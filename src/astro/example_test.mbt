// moonerfa — usage examples for the high-level API (run as tests).
// Copyright (C) 2026, Juwan and moonerfa contributors. BSD-3-Clause, see LICENSE.

///|
test "example: time scales" {
  // The second inserted at the end of 2016, in UTC, then in TT and TDB.
  let t = @astro.Time::from_iso("2016-12-31 23:59:60.5", @astro.UTC).unwrap()
  inspect(t.iso().unwrap(), content="2016-12-31 23:59:60.500")
  inspect(
    t.to(@astro.TT).unwrap().iso().unwrap(),
    content=(
      #|2017-01-01 00:01:08.684
    ),
  )
  inspect(
    t.to(@astro.TDB).unwrap().iso(sep="T").unwrap(),
    content=(
      #|2017-01-01T00:01:08.684
    ),
  )
}

///|
test "example: Crab Nebula seen from Tokyo" {
  let crab = @astro.Spherical::from_deg(83.633, 22.0145)
  let (l, b) = @astro.icrs_to_galactic(crab).to_deg()
  assert_true((l - 184.5575).abs() < 1.0e-3 && (b - -5.7843).abs() < 1.0e-3)
  let tokyo = @astro.EarthLocation::from_geodetic_deg(139.7, 35.7, 40.0)
  let t = @astro.Time::from_iso("2020-03-15T12:00:00", @astro.UTC).unwrap()
  let (az, alt) = @astro.icrs_to_altaz(crab, t, tokyo).unwrap().to_deg()
  assert_true(az >= 0.0 && az < 360.0 && alt > -90.0 && alt < 90.0)
}

///|
test "example: SkyCoord" {
  let vega = @astro.SkyCoord::from_deg(279.2347, 38.7837, @astro.ICRS)
  let altair = @astro.SkyCoord::from_deg(297.6958, 8.8683, @astro.ICRS)
  // Galactic coordinates of Altair, and the Vega-Altair distance (~34 deg).
  let g = altair.transform_to(@astro.Galactic).unwrap()
  inspect(g.frame_name(), content="Galactic")
  let sep = vega.separation(g).unwrap() * 180.0 / 3.141592653589793
  assert_true((sep - 34.2).abs() < 0.1)
  // Where Vega is from Tokyo at 2024-08-12 12:00 UTC (21:00 local).
  let t = @astro.Time::from_iso("2024-08-12T12:00:00", @astro.UTC).unwrap()
  let here = @astro.EarthLocation::from_geodetic_deg(139.69, 35.69, 40.0)
  let h = vega
    .transform_to(@astro.AltAz(t, here, @astro.Observing::default()))
    .unwrap()
  let (_, alt) = h.to_deg()
  assert_true(alt > 60.0)
  // And back.
  let back = h.transform_to(@astro.ICRS).unwrap()
  assert_true(vega.separation(back).unwrap() < 1.0e-9)
}
