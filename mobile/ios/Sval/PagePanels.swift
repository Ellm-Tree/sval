// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import UIKit
import UniformTypeIdentifiers
import WebKit

/// A page's alert, confirm and prompt panels, as the system's alert over
/// whatever is in front, titled with the host of the frame that asked, so
/// it's clear a site wrote the text. Without a delegate WebKit answers
/// every panel as dismissed, and the page never shows it. A page out of
/// view gets the answer a dismissed panel gives.
class PagePanels: NSObject, WKUIDelegate {
    var onNewWindow: (@MainActor (WKWebViewConfiguration, WKNavigationAction) -> WKWebView?)?
    var onClose: (@MainActor () -> Void)?

    /// Without this method WebKit opens no page for a link with a target
    /// or a script's `window.open` (`UIDelegate::UIClient::createNewPage`).
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        onNewWindow?(configuration, navigationAction)
    }

    func webViewDidClose(_ webView: WKWebView) {
        onClose?()
    }

    private func present(_ alert: UIAlertController, over webView: WKWebView) -> Bool {
        var controller = webView.window?.rootViewController
        while let next = controller?.presentedViewController { controller = next }
        guard let controller, !(controller is UIAlertController) else { return false }
        controller.present(alert, animated: true)
        return true
    }

    private func alert(_ message: String, frame: WKFrameInfo) -> UIAlertController {
        UIAlertController(title: frame.request.url?.host() ?? frame.securityOrigin.host, message: message,
                          preferredStyle: .alert)
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping @MainActor () -> Void) {
        let panel = alert(message, frame: frame)
        panel.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        if !present(panel, over: webView) { completionHandler() }
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping @MainActor (Bool) -> Void) {
        let panel = alert(message, frame: frame)
        panel.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
        panel.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        if !present(panel, over: webView) { completionHandler(false) }
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping @MainActor (String?) -> Void) {
        let panel = alert(prompt, frame: frame)
        panel.addTextField { $0.text = defaultText }
        panel.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(nil) })
        panel.addAction(UIAlertAction(title: "OK", style: .default) { [weak panel] _ in
            completionHandler(panel?.textFields?.first?.text ?? "")
        })
        if !present(panel, over: webView) { completionHandler(nil) }
    }
}

/// A private page's panels, and its link menu without the preview. WebKit
/// builds a web link's preview outside the page, through Data Detectors
/// (`continueContextMenuInteractionWithDataDetectors`), and turning
/// `allowsLinkPreview` off takes the whole menu away
/// (`WKContentView._registerPreview`). A menu given here keeps WebKit's
/// own items, which it puts in place of the suggested actions
/// (`overrideSuggestedActionsForConfiguration`). A page of the user's own
/// keeps WebKit's menu, which a delegate without this method leaves it.
final class PrivatePagePanels: PagePanels {
    /// WebKit's Add to Reading List (`_WKElementAction`), which hands the
    /// address to Safari's Reading List.
    private static let readingList = "WKElementActionTypeAddToReadingList"
    /// WebKit's Copy (`_WKElementAction`), which writes the link to the
    /// pasteboard for Universal Clipboard to hand on (`PrivateWebView`).
    private static let copy = "WKElementActionTypeCopy"

    func webView(_ webView: WKWebView, contextMenuConfigurationForElement elementInfo: WKContextMenuElementInfo,
                 completionHandler: @escaping @MainActor (UIContextMenuConfiguration?) -> Void) {
        let link = elementInfo.linkURL
        completionHandler(UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { suggested in
            UIMenu(children: suggested.compactMap { element in
                switch (element as? UIAction)?.identifier.rawValue {
                case Self.readingList: nil
                case Self.copy:
                    link.map { url in
                        UIAction(title: "Copy Link", image: UIImage(systemName: "doc.on.doc")) { _ in
                            PrivateWebView.copyLocally([UTType.url.identifier: url,
                                                        UTType.utf8PlainText.identifier: url.absoluteString])
                        }
                    }
                default: element
                }
            })
        })
    }
}

/// A private page's web view. WebKit writes its Copy and Cut to the general
/// pasteboard with no local-only option (`PlatformPasteboard::write`), so
/// Universal Clipboard would hand what a private page shows to the user's
/// other devices, and no WebKit setting keeps the write local. The edit
/// menu's and the keyboard's Copy and Cut reach `copy:` and `cut:` here,
/// since `WKContentView` forwards both to its web view, and write the
/// selected text local-only instead. Copy Link with Highlight writes the
/// page's address through WebKit, so it leaves the menu. A page's own
/// script writes, `navigator.clipboard` and `execCommand("copy")`, still go
/// through WebKit's pasteboard write and reach Universal Clipboard: no
/// public WebKit setting denies or redirects them, and a user script never
/// runs in a frame's initial empty document
/// (`ShouldInjectUserScriptsInInitialEmptyDocument`), whose own clipboard
/// a page can call.
final class PrivateWebView: WKWebView {
    /// The text selected in the page, or in the field that has the focus,
    /// whose selection `getSelection` leaves out.
    private static let selection = """
        (() => {
          const field = document.activeElement;
          if (field && typeof field.selectionStart === "number" && typeof field.value === "string") {
            return field.value.substring(field.selectionStart, field.selectionEnd);
          }
          return String(window.getSelection() ?? "");
        })()
        """
    /// Deletes what `selection` read. A field's text goes through
    /// `setRangeText`, which removes exactly that range: `execCommand`'s
    /// delete also takes the space before a word in a field.
    private static let deleteSelection = """
        (() => {
          const field = document.activeElement;
          if (field && typeof field.selectionStart === "number" && typeof field.value === "string") {
            field.setRangeText("", field.selectionStart, field.selectionEnd, "end");
            field.dispatchEvent(new InputEvent("input", { bubbles: true, inputType: "deleteByCut" }));
            return;
          }
          document.execCommand("delete");
        })()
        """
    /// WebKit's Copy Link with Highlight, in the menu `buildMenu` gets
    /// (`WKContentView`'s `scrollToTextFragmentGenerationMenu`).
    private static let linkWithHighlight = "WKActionScrollToTextFragmentGeneration"

    /// Writes `item` to the pasteboard, kept off Universal Clipboard.
    static func copyLocally(_ item: [String: Any]) {
        UIPasteboard.general.setItems([item], options: [.localOnly: true])
    }

    override func copy(_ sender: Any?) {
        Task { await copySelection() }
    }

    override func cut(_ sender: Any?) {
        Task {
            guard await copySelection() else { return }
            _ = try? await evaluateJavaScript(Self.deleteSelection, contentWorld: .defaultClient)
        }
    }

    /// Copies the selected text local-only, and returns whether there was
    /// any.
    @discardableResult
    private func copySelection() async -> Bool {
        guard let text = try? await evaluateJavaScript(Self.selection, contentWorld: .defaultClient) as? String,
              !text.isEmpty else { return false }
        Self.copyLocally([UTType.utf8PlainText.identifier: text])
        return true
    }

    override func buildMenu(with builder: any UIMenuBuilder) {
        super.buildMenu(with: builder)
        // WebKit's menu holds its action in an inline menu with no
        // identifier of its own.
        builder.replaceChildren(ofMenu: .root) { children in
            children.filter { child in
                guard let menu = child as? UIMenu else { return true }
                return !menu.children.contains { ($0 as? UIAction)?.identifier.rawValue == Self.linkWithHighlight }
            }
        }
    }
}
