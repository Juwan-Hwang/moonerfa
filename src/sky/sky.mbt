// moonerfa sky demo: Sun, Moon, planets and bright stars in alt/az.
// Copyright (C) 2026, Juwan and moonerfa contributors. BSD-3-Clause, see LICENSE.
//
// All astronomy is done by the ERFA routines in the parent package; this file
// only chains them. Simplifications (good to ~arcminute for a demo; see
// demo/README.md):
//   - UT1-UTC = 0, polar motion 0, no refraction (pressure 0), height 0 m.
//   - Stars: BSC5 J2000 positions and proper motions, no parallax or radial
//     velocity; ICRS -> CIRS by eraAtciq, CIRS -> observed by eraAtioq.
//   - Sun and planets: eraEpv00 / eraPlan94 heliocentric vectors (J2000 mean
//     equator, within 23 mas of ICRS), one light-time iteration for the
//     planets, TT used for TDB. Moon: eraMoon98 (GCRS). For all bodies the
//     topocentric vector (observer position from eraApco13) is formed, then
//     aberration (eraAb), BPN rotation and eraAtioq; light deflection is
//     ignored. Topocentric parallax is therefore included (it matters for the
//     Moon, ~1 deg).
//   - Planet magnitudes are fixed typical values, not computed.

///|
/// One object on the sky as seen by the observer.
pub(all) struct SkyObject {
  id : String
  name : String
  kind : String
  az : Double // degrees, N = 0, E = 90
  alt : Double // degrees
  mag : Double
}

///|
let planet_names : FixedArray[String] = [
  "Mercury", "Venus", "EMB", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune",
]

///|
/// Typical apparent V magnitudes (fixed; for symbol size only).
let planet_mags : FixedArray[Double] = [
  0.0, -4.2, 0.0, 0.5, -2.2, 0.7, 5.7, 7.8,
]

///|
/// Proper direction (GCRS unit vector) -> observed (az, alt) in degrees.
fn observe(p : FixedArray[Double], astrom : @erfa.Astrom) -> (Double, Double) {
  let u = @erfa.new_p()
  let _ = @erfa.pn(p, u)
  let ppr = @erfa.new_p()
  @erfa.ab(u, astrom.v, astrom.em, astrom.bm1, ppr)
  let pi = @erfa.new_p()
  @erfa.rxp(astrom.bpn, ppr, pi)
  let (w, di) = @erfa.c2s(pi)
  let (aob, zob, _, _, _) = @erfa.atioq(@erfa.anp(w), di, astrom)
  (aob * @erfa.DR2D, 90.0 - zob * @erfa.DR2D)
}

///|
/// Compute the sky for a UTC date/time and a place (degrees, east/north
/// positive, height 0). Returns (status, UTC as ISO text, objects); status is
/// eraApco13's (0 OK, 1 dubious year, -1 unacceptable date, in which case the
/// list is empty).
pub fn compute_sky(
  year : Int32,
  month : Int32,
  day : Int32,
  hour : Int32,
  minute : Int32,
  second : Double,
  lon_deg : Double,
  lat_deg : Double,
) -> (Int32, String, Array[SkyObject]) {
  let out : Array[SkyObject] = []
  let utc = match
    @astro.Time::from_calendar(
      year,
      month,
      day,
      hour,
      minute,
      second,
      @astro.UTC,
    ) {
    Ok(t) => t
    Err(_) => return (-1, "", out)
  }
  let (tt1, tt2) = match utc.to(@astro.TT) {
    Ok(t) => t.jd_pair()
    Err(_) => return (-1, "", out)
  }
  let iso = utc.iso(precision=0).unwrap_or("")
  let (utc1, utc2) = utc.jd_pair()
  let place = @astro.EarthLocation::from_geodetic_deg(lon_deg, lat_deg, 0.0)
  let astrom = @erfa.Astrom::new()
  let (status, _) = @erfa.apco13(
    utc1,
    utc2,
    0.0,
    place.lon,
    place.lat,
    place.height,
    0.0,
    0.0,
    0.0,
    0.0,
    0.0,
    0.55,
    astrom,
  )
  if status < 0 {
    return (status, iso, out)
  }
  // Observer heliocentric position (au, BCRS axes).
  let oh = @erfa.new_p()
  for i in 0..<3 {
    oh[i] = astrom.eh[i] * astrom.em
  }
  let p = @erfa.new_p()
  // Sun: -observer heliocentric (its light-time motion, < 0.1", ignored).
  for i in 0..<3 {
    p[i] = -oh[i]
  }
  let (az, alt) = observe(p, astrom)
  out.push({ id: "sun", name: "Sun", kind: "sun", az, alt, mag: -26.7, })
  // Moon: geocentric GCRS minus observer geocentric (eb is observer
  // barycentric, so observer geocentric = eb - Earth barycentric).
  let pvh = @erfa.new_pv()
  let pvb = @erfa.new_pv()
  let _ = @erfa.epv00(tt1, tt2, pvh, pvb)
  let pvm = @erfa.new_pv()
  @erfa.moon98(tt1, tt2, pvm)
  for i in 0..<3 {
    p[i] = pvm[0][i] - (astrom.eb[i] - pvb[0][i])
  }
  let (az, alt) = observe(p, astrom)
  out.push({ id: "moon", name: "Moon", kind: "moon", az, alt, mag: -12.7, })
  // Planets: heliocentric at t - light time, minus observer heliocentric.
  let pvp = @erfa.new_pv()
  for np in 1..<=8 {
    if np == 3 {
      continue
    }
    let _ = @erfa.plan94(tt1, tt2, np, pvp)
    for i in 0..<3 {
      p[i] = pvp[0][i] - oh[i]
    }
    let lt = @erfa.pm(p) * @erfa.ault / @erfa.DAYSEC
    let _ = @erfa.plan94(tt1, tt2 - lt, np, pvp)
    for i in 0..<3 {
      p[i] = pvp[0][i] - oh[i]
    }
    let (az, alt) = observe(p, astrom)
    let name = planet_names[np - 1]
    out.push({
      id: name.to_lower(),
      name,
      kind: "planet",
      az,
      alt,
      mag: planet_mags[np - 1],
    })
  }
  // Stars: catalogue place -> CIRS -> observed.
  let names : Map[Int32, String] = Map::from_array(bsc5_names)
  for k in 0..<bsc5_count {
    let dec = bsc5_dec[k]
    let pr = bsc5_pmra[k] * @erfa.DAS2R / @math.cos(dec)
    let pd = bsc5_pmdec[k] * @erfa.DAS2R
    let (ri, di) = @erfa.atciq(bsc5_ra[k], dec, pr, pd, 0.0, 0.0, astrom)
    let (aob, zob, _, _, _) = @erfa.atioq(ri, di, astrom)
    let hr = bsc5_hr[k]
    out.push({
      id: "HR\{hr}",
      name: names.get(hr).unwrap_or(""),
      kind: "star",
      az: aob * @erfa.DR2D,
      alt: 90.0 - zob * @erfa.DR2D,
      mag: bsc5_vmag[k],
    })
  }
  (status, iso, out)
}

///|
fn round_to(x : Double, scale : Double) -> String {
  ((x * scale).round() / scale).to_string()
}

///|
/// JS entry point: the sky as a JSON string
/// `{"status":s,"utc":"YYYY-MM-DD hh:mm:ss","lon":..,"lat":..,"objects":[
///   {"id":"sun","name":"Sun","kind":"sun","az":..,"alt":..,"mag":..},..]}`
/// with az/alt in degrees (4 decimals). Stars are listed whatever their
/// altitude; the caller draws those with alt > 0.
#export_name("sky_json")
pub fn sky_json(
  year : Int32,
  month : Int32,
  day : Int32,
  hour : Int32,
  minute : Int32,
  second : Double,
  lon_deg : Double,
  lat_deg : Double,
) -> String {
  let (status, iso, objs) = compute_sky(
    year, month, day, hour, minute, second, lon_deg, lat_deg,
  )
  let sb = StringBuilder()
  sb.write_string("{\"status\":\{status},\"utc\":\"\{iso}\",")
  sb.write_string(
    "\"lon\":\{round_to(lon_deg, 1.0e4)},\"lat\":\{round_to(lat_deg, 1.0e4)},\"objects\":[",
  )
  for i, o in objs {
    if i > 0 {
      sb.write_char(',')
    }
    sb.write_string(
      "{\"id\":\"\{o.id}\",\"name\":\"\{o.name}\",\"kind\":\"\{o.kind}\",\"az\":\{round_to(o.az, 1.0e4)},\"alt\":\{round_to(o.alt, 1.0e4)},\"mag\":\{round_to(o.mag, 100.0)}}",
    )
  }
  sb.write_string("]}")
  sb.to_string()
}
