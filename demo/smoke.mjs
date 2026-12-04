// Headless check of the compiled module: node demo/smoke.mjs
import { sky_json } from "./moonerfa_sky.js";

const [y, mo, d, h, mi, s, lon, lat] = [2024, 3, 20, 3, 6, 0, 139.69, 35.69];
const sky = JSON.parse(sky_json(y, mo, d, h, mi, s, lon, lat));
console.log(`status ${sky.status}  UTC ${sky.utc}  lon ${sky.lon}  lat ${sky.lat}`);
for (const o of sky.objects.filter((o) => o.kind !== "star")) {
  console.log(`${o.name.padEnd(8)} az ${o.az.toFixed(4).padStart(9)}  alt ${o.alt.toFixed(4).padStart(9)}`);
}
const stars = sky.objects.filter((o) => o.kind === "star");
const up = stars.filter((o) => o.alt > 0);
console.log(`stars: ${stars.length} in catalogue, ${up.length} above the horizon`);
console.log("named stars up:", up.filter((o) => o.name).map((o) => o.name).join(", "));
const t0 = performance.now();
for (let i = 0; i < 20; i++) sky_json(y, mo, d, h, i, s, lon, lat);
console.log(`time per call: ${((performance.now() - t0) / 20).toFixed(1)} ms`);
if (sky.status !== 0 || up.length < 100) process.exit(1);
