// moonerfa — SkyCoord: a direction tagged with its frame (Astropy-style).
// Copyright (C) 2026, Juwan and moonerfa contributors. BSD-3-Clause, see LICENSE.

///|
/// A celestial reference frame. `AltAz` carries what an observed frame needs:
/// the time, the observatory and the observing conditions.
pub(all) enum Frame {
  ICRS
  FK5J2000
  Galactic
  AltAz(Time, EarthLocation, Observing)
}

///|
fn Frame::name(self : Frame) -> String {
  match self {
    ICRS => "ICRS"
    FK5J2000 => "FK5(J2000)"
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
fn SkyCoord::to_icrs_dir(self : SkyCoord) -> Result[Spherical, String] {
  let c = Spherical::{ lon: self.lon, lat: self.lat, }
  match self.frame {
    ICRS => Ok(c)
    FK5J2000 => Ok(fk5_to_icrs(c))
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
    FK5J2000 => Ok(icrs_to_fk5(c))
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
