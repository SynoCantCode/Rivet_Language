// AI generated
// reads .MDL and .TRR files and draws them the way the GPU will: lit, shiny and reflective
// plain functions with no vscode in them, so they run inside the viewer's page and in node for tests
(function (root) {
    "use strict";

    const KIND_TRIANGLE = 2;
    const KIND_UV = 9;
    const HEADER_BYTES = 32;

    // ============================== small helpers ==============================

    function signed32(w) {
        return w | 0;
    }

    function signed10(v) {
        return v & 0x200 ? v - 1024 : v;
    }

    function tagAt(view, at) {
        return String.fromCharCode(view.getUint8(at), view.getUint8(at + 1), view.getUint8(at + 2), view.getUint8(at + 3));
    }

    function clamp(x, low, high) {
        return x < low ? low : (x > high ? high : x);
    }

    function smoothstep(low, high, x) {
        const t = clamp((x - low) / (high - low), 0, 1);
        return t * t * (3 - 2 * t);
    }

    // ============================== the texture layout (same math as texture_viewer.js and texture_layout.py) ==============================

    function levelSize(log2w, log2h, level) {
        return [Math.max(1, (1 << log2w) >> level), Math.max(1, (1 << log2h) >> level)];
    }

    function groups(log2w, log2h, level) {
        const size = levelSize(log2w, log2h, level);
        return [Math.max(1, size[0] >> 5), Math.max(1, size[1] >> 5)];
    }

    function levelStart(log2w, log2h, level) {
        const g = groups(log2w, log2h, 0);
        const twice = 2 * 64 * g[0] * g[1];
        return twice - (twice >> level);
    }

    function byteOf(log2w, log2h, level, x, y) {
        const gx = groups(log2w, log2h, level)[0];
        const bx = x >> 2;
        const by = y >> 2;
        const burst = levelStart(log2w, log2h, level) + 64 * ((by >> 3) * gx + (bx >> 3)) + 8 * (by & 7) + (bx & 7);
        return burst * 32 + 2 * ((y & 3) * 4 + (x & 3));
    }

    // n bits to 8 bits by copying the top bits down
    function widen(v, bits) {
        if (bits === 1) return v * 255;
        let out = v << (8 - bits);
        let have = bits;
        while (have < 8) {
            out |= out >> have;
            have *= 2;
        }
        return out & 255;
    }

    // one 16 bit texel to r g b a
    function texel(t, format) {
        if (format === 0) return [widen(t >> 11, 5), widen((t >> 5) & 63, 6), widen(t & 31, 5), 255];
        if (format === 1) return [widen((t >> 10) & 31, 5), widen((t >> 5) & 31, 5), widen(t & 31, 5), widen(t >> 15, 1)];
        return [widen((t >> 8) & 15, 4), widen((t >> 4) & 15, 4), widen(t & 15, 4), widen(t >> 12, 4)];
    }

    // a .TTX file (or an RTEX block) to its first level as plain pixels, or null if it is not one
    function decodeTexture(bytes, at) {
        at = at || 0;
        if (bytes.length < at + HEADER_BYTES) return null;
        const view = new DataView(bytes.buffer, bytes.byteOffset + at, HEADER_BYTES);
        if (tagAt(view, 0) !== "RTEX") return null;
        const log2w = view.getUint32(12, true);
        const log2h = view.getUint32(16, true);
        const format = view.getUint32(20, true);
        const smooth = view.getUint32(24, true);
        const size = levelSize(log2w, log2h, 0);
        const rgba = new Uint8Array(size[0] * size[1] * 4);
        for (let y = 0; y < size[1]; y++) {
            for (let x = 0; x < size[0]; x++) {
                const from = at + HEADER_BYTES + byteOf(log2w, log2h, 0, x, y);
                const c = texel(bytes[from] | (bytes[from + 1] << 8), format);
                const p = 4 * (y * size[0] + x);
                rgba[p] = c[0];
                rgba[p + 1] = c[1];
                rgba[p + 2] = c[2];
                rgba[p + 3] = c[3];
            }
        }
        return { log2w: log2w, log2h: log2h, format: format, smooth: smooth, w: size[0], h: size[1], rgba: rgba };
    }

    // ============================== reading the files ==============================

    // one TRIANGLE record into plain numbers
    function readTriangle(view, at) {
        const w = [];
        for (let i = 0; i < 16; i++) w.push(view.getUint32(at + 4 * i, true));
        const corners = [];
        for (let k = 0; k < 3; k++) {
            corners.push([signed32(w[3 * k]) / 65536, signed32(w[3 * k + 1]) / 65536, signed32(w[3 * k + 2]) / 65536]);
        }
        // words 12 to 15 as one 128 bit number: switches at 0, normals from bit 8, blend at 98
        const big = BigInt(w[12]) | (BigInt(w[13]) << 32n) | (BigInt(w[14]) << 64n) | (BigInt(w[15]) << 96n);
        const normals = [];
        for (let i = 0; i < 9; i++) normals.push(signed10(Number((big >> BigInt(8 + 10 * i)) & 0x3FFn)));
        return {
            corners: corners,
            colors: [w[9], w[10], w[11]],
            switches: w[12] & 0x7F,
            normals: normals,
            blend: Number((big >> 98n) & 3n),
            kind: w[15] >>> 28,
            uv: null,
            raw: w,
            rawUv: null,
        };
    }

    // the UV record after a triangle: u v of each corner, 256 = one texel
    function readUv(view, at) {
        const uv = [];
        for (let i = 0; i < 6; i++) uv.push(signed32(view.getUint32(at + 4 * i, true)) / 256);
        return uv;
    }

    // the triangles of one RTRR block that starts at byte blockAt, appended to the model
    function readTriangleBlock(view, blockAt, blockEnd, part, model) {
        const first = model.triangles.length;
        let at = blockAt + HEADER_BYTES;
        while (at + 64 <= blockEnd) {
            const kind = view.getUint32(at + 60, true) >>> 28;
            if (kind !== KIND_TRIANGLE) return "record at byte " + at + " is kind " + kind + ", not a triangle";
            const tri = readTriangle(view, at);
            tri.part = part;
            tri.at = at;
            at += 64;
            if (at + 64 <= blockEnd && view.getUint32(at + 60, true) >>> 28 === KIND_UV) {
                tri.uv = readUv(view, at);
                tri.rawUv = [];
                for (let i = 0; i < 16; i++) tri.rawUv.push(view.getUint32(at + 4 * i, true));
                at += 64;
            }
            model.triangles.push(tri);
        }
        model.parts[part].first = first;
        model.parts[part].count = model.triangles.length - first;
        return null;
    }

    // a model pack (.MLP): 64 bytes of header, then whole .MDL or .TRR files each on a 64 byte boundary
    // the distances are in the pack header in hundredths of a radius and 0 means the game's default
    function readPack(bytes) {
        if (bytes.length < 64) return { error: "too short for a pack header" };
        const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.length);
        const count = view.getUint32(12, true);
        if (count < 1 || count > 3) return { error: "a pack holds 1 to 3 files, this one says " + count };
        const pack = {
            kind: "RMLP",
            header: {
                tag: "RMLP",
                version: view.getUint32(4, true),
                dataBytes: view.getUint32(8, true),
                count: count,
                margin: view.getUint32(16, true) / 100,
                near: view.getUint32(20, true) / 100,
                far: view.getUint32(24, true) / 100,
            },
            levels: [],
            length: bytes.length,
        };
        let at = 64;
        for (let level = 0; level < count; level++) {
            if (at + HEADER_BYTES > bytes.length) return { error: "level " + level + " is cut off" };
            const size = HEADER_BYTES + view.getUint32(at + 8, true);
            if (at + size > bytes.length) return { error: "level " + level + " is cut short" };
            const part = readAny(bytes.subarray(at, at + size));
            if (part.error) return { error: "level " + level + ": " + part.error };
            // the byte positions are shown as they are in the pack file
            for (const block of part.blocks) block.at += at;
            for (const tri of part.triangles) tri.at += at;
            part.packAt = at;
            part.packSize = size;
            pack.levels.push(part);
            at += Math.floor((size + 63) / 64) * 64;
        }
        return pack;
    }

    // a .TRR, a .MDL, a .MLP or a bare error: the header, the blocks, the parts, the textures and every triangle
    function readAny(bytes) {
        if (bytes.length < HEADER_BYTES) return { error: "too short for a header" };
        const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.length);
        const tag = tagAt(view, 0);
        if (tag === "RMLP") return readPack(bytes);
        const model = { kind: tag, blocks: [], parts: [], textures: [], triangles: [], length: bytes.length };
        const header = {
            tag: tag,
            version: view.getUint32(4, true),
            dataBytes: view.getUint32(8, true),
            triangles: view.getUint32(12, true),
            records: view.getUint32(16, true),
            hasUv: (view.getUint32(20, true) & 1) === 1,
        };
        model.header = header;
        if (tag === "RTRR") {
            model.blocks.push({ tag: "RTRR", at: 0, size: bytes.length - HEADER_BYTES, info: header.triangles + " triangles" });
            model.parts.push({ shine: 0, reflect: 0, texture: -1, first: 0, count: 0, block: 0 });
            const problem = readTriangleBlock(view, 0, bytes.length, 0, model);
            if (problem) return { error: problem };
            return model;
        }
        if (tag !== "RMDL") return { error: "not a triangle records or model file: the tag is " + JSON.stringify(tag) };
        // a model: version, data bytes, block count and triangles in the header words
        header.blocks = view.getUint32(12, true);
        header.triangles = view.getUint32(16, true);
        header.records = 0;
        header.hasUv = false;
        let at = HEADER_BYTES;
        const stop = Math.min(bytes.length, HEADER_BYTES + header.dataBytes);
        let shine = 0;
        let reflect = 0;
        let texture = -1;
        while (at + HEADER_BYTES <= stop) {
            const blockTag = tagAt(view, at);
            const size = view.getUint32(at + 8, true);
            const blockIndex = model.blocks.length;
            const block = { tag: blockTag, at: at, size: size, info: "" };
            if (blockTag === "RMAT") {
                shine = view.getUint32(at + 12, true);
                reflect = view.getUint32(at + 16, true);
                block.info = "shine " + shine + ", reflect " + reflect;
            } else if (blockTag === "RTEX") {
                const t = decodeTexture(bytes, at);
                if (!t) return { error: "block at byte " + at + " is not a good texture" };
                texture = model.textures.length;
                model.textures.push(t);
                block.info = t.w + " x " + t.h + ", format " + ["565", "1555", "4444"][t.format] + (t.smooth ? ", smooth" : ", blocky");
            } else if (blockTag === "RTRR") {
                const partIndex = model.parts.length;
                model.parts.push({ shine: shine, reflect: reflect, texture: -1, first: 0, count: 0, block: blockIndex });
                const problem = readTriangleBlock(view, at, at + HEADER_BYTES + size, partIndex, model);
                if (problem) return { error: problem };
                const part = model.parts[partIndex];
                if (part.count > 0 && model.triangles[part.first].uv) part.texture = texture;
                header.hasUv = header.hasUv || !!model.triangles[part.first].uv;
                block.info = part.count + " triangles";
            } else {
                return { error: "block at byte " + at + " has the tag " + JSON.stringify(blockTag) + ", not RTEX, RMAT or RTRR" };
            }
            model.blocks.push(block);
            at += HEADER_BYTES + size;
        }
        return model;
    }

    // ============================== the reflection picture ==============================

    // two squares side by side: sky on the left, ground on the right, each rho = (2u - 1, 1 - 2v) x 16/11
    // same math as dev/demos/showcase/make_reflect.py
    function bump(angle, center, width) {
        const d = ((angle - center + 540) % 360) - 180;
        return Math.exp(-Math.pow(d / width, 2));
    }

    function environment(rx, ry, rz) {
        const up = -rz;
        const elevation = Math.asin(clamp(up, -1, 1)) * 180 / Math.PI;
        const azimuth = (Math.atan2(ry, rx) * 180 / Math.PI + 360) % 360;
        const above = smoothstep(-8, 8, elevation);
        const lift = smoothstep(0, 80, elevation);
        const sinkdown = smoothstep(0, 70, -elevation);
        const sky = [150 + lift * 85, 176 + lift * 69, 206 + lift * 49];
        const ground = [20 + sinkdown * 62, 24 + sinkdown * 68, 32 + sinkdown * 76];
        const color = [0, 1, 2].map(i => ground[i] * (1 - above) + sky[i] * above);
        [40, 160, 280].forEach(center => {
            const panel = bump(azimuth, center, 16) * smoothstep(18, 40, elevation) * (1 - smoothstep(70, 88, elevation));
            for (let i = 0; i < 3; i++) color[i] += panel * (255 - color[i]) * 0.85;
        });
        [[215, [40, 110, 255]], [335, [255, 190, 45]]].forEach(item => {
            const bar = bump(azimuth, item[0], 11) * smoothstep(-35, -10, elevation) * (1 - smoothstep(30, 55, elevation));
            for (let i = 0; i < 3; i++) color[i] += bar * item[1][i] * 0.9;
        });
        return color.map(c => clamp(c, 0, 255));
    }

    // a built in picture for when no REFLECT.TTX is found next to the model
    function defaultPicture() {
        const half = 256;
        const reach = 16 / 11;
        const w = 2 * half;
        const rgba = new Uint8Array(w * half * 4);
        for (let side = 0; side < 2; side++) {
            for (let j = 0; j < half; j++) {
                for (let i = 0; i < half; i++) {
                    const px = (2 * (i + 0.5) / half - 1) * reach;
                    const py = (1 - 2 * (j + 0.5) / half) * reach;
                    const r2 = px * px + py * py;
                    const s = 1 / (1 + r2);
                    const rz = (side === 0 ? (r2 - 1) : (1 - r2)) * s;
                    const c = environment(2 * px * s, 2 * py * s, rz);
                    const p = 4 * (j * w + side * half + i);
                    rgba[p] = c[0];
                    rgba[p + 1] = c[1];
                    rgba[p + 2] = c[2];
                    rgba[p + 3] = 255;
                }
            }
        }
        return { w: w, h: half, rgba: rgba, name: "built in" };
    }

    // ============================== drawing like the GPU ==============================

    // a colour from a picture at u v in 0 to 1, bilinear, edges clamped or repeated
    function sample(pic, u, v, repeat) {
        let x = u * pic.w - 0.5;
        let y = v * pic.h - 0.5;
        const x0 = Math.floor(x);
        const y0 = Math.floor(y);
        const fx = x - x0;
        const fy = y - y0;
        const at = (xx, yy) => {
            if (repeat) {
                xx = ((xx % pic.w) + pic.w) % pic.w;
                yy = ((yy % pic.h) + pic.h) % pic.h;
            } else {
                xx = clamp(xx, 0, pic.w - 1);
                yy = clamp(yy, 0, pic.h - 1);
            }
            return 4 * (yy * pic.w + xx);
        };
        const a = at(x0, y0), b = at(x0 + 1, y0), c = at(x0, y0 + 1), d = at(x0 + 1, y0 + 1);
        const out = [0, 0, 0];
        for (let k = 0; k < 3; k++) {
            const top = pic.rgba[a + k] * (1 - fx) + pic.rgba[b + k] * fx;
            const bottom = pic.rgba[c + k] * (1 - fx) + pic.rgba[d + k] * fx;
            out[k] = top * (1 - fy) + bottom * fy;
        }
        return out;
    }

    function normalize(v) {
        const length = Math.hypot(v[0], v[1], v[2]) || 1;
        return [v[0] / length, v[1] / length, v[2] / length];
    }

    function dot(a, b) {
        return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
    }

    // the surroundings picture's u and v for one corner: its bounce direction in the picture's frame, then the half
    // the frame is the picture's x = world x, y = world z (ahead), z = down, as the game sets it with the camera looking ahead
    function bounceInFrame(n, p) {
        const v = normalize([-p[0], -p[1], -p[2]]);
        const nv = dot(n, v);
        const r = [2 * nv * n[0] - v[0], 2 * nv * n[1] - v[1], 2 * nv * n[2] - v[2]];
        return [r[0], r[2], -r[1]];
    }

    function halfUv(rf, half) {
        // the sky half divides by 1 - z and the ground half by 1 + z
        const d = half ? Math.max(1 / 64, 1 + rf[2]) : Math.max(1 / 64, 1 - rf[2]);
        const rho = [clamp(rf[0] * 11 / 16 / d, -1, 1), clamp(rf[1] * 11 / 16 / d, -1, 1)];
        const u = 0.5 + rho[0] / 2;
        const v = 0.5 - rho[1] / 2;
        return [(u + half) / 2, v];
    }

    const SUNS = [
        { dir: normalize([0.3, 0.6, -0.75]), color: [0.9, 0.88, 0.82] },
        { dir: normalize([-0.5, 0.1, -0.6]), color: [0.27, 0.31, 0.43] },
    ];
    const AMBIENT = [0.16, 0.16, 0.19];
    const SHINE_POWER = [0, 12, 40, 150];
    const SHINE_STRENGTH = [0, 0.5, 0.7, 0.9];
    const REFLECT_STRENGTH = [0, 32, 64, 128];

    // turn a point by yaw and pitch, move it by the pan, then put it distance in front of the camera
    function placeAt(c, view, move) {
        const cy = Math.cos(view.yaw), sy = Math.sin(view.yaw), cp = Math.cos(view.pitch), sp = Math.sin(view.pitch);
        const x1 = cy * c[0] + sy * c[2];
        const z1 = -sy * c[0] + cy * c[2];
        const y2 = cp * c[1] - sp * z1;
        const z2 = sp * c[1] + cp * z1;
        if (move) return [x1 + view.panX, y2 + view.panY, z2 + view.distance];
        return [x1, y2, z2];
    }

    // the whole picture, into out.data (RGBA), with a depth buffer; returns what it cost
    // view: yaw pitch distance panX panY focal; options: hideBack, hidden (a list of part numbers), reflect (draw the reflections)
    function renderLook(model, view, options, picture, out) {
        const width = out.width;
        const height = out.height;
        const data = out.data;
        for (let i = 0; i < width * height; i++) {
            data[4 * i] = 16;
            data[4 * i + 1] = 20;
            data[4 * i + 2] = 24;
            data[4 * i + 3] = 255;
        }
        const depth = new Float32Array(width * height);
        const stats = { drawn: 0, pixels: 0, reflective: 0, textured: 0, reflectiveTriangles: 0 };
        const hidden = options.hidden || [];
        model.triangles.forEach(t => {
            const part = model.parts[t.part];
            if (hidden.indexOf(t.part) >= 0) return;
            const P = t.corners.map(c => placeAt(c, view, true));
            if (P.some(p => p[2] <= 0.05)) return;
            const S = P.map(p => [width / 2 + p[0] * view.focal / p[2], height / 2 - p[1] * view.focal / p[2]]);
            const area = (S[1][0] - S[0][0]) * (S[2][1] - S[0][1]) - (S[1][1] - S[0][1]) * (S[2][0] - S[0][0]);
            const front = area > 0;
            if (!front && options.hideBack) return;
            if (area === 0) return;
            // the corners' lit colours
            const N = [0, 1, 2].map(k => placeAt(t.normals.slice(3 * k, 3 * k + 3).map(x => x / 512), view, false));
            const base = t.colors.map(c => [(c >>> 16) & 255, (c >>> 8) & 255, c & 255]);
            const lit = [];
            const shiny = part.shine > 0;
            for (let k = 0; k < 3; k++) {
                const n = normalize(N[k]);
                const l = [AMBIENT[0], AMBIENT[1], AMBIENT[2]];
                SUNS.forEach(s => {
                    const d = Math.max(0, dot(n, s.dir));
                    for (let i = 0; i < 3; i++) l[i] += d * s.color[i];
                });
                const c = [base[k][0] * l[0], base[k][1] * l[1], base[k][2] * l[2]];
                if (shiny) {
                    const v = normalize([-P[k][0], -P[k][1], -P[k][2]]);
                    const h = normalize([SUNS[0].dir[0] + v[0], SUNS[0].dir[1] + v[1], SUNS[0].dir[2] + v[2]]);
                    const s = Math.pow(Math.max(0, dot(n, h)), SHINE_POWER[part.shine]) * SHINE_STRENGTH[part.shine] * 255;
                    for (let i = 0; i < 3; i++) c[i] += s;
                }
                lit.push(c);
            }
            // the reflections: each corner's bounce in the picture's frame, the half from the corners together, then u v
            const wantReflect = options.reflect && part.reflect > 0 && front;
            let uvs = null;
            if (wantReflect) {
                const rfs = [0, 1, 2].map(k => bounceInFrame(normalize(N[k]), P[k]));
                const half = (rfs[0][2] + rfs[1][2] + rfs[2][2]) > 0 ? 1 : 0;
                uvs = rfs.map(rf => halfUv(rf, half));
                stats.reflectiveTriangles++;
            }
            const textured = part.texture >= 0 && t.uv && options.textures;
            const texture = textured ? model.textures[part.texture] : null;
            const strength = REFLECT_STRENGTH[part.reflect] / 255;
            // the pixels of the triangle
            const inv = [1 / P[0][2], 1 / P[1][2], 1 / P[2][2]];
            const minX = Math.max(0, Math.floor(Math.min(S[0][0], S[1][0], S[2][0])));
            const maxX = Math.min(width - 1, Math.ceil(Math.max(S[0][0], S[1][0], S[2][0])));
            const minY = Math.max(0, Math.floor(Math.min(S[0][1], S[1][1], S[2][1])));
            const maxY = Math.min(height - 1, Math.ceil(Math.max(S[0][1], S[1][1], S[2][1])));
            for (let y = minY; y <= maxY; y++) {
                for (let x = minX; x <= maxX; x++) {
                    const px = x + 0.5;
                    const py = y + 0.5;
                    const w0 = ((S[1][0] - px) * (S[2][1] - py) - (S[1][1] - py) * (S[2][0] - px)) / area;
                    const w1 = ((S[2][0] - px) * (S[0][1] - py) - (S[2][1] - py) * (S[0][0] - px)) / area;
                    const w2 = 1 - w0 - w1;
                    if (w0 < 0 || w1 < 0 || w2 < 0) continue;
                    const q0 = w0 * inv[0], q1 = w1 * inv[1], q2 = w2 * inv[2];
                    const q = q0 + q1 + q2;
                    const spot = y * width + x;
                    if (q <= depth[spot]) continue;
                    depth[spot] = q;
                    const a = q0 / q, b = q1 / q, c = q2 / q;
                    let color;
                    if (!front) {
                        color = [110, 40, 40];
                    } else {
                        color = [lit[0][0] * a + lit[1][0] * b + lit[2][0] * c, lit[0][1] * a + lit[1][1] * b + lit[2][1] * c, lit[0][2] * a + lit[1][2] * b + lit[2][2] * c];
                        if (textured) {
                            const u = (t.uv[0] * a + t.uv[2] * b + t.uv[4] * c) / texture.w;
                            const v = (t.uv[1] * a + t.uv[3] * b + t.uv[5] * c) / texture.h;
                            const tc = sample(texture, u, v, true);
                            color = [color[0] * tc[0] / 255, color[1] * tc[1] / 255, color[2] * tc[2] / 255];
                            stats.textured++;
                        }
                        if (wantReflect) {
                            const u = uvs[0][0] * a + uvs[1][0] * b + uvs[2][0] * c;
                            const v = uvs[0][1] * a + uvs[1][1] * b + uvs[2][1] * c;
                            const rc = sample(picture, u, v, false);
                            color = [color[0] + rc[0] * strength, color[1] + rc[1] * strength, color[2] + rc[2] * strength];
                            stats.reflective++;
                        }
                    }
                    data[4 * spot] = clamp(color[0], 0, 255);
                    data[4 * spot + 1] = clamp(color[1], 0, 255);
                    data[4 * spot + 2] = clamp(color[2], 0, 255);
                    stats.pixels++;
                }
            }
            stats.drawn++;
        });
        return stats;
    }

    root.GpuLook = {
        readAny: readAny,
        decodeTexture: decodeTexture,
        defaultPicture: defaultPicture,
        renderLook: renderLook,
        placeAt: placeAt,
    };
    if (typeof module !== "undefined" && module.exports) module.exports = root.GpuLook;
})(typeof globalThis !== "undefined" ? globalThis : this);
