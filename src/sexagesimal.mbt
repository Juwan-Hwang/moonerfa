///|
/// Decompose days to hours, minutes, seconds, fraction. (eraD2tf)
///
/// `ndp` is the resolution (number of decimal places of seconds; negative
/// values round to 10s, 1m, 10m, 1h...). Writes hours, minutes, seconds and
/// fraction into `ihmsf` (length 4) and returns the sign, `'+'` or `'-'`.
pub fn d2tf(ndp : Int32, days : Double, ihmsf : FixedArray[Int32]) -> Char {
  let sign = if days >= 0.0 { '+' } else { '-' }
  let mut a = DAYSEC * days.abs()
  // Pre-round if resolution coarser than 1s (then pretend ndp=1).
  if ndp < 0 {
    let mut nrs = 1
    for n in 1..<=-ndp {
      nrs *= if n == 2 || n == 4 { 6 } else { 10 }
    }
    let rs = nrs.to_double()
    let w = a / rs
    a = rs * dnint(w)
  }
  // Express the unit of each field in resolution units.
  let mut nrs = 1
  for _ in 1..<=ndp {
    nrs *= 10
  }
  let rs = nrs.to_double()
  let rm = rs * 60.0
  let rh = rm * 60.0
  // Round the interval and express in resolution units.
  a = dnint(rs * a)
  // Break into fields.
  let ah = dint(a / rh)
  a -= ah * rh
  let am = dint(a / rm)
  a -= am * rm
  let as_ = dint(a / rs)
  let af = a - as_ * rs
  ihmsf[0] = ah.to_int()
  ihmsf[1] = am.to_int()
  ihmsf[2] = as_.to_int()
  ihmsf[3] = af.to_int()
  sign
}

///|
/// Decompose radians into degrees, arcminutes, arcseconds, fraction. (eraA2af)
pub fn a2af(ndp : Int32, angle : Double, idmsf : FixedArray[Int32]) -> Char {
  // Hours to degrees * radians to turns
  let f = 15.0 / D2PI
  d2tf(ndp, angle * f, idmsf)
}

///|
/// Decompose radians into hours, minutes, seconds, fraction. (eraA2tf)
pub fn a2tf(ndp : Int32, angle : Double, ihmsf : FixedArray[Int32]) -> Char {
  d2tf(ndp, angle / D2PI, ihmsf)
}

///|
fn sexagesimal(s : Char, i1 : Int32, i2 : Int32, x : Double) -> Double {
  (if s == '-' { -1.0 } else { 1.0 }) *
  (60.0 * (60.0 * i1.abs().to_double() + i2.abs().to_double()) + x.abs())
}

///|
/// Convert degrees, arcminutes, arcseconds to radians. (eraAf2a)
///
/// Returns `(status, rad)`. Status: 0 = OK, 1 = ideg outside 0-359,
/// 2 = iamin outside 0-59, 3 = asec outside 0-59.999... (result still computed).
pub fn af2a(
  s : Char,
  ideg : Int32,
  iamin : Int32,
  asec : Double,
) -> (Int32, Double) {
  let rad = sexagesimal(s, ideg, iamin, asec) * DAS2R
  if ideg < 0 || ideg > 359 {
    return (1, rad)
  }
  if iamin < 0 || iamin > 59 {
    return (2, rad)
  }
  if asec < 0.0 || asec >= 60.0 {
    return (3, rad)
  }
  (0, rad)
}

///|
/// Convert hours, minutes, seconds to radians. (eraTf2a)
///
/// Returns `(status, rad)`. Status: 0 = OK, 1 = ihour outside 0-23,
/// 2 = imin outside 0-59, 3 = sec outside 0-59.999... (result still computed).
pub fn tf2a(
  s : Char,
  ihour : Int32,
  imin : Int32,
  sec : Double,
) -> (Int32, Double) {
  let rad = sexagesimal(s, ihour, imin, sec) * DS2R
  if ihour < 0 || ihour > 23 {
    return (1, rad)
  }
  if imin < 0 || imin > 59 {
    return (2, rad)
  }
  if sec < 0.0 || sec >= 60.0 {
    return (3, rad)
  }
  (0, rad)
}

///|
/// Convert hours, minutes, seconds to days. (eraTf2d)
///
/// Returns `(status, days)` with the same status codes as `tf2a`.
pub fn tf2d(
  s : Char,
  ihour : Int32,
  imin : Int32,
  sec : Double,
) -> (Int32, Double) {
  let days = sexagesimal(s, ihour, imin, sec) / DAYSEC
  if ihour < 0 || ihour > 23 {
    return (1, days)
  }
  if imin < 0 || imin > 59 {
    return (2, days)
  }
  if sec < 0.0 || sec >= 60.0 {
    return (3, days)
  }
  (0, days)
}
