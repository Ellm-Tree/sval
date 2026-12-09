// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import UIKit
import UniformTypeIdentifiers

/// The share sheet's Open in Sval: hands the shared web address to Sval and
/// closes. It shows nothing of its own.
final class OpenViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        Task { await openShared() }
    }

    private func openShared() async {
        guard let context = extensionContext else { return }
        guard let page = await sharedPage(in: context), let link = OpenInSval.link(to: page),
              open(link)
        else {
            context.cancelRequest(withError: CocoaError(.featureUnsupported))
            return
        }
        context.completeRequest(returningItems: nil)
    }

    /// The first web address among the items the share sheet passed.
    private func sharedPage(in context: NSExtensionContext) async -> URL? {
        let attachments = (context.inputItems as? [NSExtensionItem] ?? [])
            .flatMap { $0.attachments ?? [] }
        for provider in attachments
        where provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
            guard let url = try? await provider.loadItem(forTypeIdentifier: UTType.url.identifier) as? URL,
                  let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https"
            else { continue }
            return url
        }
        return nil
    }

    /// Opens `link` through the host app's `UIApplication`. An action
    /// extension has no API that opens a URL: `NSExtensionContext.open` works
    /// only in a widget, and `UIApplication.shared` is unavailable to an
    /// extension. The extension's view sits in the host's responder chain,
    /// which reaches the host's `UIApplication`.
    private func open(_ link: URL) -> Bool {
        var responder: UIResponder? = self
        while let current = responder {
            if let application = current as? UIApplication {
                application.open(link)
                return true
            }
            responder = current.next
        }
        return false
    }
}
