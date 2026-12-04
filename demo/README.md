# moonerfa sky demo

A static page that draws the sky above a place at a given UTC time: the Sun,
the Moon, the seven other planets and the stars of the Bright Star Catalogue
down to V = 4.5, on a stereographic dome (zenith in the centre, horizon at the
edge, north up and east left, like a planisphere held overhead).

All astronomy runs in MoonBit: package `Juwan-Hwang/moonerfa/sky`
(`src/sky/`), compiled to an ES module. `main.js` only handles the controls
and the canvas.

## Build and run

```sh
demo/build.sh                     # moon build --target js --release, copies demo/moonerfa_sky.js
python3 -m http.server -d demo    # any static server; ES modules do not load from file://
node demo/smoke.mjs               # headless check of the compiled module
```

From JavaScript:

```js
import { sky_json } from "./moonerfa_sky.js";
const sky = JSON.parse(sky_json(2024, 3, 20, 3, 6, 0, 139.69, 35.69));
// args: UTC year, month, day, hour, minute, second; longitude (deg, E+), latitude (deg, N+)
// {"status":0,"utc":"2024-03-20 03:06:00","lon":139.69,"lat":35.69,"objects":[
//   {"id":"sun","name":"Sun","kind":"sun","az":187.4036,"alt":54.081,"mag":-26.7}, ...]}
```

`az` is from north through east and `alt` is above the horizon, both in degrees.
`kind` is `sun`, `moon`, `planet` or `star` (`id` = `HR<number>`; `name` is set for
about 20 bright stars). Stars below the horizon are included; the page skips them.
`status` is ERFA's: 1 means a date outside 1900–2100 (ephemerides degrade), -1 an
invalid date (empty list).

## What is computed, and what is simplified

- Observer: eraApco13 with UT1 − UTC = 0, no polar motion, height 0 m and no
  refraction (pressure 0), so altitudes are geometric (refraction lifts objects
  near the horizon by up to ~0.6°).
- Stars: BSC5 J2000 positions with their FK5 proper motions, no parallax or
  radial velocity; eraAtciq (ICRS → CIRS) then eraAtioq (CIRS → observed).
- Sun: minus the observer's heliocentric position (eraEpv00 via eraApco13).
  Planets: eraPlan94 heliocentric minus the observer's heliocentric position,
  with one light-time iteration. Moon: eraMoon98 (GCRS) minus the observer's
  geocentric position, so its ~1° topocentric parallax is included. Each body
  vector then gets aberration (eraAb), the bias-precession-nutation matrix, and
  eraAtioq. Gravitational light deflection is ignored, TT is used for TDB, and
  the plan94 frame (mean J2000 equator) is taken as ICRS (they differ by 23 mas).
- Planet magnitudes are fixed typical values (only used for symbol size).

Against Astropy 8.0.3 (`get_body` with the builtin ephemeris, AltAz with
pressure 0 and `delta_ut1_utc = 0`, Tokyo, three instants in 2024) the Sun,
planets and Sirius agree to better than 1″ and the Moon to 15″ (Astropy's
builtin Moon is a different series); `src/sky/sky_wbtest.mbt` checks this with
margins of 0.1° / 0.3° / 0.01°. For the Sun and planets Astropy's builtin
ephemeris is the same ERFA epv00/plan94, so this checks the reduction chain
rather than the ephemerides: plan94 is good to a few arcseconds
for the inner planets and up to about an arcminute for the outer ones, moon98 to
about 10 arcseconds, within 1900–2100.

## Data

Stars: Bright Star Catalogue, 5th Revised Ed. (Hoffleit & Warren, 1991), CDS
catalogue V/50, via the SAO Telescope Data Center mirror. `src/sky/bsc5_table.mbt`
is generated from the catalogue's `catalog` file (bsc5.dat, gzipped or not):

```sh
python3 tools/gen_bsc5.py path/to/bsc5.dat.gz    # writes src/sky/bsc5_table.mbt
```

It keeps every entry with V ≤ 4.5 and a J2000 position (904 stars), and checks
the hard-coded proper names against the catalogue's Bayer designations and
magnitudes.
