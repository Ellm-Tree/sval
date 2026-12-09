/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "mozilla/extensions/SvalBlockedSites.h"

#include "mozilla/Maybe.h"
#include "mozilla/OriginAttributes.h"
#include "mozilla/dom/BrowsingContext.h"
#include "mozilla/dom/Document.h"
#include "mozilla/dom/WindowGlobalParent.h"
#include "mozilla/extensions/MatchPattern.h"
#include "nsIChannel.h"
#include "nsICookieJarSettings.h"
#include "nsILoadInfo.h"
#include "nsIPrincipal.h"
#include "nsIURI.h"
#include "nsPIDOMWindow.h"
#include "nsString.h"
#include "nsXULAppAPI.h"

namespace mozilla::extensions {

// The entry of aHost, or of the nearest name above it, each with aPort after
// it: true or false where one decides, Nothing where none names them.
static Maybe<bool> EntryAlong(const AtomSet& aSites, const nsACString& aHost,
                              const nsACString& aPort) {
  nsAutoCString host(aHost);
  while (!host.IsEmpty()) {
    // An IPv6 literal is in brackets before a port, as a URL writes it.
    nsAutoCString name(host);
    if (!aPort.IsEmpty()) {
      if (host.Contains(':')) {
        name.Insert('[', 0);
        name.Append(']');
      }
      name.Append(aPort);
    }
    if (aSites.Contains(name)) {
      return Some(true);
    }
    if (aSites.Contains("~"_ns + name)) {
      return Some(false);
    }
    int32_t dot = host.FindChar('.');
    if (dot < 0) {
      break;
    }
    host.Cut(0, dot + 1);
  }
  return Nothing();
}

bool SvalHostInSites(const AtomSet& aSites, const nsACString& aName) {
  if (aName.IsEmpty()) {
    return false;
  }
  // aName is "host", "host:port" or "[ipv6]:port". A bare IPv6 literal has
  // several colons and no port.
  nsAutoCString host(aName);
  nsAutoCString port;
  if (host.First() == '[') {
    int32_t close = host.FindChar(']');
    if (close < 0) {
      return false;
    }
    port = Substring(host, close + 1);
    host = Substring(host, 1, close - 1);
  } else {
    int32_t colon = host.FindChar(':');
    if (colon >= 0 && host.RFindChar(':') == colon) {
      port = Substring(host, colon);
      host.Truncate(colon);
    }
  }
  // A fully qualified host ("example.com.") is the same site as without its
  // final dot.
  if (StringEndsWith(host, "."_ns)) {
    host.Truncate(host.Length() - 1);
  }
  // A port other than the scheme's own can be a server of its own, so the
  // entries naming the port decide before those naming the host alone.
  if (!port.IsEmpty()) {
    if (Maybe<bool> entry = EntryAlong(aSites, host, port)) {
      return *entry;
    }
  }
  if (Maybe<bool> entry = EntryAlong(aSites, host, ""_ns)) {
    return *entry;
  }
  return aSites.Contains("*"_ns);
}

static constexpr char16_t kWorkspaceMark = u'%';

bool SvalHasWorkspaces(const nsTArray<nsString>& aSites) {
  for (const nsString& entry : aSites) {
    if (!entry.IsEmpty() && entry.First() == kWorkspaceMark) {
      return true;
    }
  }
  return false;
}

bool SvalWorkspaceBlocked(const AtomSet& aSites, const nsACString& aWorkspace) {
  return !aSites.Contains("%"_ns + aWorkspace);
}

static void WorkspaceOf(dom::BrowsingContext* aContext,
                        nsACString& aWorkspace) {
  aWorkspace.Truncate();
  if (aContext) {
    aContext->Top()->GetSvalWorkspace(aWorkspace);
  }
}

void SvalWorkspaceOfLoad(nsILoadInfo* aLoadInfo, nsACString& aWorkspace) {
  uint64_t id = 0;
  if (aLoadInfo) {
    id = aLoadInfo->GetFrameBrowsingContextID();
    if (!id) {
      id = aLoadInfo->GetAssociatedBrowsingContextID();
    }
    if (!id) {
      id = aLoadInfo->GetBrowsingContextID();
    }
  }
  RefPtr<dom::BrowsingContext> context = dom::BrowsingContext::Get(id);
  WorkspaceOf(context, aWorkspace);
}

void SvalWorkspaceOfWindow(nsPIDOMWindowOuter* aWindow,
                           nsACString& aWorkspace) {
  WorkspaceOf(aWindow ? aWindow->GetBrowsingContext() : nullptr, aWorkspace);
}

void SvalNameOfURI(nsIURI* aURI, nsACString& aName) {
  aName.Truncate();
  nsAutoCString host;
  if (!aURI || NS_FAILED(aURI->GetAsciiHost(host)) || host.IsEmpty()) {
    return;
  }
  int32_t port = -1;
  if (NS_FAILED(aURI->GetPort(&port)) || port == -1) {
    aName = host;
    return;
  }
  // GetAsciiHostPort leaves out a port that is the scheme's own, and writes
  // an IPv6 literal in its brackets.
  (void)aURI->GetAsciiHostPort(aName);
}

// A web page's name; false for any other principal. A site rule names a web
// site, so an extension's own page, which has a content principal of its
// own, is on no site.
static bool NameOf(nsIPrincipal* aPrincipal, nsACString& aName) {
  aName.Truncate();
  if (!aPrincipal || !aPrincipal->GetIsContentPrincipal() ||
      !(aPrincipal->SchemeIs("http") || aPrincipal->SchemeIs("https"))) {
    return false;
  }
  nsCOMPtr<nsIURI> uri = aPrincipal->GetURI();
  SvalNameOfURI(uri, aName);
  return !aName.IsEmpty();
}

static void SiteOfPartitionKey(nsICookieJarSettings* aSettings,
                               nsACString& aSite) {
  aSite.Truncate();
  if (!aSettings) {
    return;
  }
  nsAutoString partitionKey;
  if (NS_FAILED(aSettings->GetPartitionKey(partitionKey)) ||
      partitionKey.IsEmpty()) {
    return;
  }
  nsAutoString scheme;
  nsAutoString baseDomain;
  int32_t port;
  bool foreignByAncestorContext;
  if (OriginAttributes::ParsePartitionKey(partitionKey, scheme, baseDomain,
                                          port, foreignByAncestorContext)) {
    CopyUTF16toUTF8(baseDomain, aSite);
    if (port != -1) {
      if (aSite.Contains(':') && aSite.First() != '[') {
        aSite.Insert('[', 0);
        aSite.Append(']');
      }
      aSite.Append(':');
      aSite.AppendInt(port);
    }
  }
}

void SvalTopLevelHost(nsILoadInfo* aLoadInfo, nsICookieJarSettings* aSettings,
                      nsACString& aHost) {
  if (aLoadInfo) {
    if (XRE_IsParentProcess()) {
      RefPtr<dom::WindowGlobalParent> window =
          dom::WindowGlobalParent::GetByInnerWindowId(
              aLoadInfo->GetInnerWindowID());
      if (window &&
          NameOf(window->TopWindowContext()->DocumentPrincipal(), aHost)) {
        return;
      }
    }
    if (NameOf(aLoadInfo->GetTopLevelPrincipal(), aHost)) {
      return;
    }
  }
  SiteOfPartitionKey(aSettings, aHost);
}

void SvalTopLevelHostOfWindow(nsPIDOMWindowOuter* aWindow, nsACString& aHost) {
  for (nsPIDOMWindowOuter* window = aWindow; window;) {
    dom::Document* doc = window->GetExtantDoc();
    dom::BrowsingContext* context = window->GetBrowsingContext();
    if (!doc || !context) {
      break;
    }
    if (context->IsTop()) {
      if (NameOf(doc->NodePrincipal(), aHost)) {
        return;
      }
      break;
    }
    if (nsCOMPtr<nsIChannel> channel = doc->GetChannel()) {
      nsCOMPtr<nsILoadInfo> loadInfo = channel->LoadInfo();
      if (NameOf(loadInfo->GetTopLevelPrincipal(), aHost)) {
        return;
      }
    }
    window = context->GetParent()->GetDOMWindow();
  }
  dom::Document* doc = aWindow->GetExtantDoc();
  SiteOfPartitionKey(doc ? doc->CookieJarSettings() : nullptr, aHost);
}

}  // namespace mozilla::extensions
