// Time-scale transformations. All dates are two-part Julian Dates; the
// result keeps the larger-magnitude part unchanged, as in ERFA.

///|
/// Shift the smaller part of a two-part date by `delta` days.
/// Uses `>` (not `>=`) to choose the larger part, as the ERFA routines do.
fn shift2(d1 : Double, d2 : Double, delta : Double) -> (Double, Double) {
  if d1.abs() > d2.abs() {
    (d1, d2 + delta)
  } else {
    (d1 + delta, d2)
  }
}

///|
/// TAI to TT. (eraTaitt) Returns `(status, tt1, tt2)`; status always 0.
pub fn taitt(tai1 : Double, tai2 : Double) -> (Int32, Double, Double) {
  let dtat = TTMTAI / DAYSEC
  let (a, b) = shift2(tai1, tai2, dtat)
  (0, a, b)
}

///|
/// TT to TAI. (eraTttai) Returns `(status, tai1, tai2)`; status always 0.
pub fn tttai(tt1 : Double, tt2 : Double) -> (Int32, Double, Double) {
  let dtat = TTMTAI / DAYSEC
  let (a, b) = shift2(tt1, tt2, -dtat)
  (0, a, b)
}

///|
/// TT to TDB, given `dtr` = TDB-TT in seconds (see `dtdb`). (eraTttdb)
pub fn tttdb(
  tt1 : Double,
  tt2 : Double,
  dtr : Double,
) -> (Int32, Double, Double) {
  let (a, b) = shift2(tt1, tt2, dtr / DAYSEC)
  (0, a, b)
}

///|
/// TDB to TT, given `dtr` = TDB-TT in seconds. (eraTdbtt)
pub fn tdbtt(
  tdb1 : Double,
  tdb2 : Double,
  dtr : Double,
) -> (Int32, Double, Double) {
  let (a, b) = shift2(tdb1, tdb2, -(dtr / DAYSEC))
  (0, a, b)
}

///|
/// UT1 to TAI, given `dta` = UT1-TAI in seconds. (eraUt1tai)
pub fn ut1tai(
  ut11 : Double,
  ut12 : Double,
  dta : Double,
) -> (Int32, Double, Double) {
  let (a, b) = shift2(ut11, ut12, -(dta / DAYSEC))
  (0, a, b)
}

///|
/// TAI to UT1, given `dta` = UT1-TAI in seconds. (eraTaiut1)
pub fn taiut1(
  tai1 : Double,
  tai2 : Double,
  dta : Double,
) -> (Int32, Double, Double) {
  let (a, b) = shift2(tai1, tai2, dta / DAYSEC)
  (0, a, b)
}

///|
/// UT1 to TT, given `dt` = TT-UT1 in seconds. (eraUt1tt)
pub fn ut1tt(
  ut11 : Double,
  ut12 : Double,
  dt : Double,
) -> (Int32, Double, Double) {
  let (a, b) = shift2(ut11, ut12, dt / DAYSEC)
  (0, a, b)
}

///|
/// TT to UT1, given `dt` = TT-UT1 in seconds. (eraTtut1)
pub fn ttut1(
  tt1 : Double,
  tt2 : Double,
  dt : Double,
) -> (Int32, Double, Double) {
  let (a, b) = shift2(tt1, tt2, -(dt / DAYSEC))
  (0, a, b)
}

///|
/// TCB to TDB. (eraTcbtdb) Returns `(status, tdb1, tdb2)`; status always 0.
pub fn tcbtdb(tcb1 : Double, tcb2 : Double) -> (Int32, Double, Double) {
  // 1977 Jan 1 00:00:32.184 TT, as two-part JD
  let t77td = DJM0 + DJM77
  let t77tf = TTMTAI / DAYSEC
  // TDB (days) at TAI 1977 Jan 1.0
  let tdb0 = TDB0 / DAYSEC
  if tcb1.abs() > tcb2.abs() {
    let d = tcb1 - t77td
    (0, tcb1, tcb2 + tdb0 - (d + (tcb2 - t77tf)) * ELB)
  } else {
    let d = tcb2 - t77td
    (0, tcb1 + tdb0 - (d + (tcb1 - t77tf)) * ELB, tcb2)
  }
}

///|
/// TDB to TCB. (eraTdbtcb) Returns `(status, tcb1, tcb2)`; status always 0.
pub fn tdbtcb(tdb1 : Double, tdb2 : Double) -> (Int32, Double, Double) {
  let t77td = DJM0 + DJM77
  let t77tf = TTMTAI / DAYSEC
  let tdb0 = TDB0 / DAYSEC
  // TDB to TCB rate
  let elbb = ELB / (1.0 - ELB)
  if tdb1.abs() > tdb2.abs() {
    let d = t77td - tdb1
    let f = tdb2 - tdb0
    (0, tdb1, f - (d - (f - t77tf)) * elbb)
  } else {
    let d = t77td - tdb2
    let f = tdb1 - tdb0
    (0, f - (d - (f - t77tf)) * elbb, tdb2)
  }
}

///|
/// TCG to TT. (eraTcgtt) Returns `(status, tt1, tt2)`; status always 0.
pub fn tcgtt(tcg1 : Double, tcg2 : Double) -> (Int32, Double, Double) {
  // 1977 Jan 1 00:00:32.184 TT, as MJD
  let t77t = DJM77 + TTMTAI / DAYSEC
  if tcg1.abs() > tcg2.abs() {
    (0, tcg1, tcg2 - (tcg1 - DJM0 + (tcg2 - t77t)) * ELG)
  } else {
    (0, tcg1 - (tcg2 - DJM0 + (tcg1 - t77t)) * ELG, tcg2)
  }
}

///|
/// TT to TCG. (eraTttcg) Returns `(status, tcg1, tcg2)`; status always 0.
pub fn tttcg(tt1 : Double, tt2 : Double) -> (Int32, Double, Double) {
  let t77t = DJM77 + TTMTAI / DAYSEC
  // TT to TCG rate
  let elgg = ELG / (1.0 - ELG)
  if tt1.abs() > tt2.abs() {
    (0, tt1, tt2 + (tt1 - DJM0 + (tt2 - t77t)) * elgg)
  } else {
    (0, tt1 + (tt2 - DJM0 + (tt1 - t77t)) * elgg, tt2)
  }
}

///|
/// UTC to TAI. (eraUtctai)
///
/// Returns `(status, tai1, tai2)`. Status: 1 = dubious year, 0 = OK,
/// -1 = unacceptable date. Handles leap seconds and the pre-1972 rubber
/// seconds via `dat`.
pub fn utctai(utc1 : Double, utc2 : Double) -> (Int32, Double, Double) {
  // Put the two parts of the UTC into big-first order.
  let big1 = utc1.abs() >= utc2.abs()
  let (u1, u2) = if big1 { (utc1, utc2) } else { (utc2, utc1) }
  // Get TAI-UTC at 0h today.
  let (j1, iy, im, id, fd0) = jd2cal(u1, u2)
  if j1 != 0 {
    return (j1, 0.0, 0.0)
  }
  let (j2, dat0) = dat(iy, im, id, 0.0)
  if j2 < 0 {
    return (j2, 0.0, 0.0)
  }
  // Get TAI-UTC at 12h today (to detect drift).
  let (j3, dat12) = dat(iy, im, id, 0.5)
  if j3 < 0 {
    return (j3, 0.0, 0.0)
  }
  // Get TAI-UTC at 0h tomorrow (to detect jumps).
  let (j4, iyt, imt, idt, _) = jd2cal(u1 + 1.5, u2 - fd0)
  if j4 != 0 {
    return (j4, 0.0, 0.0)
  }
  let (j, dat24) = dat(iyt, imt, idt, 0.0)
  if j < 0 {
    return (j, 0.0, 0.0)
  }
  // Separate TAI-UTC change into per-day (DLOD) and any jump (DLEAP).
  let dlod = 2.0 * (dat12 - dat0)
  let dleap = dat24 - (dat0 + dlod)
  // Remove any scaling applied to spread leap into preceding day.
  let mut fd = fd0
  fd *= (DAYSEC + dleap) / DAYSEC
  // Scale from (pre-1972) UTC seconds to SI seconds.
  fd *= (DAYSEC + dlod) / DAYSEC
  // Today's calendar date to 2-part JD.
  let (jc, z1, z2) = cal2jd(iy, im, id)
  if jc != 0 {
    return (-1, 0.0, 0.0)
  }
  // Assemble the TAI result, preserving the UTC split and order.
  let mut a2 = z1 - u1
  a2 += z2
  a2 += fd + dat0 / DAYSEC
  if big1 {
    (j, u1, a2)
  } else {
    (j, a2, u1)
  }
}

///|
/// TAI to UTC. (eraTaiutc)
///
/// Returns `(status, utc1, utc2)`. Status: 1 = dubious year, 0 = OK,
/// -1 = unacceptable date.
pub fn taiutc(tai1 : Double, tai2 : Double) -> (Int32, Double, Double) {
  let big1 = tai1.abs() >= tai2.abs()
  let (a1, a2) = if big1 { (tai1, tai2) } else { (tai2, tai1) }
  // Initial guess for UTC.
  let u1 = a1
  let mut u2 = a2
  let mut j = 0
  // Iterate (though in most cases just once is enough).
  for _ in 0..<3 {
    let (jj, g1, g2) = utctai(u1, u2)
    j = jj
    if j < 0 {
      return (j, 0.0, 0.0)
    }
    u2 += a1 - g1
    u2 += a2 - g2
  }
  if big1 {
    (j, u1, u2)
  } else {
    (j, u2, u1)
  }
}

///|
/// UT1 to UTC, given `dut1` = UT1-UTC in seconds (from IERS, supplied by
/// the caller). (eraUt1utc)
///
/// Returns `(status, utc1, utc2)`. Status: 1 = dubious year, 0 = OK,
/// -1 = unacceptable date.
pub fn ut1utc(
  ut11 : Double,
  ut12 : Double,
  dut1 : Double,
) -> (Int32, Double, Double) {
  let mut duts = dut1
  let big1 = ut11.abs() >= ut12.abs()
  let (u1, u2_0) = if big1 { (ut11, ut12) } else { (ut12, ut11) }
  let mut u2 = u2_0
  // See if the UT1 can possibly be in a leap-second day.
  let mut d1 = u1
  let mut dats1 = 0.0
  let mut js = 0
  for i in -1..<=3 {
    let d2 = u2 + i.to_double()
    let (jj, iy, im, id, _) = jd2cal(d1, d2)
    if jj != 0 {
      return (-1, 0.0, 0.0)
    }
    let (j2, dats2) = dat(iy, im, id, 0.0)
    js = j2
    if js < 0 {
      return (-1, 0.0, 0.0)
    }
    if i == -1 {
      dats1 = dats2
    }
    let ddats = dats2 - dats1
    if ddats.abs() >= 0.5 {
      // Yes, leap second nearby: ensure UT1-UTC is "before" value.
      if ddats * duts >= 0.0 {
        duts -= ddats
      }
      // UT1 for the start of the UTC day that ends in a leap.
      let (jc, cd1, cd2) = cal2jd(iy, im, id)
      if jc != 0 {
        return (-1, 0.0, 0.0)
      }
      d1 = cd1
      let us1 = cd1
      let us2 = cd2 - 1.0 + duts / DAYSEC
      // Is the UT1 after this point?
      let mut du = u1 - us1
      du += u2 - us2
      if du > 0.0 {
        // Yes: fraction of the current UTC day that has elapsed.
        let fd = du * DAYSEC / (DAYSEC + ddats)
        // Ramp UT1-UTC to bring about ERFA's JD(UTC) convention.
        duts += ddats * (if fd <= 1.0 { fd } else { 1.0 })
      }
      // Done.
      break
    }
    dats1 = dats2
  }
  // Subtract the (possibly adjusted) UT1-UTC from UT1 to give UTC.
  u2 -= duts / DAYSEC
  if big1 {
    (js, u1, u2)
  } else {
    (js, u2, u1)
  }
}

///|
/// UTC to UT1, given `dut1` = UT1-UTC in seconds (supplied by the caller).
/// (eraUtcut1)
///
/// Returns `(status, ut11, ut12)`. Status: 1 = dubious year, 0 = OK,
/// -1 = unacceptable date.
pub fn utcut1(
  utc1 : Double,
  utc2 : Double,
  dut1 : Double,
) -> (Int32, Double, Double) {
  // Look up TAI-UTC.
  let (jj, iy, im, id, _) = jd2cal(utc1, utc2)
  if jj != 0 {
    return (-1, 0.0, 0.0)
  }
  let (js0, dat_) = dat(iy, im, id, 0.0)
  if js0 < 0 {
    return (-1, 0.0, 0.0)
  }
  let mut js = js0
  // Form UT1-TAI.
  let dta = dut1 - dat_
  // UTC to TAI to UT1.
  let (jw, tai1, tai2) = utctai(utc1, utc2)
  if jw < 0 {
    return (-1, 0.0, 0.0)
  } else if jw > 0 {
    js = jw
  }
  let (jt, ut11, ut12) = taiut1(tai1, tai2, dta)
  if jt != 0 {
    return (-1, 0.0, 0.0)
  }
  (js, ut11, ut12)
}

///|
/// TDB-TT in seconds (Fairhead & Bretagnon 1990 model, about 1 ns
/// accuracy 1950-2050). (eraDtdb)
///
/// `date1+date2` is TDB as a two-part Julian Date (TT is fine), `ut` the
/// UT1 fraction of a day, `elong` the observer's east longitude (radians),
/// `u` the distance from Earth's spin axis (km) and `v` the distance north
/// of the equatorial plane (km).
pub fn dtdb(
  date1 : Double,
  date2 : Double,
  ut : Double,
  elong : Double,
  u : Double,
  v : Double,
) -> Double {
  // Time since J2000.0 in Julian millennia.
  let t = (date1 - DJ00 + date2) / DJM
  // Topocentric terms. Convert UT to local solar time in radians.
  let tsol = fmod(ut, 1.0) * D2PI + elong
  // Fundamental arguments: Simon et al. 1994.
  let w = t / 3600.0
  // Sun Mean Longitude.
  let elsun = fmod(280.46645683 + 1296027711.03429 * w, 360.0) * DD2R
  // Sun Mean Anomaly.
  let emsun = fmod(357.52910918 + 1295965810.481 * w, 360.0) * DD2R
  // Mean Elongation of Moon from Sun.
  let d = fmod(297.85019547 + 16029616012.090 * w, 360.0) * DD2R
  // Mean Longitude of Jupiter.
  let elj = fmod(34.35151874 + 109306899.89453 * w, 360.0) * DD2R
  // Mean Longitude of Saturn.
  let els = fmod(50.07744430 + 44046398.47038 * w, 360.0) * DD2R
  // TOPOCENTRIC TERMS: Moyer 1981 and Murray 1983.
  let wt = 0.00029e-10 * u * sin(tsol + elsun - els) +
    0.00100e-10 * u * sin(tsol - 2.0 * emsun) +
    0.00133e-10 * u * sin(tsol - d) +
    0.00133e-10 * u * sin(tsol + elsun - elj) -
    0.00229e-10 * u * sin(tsol + 2.0 * elsun + emsun) -
    0.02200e-10 * v * cos(elsun + emsun) +
    0.05312e-10 * u * sin(tsol - emsun) -
    0.13677e-10 * u * sin(tsol + 2.0 * elsun) -
    1.31840e-10 * v * cos(elsun) +
    3.17679e-10 * u * sin(tsol)
  // Fairhead et al. model: T**0 .. T**4 groups, summed smallest first.
  let w0 = fairhd_sum(473, 0, t)
  let w1 = fairhd_sum(678, 474, t)
  let w2 = fairhd_sum(763, 679, t)
  let w3 = fairhd_sum(783, 764, t)
  let w4 = fairhd_sum(786, 784, t)
  // Multiply by powers of T and combine.
  let wf = t * (t * (t * (t * w4 + w3) + w2) + w1) + w0
  // Adjustments to use JPL planetary masses instead of IAU.
  let wj = 0.00065e-6 * sin(6069.776754 * t + 4.021194) +
    0.00033e-6 * sin(213.299095 * t + 5.543132) +
    -0.00196e-6 * sin(6208.294251 * t + 5.696701) +
    -0.00173e-6 * sin(74.781599 * t + 2.435900) +
    0.03638e-6 * t * t
  // TDB-TT in seconds.
  wt + wf + wj
}

///|
/// Sum rows `hi` down to `lo` of the Fairhead series at time `t`.
fn fairhd_sum(hi : Int32, lo : Int32, t : Double) -> Double {
  let mut w = 0.0
  for j = hi; j >= lo; j = j - 1 {
    w += fairhd[3 * j] * sin(fairhd[3 * j + 1] * t + fairhd[3 * j + 2])
  }
  w
}
