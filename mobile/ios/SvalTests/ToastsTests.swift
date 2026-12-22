// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

@testable import Sval
import XCTest

/// The toasts' presenter: where a toast shows for what covers the main
/// screen, that a new toast takes the place of the one showing, and how
/// long each shows. Its waits are recorded and return at once.
@MainActor
final class ToastsTests: XCTestCase {
    /// The seconds each wait was asked for, in order.
    private var waits: [Double] = []

    private func presenter(assistive: Bool = false) -> Toasts {
        Toasts(windowed: false, wait: { [weak self] seconds in
            await MainActor.run { self?.waits.append(seconds) }
        }, assistive: { assistive })
    }

    func testPlaceForEachCover() {
        XCTAssertEqual(Toasts.place(cover: .none, barHeight: 100), .bottom(lift: 112))
        XCTAssertEqual(Toasts.place(cover: .workspace, barHeight: 100), .top)
        XCTAssertEqual(Toasts.place(cover: .other, barHeight: 100), .top)
    }

    func testPlaceFollowsWhatItIsTold() {
        let toasts = presenter()
        toasts.barHeight = 80
        XCTAssertEqual(toasts.place, .bottom(lift: 92), "nothing open: above the bar")
        toasts.barHeight = 50
        XCTAssertEqual(toasts.place, .bottom(lift: 62), "a folded bar lowers the toast")
        toasts.covered(by: .workspace)
        XCTAssertEqual(toasts.place, .top, "the Workspace sheet or panel open: at the top")
        toasts.covered(by: .other)
        XCTAssertEqual(toasts.place, .top, "another sheet open: at the top")
        toasts.covered(by: .none)
        XCTAssertEqual(toasts.place, .bottom(lift: 62), "the sheet closed: above the bar again")
    }

    func testNewToastReplacesTheOneShowing() async {
        // Waits that never end by themselves: only the replacement calls
        // the first one off, and nothing waits on the second.
        let toasts = Toasts(windowed: false, wait: { _ in try? await Task.sleep(for: .seconds(3600)) }, assistive: { false })
        let first = Toast(text: "Closed 1 tab")
        let second = Toast(text: "Closed 2 tabs")
        toasts.show(first)
        let firstTimer = toasts.timer
        toasts.show(second)
        XCTAssertEqual(toasts.current?.id, second.id)
        // The first toast's wait was called off, so it puts nothing away.
        await firstTimer?.value
        XCTAssertEqual(toasts.current?.id, second.id)
        toasts.dismiss(first.id)
        XCTAssertEqual(toasts.current?.id, second.id, "putting away a toast no longer showing leaves the new one")
    }

    func testEachToastShowsForItsSeconds() async {
        let toasts = presenter()
        let toast = Toast(text: "Closed 1 tab", undo: {})
        toasts.show(toast)
        await toasts.timer?.value
        XCTAssertEqual(waits, [5])
        XCTAssertNil(toasts.current, "it goes once its wait is up")

        var removed = Toast(text: "Removed from example.com")
        removed.seconds = 8
        toasts.show(removed)
        await toasts.timer?.value
        toasts.show(.privateClosed)
        await toasts.timer?.value
        XCTAssertEqual(waits, [5, 8, 3])
        XCTAssertNil(toasts.current)
    }

    /// The bar that shows the time left: on a toast with Undo while it is
    /// timed and motion is allowed, and on no other.
    func testTheCountdownShowsOnATimedUndo() {
        let undoable = Toast(text: "Deleted the “Work” group", undo: {})
        XCTAssertTrue(Toasts.countsDown(undoable, timed: true, reduceMotion: false))
        XCTAssertFalse(Toasts.countsDown(undoable, timed: false, reduceMotion: false), "no timer, no bar")
        XCTAssertFalse(Toasts.countsDown(undoable, timed: true, reduceMotion: true), "none with Reduce Motion")
        XCTAssertFalse(Toasts.countsDown(Toast(text: "Closed 1 tab"), timed: true, reduceMotion: false),
                       "nothing to act on")
        XCTAssertFalse(Toasts.countsDown(.privateClosed, timed: true, reduceMotion: false), "a notice")

        XCTAssertTrue(presenter().showing(undoable).timed)
        XCTAssertFalse(presenter(assistive: true).showing(undoable).timed,
                       "a toast with Undo that waits for VoiceOver has no timer")
        XCTAssertTrue(presenter(assistive: true).showing(Toast(text: "Closed 1 tab")).timed)
    }

    /// The countdown runs from when the toast came up, wherever it moves.
    func testMovingAToastKeepsItsCountdown() {
        let toasts = Toasts(windowed: false, wait: { _ in try? await Task.sleep(for: .seconds(3600)) }, assistive: { false })
        toasts.show(Toast(text: "Closed 1 tab", undo: {}))
        let started = toasts.started
        toasts.covered(by: .workspace)
        XCTAssertEqual(toasts.started, started, "moved to the top")
        toasts.covered(by: .none)
        XCTAssertEqual(toasts.started, started, "moved back above the bar")
        toasts.show(Toast(text: "Closed 2 tabs", undo: {}))
        XCTAssertGreaterThan(toasts.started, started, "a new toast starts full")
    }

    func testUndoStaysWhileVoiceOverRuns() async {
        let toasts = presenter(assistive: true)
        let undoable = Toast(text: "Closed 1 tab", undo: {})
        toasts.show(undoable)
        XCTAssertNil(toasts.timer, "a toast with Undo waits for VoiceOver to reach it")
        XCTAssertEqual(toasts.current?.id, undoable.id)
        toasts.dismiss(undoable.id)
        XCTAssertNil(toasts.current, "the escape gesture puts it away")

        toasts.show(Toast(text: "Closed 1 tab"))
        await toasts.timer?.value
        XCTAssertEqual(waits, [5], "one with nothing to undo goes as usual")
        XCTAssertNil(toasts.current)
    }
}

private extension Toasts {
    func showing(_ toast: Toast) -> Toasts {
        show(toast)
        return self
    }
}
