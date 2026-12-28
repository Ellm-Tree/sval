// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit
import XCTest
@testable import Sval

/// A visit's Allow Video and Audio covers its site's pages for an hour,
/// as a desktop visit does.
final class MediaVisitTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private var visit: Page.Visit { Page.Visit(site: "example.com", since: start) }

    func testItCoversEveryPageOfItsSite() {
        XCTAssertTrue(visit.covers("example.com", at: start + 60))
        XCTAssertTrue(visit.covers("www.example.com", at: start + 60))
        XCTAssertTrue(visit.covers("video.example.com", at: start + 60))
    }

    func testItCoversNoOtherSite() {
        XCTAssertFalse(visit.covers("example.org", at: start + 60))
        XCTAssertFalse(visit.covers("example.com.evil.test", at: start + 60))
    }

    func testItEndsAfterAnHour() {
        XCTAssertTrue(visit.covers("example.com", at: start + 3599))
        XCTAssertFalse(visit.covers("example.com", at: start + 3600))
    }
}

/// What a top-level load does with a page made for one video and audio
/// choice, at a site with another (`mediaLoad`).
@MainActor
final class MediaLoadTests: XCTestCase {
    private func load(_ type: WKNavigationType, appLoading: Bool = false, method: String? = "GET",
                      covered: Bool = false, choice: SiteRules.Media = .block, madeFor: SiteRules.Media = .allow,
                      canRemake: Bool = true) -> Page.MediaLoad {
        Page.mediaLoad(type, appLoading: appLoading, method: method, covered: covered, choice: choice,
                       madeFor: madeFor, canRemake: canRemake)
    }

    func testALinkFollowedToASiteWithAnotherChoiceMakesANewPage() {
        XCTAssertEqual(load(.linkActivated), .remake)
    }

    func testSvalsOwnLoadMakesANewPage() {
        XCTAssertEqual(load(.other, appLoading: true), .remake)
    }

    func testALinkToASiteWithTheSameChoiceKeepsThePage() {
        XCTAssertEqual(load(.linkActivated, choice: .allow), .keep(.allow))
    }

    /// A page's own script load, a reload and Back and Forward keep the
    /// page, guarded by the site's choice.
    func testALoadTheUserDidNotAskForKeepsThePageGuarded() {
        XCTAssertEqual(load(.other), .keep(.block))
        XCTAssertEqual(load(.reload), .keep(.block))
        XCTAssertEqual(load(.backForward), .keep(.block))
    }

    func testAPostKeepsThePage() {
        XCTAssertEqual(load(.linkActivated, method: "POST"), .keep(.block))
    }

    /// A page allowed to play where it stood keeps WebKit's press rule, so
    /// its next load makes a page without it.
    func testALoadOfAPageAllowedInPlaceMakesANewPage() {
        XCTAssertEqual(load(.linkActivated, covered: true, madeFor: .ask), .remake)
        XCTAssertEqual(load(.reload, covered: true, madeFor: .ask), .again)
        XCTAssertEqual(load(.reload, choice: .allow, madeFor: .ask), .again)
        XCTAssertEqual(load(.reload, method: "POST", covered: true, madeFor: .ask), .keep(.allow))
        XCTAssertEqual(load(.other, covered: true, madeFor: .ask), .keep(.allow))
    }

    func testALoadAVisitCoversIsAllowed() {
        XCTAssertEqual(load(.linkActivated, covered: true), .keep(.allow))
        XCTAssertEqual(load(.reload, covered: true), .keep(.allow))
    }

    func testAPageNothingCanRemakeIsKept() {
        XCTAssertEqual(load(.linkActivated, canRemake: false), .keep(.block))
    }
}

/// Media a page's guard refused starts where it is once the user allows it
/// (`Page.mediaGuard`), under the playback rule WebKit fixes for the page.
@MainActor
final class MediaAllowedInPlaceTests: XCTestCase {
    private final class Loaded: NSObject, WKNavigationDelegate {
        var finished: CheckedContinuation<Void, Never>?
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            finished?.resume()
            finished = nil
        }
    }

    /// Hands the guard's words to `heard`.
    private final class Heard: NSObject, WKScriptMessageHandler {
        var heard: (String) -> Void = { _ in }
        var token = ""
        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let words = message.body as? [String], words.count == 2 else { return }
            token = words[1]
            heard(words[0])
        }
    }

    /// A page with a sound of its own making, for a player to play.
    private static let html = """
        <!doctype html><body><script>
        const samples = 16000, bytes = new DataView(new ArrayBuffer(44 + samples));
        const text = (at, value) => [...value].forEach((c, i) => bytes.setUint8(at + i, c.charCodeAt(0)));
        text(0, "RIFF"); bytes.setUint32(4, 36 + samples, true); text(8, "WAVEfmt ");
        bytes.setUint32(16, 16, true); bytes.setUint16(20, 1, true); bytes.setUint16(22, 1, true);
        bytes.setUint32(24, 8000, true); bytes.setUint32(28, 8000, true);
        bytes.setUint16(32, 1, true); bytes.setUint16(34, 8, true);
        text(36, "data"); bytes.setUint32(40, samples, true);
        for (let i = 0; i < samples; i++) bytes.setUint8(44 + i, 128);
        const sound = URL.createObjectURL(new Blob([bytes.buffer], { type: "audio/wav" }));
        function player() {
          const made = document.createElement("video");
          made.muted = true; made.loop = true; made.playsInline = true; made.src = sound;
          document.body.append(made);
          return made;
        }
        const tried = media => media.play().then(() => "played", error => error.name);
        </script></body>
        """

    private let heard = Heard()
    private let loaded = Loaded()

    private func page() async -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = .all
        configuration.userContentController.add(heard, contentWorld: .page, name: Page.blockedMessage)
        configuration.userContentController.addUserScript(WKUserScript(
            source: Page.mediaGuard(deny: false, ask: true, presses: true),
            injectionTime: .atDocumentStart, forMainFrameOnly: false, in: .page))
        let view = WKWebView(frame: CGRect(x: 0, y: 0, width: 320, height: 640), configuration: configuration)
        // WebKit plays nothing for a page out of a window.
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        scene?.windows.first?.addSubview(view)
        addTeardownBlock { @MainActor in view.removeFromSuperview() }
        view.navigationDelegate = loaded
        await withCheckedContinuation { finished in
            loaded.finished = finished
            view.loadHTMLString(Self.html, baseURL: URL(string: "https://www.example.com/"))
        }
        return view
    }

    /// Runs `script` in the page with no press standing, which the app's
    /// own scripts otherwise count as.
    private func answer(_ script: String, in view: WKWebView) async throws -> String? {
        let later = "return await new Promise(done => setTimeout(async () => done(await (async () => { \(script) })()), 1500))"
        return try await view.callAsyncJavaScript(later, contentWorld: .page) as? String
    }

    private func playing(_ name: String, in view: WKWebView) async throws -> Bool {
        for _ in 0..<50 {
            let script = "!window.\(name).paused && window.\(name).currentTime > 0"
            if try await view.evaluateJavaScript(script) as? Bool == true { return true }
            try await Task.sleep(for: .milliseconds(100))
        }
        return false
    }

    func testRefusedMediaStartsOnceAllowed() async throws {
        let view = await page()
        let refused = try await answer("""
            window.first = player(); window.givenUp = player();
            const all = [await tried(first), await tried(givenUp)];
            givenUp.pause();
            return all.join();
            """, in: view)
        XCTAssertEqual(refused, "NotAllowedError,NotAllowedError")
        _ = try await view.evaluateJavaScript(Page.allowScript(heard.token), in: nil, contentWorld: .defaultClient)
        let started = try await playing("first", in: view)
        XCTAssertTrue(started, "what was refused plays, on the same page")
        let paused = try await view.evaluateJavaScript("window.givenUp.paused") as? Bool
        XCTAssertEqual(paused, true, "media the page paused stays paused")
    }

    /// The guard tells Sval its token with a function the page can't replace,
    /// and only a token of its form goes into a script.
    func testThePageCannotReadTheToken() async throws {
        let view = await page()
        let read = try await answer("""
            window.read = "nothing";
            const handler = webkit.messageHandlers.\(Page.blockedMessage);
            try { handler.postMessage = words => { window.read = words.join(); }; } catch (e) {}
            await tried(player());
            return window.read;
            """, in: view)
        XCTAssertEqual(read, "nothing")
        XCTAssertTrue(Page.isGuardToken(heard.token))
        XCTAssertFalse(Page.isGuardToken("a\")); alert(1); (\""))
        XCTAssertFalse(Page.isGuardToken(""))
    }

    /// The app's own page, allowed as the bar's button allows it, twice: a
    /// second Allow reaches a document the first one reached.
    func testThePageInTheAppStartsItsMediaInPlace() async throws {
        let page = Page.stubbed(media: .ask)
        page.view.frame = CGRect(x: 0, y: 0, width: 320, height: 640)
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        scene?.windows.first?.addSubview(page.view)
        addTeardownBlock { @MainActor in page.view.removeFromSuperview() }
        let committed = expectation(description: "the document commits")
        page.onLoad = { committed.fulfill() }
        page.view.loadHTMLString(Self.html, baseURL: URL(string: "https://www.example.com/"))
        await fulfillment(of: [committed], timeout: 20)
        page.onLoad = nil
        for name in ["first", "second"] {
            let refused = try await answer("window.\(name) = player(); return tried(\(name));", in: page.view)
            XCTAssertEqual(refused, "NotAllowedError")
            page.allowMedia(for: Page.Visit(site: "example.com", since: .now))
            let started = try await playing(name, in: page.view)
            XCTAssertTrue(started, "the \(name) video plays")
        }
    }

    /// A page allowed as it was made takes a stricter choice where it
    /// stands: what plays plays on, and the next play is refused.
    func testAStricterChoiceHoldsFromTheNextPlay() async throws {
        let page = Page.stubbed(media: .allow)
        page.view.frame = CGRect(x: 0, y: 0, width: 320, height: 640)
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        scene?.windows.first?.addSubview(page.view)
        addTeardownBlock { @MainActor in page.view.removeFromSuperview() }
        let committed = expectation(description: "the document commits")
        page.onLoad = { committed.fulfill() }
        page.view.loadHTMLString(Self.html, baseURL: URL(string: "https://www.example.com/"))
        await fulfillment(of: [committed], timeout: 20)
        page.onLoad = nil
        let allowed = try await answer("window.first = player(); return tried(first);", in: page.view)
        XCTAssertEqual(allowed, "played")
        for choice in [SiteRules.Media.ask, .block] {
            page.follow(choice)
            let next = try await answer("""
                const context = new AudioContext();
                const sound = await context.resume().then(() => "played", error => error.name);
                return [await tried(player()), sound, first.paused].join();
                """, in: page.view)
            XCTAssertEqual(next, "NotAllowedError,NotAllowedError,false", choice.words)
        }
        XCTAssertFalse(page.suspensions.contains(.deny), "WebKit's hold would stop what plays")
        _ = try await page.view.evaluateJavaScript("first.pause(); null")
        for _ in 0..<50 where !page.suspensions.contains(.deny) { try await Task.sleep(for: .milliseconds(100)) }
        XCTAssertTrue(page.suspensions.contains(.deny), "and takes over once nothing plays")
        page.follow(.allow)
        let again = try await answer("return tried(player());", in: page.view)
        XCTAssertEqual(again, "played")
    }

    /// WebKit still asks for a press for media the page adds once allowed,
    /// which the guard reports, and Sval's next press starts.
    func testMediaAddedAfterwardsStartsOnTheNextAllow() async throws {
        let view = await page()
        _ = try await view.evaluateJavaScript(Page.allowScript(heard.token), in: nil, contentWorld: .defaultClient)
        let reported = expectation(description: "the refusal reported")
        reported.assertForOverFulfill = false
        heard.heard = { if $0 == "press" { reported.fulfill() } }
        let later = try await answer("window.later = player(); return tried(later);", in: view)
        XCTAssertEqual(later, "NotAllowedError")
        await fulfillment(of: [reported], timeout: 5)
        _ = try await view.evaluateJavaScript(Page.allowScript(heard.token), in: nil, contentWorld: .defaultClient)
        let started = try await playing("later", in: view)
        XCTAssertTrue(started)
    }
}

/// Sval suspends a page's media for each of its reasons, and tells WebKit
/// once as the first comes and once as the last goes, since WebKit counts
/// its suspensions.
final class MediaSuspensionTests: XCTestCase {
    func testOnlyTheFirstReasonSuspends() {
        var held = Page.Suspensions()
        XCTAssertTrue(held.add(.deny))
        XCTAssertFalse(held.add(.hold))
        XCTAssertFalse(held.add(.hold))
        XCTAssertEqual(held.reasons, [.deny, .hold])
    }

    func testOnlyTheLastReasonGoingResumes() {
        var held = Page.Suspensions()
        _ = held.add(.deny)
        _ = held.add(.privacy)
        XCTAssertFalse(held.remove([.privacy]))
        XCTAssertFalse(held.remove([.hold]), "a reason not held changes nothing")
        XCTAssertTrue(held.remove([.deny]))
        XCTAssertFalse(held.remove([.deny]), "nothing is left to resume")
        XCTAssertTrue(held.add(.hold), "and the next reason suspends again")
    }

    func testReasonsGoingTogetherResumeOnce() {
        var held = Page.Suspensions()
        _ = held.add(.hold)
        _ = held.add(.privacy)
        XCTAssertTrue(held.remove([.hold, .privacy]))
    }
}

/// A page's media controls are for media the user can see or hear: a
/// muted video off the screen plays on without them.
final class PlayingFramesTests: XCTestCase {
    func testMediaShownAndHeardIsPerceived() {
        var frames = PlayingFrames()
        XCTAssertTrue(frames.report("a", playing: true, muted: false, unseen: false))
        XCTAssertTrue(frames.perceived)
        XCTAssertFalse(frames.allMuted)
    }

    func testMutedMediaInViewIsPerceivedMuted() {
        var frames = PlayingFrames()
        XCTAssertTrue(frames.report("a", playing: true, muted: true, unseen: false))
        XCTAssertTrue(frames.perceived)
        XCTAssertTrue(frames.allMuted)
    }

    func testUnseenMediaPlaysWithoutControls() {
        var frames = PlayingFrames()
        XCTAssertFalse(frames.report("a", playing: true, muted: true, unseen: true))
        XCTAssertFalse(frames.perceived)
        XCTAssertFalse(frames.isEmpty, "it still plays, so a pause covers it")
    }

    func testUnseenMediaComingIntoViewGetsControls() {
        var frames = PlayingFrames()
        _ = frames.report("a", playing: true, muted: true, unseen: true)
        XCTAssertTrue(frames.report("a", playing: true, muted: true, unseen: false))
        XCTAssertTrue(frames.perceived)
    }

    /// An unseen frame's sound says nothing of what the user hears.
    func testOnlyFramesInViewSayWhetherAllIsMuted() {
        var frames = PlayingFrames()
        _ = frames.report("seen", playing: true, muted: true, unseen: false)
        XCTAssertFalse(frames.report("hidden", playing: true, muted: true, unseen: true))
        XCTAssertTrue(frames.allMuted)
        XCTAssertTrue(frames.report("other", playing: true, muted: false, unseen: false))
        XCTAssertFalse(frames.allMuted)
    }

    func testTheLastFrameInViewStoppingEndsWhatIsPerceived() {
        var frames = PlayingFrames()
        _ = frames.report("seen", playing: true, muted: false, unseen: false)
        _ = frames.report("hidden", playing: true, muted: true, unseen: true)
        XCTAssertTrue(frames.report("seen", playing: false, muted: false, unseen: false))
        XCTAssertFalse(frames.perceived)
        XCTAssertFalse(frames.isEmpty)
    }

    func testTheSameReportAgainChangesNothing() {
        var frames = PlayingFrames()
        _ = frames.report("a", playing: true, muted: false, unseen: false)
        XCTAssertFalse(frames.report("a", playing: true, muted: false, unseen: false))
    }
}

/// Where a load of an address no web page has goes (`Page.outside`).
@MainActor
final class OutsideLoadTests: XCTestCase {
    private func url(_ text: String) -> URL { URL(string: text)! }
    private let plain = WKWebViewConfiguration()

    private func outside(_ text: String, _ type: WKNavigationType,
                         in configuration: WKWebViewConfiguration? = nil) -> Page.Outside? {
        Page.outside(url(text), type, in: configuration ?? plain)
    }

    func testWebAddressesStayInTheTab() {
        for text in ["https://example.com", "http://example.com", "about:blank", "data:text/plain,hi",
                     "blob:https://example.com/1", "javascript:void(0)",
                     "x-apple-data-detectors://0"] {
            XCTAssertNil(outside(text, .linkActivated), text)
        }
    }

    func testATappedLinkOpensItsApp() {
        for text in ["tel:+15555550100", "mailto:a@example.com", "sms:+15555550100", "maps:?q=cafe"] {
            XCTAssertEqual(outside(text, .linkActivated), .open(url(text)), text)
        }
    }

    func testAScriptOpensOnlyWhatIOSAsksAbout() {
        XCTAssertEqual(outside("tel:+15555550100", .other), .open(url("tel:+15555550100")))
        XCTAssertEqual(outside("mailto:a@example.com", .other), .drop)
        XCTAssertEqual(outside("someapp://open", .other), .drop)
    }

    func testASchemeThePageHandlesStaysInTheTab() {
        let configuration = WKWebViewConfiguration()
        configuration.setURLSchemeHandler(LocalPages(), forURLScheme: LocalPages.scheme)
        XCTAssertNil(outside("\(LocalPages.scheme)://pages/one", .other, in: configuration))
        XCTAssertNil(outside("\(LocalPages.scheme)://pages/one", .linkActivated, in: configuration))
    }
}
