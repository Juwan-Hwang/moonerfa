// moonerfa — Astropy-style coordinate API on top of the ERFA port.
// Copyright (C) 2026, Juwan and moonerfa contributors. BSD-3-Clause, see LICENSE.
//
// Frame definitions (the ICRS->FK5 B-matrix of USNO Circular 179 and the
// FK5 J2000 -> Galactic pole and origin) follow astropy.coordinates
// (Copyright (c) 2011-2024, Astropy Developers, BSD-3-Clause); see NOTICE.
// All astronomy is done by the ERFA routines in the parent package.

///|
/// An observatory position: geodetic longitude and latitude (radians, east
/// and north positive) and height above the WGS84 ellipsoid (metres).
#derive(Debug)
pub struct EarthLocation {
  lon : Double
  lat : Double
  height : Double
}

///|
/// An observatory position from degrees and metres.
pub fn EarthLocation::from_geodetic_deg(
  lon_deg : Double,
  lat_deg : Double,
  height_m : Double,
) -> EarthLocation {
  { lon: lon_deg * @erfa.DD2R, lat: lat_deg * @erfa.DD2R, height: height_m, }
}

///|
/// Geocentric cartesian position (metres, ITRS) of the location, WGS84.
pub fn EarthLocation::to_geocentric(
  self : EarthLocation,
) -> (Double, Double, Double) {
  let xyz = FixedArray::make(3, 0.0)
  let _ = @erfa.gd2gc(@erfa.WGS84, self.lon, self.lat, self.height, xyz)
  (xyz[0], xyz[1], xyz[2])
}

///|
/// A direction on the sky as longitude-like and latitude-like angles in
/// radians. The frame is part of the type of the functions that use it.
#derive(Debug)
pub struct Spherical {
  lon : Double
  lat : Double
}

///|
/// A direction from degrees.
pub fn Spherical::from_deg(lon_deg : Double, lat_deg : Double) -> Spherical {
  { lon: lon_deg * @erfa.DD2R, lat: lat_deg * @erfa.DD2R, }
}

///|
/// The direction in degrees (lon in [0, 360), lat in [-90, 90]).
pub fn Spherical::to_deg(self : Spherical) -> (Double, Double) {
  (self.lon * @erfa.DR2D, self.lat * @erfa.DR2D)
}

///|
fn new_r() -> FixedArray[FixedArray[Double]] {
  FixedArray::makei(3, fn(_) { FixedArray::make(3, 0.0) })
}

///|
fn deg(x : Double) -> Double {
  x * @erfa.DD2R
}

///|
/// ICRS -> FK5 (J2000) frame-bias matrix, USNO Circular 179, as astropy.
fn icrs_to_fk5_matrix() -> FixedArray[FixedArray[Double]] {
  let eta0 = -19.9 / 3600000.0
  let xi0 = 9.1 / 3600000.0
  let da0 = -22.9 / 3600000.0
  let r = new_r()
  @erfa.ir(r)
  @erfa.rz(deg(da0), r)
  @erfa.ry(deg(xi0), r)
  @erfa.rx(deg(-eta0), r)
  r
}

///|
/// FK5 (J2000) -> Galactic matrix from the J2000 north galactic pole and
/// origin longitude, as astropy.
fn fk5_to_galactic_matrix() -> FixedArray[FixedArray[Double]] {
  let ngp_ra = 192.8594812065348
  let ngp_dec = 27.12825118085622
  let lon0 = 122.9319185680026
  let r = new_r()
  @erfa.ir(r)
  @erfa.rz(deg(ngp_ra), r)
  @erfa.ry(deg(90.0 - ngp_dec), r)
  @erfa.rz(deg(180.0 - lon0), r)
  r
}

///|
let icrs_fk5 : FixedArray[FixedArray[Double]] = icrs_to_fk5_matrix()

///|
let icrs_gal : FixedArray[FixedArray[Double]] = {
  let r = new_r()
  @erfa.rxr(fk5_to_galactic_matrix(), icrs_fk5, r)
  r
}

///|
fn rotate(
  r : FixedArray[FixedArray[Double]],
  c : Spherical,
  inverse : Bool,
) -> Spherical {
  let v = FixedArray::make(3, 0.0)
  let w = FixedArray::make(3, 0.0)
  @erfa.s2c(c.lon, c.lat, v)
  if inverse {
    @erfa.trxp(r, v, w)
  } else {
    @erfa.rxp(r, v, w)
  }
  let (a, b) = @erfa.c2s(w)
  { lon: @erfa.anp(a), lat: b, }
}

///|
/// ICRS (ra, dec) -> FK5 equinox J2000 (ra, dec), astropy's definition.
pub fn icrs_to_fk5(c : Spherical) -> Spherical {
  rotate(icrs_fk5, c, false)
}

///|
/// FK5 equinox J2000 (ra, dec) -> ICRS (ra, dec).
pub fn fk5_to_icrs(c : Spherical) -> Spherical {
  rotate(icrs_fk5, c, true)
}

///|
/// ICRS (ra, dec) -> Galactic (l, b), astropy's definition (via FK5 J2000).
pub fn icrs_to_galactic(c : Spherical) -> Spherical {
  rotate(icrs_gal, c, false)
}

///|
/// Galactic (l, b) -> ICRS (ra, dec).
pub fn galactic_to_icrs(c : Spherical) -> Spherical {
  rotate(icrs_gal, c, true)
}

///|
/// Observing conditions for horizontal coordinates. `xp`, `yp`: polar motion
/// (radians); pressure in hPa (0 disables refraction, astropy's default),
/// temperature in deg C, relative humidity 0-1, wavelength in micrometres.
#derive(Debug)
pub struct Observing {
  xp : Double
  yp : Double
  pressure : Double
  temperature : Double
  humidity : Double
  wavelength : Double
}

///|
/// No refraction, no polar motion, 1 micrometre: astropy's AltAz defaults.
pub fn Observing::default() -> Observing {
  {
    xp: 0.0,
    yp: 0.0,
    pressure: 0.0,
    temperature: 0.0,
    humidity: 0.0,
    wavelength: 1.0,
  }
}

///|
fn utc_of(t : Time) -> Result[Time, String] {
  t.to(UTC)
}

///|
/// ICRS (ra, dec) of a distant source (no proper motion or parallax) ->
/// observed (az, alt) at `loc` and time `t` (any scale; UT1-UTC from `t.dut1`).
/// Azimuth is from north through east. Uses eraAtco13, which is what
/// astropy's ICRS -> AltAz path amounts to for the same Earth orientation.
pub fn icrs_to_altaz(
  c : Spherical,
  t : Time,
  loc : EarthLocation,
  obs~ : Observing = Observing::default(),
) -> Result[Spherical, String] {
  let u = match utc_of(t) {
    Ok(u) => u
    Err(e) => return Err(e)
  }
  let (j, aob, zob, _, _, _, _) = @erfa.atco13(
    c.lon,
    c.lat,
    0.0,
    0.0,
    0.0,
    0.0,
    u.jd1,
    u.jd2,
    u.dut1,
    loc.lon,
    loc.lat,
    loc.height,
    obs.xp,
    obs.yp,
    obs.pressure,
    obs.temperature,
    obs.humidity,
    obs.wavelength,
  )
  if j < 0 {
    Err("atco13 failed with status \{j}")
  } else {
    Ok({ lon: aob, lat: @erfa.DPI / 2.0 - zob, })
  }
}

///|
/// Observed (az, alt) -> ICRS (ra, dec), the inverse of `icrs_to_altaz`
/// (eraAtoc13).
pub fn altaz_to_icrs(
  h : Spherical,
  t : Time,
  loc : EarthLocation,
  obs~ : Observing = Observing::default(),
) -> Result[Spherical, String] {
  let u = match utc_of(t) {
    Ok(u) => u
    Err(e) => return Err(e)
  }
  let (j, rc, dc) = @erfa.atoc13(
    "A",
    h.lon,
    @erfa.DPI / 2.0 - h.lat,
    u.jd1,
    u.jd2,
    u.dut1,
    loc.lon,
    loc.lat,
    loc.height,
    obs.xp,
    obs.yp,
    obs.pressure,
    obs.temperature,
    obs.humidity,
    obs.wavelength,
  )
  if j < 0 {
    Err("atoc13 failed with status \{j}")
  } else {
    Ok({ lon: rc, lat: dc, })
  }
}
