// AI generated
// shows a .TRR triangle records file in 3D: drag to turn it, scroll to zoom, the records as numbers below
const vscode = require("vscode");
const fs = require("fs");
const path = require("path");
const look = require("./gpu_look");

// ================================ reading the file ================================

// the whole file, a .TRR or a .MDL: see gpu_look.js
function readModel(bytes) {
    return look.readAny(bytes);
}

// the textures as text so they can travel to the page
function packTextures(model) {
    for (const texture of model.textures || []) {
        texture.base64 = Buffer.from(texture.rgba).toString("base64");
        delete texture.rgba;
    }
}

// the reflection picture the game uses, found next to the model or in an assets folder next to it, or null
async function findPicture(uri) {
    const places = [["REFLECT.TTX"], ["assets", "REFLECT.TTX"], ["..", "assets", "REFLECT.TTX"]];
    for (const place of places) {
        try {
            const where = vscode.Uri.joinPath(uri, "..", ...place);
            const bytes = await vscode.workspace.fs.readFile(where);
            const picture = look.decodeTexture(bytes);
            if (picture) {
                return { w: picture.w, h: picture.h, base64: Buffer.from(picture.rgba).toString("base64"), name: place.join("/") };
            }
        } catch (error) {
            // not there, try the next place
        }
    }
    return null;
}

// ================================ the editor ================================

class ModelViewer {
    openCustomDocument(uri) {
        return { uri, dispose() {} };
    }

    async resolveCustomEditor(document, panel) {
        panel.webview.options = { enableScripts: true };
        const bytes = await vscode.workspace.fs.readFile(document.uri);
        const name = document.uri.path.split("/").pop();
        const read = readModel(bytes);
        const picture = await findPicture(document.uri);
        // a model pack holds several models, one for each detail level, any other file is one model
        const levels = read.kind === "RMLP" ? read.levels : [read];
        for (const level of levels) packTextures(level);
        const pack = read.kind === "RMLP" ? { header: read.header, length: read.length } : null;
        panel.webview.html = page(name, levels, pack, picture, 0);
    }
}

function register(context) {
    context.subscriptions.push(
        vscode.window.registerCustomEditorProvider("rivet.modelViewer", new ModelViewer(), {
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

function page(name, levels, pack, picture, startLevel) {
    const n = nonce();
    const lookSource = fs.readFileSync(path.join(__dirname, "gpu_look.js"), "utf8");
    return `<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; script-src 'nonce-${n}';">
<style>
    body { font-family: var(--vscode-font-family); color: var(--vscode-foreground); padding: 16px; }
    canvas { border: 1px solid var(--vscode-panel-border); background: #101418; cursor: grab; }
    table { border-collapse: collapse; font-family: var(--vscode-editor-font-family); font-size: 12px; margin-top: 12px; }
    td, th { padding: 2px 10px; border-bottom: 1px solid var(--vscode-panel-border); text-align: right; }
    tr.row { cursor: pointer; }
    tr.row:hover, tr.picked { background: rgba(80, 160, 255, 0.15); }
    .bad { color: var(--vscode-errorForeground); }
    label { margin-right: 16px; }
    .swatch { display: inline-block; width: 10px; height: 10px; border: 1px solid #777; vertical-align: -1px; margin-right: 6px; }
    .panel { margin-top: 14px; max-width: 720px; }
    .panel h3 { margin: 0 0 2px 0; font-size: 14px; font-weight: 600; }
    .panel .sub { opacity: 0.6; font-size: 12px; margin-bottom: 10px; }
    .panel h4 { margin: 14px 0 4px 0; font-size: 12px; font-weight: 600; opacity: 0.8; }
    .panel table { margin-top: 0; }
    .panel th { font-weight: 600; opacity: 0.7; }
    .mono { font-family: var(--vscode-editor-font-family); }
    .dim { opacity: 0.35; }
    .hint { opacity: 0.5; font-size: 11px; }
    .tips { opacity: 0.5; font-size: 11px; margin-top: 4px; }
    .tapebar { margin-top: 14px; display: flex; align-items: center; gap: 6px; font-size: 12px; }
    .tapebar button { background: var(--vscode-button-secondaryBackground, #3a3d41); color: var(--vscode-button-secondaryForeground, #ddd);
        border: none; padding: 3px 10px; font-size: 12px; cursor: pointer; }
    .tapebar button:hover { background: var(--vscode-button-secondaryHoverBackground, #45494e); }
    .tape { display: flex; gap: 2px; overflow-x: auto; padding: 6px 0 8px 0; max-width: 720px; }
    .cell { flex: 0 0 auto; min-width: 78px; padding: 4px 6px; border: 1px solid var(--vscode-panel-border); font-size: 11px; cursor: pointer; }
    .cell .at { opacity: 0.5; font-size: 10px; }
    .cell.read { opacity: 0.55; }
    .cell.now { border-color: #ffd23f; opacity: 1; box-shadow: inset 0 0 0 1px #ffd23f; }
    .tips span { margin-right: 14px; }
</style>
</head>
<body>
<div><b>${name}</b> &nbsp; <span id="facts"></span></div>
<div style="margin: 8px 0">
    <label>View <select id="mode"><option value="flat">flat, file colors</option><option value="look">GPU look: lit, shine, reflection</option></select></label>
    <label><input type="checkbox" id="hide" checked> hide back faces (the GPU's rule)</label>
    <label><input type="checkbox" id="edges" checked> edges</label>
    <label><input type="checkbox" id="order"> file order colors (blue first, red last)</label>
</div>
<div id="levelbox" style="display:none; margin: 8px 0"><label>Detail level <select id="level"></select></label></div>
<div id="packinfo" class="hint"></div>
<div id="orderfacts" class="hint"></div>
<div id="lookfacts" class="hint"></div>
<canvas id="view" width="720" height="480"></canvas>
<div id="parts" class="panel"></div>
<div class="tips"><span>Drag: turn</span><span>Right-drag or arrows: move</span><span>Scroll: zoom</span><span>Click: select</span></div>
<div class="tapebar"><b>The file as the GPU reads it</b>
    <button id="t_start">Start</button><button id="t_back">Back</button><button id="t_step">Step</button>
    <button id="t_play">Play</button><button id="t_all">Show all</button><span id="t_where" class="hint"></span></div>
<div id="tape" class="tape"></div>
<div id="detail" class="panel"></div>
<div id="list"></div>
<script nonce="${n}">${lookSource}</script>
<script nonce="${n}">
const levels = ${JSON.stringify(levels)};
const pack = ${JSON.stringify(pack)};
// the model on show: a pack has one for each detail level
let model = levels[${startLevel || 0}];
const pictureFile = ${JSON.stringify(picture)};
const SHINE_NAMES = ["off", "low", "medium", "high"];
const REFLECT_NAMES = ["off", "low", "medium", "high"];
const FOCAL = 738 * 480 / 720;
const SWITCHES = [[0x01, "DEPTH_TEST"], [0x02, "DEPTH_WRITE"], [0x04, "COLOR_WRITE"], [0x08, "HIDE_BACK"],
    [0x10, "LIT"], [0x20, "FOGGED"], [0x40, "HAS_UV"]];
const BLENDS = ["OFF", "NORMAL", "ADD", "DARKEN"];
// what each of the 16 words holds
const WORD_NAMES = ["A x", "A y", "A z", "C x", "C y", "C z", "B x", "B y", "B z", "A color", "C color", "B color",
    "switches, normals", "normals", "normals", "normals, blend, kind"];
const UV_WORD_NAMES = ["A u", "A v", "C u", "C v", "B u", "B v", "", "", "", "", "", "", "", "", "", "kind"];
const canvas = document.getElementById("view");
const ctx = canvas.getContext("2d");
let yaw = 0.6;
let pitch = 0.4;
let distance = 5;
let panX = 0;
let panY = 0;
let picked = -1;
let shapes = [];
// the tape: the file's records in order, and the read head (-1 = not reading)
let cells = [];
let head = -1;
let playing = null;
// the parts the user switched off, by part number
let hidden = [];
// the reflection picture the look uses
let picture = null;

// base64 text back into bytes
function bytesOf(text) {
    const raw = atob(text);
    const out = new Uint8Array(raw.length);
    for (let i = 0; i < raw.length; i++) out[i] = raw.charCodeAt(i);
    return out;
}

// the textures and the reflection picture as pixels
function unpackPictures() {
    for (const texture of model.textures || []) {
        if (!texture.rgba) texture.rgba = bytesOf(texture.base64);
    }
    if (pictureFile) {
        picture = { w: pictureFile.w, h: pictureFile.h, rgba: bytesOf(pictureFile.base64), name: pictureFile.name };
    } else {
        picture = GpuLook.defaultPicture();
    }
}

function lookOn() {
    return document.getElementById("mode").value === "look";
}

// the model's size, so it fits the view at the start
function fitDistance() {
    let far = 0;
    for (const t of model.triangles) for (const c of t.corners) far = Math.max(far, Math.hypot(c[0], c[1], c[2]));
    distance = Math.max(2, far * 3);
}

// turn a corner by yaw and pitch, move it by the pan, then put it distance in front of the camera
function place(c) {
    const cy = Math.cos(yaw), sy = Math.sin(yaw), cp = Math.cos(pitch), sp = Math.sin(pitch);
    const x1 = cy * c[0] + sy * c[2];
    const z1 = -sy * c[0] + cy * c[2];
    const y2 = cp * c[1] - sp * z1;
    const z2 = sp * c[1] + cp * z1;
    return [x1 + panX, y2 + panY, z2 + distance];
}

// camera space to pixels, y up becomes y down
function project(p) {
    return [canvas.width / 2 + p[0] * FOCAL / p[2], canvas.height / 2 - p[1] * FOCAL / p[2]];
}

// the 3 corner colors averaged, 0xAARRGGBB
function average(colors) {
    const part = (c, at) => (c >>> at) & 255;
    const mean = at => (part(colors[0], at) + part(colors[1], at) + part(colors[2], at)) / 3;
    return { r: mean(16), g: mean(8), b: mean(0), a: mean(24) };
}

// where a triangle sits in the file, 0 first to 1 last, as blue green yellow red
function orderColor(f) {
    const stops = [[40, 90, 255], [40, 200, 90], [240, 220, 40], [235, 50, 40]];
    const at = Math.min(f, 0.9999) * (stops.length - 1);
    const i = Math.floor(at), w = at - i;
    const c = stops[i].map((v, k) => v + (stops[i + 1][k] - v) * w);
    return { r: c[0], g: c[1], b: c[2], a: 255 };
}

// the middle of a triangle
function center(t) {
    return [0, 1, 2].map(k => (t.corners[0][k] + t.corners[1][k] + t.corners[2][k]) / 3);
}

// a jump is a next triangle far from the last one, far = 4 times the usual triangle size
function countJumps() {
    const tris = model.triangles;
    if (tris.length < 2) return "";
    const sizes = tris.map(t => (Math.hypot(...[0, 1, 2].map(k => t.corners[1][k] - t.corners[0][k])) +
        Math.hypot(...[0, 1, 2].map(k => t.corners[2][k] - t.corners[1][k]))) / 2).sort((p, q) => p - q);
    const usual = sizes[Math.floor(sizes.length / 2)] || 1;
    let jumps = 0;
    let last = center(tris[0]);
    for (let i = 1; i < tris.length; i++) {
        const now = center(tris[i]);
        if (Math.hypot(now[0] - last[0], now[1] - last[1], now[2] - last[2]) > 4 * usual) jumps++;
        last = now;
    }
    const share = (100 * jumps / (tris.length - 1)).toFixed(1);
    return "Jumps: " + jumps + " of " + (tris.length - 1) + " steps (" + share + "%) go to a triangle far from the last one. Lower is faster for the GPU.";
}

// the flat view: file colors and a simple light. paint false only works out the shapes for picking
function drawFlat(paint) {
    if (paint) {
        ctx.fillStyle = "#101418";
        ctx.fillRect(0, 0, canvas.width, canvas.height);
    }
    const hide = document.getElementById("hide").checked;
    const edges = document.getElementById("edges").checked;
    const byOrder = document.getElementById("order").checked;
    const last = Math.max(1, model.triangles.length - 1);
    shapes = [];
    model.triangles.forEach((t, index) => {
        if (hidden.indexOf(t.part) >= 0) return;
        const placed = t.corners.map(place);
        if (placed.some(p => p[2] <= 0.05)) return;
        const s = placed.map(project);
        // the gpu's front: positive screen area with y down
        const area = (s[1][0] - s[0][0]) * (s[2][1] - s[0][1]) - (s[1][1] - s[0][1]) * (s[2][0] - s[0][0]);
        const front = area > 0;
        if (hide && !front) return;
        // light from up and behind the camera, by the face's own direction
        const a = placed[0], b = placed[1], c = placed[2];
        const u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]];
        const v = [c[0] - a[0], c[1] - a[1], c[2] - a[2]];
        const nx = u[1] * v[2] - u[2] * v[1], ny = u[2] * v[0] - u[0] * v[2], nz = u[0] * v[1] - u[1] * v[0];
        const len = Math.hypot(nx, ny, nz) || 1;
        const light = Math.abs((nx * 0.3 + ny * 0.6 - nz * 0.75) / len);
        const depth = (a[2] + b[2] + c[2]) / 3;
        shapes.push({ index: index, s: s, depth: depth, light: light, front: front, color: byOrder ? orderColor(index / last) : average(t.colors), unread: readUpTo() >= -1 && head >= 0 && index > readUpTo() });
    });
    // back faces first, then far to near, so a back face never covers a front one
    shapes.sort((p, q) => (p.front - q.front) || (q.depth - p.depth));
    if (!paint) {
        outlinePicked();
        return;
    }
    for (const sh of shapes) {
        if (sh.unread) {
            ctx.strokeStyle = "rgba(120,140,170,0.18)";
            ctx.beginPath();
            ctx.moveTo(sh.s[0][0], sh.s[0][1]);
            ctx.lineTo(sh.s[1][0], sh.s[1][1]);
            ctx.lineTo(sh.s[2][0], sh.s[2][1]);
            ctx.closePath();
            ctx.stroke();
            continue;
        }
        const k = (sh.front ? 0.3 + 0.7 * sh.light : 0.25);
        const col = sh.front
            ? [sh.color.r * k, sh.color.g * k, sh.color.b * k]
            : [170 * k + 60, 40, 40];
        ctx.fillStyle = "rgba(" + col.map(Math.round).join(",") + "," + (sh.color.a / 255).toFixed(3) + ")";
        ctx.beginPath();
        ctx.moveTo(sh.s[0][0], sh.s[0][1]);
        ctx.lineTo(sh.s[1][0], sh.s[1][1]);
        ctx.lineTo(sh.s[2][0], sh.s[2][1]);
        ctx.closePath();
        ctx.fill();
        if (sh.index === picked) {
            ctx.strokeStyle = "#ffd23f";
            ctx.lineWidth = 3;
            ctx.stroke();
            ctx.lineWidth = 1;
        } else if (edges) {
            ctx.strokeStyle = "rgba(80,160,255,0.6)";
            ctx.stroke();
        }
    }
}

// a yellow edge around the picked triangle
function outlinePicked() {
    for (const sh of shapes) {
        if (sh.index !== picked) continue;
        ctx.strokeStyle = "#ffd23f";
        ctx.lineWidth = 3;
        ctx.beginPath();
        ctx.moveTo(sh.s[0][0], sh.s[0][1]);
        ctx.lineTo(sh.s[1][0], sh.s[1][1]);
        ctx.lineTo(sh.s[2][0], sh.s[2][1]);
        ctx.closePath();
        ctx.stroke();
        ctx.lineWidth = 1;
    }
}

// the GPU look: lighting, shine, reflection and textures worked out in software
function drawLook() {
    const image = ctx.createImageData(canvas.width, canvas.height);
    const view = { yaw: yaw, pitch: pitch, distance: distance, panX: panX, panY: panY, focal: FOCAL };
    const options = { hideBack: document.getElementById("hide").checked, hidden: hidden, reflect: true, textures: true };
    const stats = GpuLook.renderLook(model, view, options, picture, image);
    ctx.putImageData(image, 0, 0);
    const screen = canvas.width * canvas.height;
    const share = value => (100 * value / screen).toFixed(1) + "% of the screen";
    document.getElementById("lookfacts").textContent = "Look: " + stats.drawn + " triangles drawn, " + stats.reflectiveTriangles +
        " reflective. Reflective pixels, counting overdraw: " + stats.reflective + " (" + share(stats.reflective) + "). Textured pixels: " +
        stats.textured + " (" + share(stats.textured) + "). Reflection picture: " + picture.name + ".";
}

// the view the mode box asks for
function draw() {
    if (lookOn()) {
        drawFlat(false);
        drawLook();
        outlinePicked();
    } else {
        document.getElementById("lookfacts").textContent = "";
        drawFlat(true);
    }
}

// one row a part: show, triangles, shine, reflect, texture
function showParts() {
    const box = document.getElementById("parts");
    if (model.parts.length < 2 && model.kind === "RTRR") {
        box.innerHTML = "";
        return;
    }
    let html = "<h4>Parts</h4><table><tr><th>show</th><th>part</th><th>triangles</th><th>shine</th><th>reflect</th><th>texture</th></tr>";
    model.parts.forEach((part, i) => {
        const tex = part.texture >= 0 ? model.textures[part.texture].w + " x " + model.textures[part.texture].h : "none";
        html += "<tr><td><input type='checkbox' data-part='" + i + "'" + (hidden.indexOf(i) < 0 ? " checked" : "") + "></td><td>" + i +
            "</td><td>" + part.count + "</td><td>" + SHINE_NAMES[part.shine] + "</td><td>" + REFLECT_NAMES[part.reflect] + "</td><td>" + tex + "</td></tr>";
    });
    box.innerHTML = html + "</table>";
    box.querySelectorAll("input").forEach(el => el.addEventListener("change", () => {
        const n = Number(el.dataset.part);
        hidden = hidden.filter(x => x !== n);
        if (!el.checked) hidden.push(n);
        draw();
    }));
}

function hex(v) {
    return "0x" + (v >>> 0).toString(16).toUpperCase().padStart(8, "0");
}

function swatch(c) {
    const css = "rgba(" + ((c >>> 16) & 255) + "," + ((c >>> 8) & 255) + "," + (c & 255) + "," + (((c >>> 24) & 255) / 255) + ")";
    return '<span class="swatch" style="background:' + css + '"></span>';
}

function switchNames(sw) {
    return SWITCHES.filter(x => sw & x[0]).map(x => x[1]).join(" ");
}

// a table of 16 words, 4 a row, each with what it holds
function wordGrid(words, names) {
    let html = "<table>";
    for (let row = 0; row < 4; row++) {
        html += "<tr>";
        for (let col = 0; col < 4; col++) {
            const i = 4 * row + col;
            html += "<td class='mono'>" + i + "</td><td class='mono'>" + hex(words[i]) + "</td><td class='hint' style='text-align:left'>" + names[i] + "</td>";
        }
        html += "</tr>";
    }
    return html + "</table>";
}

// the picked triangle's record, every field
function showDetail() {
    const box = document.getElementById("detail");
    if (picked < 0) {
        box.innerHTML = "";
        return;
    }
    const t = model.triangles[picked];
    const at = t.at;
    let html = "<h3>Triangle " + picked + "</h3>";
    html += "<div class='sub'>TRIANGLE record at byte " + at + (t.uv ? ", UV record at byte " + (at + 64) : "") + "</div>";

    html += "<h4>Corners</h4><table><tr><th></th><th>x</th><th>y</th><th>z</th><th>normal x</th><th>y</th><th>z</th>" +
        (t.uv ? "<th>u</th><th>v</th>" : "") + "<th style='text-align:left'>color</th></tr>";
    for (let k = 0; k < 3; k++) {
        const c = t.corners[k];
        const nn = t.normals.slice(3 * k, 3 * k + 3).map(v => (v / 512).toFixed(3));
        html += "<tr><td>" + "ACB"[k] + "</td>" + c.map(x => "<td class='mono'>" + x.toFixed(4) + "</td>").join("") +
            nn.map(x => "<td class='mono'>" + x + "</td>").join("") +
            (t.uv ? "<td class='mono'>" + t.uv[2 * k].toFixed(1) + "</td><td class='mono'>" + t.uv[2 * k + 1].toFixed(1) + "</td>" : "") +
            "<td class='mono' style='text-align:left'>" + swatch(t.colors[k]) + hex(t.colors[k]) + "</td></tr>";
    }
    html += "</table><div class='hint'>Positions in units (Q16.16 / 65536). Normals 512 = 1.0. uv in texels. Colors 0xAARRGGBB.</div>";

    html += "<h4>Switches " + hex(t.switches) + "</h4><table><tr>" + SWITCHES.map(x => "<th>" + x[1] + "</th>").join("") + "<th>blend</th><th>kind</th></tr><tr>" +
        SWITCHES.map(x => (t.switches & x[0]) ? "<td>on</td>" : "<td class='dim'>off</td>").join("") +
        "<td>" + BLENDS[t.blend] + "</td><td>" + t.kind + "</td></tr></table>";

    html += "<h4>TRIANGLE record</h4>" + wordGrid(t.raw, WORD_NAMES);
    if (t.rawUv) html += "<h4>UV record</h4>" + wordGrid(t.rawUv, UV_WORD_NAMES);
    box.innerHTML = html;
}

// the first triangles as the numbers in their records
function list() {
    let html = "<table><tr><th>#</th><th>corner A</th><th>corner C</th><th>corner B</th><th>colors</th><th>normal (512 = 1.0)</th><th>switches</th><th>blend</th><th>uv (texels)</th></tr>";
    model.triangles.slice(0, 60).forEach((t, i) => {
        const c = t.corners.map(p => "(" + p.map(x => +x.toFixed(3)).join(", ") + ")");
        const uv = t.uv ? t.uv.map(x => +x.toFixed(1)).join(" ") : "-";
        html += "<tr class='row" + (i === picked ? " picked" : "") + "' data-i='" + i + "'><td>" + i + "</td><td>" + c[0] + "</td><td>" + c[1] + "</td><td>" + c[2] +
            "</td><td>" + t.colors.map(swatch).join("") + "</td><td>(" + t.normals.slice(0, 3).join(", ") + ")</td><td style='text-align:left'>" + switchNames(t.switches) +
            "</td><td>" + BLENDS[t.blend] + "</td><td>" + uv + "</td></tr>";
    });
    if (model.triangles.length > 60) html += "<tr><td colspan=9>… " + (model.triangles.length - 60) + " more</td></tr>";
    const box = document.getElementById("list");
    box.innerHTML = html + "</table>";
    box.querySelectorAll("tr.row").forEach(r => r.addEventListener("click", () => pick(Number(r.dataset.i))));
}

function pick(i) {
    picked = (i === picked) ? -1 : i;
    draw();
    list();
    showDetail();
}

// the last triangle the head has read, -1 before any
function readUpTo() {
    if (head < 0) return -2;
    const c = cells[head];
    return (c.type === "tri" || c.type === "uv") ? c.i : c.upTo;
}

// one cell per record in file order. a model also gets a cell for each block header
function buildTape() {
    cells = [{ type: "header", at: 0, upTo: -1 }];
    let seen = -1;
    const addTriangles = partIndex => {
        model.triangles.forEach((t, i) => {
            if (t.part !== partIndex) return;
            cells.push({ type: "tri", i: i, at: t.at });
            if (t.uv) cells.push({ type: "uv", i: i, at: t.at + 64 });
            seen = i;
        });
    };
    if (model.kind === "RTRR") {
        addTriangles(0);
    } else {
        model.blocks.forEach((b, n) => {
            cells.push({ type: "block", b: n, at: b.at, upTo: seen });
            if (b.tag === "RTRR") addTriangles(model.parts.findIndex(part => part.block === n));
        });
    }
    let html = "";
    cells.forEach((c, k) => {
        let label = "UV " + c.i;
        if (c.type === "header") label = model.kind + " header";
        else if (c.type === "block") label = model.blocks[c.b].tag + " header";
        else if (c.type === "tri") label = "TRIANGLE " + c.i;
        html += "<div class='cell " + c.type + "' data-k='" + k + "'>" + label + "<div class='at'>byte " + c.at + "</div></div>";
    });
    const tape = document.getElementById("tape");
    tape.innerHTML = html;
    tape.querySelectorAll(".cell").forEach(el => el.addEventListener("click", () => setHead(Number(el.dataset.k))));
}

// the header's 8 words
function showHeader() {
    const h = model.header;
    let rows = [["0", "tag", h.tag], ["4", "version", h.version], ["8", "data bytes", h.dataBytes], ["12", "triangles", h.triangles],
        ["16", "records", h.records], ["20", "flags", h.hasUv ? "1 (uv)" : "0"], ["24", "spare", 0], ["28", "spare", 0]];
    if (model.kind === "RMDL") {
        rows = [["0", "tag", h.tag], ["4", "version", h.version], ["8", "data bytes", h.dataBytes], ["12", "blocks", h.blocks],
            ["16", "triangles", h.triangles], ["20", "spare", 0], ["24", "spare", 0], ["28", "spare", 0]];
    }
    let html = "<h3>Header</h3><div class='sub'>bytes 0 to 31, read first</div><table><tr><th>byte</th><th style='text-align:left'>field</th><th>value</th></tr>";
    for (const r of rows) html += "<tr><td class='mono'>" + r[0] + "</td><td style='text-align:left'>" + r[1] + "</td><td class='mono'>" + r[2] + "</td></tr>";
    document.getElementById("detail").innerHTML = html + "</table>";
}

// a block's own 32 byte header
function showBlock(c) {
    const b = model.blocks[c.b];
    let html = "<h3>" + b.tag + " block header</h3><div class='sub'>bytes " + b.at + " to " + (b.at + 31) + ", then " + b.size + " bytes of data</div>";
    html += "<table><tr><th style='text-align:left'>field</th><th>value</th></tr><tr><td style='text-align:left'>tag</td><td class='mono'>" + b.tag +
        "</td></tr><tr><td style='text-align:left'>data bytes</td><td class='mono'>" + b.size + "</td></tr><tr><td style='text-align:left'>holds</td><td>" +
        b.info + "</td></tr></table>";
    document.getElementById("detail").innerHTML = html;
}

// move the read head to cell k and show what it reads
function setHead(k) {
    head = Math.max(0, Math.min(cells.length - 1, k));
    const c = cells[head];
    document.querySelectorAll(".cell").forEach((el, n) => {
        el.classList.toggle("now", n === head);
        el.classList.toggle("read", n < head);
    });
    const el = document.querySelector(".cell[data-k='" + head + "']");
    if (el && el.scrollIntoView) el.scrollIntoView({ block: "nearest", inline: "nearest" });
    document.getElementById("t_where").textContent = "record " + head + " of " + (cells.length - 1) + ", byte " + c.at;
    if (c.type === "header" || c.type === "block") {
        picked = -1;
        draw();
        list();
        if (c.type === "header") showHeader();
        else showBlock(c);
    } else {
        picked = c.i;
        draw();
        list();
        showDetail();
    }
}

function stopPlay() {
    if (playing) { clearInterval(playing); playing = null; }
    document.getElementById("t_play").textContent = "Play";
}

// is point p inside the triangle s on screen
function inside(p, s) {
    const side = (a, b) => (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0]);
    const d0 = side(s[0], s[1]), d1 = side(s[1], s[2]), d2 = side(s[2], s[0]);
    return (d0 >= 0 && d1 >= 0 && d2 >= 0) || (d0 <= 0 && d1 <= 0 && d2 <= 0);
}

// everything that shows the model on show, run again when another level is picked
function showModel() {
  if (model.error) {
    document.getElementById("facts").innerHTML = '<span class="bad">' + model.error + "</span>";
  } else {
    const h = model.header;
    if (model.kind === "RMDL") {
        document.getElementById("facts").textContent = "model: " + model.blocks.length + " blocks, " + model.parts.length + " parts, " +
            model.textures.length + " textures, " + h.triangles + " triangles, " + model.length + " bytes";
    } else {
        document.getElementById("facts").textContent = h.triangles + " triangles, " + h.records + " records, " +
            (h.hasUv ? "with uv, " : "no uv, ") + model.length + " bytes, version " + h.version;
    }
    unpackPictures();
    if (model.kind === "RMDL") document.getElementById("mode").value = "look";
    fitDistance();
    draw();
    list();
    buildTape();
    showParts();
    document.getElementById("orderfacts").textContent = countJumps();
  }
}

// the level box and the pack's numbers, only for a model pack
function setupPack() {
    if (pack === null || pack.header === undefined) return;
    const box = document.getElementById("level");
    levels.forEach((level, i) => {
        const option = document.createElement("option");
        option.value = i;
        option.textContent = "level " + i + ": " + (level.header ? level.header.triangles : "?") + " triangles, " + level.packSize + " bytes";
        box.appendChild(option);
    });
    box.value = String(levels.indexOf(model));
    document.getElementById("levelbox").style.display = "block";
    const h = pack.header;
    const word = (value, fallback) => value > 0 ? value + " radii" : "the game's default (" + fallback + ")";
    document.getElementById("packinfo").textContent = "Model pack, " + h.count + " levels, " + pack.length + " bytes. Level 1 takes over from " +
        word(h.near, 8) + ", level 2 from " + word(h.far, 20) + ", margin " + word(h.margin, 1) + ". Distances are measured in the model's own radii.";
    box.onchange = () => {
        stopPlay();
        model = levels[Number(box.value)];
        picked = -1;
        head = -1;
        hidden = [];
        showModel();
    };
}

showModel();
setupPack();

// mouse: left drag turns, right or shift drag moves, a click picks, wheel zooms
let dragging = null;
let moved = false;
canvas.addEventListener("contextmenu", e => e.preventDefault());
canvas.addEventListener("mousedown", e => { dragging = { x: e.clientX, y: e.clientY, pan: e.button === 2 || e.shiftKey }; moved = false; });
window.addEventListener("mouseup", e => {
    if (dragging && !moved && !dragging.pan) {
        const r = canvas.getBoundingClientRect();
        const p = [e.clientX - r.left, e.clientY - r.top];
        // the last one drawn on top wins
        for (let k = shapes.length - 1; k >= 0; k--) {
            if (inside(p, shapes[k].s)) { pick(shapes[k].index); break; }
        }
    }
    dragging = null;
});
window.addEventListener("mousemove", e => {
    if (!dragging) return;
    const dx = e.clientX - dragging.x, dy = e.clientY - dragging.y;
    if (Math.abs(dx) + Math.abs(dy) > 2) moved = true;
    if (dragging.pan) {
        panX += dx * distance / FOCAL;
        panY -= dy * distance / FOCAL;
    } else {
        yaw += dx * 0.01;
        pitch += dy * 0.01;
    }
    dragging.x = e.clientX;
    dragging.y = e.clientY;
    draw();
});
window.addEventListener("keydown", e => {
    const step = distance * 0.05;
    if (e.key === "ArrowLeft") panX -= step;
    else if (e.key === "ArrowRight") panX += step;
    else if (e.key === "ArrowUp") panY += step;
    else if (e.key === "ArrowDown") panY -= step;
    else return;
    e.preventDefault();
    draw();
});
canvas.addEventListener("wheel", e => {
    e.preventDefault();
    distance *= e.deltaY > 0 ? 1.1 : 0.9;
    draw();
});
document.getElementById("t_start").onclick = () => { stopPlay(); setHead(0); };
document.getElementById("t_back").onclick = () => { stopPlay(); setHead(head <= 0 ? 0 : head - 1); };
document.getElementById("t_step").onclick = () => { stopPlay(); setHead(head + 1); };
document.getElementById("t_play").onclick = () => {
    if (playing) { stopPlay(); return; }
    if (head < 0 || head >= cells.length - 1) setHead(0);
    document.getElementById("t_play").textContent = "Pause";
    playing = setInterval(() => {
        if (head >= cells.length - 1) { stopPlay(); return; }
        setHead(head + 1);
    }, 350);
};
document.getElementById("t_all").onclick = () => {
    stopPlay();
    head = -1;
    picked = -1;
    document.querySelectorAll(".cell").forEach(el => el.classList.remove("now", "read"));
    document.getElementById("t_where").textContent = "";
    document.getElementById("detail").innerHTML = "";
    draw();
    list();
};
document.getElementById("mode").onchange = draw;
document.getElementById("hide").onchange = draw;
document.getElementById("edges").onchange = draw;
document.getElementById("order").onchange = draw;
</script>
</body>
</html>`;
}

module.exports = { register, readModel, packTextures, page };
