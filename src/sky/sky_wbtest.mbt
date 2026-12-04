// moonerfa sky demo tests.
// Copyright (C) 2026, Juwan and moonerfa contributors. BSD-3-Clause, see LICENSE.

///|
/// Angular separation (deg) between two (az, alt) directions in degrees.
fn sep_deg(az1 : Double, alt1 : Double, az2 : Double, alt2 : Double) -> Double {
  let a = @erfa.new_p()
  let b = @erfa.new_p()
  @erfa.s2c(az1 * @erfa.DD2R, alt1 * @erfa.DD2R, a)
  @erfa.s2c(az2 * @erfa.DD2R, alt2 * @erfa.DD2R, b)
  @erfa.sepp(a, b) * @erfa.DR2D
}

///|
/// Expected topocentric (az, alt) in degrees from Tokyo (139.69 E, 35.69 N,
/// height 0 m), produced once with Astropy 8.0.3 and pyerfa (script not kept):
///   get_body(name, t, loc).transform_to(AltAz(obstime=t, location=loc,
///   pressure=0)) with the default "builtin" ephemeris and t.delta_ut1_utc = 0;
///   Sirius as SkyCoord(BSC5 J2000 position, pm -0.553/-1.205 arcsec/yr,
///   distance 1/0.375 pc, rv 0, obstime J2000).apply_space_motion(t) to AltAz.
/// Astropy used its bundled IERS polar motion (~0.3"), we use 0.
/// Columns: y, m, d, h, min (UTC, s = 0), id, az, alt, tolerance (deg).
let astropy_ref : Array[
  (Int32, Int32, Int32, Int32, Int32, String, Double, Double, Double),
] = [
  (2024, 3, 20, 3, 6, "sun", 187.403631, 54.081028, 0.1),
  (2024, 3, 20, 3, 6, "moon", 50.821699, -10.433929, 0.3),
  (2024, 3, 20, 3, 6, "mercury", 156.936194, 60.684963, 0.1),
  (2024, 3, 20, 3, 6, "venus", 209.429933, 40.718407, 0.1),
  (2024, 3, 20, 3, 6, "mars", 219.548383, 31.379807, 0.1),
  (2024, 3, 20, 3, 6, "jupiter", 110.538085, 50.318145, 0.1),
  (2024, 3, 20, 3, 6, "saturn", 207.177206, 41.922862, 0.1),
  (2024, 3, 20, 3, 6, "uranus", 103.551518, 47.483515, 0.1),
  (2024, 3, 20, 3, 6, "neptune", 190.007123, 51.744955, 0.1),
  (2024, 3, 20, 3, 6, "HR2491", 99.788886, -15.419173, 0.01),
  (2024, 8, 12, 15, 0, "sun", 4.330575, -39.515251, 0.1),
  (2024, 8, 12, 15, 0, "moon", 257.494700, -20.430343, 0.3),
  (2024, 8, 12, 15, 0, "mercury", 351.510978, -47.542559, 0.1),
  (2024, 8, 12, 15, 0, "venus", 339.504234, -42.667545, 0.1),
  (2024, 8, 12, 15, 0, "mars", 61.754802, -0.611065, 0.1),
  (2024, 8, 12, 15, 0, "jupiter", 61.228469, -1.508690, 0.1),
  (2024, 8, 12, 15, 0, "saturn", 147.712110, 42.157470, 0.1),
  (2024, 8, 12, 15, 0, "uranus", 74.908113, 12.170249, 0.1),
  (2024, 8, 12, 15, 0, "neptune", 132.193559, 41.321631, 0.1),
  (2024, 8, 12, 15, 0, "HR2491", 76.382579, -46.137989, 0.01),
  (2024, 3, 20, 9, 0, "sun", 271.744608, -2.262939, 0.1),
  (2024, 3, 20, 9, 0, "moon", 100.517107, 54.880554, 0.3),
  (2024, 3, 20, 9, 0, "mercury", 269.482392, 15.210598, 0.1),
  (2024, 3, 20, 9, 0, "venus", 274.824871, -21.843245, 0.1),
  (2024, 3, 20, 9, 0, "mars", 278.227179, -33.988931, 0.1),
  (2024, 3, 20, 9, 0, "jupiter", 259.188679, 40.950540, 0.1),
  (2024, 3, 20, 9, 0, "saturn", 274.043281, -20.191129, 0.1),
  (2024, 3, 20, 9, 0, "uranus", 257.715163, 46.198355, 0.1),
  (2024, 3, 20, 9, 0, "neptune", 271.142986, -5.229324, 0.1),
  (2024, 3, 20, 9, 0, "HR2491", 169.827535, 36.946586, 0.01),
]

///|
test "sky vs astropy (Tokyo)" {
  for row in astropy_ref {
    let (y, mo, d, h, mi, id, az, alt, tol) = row
    let (status, _, objs) = compute_sky(y, mo, d, h, mi, 0.0, 139.69, 35.69)
    assert_eq(status, 0)
    let o = objs.search_by(fn(o) { o.id == id }).map(fn(i) { objs[i] }).unwrap()
    let s = sep_deg(o.az, o.alt, az, alt)
    if s > tol {
      fail("\{id} at \{y}-\{mo}-\{d} \{h}:\{mi}: off by \{s} deg")
    }
  }
}

///|
test "sky_json shape" {
  let j = sky_json(2024, 3, 20, 3, 6, 0.0, 139.69, 35.69)
  assert_true(j.has_prefix("{\"status\":0,\"utc\":\"2024-03-20 03:06:00\""))
  let (_, _, objs) = compute_sky(2024, 3, 20, 3, 6, 0.0, 139.69, 35.69)
  // Sun, Moon, 7 planets, then the catalogue.
  assert_eq(objs.length(), 9 + bsc5_count)
  assert_eq(objs[0].id, "sun")
  assert_eq(objs[1].id, "moon")
  assert_eq(objs[8].id, "neptune")
  // Polaris stays near altitude = latitude, azimuth near north.
  let polaris = objs
    .search_by(fn(o) { o.name == "Polaris" })
    .map(fn(i) { objs[i] })
    .unwrap()
  assert_true((polaris.alt - 35.69).abs() < 1.0)
  // Bad date.
  let (st, _, none) = compute_sky(2024, 13, 1, 0, 0, 0.0, 0.0, 0.0)
  assert_eq(st, -1)
  assert_eq(none.length(), 0)
}
