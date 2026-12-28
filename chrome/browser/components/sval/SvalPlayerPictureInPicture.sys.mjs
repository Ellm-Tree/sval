/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Whether a page's own video player offers Picture-in-Picture, so the
 * toggle Firefox draws over a video (`PictureInPictureToggleChild`) leaves
 * the offer to the player. No standard marks such a button, so it is known
 * by its name: "picture in picture" or the word "pip" in its element name,
 * class, id or label, as video.js, JW Player, Plyr and Media Chrome name
 * theirs.
 */

/** What a player's button can be; Media Chrome's is an element of its own. */
const BUTTONS = 'button, [role="button"], media-pip-button';

/** The attributes a player names its button in. */
const NAMES = ["class", "id", "aria-label", "title", "data-plyr"];

/**
 * "picture in picture" however it is joined, or "pip" as a word of its own,
 * camel case included, which "pipeline" is not.
 */
const PICTURE_IN_PICTURE =
  /[Pp]icture[-_ ]?[Ii]n[-_ ]?[Pp]icture|(?<![A-Za-z])(?:pip|Pip|PiP|PIP)(?![a-z])|(?<=[a-z])(?:Pip|PiP|PIP)(?![a-z])/;

/**
 * @param {Element} button
 * @returns {boolean} whether it is named for Picture-in-Picture.
 */
function isNamedForIt(button) {
  return (
    PICTURE_IN_PICTURE.test(button.localName) ||
    NAMES.some(name => PICTURE_IN_PICTURE.test(button.getAttribute(name) ?? ""))
  );
}

/**
 * Whether a Picture-in-Picture button of the page's lies over `video`. One
 * the player keeps out of the page (`display: none`) or disabled offers
 * nothing. One faded out with the player's other controls counts, because
 * the pointer that shows the toggle shows them too.
 *
 * @param {HTMLVideoElement} video
 * @returns {boolean}
 */
export function playerOffersPictureInPicture(video) {
  const utils = video.documentGlobal.windowUtils;
  const over = utils.getBoundsWithoutFlushing(video);
  for (const root of new Set([video.getRootNode(), video.ownerDocument])) {
    for (const button of root.querySelectorAll(BUTTONS)) {
      if (!isNamedForIt(button) || button.disabled) {
        continue;
      }
      const box = utils.getBoundsWithoutFlushing(button);
      if (
        box.width &&
        box.height &&
        box.left < over.right &&
        box.right > over.left &&
        box.top < over.bottom &&
        box.bottom > over.top
      ) {
        return true;
      }
    }
  }
  return false;
}
