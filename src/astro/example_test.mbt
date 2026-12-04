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
