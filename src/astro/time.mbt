// moonerfa — Astropy-style time API on top of the ERFA port.
// Copyright (C) 2026, Juwan and moonerfa contributors. BSD-3-Clause, see LICENSE.
//
// The conversion chains, the two-part normalisation (day_frac/two_sum) and the
// TDB-TT approximation follow astropy.time (Copyright (c) 2011-2024,
// Astropy Developers, BSD-3-Clause); see NOTICE. All astronomy is done by the
// ERFA routines in the parent package.

///|
/// A time scale, as in `astropy.time`.
#derive(Eq, Debug)
pub(all) enum Scale {
  TAI
  TT
  UTC
  UT1
  TDB
  TCG
  TCB
}

///|
fn Scale::erfa_name(self : Scale) -> String {
  match self {
    TAI => "TAI"
    TT => "TT"
    UTC => "UTC"
    UT1 => "UT1"
    TDB => "TDB"
    TCG => "TCG"
    TCB => "TCB"
  }
}

///|
fn Scale::key(self : Scale) -> String {
  self.erfa_name().to_lower()
}

///|
fn Scale::of_key(s : String) -> Scale {
  match s {
    "tai" => TAI
    "tt" => TT
    "utc" => UTC
    "ut1" => UT1
    "tdb" => TDB
    "tcg" => TCG
    _ => TCB
  }
}

///|
/// An instant as a two-part Julian Date in a given scale, like
/// `astropy.time.Time`. `jd1` holds an integer number of days and `jd2` the
/// fraction in [-0.5, 0.5], as astropy normalises them.
///
/// `dut1` is UT1-UTC in seconds, used only for conversions to and from UT1
/// (astropy reads it from IERS tables; here the caller supplies it, default 0).
#derive(Debug)
pub struct Time {
  jd1 : Double
  jd2 : Double
  scale : Scale
  dut1 : Double
}

///|
/// Exact sum of two doubles as (sum, error) (Shewchuk), as astropy's two_sum.
fn two_sum(a : Double, b : Double) -> (Double, Double) {
  let x = a + b
  let mut eb = x - a
  let mut ea = x - eb
  eb = b - eb
  ea = a - ea
  (x, ea + eb)
}

///|
/// Round half to even, as numpy's round.
fn round_even(x : Double) -> Double {
  let r = @math.round(x)
  if (r - x).abs() == 0.5 {
    2.0 * @math.round(x / 2.0)
  } else {
    r
  }
}

///|
fn sign(x : Double) -> Double {
  if x > 0.0 {
    1.0
  } else if x < 0.0 {
    -1.0
  } else {
    0.0
  }
}

///|
/// Normalise a two-part JD to (integer day, fraction), as astropy's day_frac.
fn day_frac(val1 : Double, val2 : Double) -> (Double, Double) {
  let (sum12, err12) = two_sum(val1, val2)
  let mut day = round_even(sum12)
  let (frac, check) = two_sum(sum12 - day, err12)
  let excess = if frac * sign(check) != 0.5 {
    round_even(frac)
  } else {
    round_even(frac + 2.0 * check)
  }
  day = day + excess
  let mut f = sum12 - day
  f = f + err12
  (day, f)
}

///|
/// A time from a two-part Julian Date (`jd1 + jd2`, split however you like).
pub fn Time::from_jd(
  jd1 : Double,
  jd2 : Double,
  scale : Scale,
  dut1~ : Double = 0.0,
) -> Time {
  let (a, b) = day_frac(jd1, jd2)
  { jd1: a, jd2: b, scale, dut1, }
}

///|
/// A time from a Modified Julian Date.
pub fn Time::from_mjd(
  mjd : Double,
  scale : Scale,
  dut1~ : Double = 0.0,
) -> Time {
  Time::from_jd(@erfa.DJM0, mjd, scale, dut1~)
}

///|
/// A time from calendar fields (seconds may be 60.x inside a UTC leap second).
pub fn Time::from_calendar(
  year : Int32,
  month : Int32,
  day : Int32,
  hour : Int32,
  minute : Int32,
  second : Double,
  scale : Scale,
  dut1~ : Double = 0.0,
) -> Result[Time, String] {
  let (j, d1, d2) = @erfa.dtf2d(
    scale.erfa_name(),
    year,
    month,
    day,
    hour,
    minute,
    second,
  )
  if j < 0 {
    Err("dtf2d failed with status \{j}")
  } else {
    Ok(Time::from_jd(d1, d2, scale, dut1~))
  }
}

///|
fn parse_int(s : StringView) -> Int32? {
  if s.length() == 0 {
    return None
  }
  let mut n = 0
  for c in s {
    if c < '0' || c > '9' {
      return None
    }
    n = n * 10 + (c.to_int() - '0'.to_int())
  }
  Some(n)
}

///|
/// A time from an ISO 8601 string: `YYYY-MM-DD`, optionally followed by
/// ` ` or `T` and `hh:mm` or `hh:mm:ss[.fff…]` (astropy's iso/isot formats).
pub fn Time::from_iso(
  s : String,
  scale : Scale,
  dut1~ : Double = 0.0,
) -> Result[Time, String] {
  let bad = Err("not an ISO time: \{s}")
  let (date, clock) = match s.find(" ") {
    Some(i) => (s.clamped_view(end=i), s.clamped_view(start=i + 1))
    None =>
      match s.find("T") {
        Some(i) => (s.clamped_view(end=i), s.clamped_view(start=i + 1))
        None => (s.clamped_view(), "".clamped_view())
      }
  }
  let d = date.split("-").to_array()
  if d.length() != 3 {
    return bad
  }
  let (y, m, dd) = match (parse_int(d[0]), parse_int(d[1]), parse_int(d[2])) {
    (Some(y), Some(m), Some(dd)) => (y, m, dd)
    _ => return bad
  }
  let mut hr = 0
  let mut mn = 0
  let mut sec = 0.0
  if clock.length() > 0 {
    let c = clock.split(":").to_array()
    if c.length() < 2 || c.length() > 3 {
      return bad
    }
    match (parse_int(c[0]), parse_int(c[1])) {
      (Some(h), Some(mi)) => {
        hr = h
        mn = mi
      }
      _ => return bad
    }
    if c.length() == 3 {
      sec = @string.parse_double(c[2]) catch { _ => return bad }
    }
  }
  Time::from_calendar(y, m, dd, hr, mn, sec, scale, dut1~)
}

///|
/// The Julian Date as a single double (loses precision; prefer `jd1`/`jd2`).
pub fn Time::jd(self : Time) -> Double {
  self.jd1 + self.jd2
}

///|
/// The two-part Julian Date.
pub fn Time::jd_pair(self : Time) -> (Double, Double) {
  (self.jd1, self.jd2)
}

///|
/// The Modified Julian Date as a single double.
pub fn Time::mjd(self : Time) -> Double {
  self.jd1 - @erfa.DJM0 + self.jd2
}

///|
/// TDB-TT in seconds at a TT or TDB instant, geocentric, as astropy computes
/// it for a Time without a location.
fn delta_tdb_tt(jd1 : Double, jd2 : Double) -> Double {
  let (_, a1, a2) = @erfa.tttai(jd1, jd2)
  let (_, u1, u2) = @erfa.taiutc(a1, a2)
  let (_, ut) = day_frac(u1 - 0.5, u2)
  @erfa.dtdb(jd1, jd2, ut, 0.0, 0.0, 0.0)
}

///|
/// The intermediate scales between two scales (astropy's MULTI_HOPS).
fn hops(a : String, b : String) -> Array[String] {
  match (a, b) {
    ("tai", "tcb") => ["tt", "tdb"]
    ("tai", "tcg") => ["tt"]
    ("tai", "ut1") => ["utc"]
    ("tai", "tdb") => ["tt"]
    ("tcb", "tcg") => ["tdb", "tt"]
    ("tcb", "tt") => ["tdb"]
    ("tcb", "ut1") => ["tdb", "tt", "tai", "utc"]
    ("tcb", "utc") => ["tdb", "tt", "tai"]
    ("tcg", "tdb") => ["tt"]
    ("tcg", "ut1") => ["tt", "tai", "utc"]
    ("tcg", "utc") => ["tt", "tai"]
    ("tdb", "ut1") => ["tt", "tai", "utc"]
    ("tdb", "utc") => ["tt", "tai"]
    ("tt", "ut1") => ["tai", "utc"]
    ("tt", "utc") => ["tai"]
    _ => []
  }
}

///|
/// One ERFA scale step.
fn step(
  s1 : String,
  s2 : String,
  jd1 : Double,
  jd2 : Double,
  dut1 : Double,
) -> (Int32, Double, Double) {
  match (s1, s2) {
    ("tai", "tt") => @erfa.taitt(jd1, jd2)
    ("tt", "tai") => @erfa.tttai(jd1, jd2)
    ("tai", "utc") => @erfa.taiutc(jd1, jd2)
    ("utc", "tai") => @erfa.utctai(jd1, jd2)
    ("utc", "ut1") => @erfa.utcut1(jd1, jd2, dut1)
    ("ut1", "utc") => @erfa.ut1utc(jd1, jd2, dut1)
    ("tt", "tcg") => @erfa.tttcg(jd1, jd2)
    ("tcg", "tt") => @erfa.tcgtt(jd1, jd2)
    ("tdb", "tcb") => @erfa.tdbtcb(jd1, jd2)
    ("tcb", "tdb") => @erfa.tcbtdb(jd1, jd2)
    ("tt", "tdb") => @erfa.tttdb(jd1, jd2, delta_tdb_tt(jd1, jd2))
    ("tdb", "tt") => @erfa.tdbtt(jd1, jd2, delta_tdb_tt(jd1, jd2))
    _ => abort("no direct step \{s1} -> \{s2}")
  }
}

///|
/// The same instant in another scale. Fails only when an ERFA step reports an
/// error (e.g. an unacceptable date for UTC); warnings are ignored, as
/// astropy turns them into Python warnings.
pub fn Time::to(self : Time, scale : Scale) -> Result[Time, String] {
  if scale == self.scale {
    return Ok(self)
  }
  let a = self.scale.key()
  let b = scale.key()
  let chain = if a < b {
    [a, ..hops(a, b), b]
  } else {
    let c = [b, ..hops(b, a), a]
    c.rev_in_place()
    c
  }
  let mut jd1 = self.jd1
  let mut jd2 = self.jd2
  for i = 0; i + 1 < chain.length(); i = i + 1 {
    let (j, x1, x2) = step(chain[i], chain[i + 1], jd1, jd2, self.dut1)
    if j < 0 {
      return Err("\{chain[i]} -> \{chain[i + 1]} failed with status \{j}")
    }
    jd1 = x1
    jd2 = x2
  }
  let (d1, d2) = day_frac(jd1, jd2)
  Ok({ jd1: d1, jd2: d2, scale: Scale::of_key(b), dut1: self.dut1, })
}

///|
fn pad(n : Int32, w : Int32) -> String {
  let s = n.abs().to_string()
  let z = if s.length() < w { "0".repeat(w - s.length()) } else { "" }
  (if n < 0 { "-" } else { "" }) + z + s
}

///|
/// Calendar fields rounded to `precision` decimal places of seconds:
/// (year, month, day, hour, minute, second, fraction-as-integer).
pub fn Time::to_calendar(
  self : Time,
  precision~ : Int32 = 3,
) -> Result[(Int32, Int32, Int32, Int32, Int32, Int32, Int32), String] {
  let ihmsf = FixedArray::make(4, 0)
  let (j, y, m, d) = @erfa.d2dtf(
    self.scale.erfa_name(),
    precision,
    self.jd1,
    self.jd2,
    ihmsf,
  )
  if j < 0 {
    Err("d2dtf failed with status \{j}")
  } else {
    Ok((y, m, d, ihmsf[0], ihmsf[1], ihmsf[2], ihmsf[3]))
  }
}

///|
/// ISO string `YYYY-MM-DD hh:mm:ss.fff` (astropy's `iso`); `sep` may be "T"
/// for astropy's `isot`.
pub fn Time::iso(
  self : Time,
  precision~ : Int32 = 3,
  sep~ : String = " ",
) -> Result[String, String] {
  let (y, m, d, h, mi, s, f) = match self.to_calendar(precision~) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let frac = if precision > 0 { "." + pad(f, precision) } else { "" }
  Ok(
    "\{pad(y, 4)}-\{pad(m, 2)}-\{pad(d, 2)}\{sep}\{pad(h, 2)}:\{pad(mi, 2)}:\{pad(s, 2)}\{frac}",
  )
}

///|
/// Prints the scale as ERFA and astropy name it in upper case ("TDB").
pub impl Show for Scale with fn output(self, logger) {
  logger.write_string(self.erfa_name())
}
