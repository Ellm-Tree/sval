/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

import { focusTypesIn } from "moz-src:///browser/components/sval/SvalUndoMessage.sys.mjs";

/**
 * Answers, for the Undo message (`SvalPanelUndo`), whether the element with
 * focus in this document is one a person types in. Such a field undoes its
 * own typing with the undo key, so the key stays the page's. The parent asks
 * only while an Undo message shows and the page's own script left the key
 * alone.
 */
export class SvalUndoKeyChild extends JSWindowActorChild {
  receiveMessage({ name }) {
    if (name !== "SvalUndoKey:Typing") {
      return null;
    }
    return focusTypesIn(this.document);
  }
}
