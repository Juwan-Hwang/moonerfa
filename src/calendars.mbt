///|
/// Gregorian calendar to Julian Date. (eraCal2jd)
///
/// Returns `(status, djm0, djm)`: `djm0` is the MJD zero-point (always
/// 2400000.5) and `djm` the Modified Julian Date for 0 hrs.
/// Status: 0 = OK, -1 = bad year (outputs unset), -2 = bad month (outputs
/// unset), -3 = bad day (outputs computed).
pub fn cal2jd(iy : Int32, im : Int32, id : Int32) -> (Int32, Double, Double) {
  let iymin = -4799
  let mtab = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
  let mut j = 0
  if iy < iymin {
    return (-1, 0.0, 0.0)
  }
  if im < 1 || im > 12 {
    return (-2, 0.0, 0.0)
  }
  let ly = if im == 2 && iy % 4 == 0 && (iy % 100 != 0 || iy % 400 == 0) {
    1
  } else {
    0
  }
  if id < 1 || id > mtab[im - 1] + ly {
    j = -3
  }
  let my = (im - 14) / 12
  let iypmy = (iy + my).to_int64()
  let djm = (1461L * (iypmy + 4800L) / 4L +
  367L * (im - 2 - 12 * my).to_int64() / 12L -
  3L * ((iypmy + 4900L) / 100L) / 4L +
  id.to_int64() -
  2432076L).to_double()
  (j, DJM0, djm)
}

///|
/// Julian Date to Gregorian year, month, day and fraction of a day. (eraJd2cal)
///
/// Returns `(status, iy, im, id, fd)`. Status: 0 = OK, -1 = unacceptable
/// date (outputs zero).
pub fn jd2cal(
  dj1 : Double,
  dj2 : Double,
) -> (Int32, Int32, Int32, Int32, Double) {
  let djmin = -68569.5
  let djmax = 1.0e9
  let dj = dj1 + dj2
  if dj < djmin || dj > djmax {
    return (-1, 0, 0, 0, 0.0)
  }
  let d1 = dnint(dj1)
  let f1 = dj1 - d1
  let mut jd = d1.to_int64()
  let d2 = dnint(dj2)
  let f2 = dj2 - d2
  jd += d2.to_int64()
  // Compute f1+f2+0.5 using compensated summation (Klein 2006).
  let mut s = 0.5
  let mut cs = 0.0
  for x in [f1, f2] {
    let t = s + x
    cs += if s.abs() >= x.abs() { s - t + x } else { x - t + s }
    s = t
    if s >= 1.0 {
      jd += 1L
      s -= 1.0
    }
  }
  let mut f = s + cs
  cs = f - s
  // Deal with negative f.
  if f < 0.0 {
    f = s + 1.0
    cs += 1.0 - f + s
    s = f
    f = s + cs
    cs = f - s
    jd -= 1L
  }
  // Deal with f that is 1.0 or more (when rounded to double).
  if f - 1.0 >= -dbl_epsilon / 4.0 {
    let t = s - 1.0
    cs += s - t - 1.0
    s = t
    f = s + cs
    if -dbl_epsilon / 2.0 < f {
      jd += 1L
      f = if f > 0.0 { f } else { 0.0 }
    }
  }
  // Express day in Gregorian calendar.
  let mut l = jd + 68569L
  let n = 4L * l / 146097L
  l -= (146097L * n + 3L) / 4L
  let i = 4000L * (l + 1L) / 1461001L
  l -= 1461L * i / 4L - 31L
  let k = 80L * l / 2447L
  let id = (l - 2447L * k / 80L).to_int()
  l = k / 11L
  let im = (k + 2L - 12L * l).to_int()
  let iy = (100L * (n - 49L) + i + l).to_int()
  (0, iy, im, id, f)
}

///|
/// Julian Date to Julian Epoch. (eraEpj)
pub fn epj(dj1 : Double, dj2 : Double) -> Double {
  2000.0 + (dj1 - DJ00 + dj2) / DJY
}

///|
/// Julian Date to Besselian Epoch. (eraEpb)
pub fn epb(dj1 : Double, dj2 : Double) -> Double {
  // J2000.0-B1900.0 (2415019.81352) in days
  let d1900 = 36524.68648
  1900.0 + (dj1 - DJ00 + (dj2 + d1900)) / DTY
}
