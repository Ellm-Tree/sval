// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import XCTest
@testable import Sval

/// Where the list and the grid stand as their rows change: the rows on
/// screen hold still while one of them closes.
@MainActor
final class TreeScrollTests: AppModelTestCase {
    private var tabs: [String] = []
    private var loose: [String] = []
    private var kept: [Any] = []

    /// A Workspace of 50 tabs in five groups, on a screen that shows a few.
    private func shown(_ layout: TabLayout, in model: AppModel, workspace: String, collapsed: Set<String> = [],
                       place: TreePlace? = nil) throws
        -> (tree: TreeView, coordinator: TreeView.Coordinator, view: UICollectionView) {
        let actions = TreeActions(open: { _ in }, toggle: { _ in },
                                  close: { row in Task { await model.browser.close(row) != nil } },
                                  closeSplit: { _, _ in Task { true } },
                                  drop: { _ in }, tabMenu: { _ in UIMenu() },
                                  splitMenu: { _, _ in UIMenu() }, groupMenu: { _ in [] }, paneMenu: { _, _, _ in [] },
                                  openPane: { _ in }, pinOpened: {})
        let tree = TreeView(model: model, workspace: workspace, layout: layout, collapsed: collapsed, editing: false,
                            selected: [], marked: [], scheme: .dark, tint: nil, sideways: false, reduceMotion: false,
                            dropState: TreeDropState(), actions: actions, place: place)
        let coordinator = tree.makeCoordinator()
        let view = coordinator.make(tree)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: 390, height: 600)
        view.frame = window.bounds
        window.addSubview(view)
        window.isHidden = false
        kept += [window, coordinator]
        return (tree, coordinator, view)
    }

    private func launched() async throws -> (AppModel, String) {
        let model = try await harness.launch()
        let workspace = try XCTUnwrap(model.browser.workspaceId)
        var ops: [[String: Any]] = []
        for group in 0..<5 {
            let id = AppHarness.id()
            ops.append(["kind": "addGroup", "parent": workspace, "name": "Group \(group)", "id": id])
            ops.append(["kind": "setAppearance", "id": id, "color": ["orange", "green", "pink", "blue", "red"][group]])
            for n in 0..<10 {
                let tab = AppHarness.id()
                tabs.append(tab)
                ops.append(["kind": "addTab", "parent": id, "name": "Tab \(group).\(n)", "url": "about:blank", "id": tab])
            }
            // A tab alone between two groups, whose close takes its section.
            loose.append(AppHarness.id())
            ops.append(["kind": "addTab", "parent": workspace, "name": "Loose \(group)", "url": "about:blank", "id": loose[group]])
        }
        let added = await model.editTree(ops, side: .shared)
        XCTAssertTrue(added)
        return (model, workspace)
    }

    private func settle(_ view: UICollectionView) async throws {
        view.layoutIfNeeded()
        try await Task.sleep(for: .milliseconds(600))
        view.layoutIfNeeded()
    }

    /// Where the row of `id` stands on the screen.
    private func place(_ id: String, _ view: UICollectionView) throws -> CGFloat {
        let source = try XCTUnwrap(view.dataSource as? UICollectionViewDiffableDataSource<String, String>)
        let path = try XCTUnwrap(source.indexPath(for: id))
        return try XCTUnwrap(view.layoutAttributesForItem(at: path)).frame.minY - view.contentOffset.y
    }

    /// Closes `closing` with `front` in front, after a scroll that brings
    /// `watching` near the screen's top, and checks that it holds still.
    private func closes(_ layout: TabLayout, front: String, closing: String, watching: String, previous: String? = nil,
                        in model: AppModel, _ workspace: String, line: UInt = #line) async throws {
        if let previous { model.browser.select(previous) }
        model.browser.select(front)
        let (tree, coordinator, view) = try shown(layout, in: model, workspace: workspace)
        try await settle(view)
        let source = try XCTUnwrap(view.dataSource as? UICollectionViewDiffableDataSource<String, String>)
        view.scrollToItem(at: try XCTUnwrap(source.indexPath(for: watching)), at: .top, animated: false)
        try await settle(view)
        let before = try place(watching, view)
        XCTAssertTrue((0..<600).contains(before), "the row watched is on screen, at \(before)", line: line)
        let closed = await model.browser.close(try XCTUnwrap(model.row(closing)))
        XCTAssertNotNil(closed, line: line)
        coordinator.update(tree)
        try await settle(view)
        XCTAssertEqual(try place(watching, view), before, accuracy: 1, "the row above holds still", line: line)
    }

    func testRowsHoldStillAsATabCloses() async throws {
        let (model, workspace) = try await launched()
        for layout in [TabLayout.list, .grid] {
            let at = layout == .list ? 0 : 1
            try await closes(layout, front: tabs[5], closing: tabs[27 + at], watching: tabs[24], in: model, workspace)
        }
    }

    func testRowsHoldStillAsATabBetweenGroupsCloses() async throws {
        let (model, workspace) = try await launched()
        try await closes(.list, front: tabs[5], closing: loose[2], watching: tabs[28], in: model, workspace)
        try await closes(.grid, front: tabs[5], closing: loose[1], watching: tabs[18], in: model, workspace)
    }

    func testRowsHoldStillAsTheTabInFrontCloses() async throws {
        let (model, workspace) = try await launched()
        try await closes(.list, front: tabs[27], closing: tabs[27], watching: tabs[24], previous: tabs[2], in: model, workspace)
        try await closes(.grid, front: tabs[29], closing: tabs[29], watching: tabs[24], previous: tabs[2], in: model, workspace)
    }

    /// The list and the grid each take over where the other stood.
    func testSwitchingLayoutKeepsThePlace() async throws {
        let (model, workspace) = try await launched()
        model.browser.select(tabs[5])
        let place = TreePlace()
        var (_, _, view) = try shown(.list, in: model, workspace: workspace, place: place)
        try await settle(view)
        let source = try XCTUnwrap(view.dataSource as? UICollectionViewDiffableDataSource<String, String>)
        view.scrollToItem(at: try XCTUnwrap(source.indexPath(for: tabs[24])), at: .top, animated: false)
        try await settle(view)
        for layout in [TabLayout.grid, .list, .grid] {
            view = try shown(layout, in: model, workspace: workspace, place: place).view
            try await settle(view)
            let y = try self.place(tabs[24], view) - view.adjustedContentInset.top
            XCTAssertTrue((-1..<60).contains(y), "the row at the top stays there in the \(layout.rawValue), at \(y)")
        }
    }

    /// A tree opened with no row for the tab in front stays where it is when
    /// another tab comes to the front.
    func testALaterTabInFrontDoesNotScroll() async throws {
        let (model, workspace) = try await launched()
        let group = try XCTUnwrap(model.row(tabs[0])?.parentId)
        model.browser.select(tabs[0])
        let (tree, coordinator, view) = try shown(.list, in: model, workspace: workspace, collapsed: [group])
        try await settle(view)
        let before = view.contentOffset.y
        model.browser.select(tabs[35])
        coordinator.update(tree)
        try await settle(view)
        XCTAssertEqual(view.contentOffset.y, before, accuracy: 1)
    }

    /// Scrolled to its end, the last row stands clear of the tree's foot.
    func testTheLastRowStandsClearOfTheFoot() async throws {
        let (model, workspace) = try await launched()
        for layout in [TabLayout.list, .grid] {
            let view = try shown(layout, in: model, workspace: workspace).view
            try await settle(view)
            let source = try XCTUnwrap(view.dataSource as? UICollectionViewDiffableDataSource<String, String>)
            let last = try XCTUnwrap(source.indexPath(for: loose[4]))
            view.scrollToItem(at: last, at: .bottom, animated: false)
            try await settle(view)
            let end = view.contentSize.height + view.adjustedContentInset.bottom - view.bounds.height
            view.contentOffset.y = end
            // A card stands inside its cell, which keeps `padY` around it.
            let margin = layout == .grid ? GridMetrics.padY : 0
            let foot = try XCTUnwrap(view.layoutAttributesForItem(at: last)).frame.maxY - margin - view.contentOffset.y
            XCTAssertLessThanOrEqual(foot, view.bounds.height - 6, "in the \(layout.rawValue)")
        }
    }

    /// A tree opens with the tab in front on screen.
    func testATreeOpensOnTheTabInFront() async throws {
        let (model, workspace) = try await launched()
        model.browser.select(tabs[35])
        for layout in [TabLayout.list, .grid] {
            let view = try shown(layout, in: model, workspace: workspace).view
            try await settle(view)
            XCTAssertTrue((0..<600).contains(try place(tabs[35], view)))
        }
    }
}
