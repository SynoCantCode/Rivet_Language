// AI generated
// shows .TTX and .RTX textures and .FNT fonts as pictures: every mip level, as the GPU will show it
const vscode = require("vscode");

const FORMAT_NAMES = ["565", "1555", "4444"];

// ============================== the layout (same math as texture_layout.py) ==============================

function levelSize(log2w, log2h, level) {
    return [Math.max(1, (1 << log2w) >> level), Math.max(1, (1 << log2h) >> level)];
}

function levelCount(log2w, log2h) {
    return Math.max(log2w, log2h) + 1;
}

// groups of 32 x 32 texels across and down
function groups(log2w, log2h, level) {
    const [w, h] = levelSize(log2w, log2h, level);
    return [Math.max(1, w >> 5), Math.max(1, h >> 5)];
}

function levelStart(log2w, log2h, level) {
    const [gx, gy] = groups(log2w, log2h, 0);
    const twice = 2 * 64 * gx * gy;
    return twice - (twice >> level);
}

// byte where texel x y of a level sits
function byteOf(log2w, log2h, level, x, y) {
    const [gx] = groups(log2w, log2h, level);
    const bx = x >> 2;
    const by = y >> 2;
    const burst = levelStart(log2w, log2h, level) + 64 * ((by >> 3) * gx + (bx >> 3)) + 8 * (by & 7) + (bx & 7);
    return burst * 32 + 2 * ((y & 3) * 4 + (x & 3));
}

function totalBytes(log2w, log2h) {
    const last = levelCount(log2w, log2h) - 1;
    return byteOf(log2w, log2h, last, 0, 0) + 32;
}

// ================================ the file ================================

// header RTEX: tag version bytes log2w log2h format spare spare
function readHeader(bytes) {
    if (bytes.length < 32) return null;
    const tag = String.fromCharCode(bytes[0], bytes[1], bytes[2], bytes[3]);
    if (tag !== "RTEX") return null;
    const view = new DataView(bytes.buffer, bytes.byteOffset, 32);
    return {
        dataBytes: view.getUint32(8, true),
        log2w: view.getUint32(12, true),
        log2h: view.getUint32(16, true),
        format: view.getUint32(20, true),
    };
}

// no header: every size whose layout fills exactly this many bytes
function sizesThatFit(length) {
    const fits = [];
    for (let log2w = 3; log2w <= 10; log2w++) {
        for (let log2h = 3; log2h <= 10; log2h++) {
            if (totalBytes(log2w, log2h) === length) fits.push([log2w, log2h]);
        }
    }
    return fits;
}

// a .FNT is a 128 byte font header and then an ordinary RTEX texture
function readFont(bytes) {
    if (bytes.length < 160 || String.fromCharCode(...bytes.subarray(0, 4)) !== "RFNT") return null;
    const view = new DataView(bytes.buffer, bytes.byteOffset, 16);
    return { height: view.getUint32(8, true), pad: view.getUint32(12, true) };
}

// what the page needs to know about the file
function describe(bytes) {
    const font = readFont(bytes);
    if (font) {
        const inside = describe(bytes.subarray(128));
        return { ...inside, start: 128 + inside.start, font };
    }
    const header = readHeader(bytes);
    if (header) {
        return { header: true, start: 32, sizes: [[header.log2w, header.log2h]], format: header.format };
    }
    return { header: false, start: 0, sizes: sizesThatFit(bytes.length), format: 0 };
}

// ================================ the editor ================================

class TextureViewer {
    openCustomDocument(uri) {
        return { uri, dispose() {} };
    }

    async resolveCustomEditor(document, panel) {
        panel.webview.options = { enableScripts: true };
        const bytes = await vscode.workspace.fs.readFile(document.uri);
        const name = document.uri.path.split("/").pop();
        const info = describe(bytes);
        panel.webview.html = page(name, Buffer.from(bytes).toString("base64"), bytes.length, info);
    }
}

function register(context) {
    context.subscriptions.push(
        vscode.window.registerCustomEditorProvider("rivet.textureViewer", new TextureViewer(), {
            supportsMultipleEditorsPerDocument: true,
        })
    );
}

// ================================ the page ================================

function nonce() {
    let text = "";
    const letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
    for (let i = 0; i < 32; i++) text += letters[Math.floor(Math.random() * letters.length)];
    return text;
}

function page(name, base64, length, info) {
    const n = nonce();
    return `<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'nonce-${n}';">
<style>
    body { font-family: var(--vscode-font-family); color: var(--vscode-foreground); padding: 16px; }
    .row { display: flex; flex-wrap: wrap; gap: 20px; align-items: flex-end; margin-top: 16px; }
    .level { display: flex; flex-direction: column; align-items: center; gap: 4px; font-size: 12px; opacity: 0.9; }
    canvas {
        image-rendering: pixelated;
        background: repeating-conic-gradient(#888 0% 25%, #ccc 0% 50%) 0 0 / 16px 16px;
        border: 1px solid var(--vscode-panel-border);
    }
    select { margin-left: 6px; margin-right: 16px; }
    .bad { color: var(--vscode-errorForeground); }
</style>
</head>
<body>
<div><b>${name}</b> &nbsp; <span id="facts"></span></div>
<div id="choices" style="margin-top: 8px"></div>
<div id="levels" class="row"></div>
<script nonce="${n}">
const info = ${JSON.stringify(info)};
const length = ${length};
const FORMAT_NAMES = ${JSON.stringify(FORMAT_NAMES)};
${levelSize.toString()}
${levelCount.toString()}
${groups.toString()}
${levelStart.toString()}
${byteOf.toString()}

let bytes = null;
let size = info.sizes[0];
let format = info.format;

// n bits -> 8 bits by copying the top bits down
function widen(v, bits) {
    if (bits === 1) return v * 255;
    let out = v << (8 - bits);
    let have = bits;
    while (have < 8) { out |= out >> have; have *= 2; }
    return out & 255;
}

// one 16 bit texel -> r g b a
function color(t) {
    if (format === 0) return [widen(t >> 11, 5), widen((t >> 5) & 63, 6), widen(t & 31, 5), 255];
    if (format === 1) return [widen((t >> 10) & 31, 5), widen((t >> 5) & 31, 5), widen(t & 31, 5), widen(t >> 15, 1)];
    return [widen((t >> 8) & 15, 4), widen((t >> 4) & 15, 4), widen(t & 15, 4), widen(t >> 12, 4)];
}

function drawLevel(log2w, log2h, level, zoom) {
    const [w, h] = levelSize(log2w, log2h, level);
    const canvas = document.createElement("canvas");
    canvas.width = w;
    canvas.height = h;
    // texels grow up to 8 screen pixels on the small levels so they stay visible
    // a level is never bigger than the one before it
    let shown = zoom;
    if (level > 0) shown = Math.max(zoom, Math.min(8, zoom << (level - 1)));
    canvas.style.width = w * shown + "px";
    canvas.style.height = h * shown + "px";
    const picture = canvas.getContext("2d").createImageData(w, h);
    for (let y = 0; y < h; y++) {
        for (let x = 0; x < w; x++) {
            const at = info.start + byteOf(log2w, log2h, level, x, y);
            const [r, g, b, a] = color(bytes[at] | (bytes[at + 1] << 8));
            const p = 4 * (y * w + x);
            picture.data[p] = r; picture.data[p + 1] = g; picture.data[p + 2] = b; picture.data[p + 3] = a;
        }
    }
    canvas.getContext("2d").putImageData(picture, 0, 0);
    // fonts have white letters so they need a dark back
    if (info.font) canvas.style.background = "#14182a";
    if (info.font && level === 0) drawBoxes(canvas, w, h);
    const box = document.createElement("div");
    box.className = "level";
    box.appendChild(canvas);
    box.appendChild(document.createTextNode("level " + level + ": " + w + " x " + h));
    return box;
}

// the 12 x 8 boxes the letters sit in
function drawBoxes(canvas, w, h) {
    const pen = canvas.getContext("2d");
    const wide = Math.floor(w / 12);
    const tall = Math.floor(h / 8);
    pen.fillStyle = "rgba(90, 110, 170, 0.8)";
    for (let i = 0; i <= 12; i++) pen.fillRect(i * wide, 0, 1, tall * 8);
    for (let j = 0; j <= 8; j++) pen.fillRect(0, j * tall, wide * 12, 1);
}

function draw() {
    const levels = document.getElementById("levels");
    levels.innerHTML = "";
    if (!size) {
        levels.innerHTML = '<span class="bad">' + length + " bytes does not match any texture size (8 to 1024 each way)</span>";
        return;
    }
    const [log2w, log2h] = size;
    const biggest = Math.max(1 << log2w, 1 << log2h);
    const zoom = Math.max(1, Math.min(8, Math.floor(512 / biggest)));
    for (let level = 0; level < levelCount(log2w, log2h); level++) {
        levels.appendChild(drawLevel(log2w, log2h, level, zoom));
    }
}

function facts() {
    let text = length + " bytes, ";
    text += info.header ? "RTEX header" : "no header (size and format guessed)";
    if (info.font) text += ", font with letters " + info.font.height + " tall";
    document.getElementById("facts").textContent = text;
}

// dropdowns for the guesses when there is no header
function choices() {
    const place = document.getElementById("choices");
    if (info.header || !size) {
        place.textContent = size ? "format " + FORMAT_NAMES[format] : "";
        return;
    }
    let html = "size<select id='size'>";
    info.sizes.forEach((s, i) => { html += "<option value='" + i + "'>" + (1 << s[0]) + " x " + (1 << s[1]) + "</option>"; });
    html += "</select>format<select id='format'>";
    FORMAT_NAMES.forEach((f, i) => { html += "<option value='" + i + "'>" + f + "</option>"; });
    html += "</select>";
    place.innerHTML = html;
    document.getElementById("size").onchange = (e) => { size = info.sizes[e.target.value]; draw(); };
    document.getElementById("format").onchange = (e) => { format = Number(e.target.value); draw(); };
}

const text = atob("${base64}");
bytes = new Uint8Array(text.length);
for (let i = 0; i < text.length; i++) bytes[i] = text.charCodeAt(i);
facts();
choices();
draw();
</script>
</body>
</html>`;
}

module.exports = { register, describe, byteOf, totalBytes };
