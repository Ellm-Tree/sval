/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * The groups a server sees in Sval's TLS ClientHello match release
 * Firefox's: the FFDHE groups are offered only while a DHE cipher suite is
 * on, and both are off by default. A server here is a plain socket that
 * reads the first record a connection sends, which is the ClientHello.
 */

const { within } = ChromeUtils.importESModule(
  "resource://testing-common/SvalTestWait.sys.mjs"
);
const { NetUtil } = ChromeUtils.importESModule(
  "resource://gre/modules/NetUtil.sys.mjs"
);

do_get_profile();

const FFDHE_2048 = 0x0100;
const FFDHE_3072 = 0x0101;
const X25519 = 0x001d;

/**
 * Reads `count` bytes from `stream`, waiting for them as they arrive.
 *
 * @param {nsIAsyncInputStream} stream
 * @param {nsIBinaryInputStream} binary The same stream, read as bytes.
 * @param {number} count
 * @returns {Promise<number[]>}
 */
async function readBytes(stream, binary, count) {
  const bytes = [];
  while (bytes.length < count) {
    await new Promise(resolve =>
      stream.asyncWait(resolve, 0, 0, Services.tm.currentThread)
    );
    const available = Math.min(stream.available(), count - bytes.length);
    bytes.push(...binary.readByteArray(available));
  }
  return bytes;
}

/**
 * @param {number[]} hello A ClientHello record.
 * @returns {number[]} The groups its supported_groups extension names.
 */
function supportedGroups(hello) {
  let at = 5;
  Assert.equal(hello[0], 0x16, "the first record is a handshake");
  Assert.equal(hello[at], 0x01, "and its message is a ClientHello");
  const u16 = i => (hello[i] << 8) | hello[i + 1];
  // Message type and length, client version, random.
  at += 4 + 2 + 32;
  at += 1 + hello[at];
  at += 2 + u16(at);
  at += 1 + hello[at];
  const end = at + 2 + u16(at);
  at += 2;
  while (at < end) {
    const type = u16(at);
    const length = u16(at + 2);
    if (type == 0x000a) {
      const groups = [];
      for (let i = at + 6; i < at + 6 + u16(at + 4); i += 2) {
        groups.push(u16(i));
      }
      return groups;
    }
    at += 4 + length;
  }
  throw new Error("the ClientHello has no supported_groups extension");
}

/**
 * Opens an HTTPS connection to a socket on this computer and answers with
 * the groups its ClientHello offers. The request ends once it is read.
 *
 * @returns {Promise<number[]>}
 */
async function offeredGroups() {
  const server = Cc["@mozilla.org/network/server-socket;1"].createInstance(
    Ci.nsIServerSocket
  );
  server.init(-1, true, -1);
  const accepted = new Promise(resolve =>
    server.asyncListen({
      onSocketAccepted: (socket, transport) => resolve(transport),
      onStopListening() {},
    })
  );
  const channel = NetUtil.newChannel({
    uri: `https://localhost:${server.port}/`,
    loadUsingSystemPrincipal: true,
  });
  const closed = new Promise(resolve =>
    channel.asyncOpen({
      onStartRequest() {},
      onDataAvailable() {},
      onStopRequest: resolve,
    })
  );
  const transport = await within(accepted, 10_000, "the connection");
  const stream = transport
    .openInputStream(0, 0, 0)
    .QueryInterface(Ci.nsIAsyncInputStream);
  const binary = Cc["@mozilla.org/binaryinputstream;1"].createInstance(
    Ci.nsIBinaryInputStream
  );
  binary.setInputStream(stream);
  const header = await within(
    readBytes(stream, binary, 5),
    10_000,
    "the record's header"
  );
  const body = await within(
    readBytes(stream, binary, (header[3] << 8) | header[4]),
    10_000,
    "the ClientHello"
  );
  // A client whose handshake the server drops may retry it, so the test
  // ends the request itself once it has read what it came for.
  channel.cancel(Cr.NS_BINDING_ABORTED);
  transport.close(Cr.NS_OK);
  server.close();
  await within(closed, 10_000, "the request ending");
  return supportedGroups([...header, ...body]);
}

add_task(async function a_server_sees_no_ffdhe_groups_by_default() {
  const groups = await offeredGroups();
  Assert.ok(groups.includes(X25519), "the ClientHello offers x25519");
  Assert.ok(
    !groups.includes(FFDHE_2048) && !groups.includes(FFDHE_3072),
    `with the DHE cipher suites off no FFDHE group is offered: ${groups}`
  );
});

add_task(async function a_dhe_cipher_suite_brings_the_ffdhe_groups_back() {
  Services.prefs.setBoolPref("security.ssl3.dhe_rsa_aes_128_sha", true);
  registerCleanupFunction(() =>
    Services.prefs.clearUserPref("security.ssl3.dhe_rsa_aes_128_sha")
  );
  const groups = await offeredGroups();
  Assert.ok(
    groups.includes(FFDHE_2048) && groups.includes(FFDHE_3072),
    `a DHE suite turned on offers ffdhe2048 and ffdhe3072: ${groups}`
  );
});
