// UI and drawing only; all astronomy is in moonerfa_sky.js (MoonBit -> JS).
import { sky_json } from "./moonerfa_sky.js";

const CITIES = [
  ["Tokyo", 139.69, 35.69],
  ["Beijing", 116.40, 39.90],
  ["London", -0.13, 51.51],
  ["New York", -74.01, 40.71],
  ["Sydney", 151.21, -33.87],
  ["Reykjavík", -21.94, 64.15],
  ["Quito", -78.47, -0.18],
];

const $ = (id) => document.getElementById(id);
const canvas = $("sky");
const ctx = canvas.getContext("2d");

for (const [name] of CITIES) $("city").add(new Option(name, name));
$("city").add(new Option("Custom", ""));

function setCity(name) {
  const c = CITIES.find((c) => c[0] === name);
  if (!c) return;
  $("lon").value = c[1];
  $("lat").value = c[2];
}

const pad = (n) => String(n).padStart(2, "0");
function setNow() {
  const d = new Date();
  $("when").value = `${d.getUTCFullYear()}-${pad(d.getUTCMonth() + 1)}-${pad(d.getUTCDate())}T${pad(d.getUTCHours())}:${pad(d.getUTCMinutes())}`;
  $("offset").value = 0;
}

function currentTime() {
  const base = Date.parse($("when").value + ":00Z");
  return new Date((isNaN(base) ? Date.now() : base) + Number($("offset").value) * 60000);
}

function compute() {
  const t = currentTime();
  const lon = Number($("lon").value), lat = Number($("lat").value);
  const json = sky_json(t.getUTCFullYear(), t.getUTCMonth() + 1, t.getUTCDate(),
    t.getUTCHours(), t.getUTCMinutes(), t.getUTCSeconds(), lon, lat);
  return JSON.parse(json);
}

// Stereographic projection from the zenith: N up, E left.
function project(az, alt, cx, cy, R) {
  const z = (90 - alt) * Math.PI / 180;
  const r = R * Math.tan(z / 2);
  const a = az * Math.PI / 180;
  return [cx - r * Math.sin(a), cy - r * Math.cos(a)];
}

const PLANET_COLORS = {
  mercury: "#c9b8a6", venus: "#fff3c4", mars: "#ff7b54", jupiter: "#f3d3a5",
  saturn: "#e8d48b", uranus: "#9fe3e8", neptune: "#7f9cff",
};

function draw(sky) {
  const W = canvas.width, cx = W / 2, cy = W / 2, R = W * 0.44;
  const sun = sky.objects.find((o) => o.id === "sun");
  // Sky tint by Sun altitude: day, twilight, night.
  const s = sun.alt;
  const dome = s > 0 ? "#1c3a66" : s > -6 ? "#15264a" : s > -12 ? "#0d1733" : s > -18 ? "#0a1026" : "#070b19";
  ctx.fillStyle = "#05070d";
  ctx.fillRect(0, 0, W, W);
  ctx.fillStyle = dome;
  ctx.beginPath(); ctx.arc(cx, cy, R, 0, 2 * Math.PI); ctx.fill();

  // Altitude circles 30, 60 and the horizon.
  ctx.strokeStyle = "#2a3654"; ctx.lineWidth = 1.5;
  for (const alt of [30, 60]) {
    ctx.beginPath(); ctx.arc(cx, cy, R * Math.tan((90 - alt) * Math.PI / 360), 0, 2 * Math.PI); ctx.stroke();
  }
  ctx.strokeStyle = "#6d7da3"; ctx.lineWidth = 3;
  ctx.beginPath(); ctx.arc(cx, cy, R, 0, 2 * Math.PI); ctx.stroke();
  ctx.fillStyle = "#9fb0d6"; ctx.font = "bold 36px system-ui, sans-serif";
  ctx.textAlign = "center"; ctx.textBaseline = "middle";
  for (const [lab, az] of [["N", 0], ["E", 90], ["S", 180], ["W", 270]]) {
    const a = az * Math.PI / 180;
    ctx.fillText(lab, cx - (R + 40) * Math.sin(a), cy - (R + 40) * Math.cos(a));
  }

  ctx.save();
  ctx.beginPath(); ctx.arc(cx, cy, R, 0, 2 * Math.PI); ctx.clip();
  ctx.font = "24px system-ui, sans-serif"; ctx.textAlign = "left"; ctx.textBaseline = "middle";
  let nStars = 0;
  for (const o of sky.objects) {
    if (o.kind !== "star" || o.alt <= 0) continue;
    nStars++;
    const [x, y] = project(o.az, o.alt, cx, cy, R);
    const r = Math.max(1.2, 1.6 * (5.2 - o.mag));
    ctx.fillStyle = "#f4f6ff";
    ctx.beginPath(); ctx.arc(x, y, r, 0, 2 * Math.PI); ctx.fill();
    if (o.name) { ctx.fillStyle = "#aab6d3"; ctx.fillText(o.name, x + r + 4, y); }
  }
  ctx.font = "bold 26px system-ui, sans-serif";
  for (const o of sky.objects) {
    if (o.kind === "star" || o.alt <= 0) continue;
    const [x, y] = project(o.az, o.alt, cx, cy, R);
    let r, color;
    if (o.kind === "sun") { r = 20; color = "#ffd54a"; }
    else if (o.kind === "moon") { r = 17; color = "#e6e9f0"; }
    else { r = Math.max(4, 8 - o.mag); color = PLANET_COLORS[o.id] || "#fff"; }
    ctx.fillStyle = color;
    ctx.beginPath(); ctx.arc(x, y, r, 0, 2 * Math.PI); ctx.fill();
    ctx.fillText(o.name, x + r + 6, y - r);
  }
  ctx.restore();
  return nStars;
}

function fmtDeg(x, pos, neg) { return `${Math.abs(x).toFixed(2)}°${x >= 0 ? pos : neg}`; }

function update() {
  const m = Number($("offset").value);
  $("offv").textContent = `${m < 0 ? "−" : "+"}${Math.floor(Math.abs(m) / 60)}:${pad(Math.abs(m) % 60)}`;
  const sky = compute();
  if (sky.status < 0) { $("info").textContent = "Date not supported."; return; }
  const n = draw(sky);
  const up = sky.objects.filter((o) => o.kind !== "star" && o.alt > 0).map((o) => o.name);
  $("info").textContent = `${sky.utc} UTC · ${fmtDeg(sky.lon, "E", "W")} ${fmtDeg(sky.lat, "N", "S")} · ` +
    `${n} stars up · ${up.length ? up.join(", ") : "no Sun, Moon or planets"} above the horizon` +
    (sky.status > 0 ? " · (date outside 1900–2100: ephemerides degraded)" : "");
}

$("city").addEventListener("change", () => { setCity($("city").value); update(); });
for (const id of ["lon", "lat"]) $(id).addEventListener("input", () => { $("city").value = ""; update(); });
$("when").addEventListener("change", update);
$("offset").addEventListener("input", update);
$("now").addEventListener("click", () => { setNow(); update(); });

setCity("Tokyo");
setNow();
update();
