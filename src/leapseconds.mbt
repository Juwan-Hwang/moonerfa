///|
/// One entry of the leap-second table: from the start of `month` of
/// `iyear`, TAI-UTC = `delat` seconds. (eraLEAPSECOND)
#derive(Eq, Debug)
pub(all) struct LeapSecond {
  iyear : Int32
  month : Int32
  delat : Double
}

///|
/// Built-in table of TAI-UTC changes, copied from ERFA 2.0.1 dat.c.
let builtin_leap_seconds : Array[LeapSecond] = [
  { iyear: 1960, month: 1, delat: 1.4178180, },
  { iyear: 1961, month: 1, delat: 1.4228180, },
  { iyear: 1961, month: 8, delat: 1.3728180, },
  { iyear: 1962, month: 1, delat: 1.8458580, },
  { iyear: 1963, month: 11, delat: 1.9458580, },
  { iyear: 1964, month: 1, delat: 3.2401300, },
  { iyear: 1964, month: 4, delat: 3.3401300, },
  { iyear: 1964, month: 9, delat: 3.4401300, },
  { iyear: 1965, month: 1, delat: 3.5401300, },
  { iyear: 1965, month: 3, delat: 3.6401300, },
  { iyear: 1965, month: 7, delat: 3.7401300, },
  { iyear: 1965, month: 9, delat: 3.8401300, },
  { iyear: 1966, month: 1, delat: 4.3131700, },
  { iyear: 1968, month: 2, delat: 4.2131700, },
  { iyear: 1972, month: 1, delat: 10.0, },
  { iyear: 1972, month: 7, delat: 11.0, },
  { iyear: 1973, month: 1, delat: 12.0, },
  { iyear: 1974, month: 1, delat: 13.0, },
  { iyear: 1975, month: 1, delat: 14.0, },
  { iyear: 1976, month: 1, delat: 15.0, },
  { iyear: 1977, month: 1, delat: 16.0, },
  { iyear: 1978, month: 1, delat: 17.0, },
  { iyear: 1979, month: 1, delat: 18.0, },
  { iyear: 1980, month: 1, delat: 19.0, },
  { iyear: 1981, month: 7, delat: 20.0, },
  { iyear: 1982, month: 7, delat: 21.0, },
  { iyear: 1983, month: 7, delat: 22.0, },
  { iyear: 1985, month: 7, delat: 23.0, },
  { iyear: 1988, month: 1, delat: 24.0, },
  { iyear: 1990, month: 1, delat: 25.0, },
  { iyear: 1991, month: 1, delat: 26.0, },
  { iyear: 1992, month: 7, delat: 27.0, },
  { iyear: 1993, month: 7, delat: 28.0, },
  { iyear: 1994, month: 7, delat: 29.0, },
  { iyear: 1996, month: 1, delat: 30.0, },
  { iyear: 1997, month: 7, delat: 31.0, },
  { iyear: 1999, month: 1, delat: 32.0, },
  { iyear: 2006, month: 1, delat: 33.0, },
  { iyear: 2009, month: 1, delat: 34.0, },
  { iyear: 2012, month: 7, delat: 35.0, },
  { iyear: 2015, month: 7, delat: 36.0, },
  { iyear: 2017, month: 1, delat: 37.0, },
]

///|
/// The table in use; `None` means the built-in one.
let leap_seconds_override : Ref[Array[LeapSecond]?] = { val: None, }

///|
fn current_leap_seconds() -> Array[LeapSecond] {
  match leap_seconds_override.val {
    Some(t) => t
    None => builtin_leap_seconds
  }
}

///|
/// Get a copy of the leap-second table in use. (eraGetLeapSeconds)
pub fn get_leap_seconds() -> Array[LeapSecond] {
  current_leap_seconds().copy()
}

///|
/// Replace the leap-second table used by `dat` and everything built on it,
/// e.g. to append a newly announced leap second. Entries must be in
/// chronological order. An empty array restores the built-in table.
/// (eraSetLeapSeconds)
pub fn set_leap_seconds(table : Array[LeapSecond]) -> Unit {
  leap_seconds_override.val = if table.is_empty() {
    None
  } else {
    Some(table.copy())
  }
}

///|
/// Release year of the built-in table; `dat` warns for dates after IYV+5.
let iyv : Int32 = 2023

///|
/// Drift rates for the pre-1972 entries (reference MJD, rate in s/day).
let drift : Array[(Double, Double)] = [
  (37300.0, 0.0012960),
  (37300.0, 0.0012960),
  (37300.0, 0.0012960),
  (37665.0, 0.0011232),
  (37665.0, 0.0011232),
  (38761.0, 0.0012960),
  (38761.0, 0.0012960),
  (38761.0, 0.0012960),
  (38761.0, 0.0012960),
  (38761.0, 0.0012960),
  (38761.0, 0.0012960),
  (38761.0, 0.0012960),
  (39126.0, 0.0025920),
  (39126.0, 0.0025920),
]

///|
/// TAI-UTC for a given UTC date. (eraDat)
///
/// Returns `(status, deltat)`. Status: 1 = dubious year (before 1960 or well
/// after the table's release), 0 = OK, -1 = bad year, -2 = bad month,
/// -3 = bad day, -4 = bad fraction, -5 = internal error.
pub fn dat(iy : Int32, im : Int32, id : Int32, fd : Double) -> (Int32, Double) {
  let changes = current_leap_seconds()
  if fd < 0.0 || fd > 1.0 {
    return (-4, 0.0)
  }
  let (j0, _, djm) = cal2jd(iy, im, id)
  if j0 < 0 {
    return (j0, 0.0)
  }
  let mut j = j0
  if iy < changes[0].iyear {
    return (1, 0.0)
  }
  if iy > iyv + 5 {
    j = 1
  }
  let m = 12 * iy + im
  let mut i = changes.length() - 1
  while i >= 0 {
    if m >= 12 * changes[i].iyear + changes[i].month {
      break
    }
    i -= 1
  }
  if i < 0 {
    return (-5, 0.0)
  }
  let mut da = changes[i].delat
  if i < drift.length() {
    let (d0, rate) = drift[i]
    da += (djm + fd - d0) * rate
  }
  (j, da)
}
