// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import Foundation

#if DEBUG
/// Sample sites for the App Store's screenshots: a recipe blog whose
/// newsletter offer covers the recipe, for Remove from This Site, and a
/// music page, for the media card. `Page.load` serves them from here
/// under their own addresses, so no real site shows in a screenshot.
/// Neither name is registered to anyone. Their picture and recording are
/// in the public domain (CC0), loaded from Wikimedia Commons.
enum DemoPages {
    static let recipe = "https://basilandbrine.com/recipes/ten-minute-tomato-sauce/"
    static let music = "https://lowlampradio.fm/now-playing/"

    /// The page for `url`, in the showroom only.
    static func html(for url: URL) -> String? {
        guard Demo.showroom else { return nil }
        switch url.absoluteString {
        case recipe: return recipePage
        case music: return musicPage
        default: return nil
        }
    }

    // The offer's classes avoid the words that filter lists hide on every
    // site, such as "newsletter", "popup" and "modal", so blocking leaves
    // it for the picker.
    private static let recipePage = """
    <!DOCTYPE html>
    <html lang="en">
    <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Ten-Minute Tomato Sauce · Basil & Brine</title>
    <style>
    :root { --ink: #2b2420; --soft: #6f625a; --accent: #b8452a; --paper: #fbf7f1; --line: #eadfd3; }
    body { margin: 0; background: var(--paper); color: var(--ink); font: 18px/1.6 Georgia, serif; }
    .top { display: flex; align-items: center; justify-content: space-between; padding: 14px 20px;
      background: #fff; border-bottom: 1px solid var(--line); font-family: "Avenir Next", sans-serif; }
    .brand { font-weight: 700; font-size: 22px; color: var(--accent); letter-spacing: .01em; }
    .links { display: flex; gap: 18px; font-size: 15px; color: var(--soft); }
    main { max-width: 760px; margin: 0 auto; padding: 22px 20px 80px; }
    .kicker { font: 600 12px "Avenir Next", sans-serif; letter-spacing: .12em; text-transform: uppercase; color: var(--accent); }
    h1 { font-size: 36px; line-height: 1.1; margin: 6px 0 10px; }
    .by { font: 14px "Avenir Next", sans-serif; color: var(--soft); margin-bottom: 18px; }
    img { display: block; width: 100%; aspect-ratio: 3 / 2; object-fit: cover; border-radius: 14px; }
    .facts { display: flex; gap: 10px; margin: 18px 0; font-family: "Avenir Next", sans-serif; }
    .facts div { flex: 1; background: #fff; border: 1px solid var(--line); border-radius: 12px; padding: 10px;
      text-align: center; font-size: 13px; color: var(--soft); }
    .facts b { display: block; font-size: 18px; color: var(--ink); }
    h2 { font: 700 21px "Avenir Next", sans-serif; margin: 28px 0 8px; }
    ul, ol { padding-left: 22px; }
    .veil { position: fixed; inset: 0; background: rgba(30, 20, 14, .45); display: flex;
      align-items: center; justify-content: center; padding: 24px; }
    .offer { box-sizing: border-box; width: 100%; max-width: 360px; background: #fff; border-radius: 22px;
      padding: 30px 26px 22px; text-align: center; font-family: "Avenir Next", sans-serif;
      box-shadow: 0 24px 60px rgba(0, 0, 0, .3); }
    .offer h3 { font: 700 25px/1.15 Georgia, serif; margin: 0 0 8px; }
    .offer p { color: var(--soft); font-size: 15px; line-height: 1.45; margin: 0 0 18px; }
    .field { border: 1px solid #d9cbbd; border-radius: 999px; padding: 12px 18px; text-align: left;
      color: #a89a8f; font-size: 15px; margin-bottom: 10px; }
    .go { background: var(--accent); color: #fff; border-radius: 999px; padding: 12px; font-weight: 600; }
    .later { margin-top: 14px; color: var(--soft); font-size: 14px; text-decoration: underline; }
    </style>
    </head>
    <body>
    <div class="top"><span class="brand">Basil &amp; Brine</span>
    <span class="links"><span>Recipes</span><span>Pantry</span><span>About</span></span></div>
    <main>
    <div class="kicker">Weeknight dinners</div>
    <h1>Ten-Minute Tomato Sauce</h1>
    <div class="by">From the Basil &amp; Brine kitchen · Updated January 9</div>
    <img src="https://upload.wikimedia.org/wikipedia/commons/thumb/5/52/Fresh_Tomato_Sauce_%28Unsplash%29.jpg/1280px-Fresh_Tomato_Sauce_%28Unsplash%29.jpg" alt="A jar of tomato sauce beside two tomatoes">
    <div class="facts"><div><b>10 min</b>Total</div><div><b>4</b>Servings</div><div><b>6</b>Ingredients</div></div>
    <p>This is the sauce we make on nights when there's no time to cook. Good canned tomatoes do most of the work, and a knob of butter at the end makes it taste like it simmered all afternoon.</p>
    <h2>Ingredients</h2>
    <ul>
    <li>1 can (28 oz) whole peeled tomatoes</li>
    <li>3 tablespoons olive oil</li>
    <li>2 cloves garlic, sliced</li>
    <li>1 tablespoon butter</li>
    <li>A handful of basil leaves</li>
    <li>Salt, to taste</li>
    </ul>
    <h2>Method</h2>
    <ol>
    <li>Warm the oil in a wide pan and cook the garlic until it just turns golden.</li>
    <li>Crush the tomatoes into the pan by hand and simmer for eight minutes.</li>
    <li>Stir in the butter and basil, and season with salt.</li>
    </ol>
    </main>
    <div class="veil"><div class="offer">
    <h3>Get our Sunday recipes</h3>
    <p>One new dinner idea in your inbox every week.</p>
    <div class="field">Your email address</div>
    <div class="go">Sign Me Up</div>
    <div class="later">Maybe later</div>
    </div></div>
    </body>
    </html>
    """

    // The recordings are Teknopazzo's Gymnopédie No. 1 and Membeth's
    // Nocturne in E-flat, both CC0, in the MP3s Wikimedia Commons makes of
    // them. The artwork is the page's own drawing, so the card's picture
    // needs no host of its own.
    private static let musicPage = """
    <!DOCTYPE html>
    <html lang="en">
    <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Gymnopédie No. 1 · Low Lamp Radio</title>
    <style>
    body { margin: 0; min-height: 100vh; background: #17121f; color: #f4ecdf;
      font: 17px/1.5 "Avenir Next", sans-serif; }
    .top { padding: 16px 22px; font-weight: 700; letter-spacing: .04em; color: #f2b562; }
    main { max-width: 520px; margin: 0 auto; padding: 12px 24px 60px; text-align: center; }
    .art { aspect-ratio: 1; border-radius: 22px; margin: 10px 0 24px;
      background: radial-gradient(circle at 50% 38%, #ffd38a 0, #e48b3c 18%, #7a2f4f 46%, #2a1838 78%); }
    .label { font-size: 13px; letter-spacing: .14em; text-transform: uppercase; color: #b9a9c9; }
    h1 { font: 600 30px/1.15 Georgia, serif; margin: 6px 0 4px; }
    .who { color: #cdbfdc; margin-bottom: 24px; }
    button { font: 600 18px "Avenir Next", sans-serif; color: #17121f; background: #f2b562; border: 0;
      border-radius: 999px; padding: 14px 44px; }
    .next { margin-top: 34px; text-align: left; color: #b9a9c9; font-size: 15px; }
    .next div { padding: 10px 0; border-top: 1px solid #2f2640; }
    .credit { margin-top: 26px; font-size: 12px; color: #7f7191; }
    </style>
    </head>
    <body>
    <div class="top">LOW LAMP RADIO</div>
    <main>
    <div class="art"></div>
    <div class="label">Now playing</div>
    <h1 id="name">Gymnopédie No. 1</h1>
    <div class="who" id="who">Erik Satie</div>
    <button id="play" aria-label="Play">Play</button>
    <div class="next">Up next<div id="next">Nocturne in E-flat · Frédéric Chopin</div></div>
    <div class="credit">Recordings by Teknopazzo and Membeth, in the public domain.</div>
    </main>
    <audio id="track" preload="none" src="https://upload.wikimedia.org/wikipedia/commons/transcoded/b/b7/Gymnopedie_No._1..ogg/Gymnopedie_No._1..ogg.mp3"></audio>
    <script>
    const track = document.getElementById("track"), play = document.getElementById("play");
    const tracks = [
      { title: "Gymnopédie No. 1", artist: "Erik Satie", src: track.src },
      { title: "Nocturne in E-flat", artist: "Frédéric Chopin",
        src: "https://upload.wikimedia.org/wikipedia/commons/transcoded/c/ca/Chopin.Nocturne.Es-Dur.opus.9.2.ogg/Chopin.Nocturne.Es-Dur.opus.9.2.ogg.mp3" },
    ];
    let at = 0;
    // The cover drawn as .art is, for the Media Session's artwork.
    const art = (() => {
      const canvas = document.createElement("canvas");
      canvas.width = canvas.height = 512;
      const g = canvas.getContext("2d");
      const glow = g.createRadialGradient(256, 195, 0, 256, 195, 450);
      for (const [stop, color] of [[0, "#ffd38a"], [0.18, "#e48b3c"], [0.46, "#7a2f4f"], [0.78, "#2a1838"], [1, "#2a1838"]]) {
        glow.addColorStop(stop, color);
      }
      g.fillStyle = glow;
      g.fillRect(0, 0, 512, 512);
      return canvas.toDataURL("image/png");
    })();
    const show = () => {
      const now = tracks[at], next = tracks[(at + 1) % tracks.length];
      document.getElementById("name").textContent = now.title;
      document.getElementById("who").textContent = now.artist;
      document.getElementById("next").textContent = next.title + " · " + next.artist;
      navigator.mediaSession.metadata = new MediaMetadata({ title: now.title, artist: now.artist,
        album: "Low Lamp Radio", artwork: [{ src: art, sizes: "512x512", type: "image/png" }] });
    };
    const go = index => {
      at = (index + tracks.length) % tracks.length;
      track.src = tracks[at].src;
      show();
      track.play();
    };
    navigator.mediaSession.setActionHandler("previoustrack", () => {
      if (track.currentTime > 3) track.currentTime = 0;
      else go(at - 1);
    });
    navigator.mediaSession.setActionHandler("nexttrack", () => go(at + 1));
    play.addEventListener("click", () => {
      if (track.paused) {
        track.play();
        show();
      } else {
        track.pause();
      }
    });
    track.addEventListener("play", () => { play.textContent = "Pause"; play.setAttribute("aria-label", "Pause"); });
    track.addEventListener("pause", () => { play.textContent = "Play"; play.setAttribute("aria-label", "Play"); });
    </script>
    </body>
    </html>
    """
}
#endif
