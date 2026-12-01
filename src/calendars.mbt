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

///|
/// Julian Date to Gregorian calendar, rounded to `ndp` decimal places of
/// a day. (eraJdcalf)
///
/// Writes year, month, day and the fraction of the day in units of 10^-ndp
/// into `iymdf` (length 4) and returns the status: -1 = date out of range,
/// 0 = OK, 1 = `ndp` not 0-9 (interpreted as 0).
pub fn jdcalf(
  ndp : Int32,
  dj1 : Double,
  dj2 : Double,
  iymdf : FixedArray[Int32],
) -> Int32 {
  // Denominator of fraction (e.g. 100 for 2 decimal places).
  let (j0, denom) = if ndp >= 0 && ndp <= 9 {
    (0, @math.pow(10.0, ndp.to_double()))
  } else {
    (1, 1.0)
  }
  let mut j = j0
  // Copy the date, big then small.
  let (d1_, d2) = if dj1.abs() >= dj2.abs() { (dj1, dj2) } else { (dj2, dj1) }
  // Realign to midnight (without rounding error).
  let d1 = d1_ - 0.5
  // Separate day and fraction (as precisely as possible).
  let mut d = dnint(d1)
  let f1 = d1 - d
  let mut djd = d
  d = dnint(d2)
  let f2 = d2 - d
  djd += d
  d = dnint(f1 + f2)
  let mut f = f1 - d + f2
  if f < 0.0 {
    f += 1.0
    d -= 1.0
  }
  djd += d
  // Round the total fraction to the specified number of places.
  let rf = dnint(f * denom) / denom
  // Re-align to noon.
  djd += 0.5
  // Convert to Gregorian calendar.
  let (js, iy, im, id, fd) = jd2cal(djd, rf)
  iymdf[0] = iy
  iymdf[1] = im
  iymdf[2] = id
  if js == 0 {
    iymdf[3] = dnint(fd * denom).to_int()
  } else {
    j = js
  }
  j
}

///|
/// Besselian Epoch to Julian Date. (eraEpb2jd) Returns `(djm0, djm)`.
pub fn epb2jd(epb : Double) -> (Double, Double) {
  (DJM0, 15019.81352 + (epb - 1900.0) * DTY)
}

///|
/// Julian Epoch to Julian Date. (eraEpj2jd) Returns `(djm0, djm)`.
pub fn epj2jd(epj : Double) -> (Double, Double) {
  (DJM0, DJM00 + (epj - 2000.0) * 365.25)
}

///|
/// Format a two-part Julian Date for output as calendar date and time,
/// handling UTC leap seconds. (eraD2dtf)
///
/// `scale` is the time scale name; only "UTC" gets special leap-second
/// treatment. Returns `(status, iy, im, id)`. Status: 1 = dubious
/// year, 0 = OK, -1 = unacceptable date.
pub fn d2dtf(
  scale : String,
  ndp : Int32,
  d1 : Double,
  d2 : Double,
  ihmsf : FixedArray[Int32],
) -> (Int32, Int32, Int32, Int32) {
  let fail = (-1, 0, 0, 0)
  let a1 = d1
  let b1 = d2
  // Provisional calendar date.
  let (js0, iy0, im0, id0, fd0) = jd2cal(a1, b1)
  if js0 != 0 {
    return fail
  }
  let mut iy1 = iy0
  let mut im1 = im0
  let mut id1 = id0
  let mut fd = fd0
  let mut js = js0
  // Is this a leap second day?
  let mut leap = false
  if scale == "UTC" {
    // TAI-UTC at 0h today.
    let (j1, dat0) = dat(iy1, im1, id1, 0.0)
    if j1 < 0 {
      return fail
    }
    // TAI-UTC at 12h today (to detect drift).
    let (j2, dat12) = dat(iy1, im1, id1, 0.5)
    if j2 < 0 {
      return fail
    }
    // TAI-UTC at 0h tomorrow (to detect jumps).
    let (j3, iy2, im2, id2, _) = jd2cal(a1 + 1.5, b1 - fd)
    if j3 != 0 {
      return fail
    }
    let (j4, dat24) = dat(iy2, im2, id2, 0.0)
    if j4 < 0 {
      return fail
    }
    js = j4
    // Any sudden change in TAI-UTC (seconds).
    let dleap = dat24 - (2.0 * dat12 - dat0)
    // If leap second day, scale the fraction of a day into SI.
    leap = dleap.abs() > 0.5
    if leap {
      fd += fd * dleap / DAYSEC
    }
  }
  // Provisional time of day.
  let ihmsf1 = FixedArray::make(4, 0)
  let _ = d2tf(ndp, fd, ihmsf1)
  // Has the (rounded) time gone past 24h?
  if ihmsf1[0] > 23 {
    // Yes. We probably need tomorrow's calendar date.
    let (j5, iy2, im2, id2, _) = jd2cal(a1 + 1.5, b1 - fd)
    if j5 != 0 {
      return fail
    }
    js = j5
    let tomorrow = fn() {
      iy1 = iy2
      im1 = im2
      id1 = id2
      ihmsf1[0] = 0
      ihmsf1[1] = 0
      ihmsf1[2] = 0
    }
    if !leap {
      // Use 0h tomorrow.
      tomorrow()
    } else {
      // Is there a leap second?
      if ihmsf1[2] > 0 {
        // Use 0h tomorrow.
        tomorrow()
      } else {
        // Use 23 59 60 ... today.
        ihmsf1[0] = 23
        ihmsf1[1] = 59
        ihmsf1[2] = 60
      }
      // If rounding to 10s or coarser always go up to new day.
      if ndp < 0 && ihmsf1[2] == 60 {
        tomorrow()
      }
    }
  }
  for i in 0..<4 {
    ihmsf[i] = ihmsf1[i]
  }
  (js, iy1, im1, id1)
}

///|
/// Encode date and time fields into a two-part Julian Date, allowing for
/// UTC leap seconds. (eraDtf2d)
///
/// Returns `(status, d1, d2)`. Status: 3 = both of next two, 2 = time is
/// after end of day, 1 = dubious year, 0 = OK, -1 = bad year, -2 = bad
/// month, -3 = bad day, -4 = bad hour, -5 = bad minute, -6 = bad second.
pub fn dtf2d(
  scale : String,
  iy : Int32,
  im : Int32,
  id : Int32,
  ihr : Int32,
  imn : Int32,
  sec : Double,
) -> (Int32, Double, Double) {
  // Today's Julian Day Number.
  let (jc, dj0, w) = cal2jd(iy, im, id)
  if jc != 0 {
    return (jc, 0.0, 0.0)
  }
  let dj = dj0 + w
  // Day length and final minute length in seconds (provisional).
  let mut day = DAYSEC
  let mut seclim = 60.0
  let mut js = 0
  // Deal with the UTC leap second case.
  if scale == "UTC" {
    // TAI-UTC at 0h today.
    let (j1, dat0) = dat(iy, im, id, 0.0)
    if j1 < 0 {
      return (j1, 0.0, 0.0)
    }
    // TAI-UTC at 12h today (to detect drift).
    let (j2, dat12) = dat(iy, im, id, 0.5)
    if j2 < 0 {
      return (j2, 0.0, 0.0)
    }
    // TAI-UTC at 0h tomorrow (to detect jumps).
    let (j3, iy2, im2, id2, _) = jd2cal(dj, 1.5)
    if j3 != 0 {
      return (j3, 0.0, 0.0)
    }
    let (j4, dat24) = dat(iy2, im2, id2, 0.0)
    if j4 < 0 {
      return (j4, 0.0, 0.0)
    }
    js = j4
    // Any sudden change in TAI-UTC between today and tomorrow.
    let dleap = dat24 - (2.0 * dat12 - dat0)
    // If leap second day, correct the day and final minute lengths.
    day += dleap
    if ihr == 23 && imn == 59 {
      seclim += dleap
    }
  }
  // Validate the time.
  if ihr >= 0 && ihr <= 23 {
    if imn >= 0 && imn <= 59 {
      if sec >= 0.0 {
        if sec >= seclim {
          js += 2
        }
      } else {
        js = -6
      }
    } else {
      js = -5
    }
  } else {
    js = -4
  }
  if js < 0 {
    return (js, 0.0, 0.0)
  }
  // The time in days.
  let time = (60.0 * (60 * ihr + imn).to_double() + sec) / day
  (js, dj, time)
}
