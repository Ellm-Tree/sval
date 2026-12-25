// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Observation
import SwiftUI
import WebKit

/// Files the pages download. Each goes to Downloads in the app's Documents,
/// which the Files app shows under On My iPhone › Sval
/// (`UIFileSharingEnabled`, `LSSupportsOpeningDocumentsInPlace`), and opens
/// in Quick Look once it has arrived. A private tab's download is kept the
/// same way, since the user asked for the file, and nothing records it. It
/// shows only while the private session is in front, and ends with the
/// session if it is still under way.
@MainActor
@Observable
final class Downloads: NSObject, WKDownloadDelegate {
    struct Item: Identifiable {
        let id = UUID()
        let download: WKDownload
        /// The tab that shows the download, when it had shown nothing.
        let tab: String?
        /// Whether a private tab started it.
        let isPrivate: Bool
        var name: String
        var fraction: Double = 0
        var destination: URL?
    }

    /// The downloads under way, oldest first.
    private(set) var items: [Item] = []
    @ObservationIgnored private var watches: [ObjectIdentifier: NSKeyValueObservation] = [:]
    /// Each tab that had shown nothing when its load became a download,
    /// with the file once it has arrived, until the tab loads a page. It
    /// shows the file (`DownloadPage`).
    private(set) var tabs: [String: URL?] = [:]
    /// The file just downloaded, which shows in Quick Look, the system's
    /// viewer with Share, Save to Files and Markup (`BrowserView`).
    var preview: URL? {
        didSet { if preview == nil { previewIsPrivate = false } }
    }
    @ObservationIgnored private var previewIsPrivate = false
    /// Told when a download fails, with the file's name.
    @ObservationIgnored var onFailure: ((String) -> Void)?
    /// Whether the private session is in front.
    @ObservationIgnored var inPrivate: () -> Bool = { false }

    /// The downloads under way that show: a private tab's only while the
    /// private session is in front.
    var shown: [Item] {
        let inPrivate = inPrivate()
        return items.filter { !$0.isPrivate || inPrivate }
    }

    /// Shows `file` in Quick Look.
    func show(_ file: URL, isPrivate: Bool) {
        preview = file
        previewIsPrivate = isPrivate
    }

    /// Takes a private tab's file out of Quick Look, as the private session
    /// leaves the front.
    func hidePrivatePreview() {
        if previewIsPrivate { preview = nil }
    }

    /// Cancels every private tab's download still under way, as the private
    /// session ends.
    func endPrivateSession() {
        for item in items where item.isPrivate {
            item.download.cancel(nil)
            finish(ObjectIdentifier(item.download))
        }
        hidePrivatePreview()
    }

    static var folder: URL { URL.documentsDirectory.appending(path: "Downloads", directoryHint: .isDirectory) }

    /// Saves `download` when the user `asked` for it. A page's script could
    /// otherwise save file after file, each opening over the page.
    func start(_ download: WKDownload, asked: Bool, tab: String?, isPrivate: Bool) {
        guard asked else {
            download.cancel(nil)
            Diagnostics.log("downloads: refused one the user didn't start")
            return
        }
        download.delegate = self
        let name = download.originalRequest?.url?.lastPathComponent ?? ""
        items.append(Item(download: download, tab: tab, isPrivate: isPrivate, name: name))
        if let tab { tabs[tab] = .some(nil) }
        let key = ObjectIdentifier(download)
        watches[key] = download.progress.observe(\.fractionCompleted) { [weak self] progress, _ in
            let fraction = progress.fractionCompleted
            Task { @MainActor in self?.update(key) { $0.fraction = fraction } }
        }
        Diagnostics.log("downloads: started, \(items.count) under way")
    }

    func forget(tab: String) {
        tabs[tab] = nil
    }

    func cancel(_ item: Item) {
        item.download.cancel(nil)
        finish(ObjectIdentifier(item.download))
        Diagnostics.log("downloads: cancelled")
    }

    // MARK: WKDownloadDelegate

    func download(_ download: WKDownload, decideDestinationUsing response: URLResponse,
                  suggestedFilename: String, completionHandler: @escaping @MainActor (URL?) -> Void) {
        do {
            try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
            let destination = Self.unused(Self.folder.appending(path: Self.safeName(suggestedFilename)))
            update(ObjectIdentifier(download)) {
                $0.name = destination.lastPathComponent
                $0.destination = destination
            }
            completionHandler(destination)
        } catch {
            Diagnostics.log("downloads: no folder: \(Diagnostics.name(error))")
            completionHandler(nil)
        }
    }

    func downloadDidFinish(_ download: WKDownload) {
        let key = ObjectIdentifier(download)
        let item = items.first { ObjectIdentifier($0.download) == key }
        let destination = item?.destination
        if let tab = item?.tab, tabs[tab] != nil { tabs[tab] = destination }
        finish(key)
        Diagnostics.log("downloads: finished")
        if let item, let destination, !item.isPrivate || inPrivate() {
            show(destination, isPrivate: item.isPrivate)
        }
    }

    func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {
        let key = ObjectIdentifier(download)
        let item = items.first { ObjectIdentifier($0.download) == key }
        finish(key)
        Diagnostics.log("downloads: failed: \(Diagnostics.name(error))")
        if item?.isPrivate != true || inPrivate() { onFailure?(item?.name ?? "") }
    }

    // MARK: Parts

    private func update(_ key: ObjectIdentifier, _ change: (inout Item) -> Void) {
        guard let index = items.firstIndex(where: { ObjectIdentifier($0.download) == key }) else { return }
        change(&items[index])
    }

    private func finish(_ key: ObjectIdentifier) {
        watches.removeValue(forKey: key)?.invalidate()
        items.removeAll { ObjectIdentifier($0.download) == key }
    }

    /// `name` as a file name in the folder: no path, and a name for none.
    nonisolated static func safeName(_ name: String) -> String {
        let last = (name as NSString).lastPathComponent
            .replacingOccurrences(of: ":", with: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return ["", ".", "..", "/"].contains(last) ? "Download" : last
    }

    /// `url`, or the first of `name 2.ext`, `name 3.ext`… that is free, so
    /// a second download of a file never replaces the first.
    nonisolated static func unused(_ url: URL, exists: (URL) -> Bool = { FileManager.default.fileExists(atPath: $0.path) }) -> URL {
        guard exists(url) else { return url }
        let folder = url.deletingLastPathComponent()
        let ext = url.pathExtension
        let stem = url.deletingPathExtension().lastPathComponent
        var number = 2
        while true {
            let name = ext.isEmpty ? "\(stem) \(number)" : "\(stem) \(number).\(ext)"
            let candidate = folder.appending(path: name)
            if !exists(candidate) { return candidate }
            number += 1
        }
    }
}

/// The downloads under way, as a glass capsule above the bar, as the ask
/// for video and audio is drawn (`MediaAsk`): the file's name with its
/// progress, and × to cancel.
struct DownloadCapsule: View {
    @Environment(AppModel.self) private var model
    let colors: BarColors

    var body: some View {
        let downloads = model.browser.downloads
        let shown = downloads.shown
        if let item = shown.last {
            let title = shown.count > 1 ? "\(item.name) and \(shown.count - 1) more" : item.name
            ClosingCapsule(colors: colors, closeLabel: "Cancel \(item.name)", onClose: { downloads.cancel(item) }) {
                HStack(spacing: Space.rowGap) {
                    Gauge(value: item.fraction) { EmptyView() }
                        .gaugeStyle(.accessoryCircularCapacity)
                        .tint(colors.ink)
                        .scaleEffect(0.4)
                        .frame(width: 22, height: 22)
                    Text(title)
                        .font(.system(.subheadline, weight: .semibold))
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .padding(.leading, Space.glassInset)
                .padding(.trailing, 10)
                .frame(minHeight: RowMetrics.target)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Downloading \(title)")
                .accessibilityValue(Text(item.fraction, format: .percent.precision(.fractionLength(0))))
            }
            .frame(maxWidth: 360)
        }
    }
}

/// A tab whose load became a download, which has no page of its own: the
/// file, its address, and the file in Quick Look once it has arrived.
struct DownloadPage: View {
    @Environment(AppModel.self) private var model
    @Environment(\.appearance) private var scheme

    let row: OutlineRow
    let address: String
    /// The file, once it has arrived.
    let file: URL?
    let workspace: OutlineRow?

    var body: some View {
        let theme = Theme(scheme, tint: model.tint(of: workspace))
        let name = file?.lastPathComponent ?? URL(string: address)?.lastPathComponent ?? address
        TabNotice(symbol: "arrow.down.doc", title: name, address: address, row: row, workspace: workspace) {
            if let file {
                Button("Open", systemImage: "doc.text.magnifyingglass") {
                    model.browser.downloads.show(file, isPrivate: model.isPrivate(row.id))
                }
                    .foregroundStyle(theme.text)
            }
        }
    }
}

/// A load that failed and left its tab empty: the system's reason, or
/// that the page's web process kept ending, the address, and the load
/// again.
struct FailedPage: View {
    @Environment(AppModel.self) private var model
    @Environment(\.appearance) private var scheme

    let failure: Page.LoadFailure
    /// The tab, which a pin's page has none of.
    let row: OutlineRow?
    let workspace: OutlineRow?

    var body: some View {
        let theme = Theme(scheme, tint: model.tint(of: workspace))
        TabNotice(symbol: "exclamationmark.triangle",
                  title: failure.keepsClosing ? "Page cannot load" : "Sval can't open this page",
                  detail: failure.keepsClosing ? nil : failure.reason,
                  address: failure.url.absoluteString, row: row, workspace: workspace,
                  openAnyway: failure.opensAnyway ? { model.browser.openAnyway() } : nil) {
            Button("Try Again", systemImage: "arrow.clockwise") { model.browser.reload() }
                .foregroundStyle(theme.text)
        }
    }
}

/// What a tab with no page of its own shows, drawn on the home page's
/// field: a glyph, a title, the address, and what can be done, which ends
/// with Close Tab for a tab.
struct TabNotice<Actions: View>: View {
    @Environment(AppModel.self) private var model
    @Environment(\.appearance) private var scheme

    let symbol: String
    let title: String
    var detail: String?
    let address: String
    let row: OutlineRow?
    let workspace: OutlineRow?
    /// Opens a page whose certificate iOS doesn't trust.
    var openAnyway: (() -> Void)?
    @ViewBuilder let actions: Actions

    var body: some View {
        let theme = Theme(scheme, tint: model.tint(of: workspace))
        let glow = theme.tint?.swatch(dark: theme.dark) ?? Color(hex: Palette.navy)
        ScrollView {
            VStack(spacing: NoticePage.spacing) {
                NoticeMark(symbol: symbol, theme: theme)
                Text(title)
                    .font(SvalFont.title(.title2))
                    .foregroundStyle(theme.text)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .accessibilityAddTraits(.isHeader)
                if let detail {
                    Text(detail)
                        .font(.system(.body))
                        .foregroundStyle(theme.body)
                        .multilineTextAlignment(.center)
                }
                NoticeAddress(address: address, theme: theme)
                HStack(spacing: Space.buttons) {
                    actions
                    if let row {
                        Button("Close Tab", systemImage: "xmark", role: .destructive) {
                            Task { await model.browser.close(row) }
                        }
                        .foregroundStyle(theme.dangerText)
                    }
                }
                .glassButtonStyle()
                .padding(.top, 4)
                if let openAnyway {
                    Button("Open Anyway", action: openAnyway)
                        .foregroundStyle(theme.text)
                        .glassButtonStyle()
                }
            }
            .padding(.horizontal, NoticePage.side)
            .padding(.vertical, NoticePage.ends)
            .frame(maxWidth: NoticePage.width)
            .frame(maxWidth: .infinity)
            .containerRelativeFrame(.vertical, alignment: .center)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background {
            if row.map({ model.isPrivate($0.id) }) ?? false {
                PrivateBackdrop()
            } else {
                HomeField(ground: theme.sheet, glow: glow, dark: theme.dark)
            }
        }
    }
}

/// The frame of a page that stands in for a tab or a Workspace's home: a
/// column of text centred on the screen.
enum NoticePage {
    /// The column from the screen's sides.
    static let side: CGFloat = 28
    /// The column's room above and below it.
    static let ends: CGFloat = 48
    /// The column's widest, on an iPad or a phone held sideways.
    static let width: CGFloat = 520
    /// The column's parts from each other.
    static let spacing: CGFloat = 16
}

/// A notice page's symbol, in a well at the head of the page.
struct NoticeMark: View {
    let symbol: String
    let theme: Theme

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 30, weight: .medium))
            .foregroundStyle(theme.body)
            .frame(width: 68, height: 68)
            .well(theme.well, edge: theme.divider, radius: Radius.tile(68))
            .accessibilityHidden(true)
    }
}

/// The address a notice page is about, in a well to select and copy from.
struct NoticeAddress: View {
    let address: String
    let theme: Theme

    var body: some View {
        Text(address)
            .font(SvalFont.code(.footnote))
            .foregroundStyle(theme.body)
            .lineLimit(3)
            .textSelection(.enabled)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.well, in: .rect(cornerRadius: Radius.well))
    }
}
