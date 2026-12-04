// moonerfa — a short tour of the library. Run: moon run src/examples/tour
// Copyright (C) 2026, Juwan and moonerfa contributors. BSD-3-Clause, see LICENSE.

///|
fn deg(rad : Double) -> Double {
  rad * @erfa.DR2D
}

///|
fn main {
  // 1. Low level: the ERFA routines themselves, C names without the prefix.
  let (_, u1, u2) = @erfa.dtf2d("UTC", 2016, 12, 31, 23, 59, 60.5)
  let (_, a1, a2) = @erfa.utctai(u1, u2)
  let (_, t1, t2) = @erfa.taitt(a1, a2)
  println("Leap second 2016-12-31 23:59:60.5 UTC is TT JD \{t1 + t2}")
  println("Earth rotation angle then: \{deg(@erfa.era00(u1, u2))} deg")

  // 2. Time: scales and ISO strings, as astropy.time.Time.
  let t = @astro.Time::from_iso("2024-08-12 12:00:00", @astro.UTC).unwrap()
  println(
    "2024-08-12 12:00:00 UTC = \{t.to(@astro.TT).unwrap().iso().unwrap()} TT",
  )
  println(
    "                        = \{t.to(@astro.TDB).unwrap().iso().unwrap()} TDB",
  )

  // 3. SkyCoord: one direction, many frames, as astropy.coordinates.SkyCoord.
  let vega = @astro.SkyCoord::from_deg(279.2347, 38.7837, @astro.ICRS)
  for f in [@astro.FK5(2000.0), @astro.FK5(2025.0), @astro.FK4, @astro.Galactic] {
    let (lon, lat) = vega.transform_to(f).unwrap().to_deg()
    println(
      "Vega in \{vega.transform_to(f).unwrap().frame_name()}: \{lon}, \{lat}",
    )
  }
  let altair = @astro.SkyCoord::from_deg(297.6958, 8.8683, @astro.ICRS)
  println("Vega to Altair: \{deg(vega.separation(altair).unwrap())} deg")

  // 4. Observed place: where Vega is from Tokyo (refraction off).
  let tokyo = @astro.EarthLocation::from_geodetic_deg(139.69, 35.69, 40.0)
  let here = @astro.AltAz(t, tokyo, @astro.Observing::default())
  let (az, alt) = vega.transform_to(here).unwrap().to_deg()
  println("From Tokyo at 21:00 JST: azimuth \{az} deg, altitude \{alt} deg")
}
