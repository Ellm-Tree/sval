/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * getBufferSubData gives a page back exactly what it uploaded or computed,
 * since a mesh's index list with one changed byte points outside the mesh.
 * Canvas noise applies only to a buffer that holds pixels: one readPixels
 * filled, or one copied from it. Where Strict blocks a third-party frame from
 * reading canvases, whatever the GPU wrote is replaced, since a shader can copy
 * a picture into its output.
 */

/**
 * Reads buffers of each kind back through WebGL 2. Evaluated in the page's own
 * global and in a worker, so it must stand alone.
 *
 * @param {HTMLCanvasElement|OffscreenCanvas} canvas
 * @returns {object} For each buffer, how many bytes differ from what the page
 *   put there or the GPU wrote.
 */
function buffersProbe(canvas) {
  const gl = canvas.getContext("webgl2");
  if (!gl) {
    return { error: "no WebGL 2" };
  }
  const changed = (target, expected) => {
    const read = new Uint8Array(expected.byteLength);
    gl.getBufferSubData(target, 0, read);
    const bytes = new Uint8Array(expected.buffer);
    return read.filter((byte, i) => byte !== bytes[i]).length;
  };
  const fill = (target, data) => {
    const buffer = gl.createBuffer();
    gl.bindBuffer(target, buffer);
    gl.bufferData(target, data, gl.STATIC_READ);
    return buffer;
  };
  const result = {};

  const indices = Uint16Array.from({ length: 300 }, (_, i) => i);
  fill(gl.ELEMENT_ARRAY_BUFFER, indices);
  result.indices = changed(gl.ELEMENT_ARRAY_BUFFER, indices);

  const vertices = Float32Array.from({ length: 256 }, (_, i) => i / 4);
  const vertexBuffer = fill(gl.ARRAY_BUFFER, vertices);
  result.vertices = changed(gl.ARRAY_BUFFER, vertices);

  // A vertex shader that hands its input on, captured by transform feedback,
  // is how a page computes particles on the GPU.
  const program = gl.createProgram();
  for (const [type, source] of [
    [
      gl.VERTEX_SHADER,
      `#version 300 es
      in vec4 given;
      out vec4 computed;
      void main() { computed = given; gl_Position = vec4(0.0); }`,
    ],
    [
      gl.FRAGMENT_SHADER,
      `#version 300 es
      void main() {}`,
    ],
  ]) {
    const shader = gl.createShader(type);
    gl.shaderSource(shader, source);
    gl.compileShader(shader);
    gl.attachShader(program, shader);
  }
  gl.bindAttribLocation(program, 0, "given");
  gl.transformFeedbackVaryings(program, ["computed"], gl.INTERLEAVED_ATTRIBS);
  gl.linkProgram(program);
  gl.useProgram(program);
  gl.bindBuffer(gl.ARRAY_BUFFER, vertexBuffer);
  gl.enableVertexAttribArray(0);
  gl.vertexAttribPointer(0, 4, gl.FLOAT, false, 0, 0);
  gl.bindBuffer(gl.ARRAY_BUFFER, null);
  const computed = gl.createBuffer();
  gl.bindBufferBase(gl.TRANSFORM_FEEDBACK_BUFFER, 0, computed);
  gl.bufferData(
    gl.TRANSFORM_FEEDBACK_BUFFER,
    vertices.byteLength,
    gl.STREAM_READ
  );
  gl.enable(gl.RASTERIZER_DISCARD);
  gl.beginTransformFeedback(gl.POINTS);
  gl.drawArrays(gl.POINTS, 0, vertices.length / 4);
  gl.endTransformFeedback();
  gl.disable(gl.RASTERIZER_DISCARD);
  gl.bindBufferBase(gl.TRANSFORM_FEEDBACK_BUFFER, 0, null);
  gl.bindBuffer(gl.ARRAY_BUFFER, computed);
  result.computed = changed(gl.ARRAY_BUFFER, vertices);

  // Noise leaves an image of one color alone, so the picture has two.
  const side = 32;
  canvas.width = canvas.height = side;
  gl.clearColor(1, 0, 0, 1);
  gl.clear(gl.COLOR_BUFFER_BIT);
  gl.enable(gl.SCISSOR_TEST);
  gl.scissor(0, 0, side, side / 2);
  gl.clearColor(0, 0, 1, 1);
  gl.clear(gl.COLOR_BUFFER_BIT);
  const picture = Uint8Array.from({ length: side * side * 4 }, (_, i) => {
    const blue = i < side * side * 2;
    return [blue ? 0 : 255, 0, blue ? 255 : 0, 255][i % 4];
  });
  const pixels = gl.createBuffer();
  gl.bindBuffer(gl.PIXEL_PACK_BUFFER, pixels);
  gl.bufferData(gl.PIXEL_PACK_BUFFER, picture.byteLength, gl.STREAM_READ);
  gl.readPixels(0, 0, side, side, gl.RGBA, gl.UNSIGNED_BYTE, 0);
  result.pixels = changed(gl.PIXEL_PACK_BUFFER, picture);

  gl.bindBuffer(gl.COPY_WRITE_BUFFER, gl.createBuffer());
  gl.bufferData(gl.COPY_WRITE_BUFFER, picture.byteLength, gl.STREAM_READ);
  gl.copyBufferSubData(
    gl.PIXEL_PACK_BUFFER,
    gl.COPY_WRITE_BUFFER,
    0,
    0,
    picture.byteLength
  );
  result.copiedPixels = changed(gl.COPY_WRITE_BUFFER, picture);

  result.glError = gl.getError();
  return result;
}

/**
 * @param {BrowsingContext} context
 * @returns {Promise<object>} What the context's page and a worker it starts
 *   read back.
 */
function readBuffers(context) {
  return within(
    SpecialPowers.spawn(context, [buffersProbe.toString()], async probe =>
      JSON.parse(
        await content.wrappedJSObject.eval(`(async () => {
          const probe = ${probe};
          const url = URL.createObjectURL(new Blob([
            "postMessage((" + probe + ")(new OffscreenCanvas(1, 1)));",
          ]));
          const worker = new Worker(url);
          const fromWorker = await new Promise((resolve, reject) => {
            worker.onmessage = e => resolve(e.data);
            worker.onerror = e => reject(new Error(e.message));
          });
          worker.terminate();
          URL.revokeObjectURL(url);
          return JSON.stringify({
            document: probe(document.createElement("canvas")),
            worker: fromWorker,
          });
        })()`)
      )
    ),
    20_000,
    "the page's and its worker's buffers"
  );
}

/**
 * @param {object} buffers What `buffersProbe` returned.
 * @param {string} realm
 */
function assertUploadsExact(buffers, realm) {
  info(`${realm}: ${JSON.stringify(buffers)}`);
  Assert.equal(buffers.error, undefined, `${realm}: WebGL 2 runs`);
  Assert.equal(buffers.glError, 0, `${realm}: no WebGL error`);
  Assert.equal(buffers.indices, 0, `${realm}: a mesh's indices are exact`);
  Assert.equal(buffers.vertices, 0, `${realm}: its vertices are exact`);
}

add_task(async function only_buffers_that_hold_pixels_get_noise() {
  await BrowserTestUtils.withNewTab(PAGE2, async browser => {
    const read = await readBuffers(browser.browsingContext);
    for (const [realm, buffers] of Object.entries(read)) {
      assertUploadsExact(buffers, realm);
      Assert.equal(buffers.computed, 0, `${realm}: computed data is exact`);
      Assert.greater(buffers.pixels, 0, `${realm}: pixels get noise`);
      Assert.greater(buffers.copiedPixels, 0, `${realm}: so does their copy`);
    }
  });
});

add_task(async function a_blocked_frame_reads_nothing_the_gpu_wrote() {
  // Strict's "Third-party canvas reads blocked".
  const pref = "privacy.fingerprintingProtection.overrides";
  await SpecialPowers.pushPrefEnv({
    set: [
      [
        pref,
        `${Services.prefs.getStringPref(pref)},+CanvasExtractionFromThirdPartiesIsBlocked`,
      ],
    ],
  });
  await BrowserTestUtils.withNewTab(PAGE2, async browser => {
    const frame = await within(
      SpecialPowers.spawn(browser, [ORG_PAGE], async src => {
        const iframe = content.document.createElement("iframe");
        const loaded = new Promise(resolve =>
          iframe.addEventListener("load", resolve, { once: true })
        );
        iframe.src = src;
        content.document.body.append(iframe);
        await loaded;
        return iframe.browsingContext;
      }),
      10_000,
      "the third-party frame's load"
    );
    const read = await readBuffers(frame);
    for (const [realm, buffers] of Object.entries(read)) {
      assertUploadsExact(buffers, `frame's ${realm}`);
      for (const kind of ["computed", "pixels", "copiedPixels"]) {
        Assert.greater(buffers[kind], 0, `frame's ${realm}: ${kind} replaced`);
      }
    }
  });
  await SpecialPowers.popPrefEnv();
});
