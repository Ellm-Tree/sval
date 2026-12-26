// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import SwiftUI
import XCTest
@testable import Sval

/// The group boxes as the list and the grid lay them out on a screen, over
/// the real model.
@MainActor
final class GroupBoxLayoutTests: AppModelTestCase {
    private let fade = #"{"c":0.02,"h":330,"l":0.12,"to":{"c":0.2,"h":330,"l":0.42}}"#

    /// News, with one feed's group after another and nothing below them,
    /// and a group beside it.
    private func shown(_ layout: TabLayout) async throws -> (view: UICollectionView, ids: [String]) {
        let model = try await harness.launch()
        let workspace = try XCTUnwrap(model.browser.workspaceId)
        let ids = (0..<4).map { _ in AppHarness.id() }
        var ops: [[String: Any]] = []
        for (id, parent, name, color) in [(ids[0], workspace, "News", fade), (ids[1], ids[0], "One", "orange"),
                                          (ids[2], ids[0], "Two", "green"), (ids[3], workspace, "Shopping", "pink")] {
            ops.append(["kind": "addGroup", "parent": parent, "name": name, "id": id])
            var look: [String: Any] = ["kind": "setAppearance", "id": id]
            look["color"] = AppModel.appearanceColor(color)
            ops.append(look)
        }
        for (n, group) in [ids[1], ids[1], ids[2], ids[3], ids[3]].enumerated() {
            ops.append(["kind": "addTab", "parent": group, "name": "Tab \(n)", "url": "about:blank", "id": AppHarness.id()])
        }
        let added = await model.editTree(ops, side: .shared)
        XCTAssertTrue(added)
        let actions = TreeActions(open: { _ in }, toggle: { _ in }, close: { _ in Task { true } }, closeSplit: { _, _ in Task { true } },
                                  drop: { _ in }, tabMenu: { _ in UIMenu() },
                                  splitMenu: { _, _ in UIMenu() }, groupMenu: { _ in [] }, paneMenu: { _, _, _ in [] },
                                  openPane: { _ in }, pinOpened: {})
        let tree = TreeView(model: model, workspace: workspace, layout: layout, collapsed: [ids[1], ids[2]], editing: false,
                            selected: [], marked: [], scheme: .dark, tint: nil, sideways: false, reduceMotion: true,
                            dropState: TreeDropState(), actions: actions)
        let coordinator = tree.makeCoordinator()
        let view = coordinator.make(tree)
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: 390, height: 700)
        window.backgroundColor = .init(red: 0.2, green: 0.22, blue: 0.4, alpha: 1)
        view.frame = window.bounds
        window.addSubview(view)
        window.isHidden = false
        view.layoutIfNeeded()
        try await Task.sleep(for: .milliseconds(300))
        view.layoutIfNeeded()
        addTeardownBlock { @MainActor in
            withExtendedLifetime(coordinator) { window.isHidden = true }
        }
        if let folder = ProcessInfo.processInfo.environment["SVAL_SHOTS"] {
            let picture = UIGraphicsImageRenderer(bounds: window.bounds).pngData { _ in
                window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
            }
            try picture.write(to: URL(filePath: folder).appending(path: "groups-\(layout.rawValue).png"))
        }
        return (view, ids)
    }

    /// Each group's one box, by group, as the views on screen are placed.
    private func boxes(in view: UICollectionView, _ ids: [String]) throws -> [CGRect] {
        let drawn = view.subviews.filter { $0 is GroupBoxView }
        XCTAssertEqual(drawn.count, ids.count, "one box for each group")
        let layout = try XCTUnwrap(view.collectionViewLayout as? GroupBoxLayout)
        return try ids.map { id in
            let frame = try XCTUnwrap(layout.frame(of: id))
            XCTAssertEqual(drawn.filter { $0.frame == frame }.count, 1, "the box is drawn where the layout says")
            return frame
        }
    }

    func testTheListDrawsOneBoxAroundTheGroupsInAGroup() async throws {
        let (view, ids) = try await shown(.list)
        let boxes = try boxes(in: view, ids)
        XCTAssertTrue(boxes[0].contains(boxes[1]))
        XCTAssertTrue(boxes[0].contains(boxes[2]))
        XCTAssertEqual(boxes[0].maxY - boxes[2].maxY, ListMetrics.nestBottom, accuracy: 0.5)
        XCTAssertEqual(boxes[1].height, boxes[2].height, accuracy: 0.5, "a group that ends its parent is no taller")
        XCTAssertEqual(boxes[3].minY - boxes[0].maxY, ListMetrics.gap, accuracy: 0.5)
    }

    func testTheGridDrawsOneBoxAroundTheGroupsInAGroup() async throws {
        let (view, ids) = try await shown(.grid)
        let boxes = try boxes(in: view, ids)
        XCTAssertTrue(boxes[0].contains(boxes[1]))
        XCTAssertTrue(boxes[0].contains(boxes[2]))
        XCTAssertEqual(boxes[0].maxY - boxes[2].maxY, GridMetrics.boxBottom, accuracy: 0.5)
        XCTAssertEqual(boxes[1].height, boxes[2].height, accuracy: 0.5)
        XCTAssertFalse(boxes[0].intersects(boxes[3]))
    }
}
