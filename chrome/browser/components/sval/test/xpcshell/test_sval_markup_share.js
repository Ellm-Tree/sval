/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* globals CompressionStream */

/**
 * Markup Notes in a link (markup spec §7): a page's notes pack into a
 * link's `sval=` and come back as the same notes, marked as shared, and a
 * payload that fails any check is refused whole (§7.3).
 */

const {
  pack,
  unpack,
  checked,
  recordsOf,
  readFile,
  shareFile,
  tooMany,
  MAX_NOTES,
  MAX_REPLIES,
} = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalMarkupShare.sys.mjs"
);

const PAGE = "https://example.com/article";
const AUTHOR = "urn:uuid:11111111-1111-4111-8111-111111111111";
const AGENT = "urn:uuid:22222222-2222-4222-8222-222222222222";
const NOTE = "33333333-3333-4333-8333-333333333333";
const REPLY = "44444444-4444-4444-8444-444444444444";
const ANSWER = "55555555-5555-4555-8555-555555555555";
const ELEMENT = "66666666-6666-4666-8666-666666666666";
const ON_PAGE = "77777777-7777-4777-8777-777777777777";

const AT = "2026-12-06T21:00:00.000Z";

const person = {
  id: AUTHOR,
  type: "Person",
  nickname: "POLAR SKYWATCHER",
  "sval:seed": 1643288786,
};
const agent = {
  id: AGENT,
  type: ["Software", "Agent"],
  nickname: "Claude Code",
  "sval:app": "claudecode",
};

const annotation = (id, creator, rest) => ({
  id: `urn:uuid:${id}`,
  type: "Annotation",
  created: AT,
  modified: AT,
  creator,
  ...rest,
});

/** A page's notes as the store reads them: one of each kind. */
const MARKUP = [
  {
    id: NOTE,
    offset: { x: 12, y: -40 },
    record: annotation(NOTE, person, {
      motivation: "commenting",
      body: { type: "TextualBody", format: "text/plain", value: "Source?" },
      target: {
        source: PAGE,
        selector: [
          {
            type: "TextQuoteSelector",
            exact: "rates fell sharply",
            prefix: "claims that ",
            suffix: " in 2024",
          },
          { type: "TextPositionSelector", start: 40, end: 58 },
        ],
      },
      "sval:status": "open",
    }),
    replies: [
      {
        id: REPLY,
        record: annotation(REPLY, agent, {
          motivation: "replying",
          body: { type: "TextualBody", format: "text/plain", value: "Done" },
          target: `urn:uuid:${NOTE}`,
          "sval:status": "done",
        }),
      },
      {
        id: ANSWER,
        record: annotation(ANSWER, person, {
          motivation: "replying",
          body: { type: "TextualBody", format: "text/plain", value: "Thanks" },
          target: `urn:uuid:${REPLY}`,
        }),
      },
    ],
  },
  {
    id: ELEMENT,
    offset: null,
    record: annotation(ELEMENT, person, {
      motivation: "highlighting",
      target: {
        source: PAGE,
        selector: [{ type: "CssSelector", value: "#main > p:nth-child(2)" }],
        "sval:label": "Paragraph",
      },
    }),
    replies: [],
  },
  {
    id: ON_PAGE,
    offset: null,
    record: annotation(ON_PAGE, person, {
      motivation: "commenting",
      body: { type: "TextualBody", format: "text/plain", value: "Read later" },
      target: { source: PAGE },
    }),
    replies: [],
  },
];

/**
 * @param {Array} packed
 * @returns {Promise<string>} `packed` deflated and encoded as a link holds it.
 */
async function encode(packed) {
  const stream = new CompressionStream("deflate-raw");
  const writer = stream.writable.getWriter();
  writer.write(new TextEncoder().encode(JSON.stringify(packed)));
  writer.close();
  const bytes = new Uint8Array(
    await new Response(stream.readable).arrayBuffer()
  );
  return ChromeUtils.base64URLEncode(bytes, { pad: false });
}

add_task(async function notes_come_back_as_they_were_shared() {
  const data = await pack(MARKUP);
  Assert.ok(/^[A-Za-z0-9_-]+$/.test(data), "a link's characters only");
  const notes = recordsOf(await unpack(data), PAGE);
  Assert.deepEqual(
    notes.map(n => n.id),
    [NOTE, ELEMENT, ON_PAGE]
  );
  const [text, element, page] = notes;
  Assert.deepEqual(text.record.target, MARKUP[0].record.target);
  Assert.equal(text.record.body.value, "Source?");
  Assert.equal(text.record["sval:status"], "open");
  Assert.deepEqual(text.record.creator, person);
  Assert.deepEqual(text.offset, { x: 12, y: -40 });
  Assert.equal(text.record.created, AT);
  Assert.ok(text.record["sval:shared"], "marked as shared");
  Assert.deepEqual(
    text.replies.map(r => [r.id, r.record.target, r.record["sval:status"]]),
    [
      [REPLY, `urn:uuid:${NOTE}`, "done"],
      [ANSWER, `urn:uuid:${REPLY}`, undefined],
    ],
    "replies keep the reply each answers"
  );
  Assert.deepEqual(text.replies[0].record.creator, agent);
  Assert.deepEqual(element.record.target, MARKUP[1].record.target);
  Assert.equal(element.record.motivation, "highlighting");
  Assert.deepEqual(page.record.target, { source: PAGE });
  Assert.equal(page.record.body.value, "Read later");
});

add_task(async function a_note_is_plain_text() {
  const packed = await unpack(await pack(MARKUP));
  packed[2][0][5] = "Call ‮evil‬ now\u0007";
  packed[2][0][4][1] = "rates \u202Efell";
  const [note] = recordsOf(packed, PAGE);
  Assert.equal(note.record.body.value, "Call evil now");
  Assert.equal(
    note.record.target.selector[0].exact,
    "rates fell",
    "and so is what it quotes"
  );
});

add_task(async function a_malformed_payload_is_refused_whole() {
  const good = await unpack(await pack(MARKUP));
  const refused = async (what, change) => {
    const packed = structuredClone(good);
    change(packed);
    await Assert.rejects(
      unpack(await encode(packed)),
      e => e.name === "SvalShareRefused",
      what
    );
  };
  await refused("another version", p => (p[0] = 2));
  await refused("an id that is no UUID", p => (p[2][0][0] = "x"));
  await refused("an id twice", p => (p[2][1][0] = p[2][0][0]));
  await refused("an author that isn't there", p => (p[2][0][1] = 9));
  await refused("a person with an app", p => (p[1][0][4] = "claudecode"));
  await refused("a reply to a reply not in the thread", p => {
    p[2][0][8][1][6] = ELEMENT;
  });
  await refused("a highlight with no place", p => {
    p[2][2][4] = null;
    p[2][2][5] = "";
  });
  await refused("an offset far off the page", p => (p[2][0][7] = [1e9, 0]));
  await refused("text too long", p => (p[2][0][5] = "x".repeat(10_001)));

  await Assert.rejects(unpack("%%%"), e => e.name === "SvalShareRefused");
  await Assert.rejects(unpack(""), e => e.name === "SvalShareRefused");
  Assert.throws(
    () => checked({}),
    e => e.name === "SvalShareRefused"
  );
});

// A link's notes as the iPhone's tests read them too
// (`MarkupTests.sample` in mobile/ios/SvalTests), so both read one format.
const PHONE_SAMPLE =
  "jZKxTsMwFEV_xXoTSLaUpG4TMYAQCyNSBwbLg0ldEmGSKHEF2foh8HP9EvxcPzXdOMPVvYPj-56jcq4U5AkRRaJUFAngGYeX3pmRbT_mL-Prxo7AS94dnNNcQZEQUSRKRZEAnnN4cuawsxAPcqjPSWssskqIKBKlokhgkbzcrLMI2TxYFRqOxtuJ7a1zbGrMOLgZ4h3t58R8YzwLkbVd8KFBUWoO2_4w1vYBq6m84EJmsYpMiItU5Ag8k-4vLlXQwrMdLWs9ayfsSztaJ0QUiVJRJBbzrbIrC6Ex_18xjfuETUJEkSgVRWIxg7xch1aFt3rrdzO7Z8Nd5xvR74WfB3tT3IYlno4_j51x8-QnZr8HW_vT8Rc0ljzPy1XsUCZEFIlSUSQWI6-zK3v-R16b3lk2mHe7_LjWfw";

add_task(async function the_phone_s_sample_link_reads_as_it_does_there() {
  const notes = recordsOf(await unpack(PHONE_SAMPLE), PAGE);
  Assert.deepEqual(
    notes.map(n => n.id),
    [NOTE, ELEMENT, ON_PAGE]
  );
  const [text, element, page] = notes;
  Assert.equal(text.record.body.value, "Source?");
  Assert.equal(text.record["sval:status"], "open");
  Assert.equal(text.record.creator.nickname, "Polar Skywatcher");
  Assert.deepEqual(text.offset, { x: 12, y: -40 });
  Assert.equal(text.record.target.selector[0].exact, "rates fell sharply");
  Assert.deepEqual(text.record.target.selector[1], {
    type: "TextPositionSelector",
    start: 27,
    end: 45,
  });
  Assert.deepEqual(
    text.replies.map(r => [r.id, r.record.target, r.record["sval:status"]]),
    [
      [REPLY, `urn:uuid:${NOTE}`, undefined],
      [ANSWER, `urn:uuid:${REPLY}`, "done"],
    ]
  );
  Assert.equal(element.record.creator["sval:app"], "claude");
  Assert.equal(element.record.target["sval:label"], "“Analysts expect”");
  Assert.equal(element.record.motivation, "highlighting");
  Assert.deepEqual(page.record.target, { source: PAGE });
});

add_task(async function inflating_stops_at_its_limit() {
  // A megabyte of one character deflates to about a kilobyte.
  const bomb = await encode([1, [], [], "x".repeat(1024 * 1024)]);
  Assert.less(bomb.length, 4000, "small in a link");
  await Assert.rejects(unpack(bomb), e => e.name === "SvalShareRefused");
});

add_task(function a_file_is_read_as_a_link_is() {
  const { page, packed } = readFile(shareFile(MARKUP));
  Assert.equal(page, PAGE);
  Assert.deepEqual(
    recordsOf(packed, page).map(n => [n.id, n.replies.length]),
    [
      [NOTE, 2],
      [ELEMENT, 0],
      [ON_PAGE, 0],
    ]
  );
  const file = JSON.parse(shareFile(MARKUP));
  // A reply that answers a reply under itself ends the walk.
  file.first.items.push({
    ...file.first.items[1],
    target: `urn:uuid:${ANSWER}`,
  });
  Assert.equal(
    recordsOf(readFile(JSON.stringify(file)).packed, PAGE)[0].replies.length,
    2
  );
  file.first.items = Array.from({ length: 2501 }, () => file.first.items[0]);
  Assert.throws(
    () => readFile(JSON.stringify(file)),
    e => e.name === "SvalShareRefused",
    "a file with more than a link may hold is refused"
  );
});

/**
 * `MARKUP`'s first note with `change` made to a copy of it.
 *
 * @param {Function} change Given the copy.
 * @returns {object[]} A page's notes, the changed note alone.
 */
function withNote(change) {
  const note = structuredClone(MARKUP[0]);
  change(note);
  return [note];
}

/**
 * @param {object[]} markup A page's notes, as the store reads them.
 * @returns {Promise<object[][]>} The notes as a link and as a file give
 *   them back.
 */
async function sharedBothWays(markup) {
  const file = readFile(shareFile(markup));
  return [
    recordsOf(await unpack(await pack(markup)), PAGE),
    recordsOf(file.packed, file.page),
  ];
}

const quoteOf = note =>
  note.record.target.selector.find(s => s.type === "TextQuoteSelector").exact;

add_task(async function a_long_highlight_is_shared() {
  // As long as an agent may quote (`add_markup_note`).
  const long = "rates fell ".repeat(900);
  Assert.greater(long.length, 4000);
  const markup = withNote(note => {
    note.record.target.selector[0].exact = long;
  });
  for (const [note] of await sharedBothWays(markup)) {
    Assert.equal(quoteOf(note), long, "the whole quote comes back");
  }
});

add_task(async function a_highlight_past_the_limit_is_shared_by_its_start() {
  const huge = "0123456789".repeat(1500);
  const markup = withNote(note => {
    note.record.target.selector[0].exact = huge;
  });
  for (const [note] of await sharedBothWays(markup)) {
    Assert.equal(quoteOf(note), huge.slice(0, 10_000));
  }
});

add_task(async function a_reply_that_only_moved_the_note_is_left_out() {
  // An agent's reply that moves a note has no text and no status.
  const markup = withNote(note => {
    delete note.replies[0].record.body;
    delete note.replies[0].record["sval:status"];
  });
  for (const [note] of await sharedBothWays(markup)) {
    Assert.deepEqual(
      note.replies.map(reply => [reply.id, reply.record.target]),
      [[ANSWER, `urn:uuid:${NOTE}`]],
      "what answered the move answers the note"
    );
  }
});

add_task(async function a_page_note_with_no_text_is_left_out() {
  const empty = structuredClone(MARKUP[2]);
  delete empty.record.body;
  for (const notes of await sharedBothWays([empty, MARKUP[0]])) {
    Assert.deepEqual(
      notes.map(note => note.id),
      [NOTE],
      "the other notes are shared without it"
    );
  }
});

add_task(async function a_reply_listed_before_the_one_it_answers_is_shared() {
  // Two devices' clocks can order a thread this way.
  const markup = withNote(note => {
    note.replies.reverse();
  });
  const [note] = recordsOf(await unpack(await pack(markup)), PAGE);
  Assert.deepEqual(
    note.replies.map(reply => [reply.id, reply.record.target]),
    [
      [REPLY, `urn:uuid:${NOTE}`],
      [ANSWER, `urn:uuid:${REPLY}`],
    ]
  );
});

add_task(async function too_many_notes_or_replies_are_told_before_packing() {
  const copies = (count, of) =>
    Array.from({ length: count }, () => {
      const id = Services.uuid.generateUUID().toString().slice(1, -1);
      const copy = structuredClone(of);
      copy.id = id;
      copy.record.id = `urn:uuid:${id}`;
      return copy;
    });
  const bare = { ...MARKUP[1] };
  const replies = count => [
    { ...MARKUP[0], replies: copies(count, MARKUP[0].replies[0]) },
  ];

  Assert.ok(!tooMany(copies(MAX_NOTES, bare)), "the most notes are shared");
  await pack(copies(MAX_NOTES, bare));
  Assert.ok(tooMany(copies(MAX_NOTES + 1, bare)), "one more is too many");
  await Assert.rejects(
    pack(copies(MAX_NOTES + 1, bare)),
    e => e.name === "SvalShareRefused",
    "which packing refuses"
  );

  Assert.ok(!tooMany(replies(MAX_REPLIES)), "the most replies are shared");
  await pack(replies(MAX_REPLIES));
  Assert.ok(tooMany(replies(MAX_REPLIES + 1)), "one more is too many");
  await Assert.rejects(
    pack(replies(MAX_REPLIES + 1)),
    e => e.name === "SvalShareRefused",
    "which packing refuses"
  );
});
