// moonerfa — SkyCoord: a direction tagged with its frame (Astropy-style).
// Copyright (C) 2026, Juwan and moonerfa contributors. BSD-3-Clause, see LICENSE.

///|
/// A celestial reference frame.
/// - `FK5(equinox)`: FK5 at a Julian-epoch equinox (`FK5(2000.0)` is J2000);
///   precession is IAU 2006 (eraBp06), as Astropy's FK5.
/// - `FK4`: FK4 at equinox and epoch B1950.0, E-terms included, through
///   eraFk45z / eraFk54z (zero proper motion in FK5). This is ERFA's own
///   conversion; Astropy's FK4 frame uses a different formulation and the two
///   agree to about 1.5 mas.
/// - `AltAz` carries what an observed frame needs: the time, the observatory
///   and the observing conditions.
pub(all) enum Frame {
  ICRS
  FK5(Double)
  FK4
  Galactic
  AltAz(Time, EarthLocation, Observing)
}

///|
fn Frame::name(self : Frame) -> String {
  match self {
    ICRS => "ICRS"
    FK5(e) => "FK5(J\{e})"
    FK4 => "FK4(B1950)"
    Galactic => "Galactic"
    AltAz(_, _, _) => "AltAz"
  }
}

///|
/// A direction on the sky in a frame, like a scalar `astropy.coordinates.
/// SkyCoord` without distance or velocity. Angles are radians: (ra, dec) for
/// ICRS and FK5, (l, b) for Galactic, (az, alt) for AltAz.
pub struct SkyCoord {
  lon : Double
  lat : Double
  frame : Frame
}

///|
/// A coordinate from angles in radians.
pub fn SkyCoord::new(lon : Double, lat : Double, frame : Frame) -> SkyCoord {
  { lon: @erfa.anp(lon), lat, frame, }
}

///|
/// A coordinate from angles in degrees.
pub fn SkyCoord::from_deg(
  lon_deg : Double,
  lat_deg : Double,
  frame : Frame,
) -> SkyCoord {
  SkyCoord::new(lon_deg * @erfa.DD2R, lat_deg * @erfa.DD2R, frame)
}

///|
/// The angles in degrees (lon in [0, 360)).
pub fn SkyCoord::to_deg(self : SkyCoord) -> (Double, Double) {
  (self.lon * @erfa.DR2D, self.lat * @erfa.DR2D)
}

///|
/// The frame's name ("ICRS", "FK5(J2000)", "Galactic", "AltAz").
pub fn SkyCoord::frame_name(self : SkyCoord) -> String {
  self.frame.name()
}

///|
/// FK5 precession from one Julian-epoch equinox to another (IAU 2006, no
/// frame bias), as Astropy's FK5 self-transform.
fn fk5_precess(c : Spherical, from_epj : Double, to_epj : Double) -> Spherical {
  if from_epj == to_epj {
    return c
  }
  let rb = new_r()
  let rp_from = new_r()
  let rp_to = new_r()
  let rbp = new_r()
  let (a1, a2) = @erfa.epj2jd(from_epj)
  @erfa.bp06(a1, a2, rb, rp_from, rbp)
  let (b1, b2) = @erfa.epj2jd(to_epj)
  @erfa.bp06(b1, b2, rb, rp_to, rbp)
  let p = FixedArray::make(3, 0.0)
  @erfa.s2c(c.lon, c.lat, p)
  @erfa.trxp(rp_from, p, p)
  @erfa.rxp(rp_to, p, p)
  let (lon, lat) = @erfa.c2s(p)
  { lon: @erfa.anp(lon), lat, }
}

///|
fn SkyCoord::to_icrs_dir(self : SkyCoord) -> Result[Spherical, String] {
  let c = Spherical::{ lon: self.lon, lat: self.lat, }
  match self.frame {
    ICRS => Ok(c)
    FK5(e) => Ok(fk5_to_icrs(fk5_precess(c, e, 2000.0)))
    FK4 => {
      let (r, d) = @erfa.fk45z(c.lon, c.lat, 1950.0)
      Ok(fk5_to_icrs({ lon: r, lat: d, }))
    }
    Galactic => Ok(galactic_to_icrs(c))
    AltAz(t, loc, obs) => altaz_to_icrs(c, t, loc, obs~)
  }
}

///|
/// The same direction in another frame, going through ICRS (as Astropy's
/// transform graph does for these frames). Fails only when an observed-frame
/// step fails (e.g. an unacceptable UTC date).
pub fn SkyCoord::transform_to(
  self : SkyCoord,
  frame : Frame,
) -> Result[SkyCoord, String] {
  let c = match self.to_icrs_dir() {
    Ok(c) => c
    Err(e) => return Err(e)
  }
  let out = match frame {
    ICRS => Ok(c)
    FK5(e) => Ok(fk5_precess(icrs_to_fk5(c), 2000.0, e))
    FK4 => {
      let f = icrs_to_fk5(c)
      let (r, d, _, _) = @erfa.fk54z(f.lon, f.lat, 1950.0)
      Ok({ lon: r, lat: d, })
    }
    Galactic => Ok(icrs_to_galactic(c))
    AltAz(t, loc, obs) => icrs_to_altaz(c, t, loc, obs~)
  }
  match out {
    Ok(s) => Ok({ lon: @erfa.anp(s.lon), lat: s.lat, frame, })
    Err(e) => Err(e)
  }
}

///|
/// Angular separation in radians, with `other` first transformed into this
/// coordinate's frame (eraSeps), as Astropy's `separation`.
pub fn SkyCoord::separation(
  self : SkyCoord,
  other : SkyCoord,
) -> Result[Double, String] {
  match other.transform_to(self.frame) {
    Ok(o) => Ok(@erfa.seps(self.lon, self.lat, o.lon, o.lat))
    Err(e) => Err(e)
  }
}

///|
/// Position angle of `other` from this coordinate, east of north, radians
/// in [0, 2pi) (eraPas), as Astropy's `position_angle`.
pub fn SkyCoord::position_angle(
  self : SkyCoord,
  other : SkyCoord,
) -> Result[Double, String] {
  match other.transform_to(self.frame) {
    Ok(o) => Ok(@erfa.anp(@erfa.pas(self.lon, self.lat, o.lon, o.lat)))
    Err(e) => Err(e)
  }
}
