// Helpers mirroring the macros in ERFA erfam.h.

///|
/// DBL_EPSILON from <float.h>
let dbl_epsilon : Double = 2.220446049250313080847263336181640625e-16

///|
/// ERFA_DINT: truncate to whole number.
fn dint(a : Double) -> Double {
  if a < 0.0 {
    a.ceil()
  } else {
    a.floor()
  }
}

///|
/// ERFA_DNINT: round to nearest whole number, halves away from zero.
fn dnint(a : Double) -> Double {
  if a.abs() < 0.5 {
    0.0
  } else if a < 0.0 {
    (a - 0.5).ceil()
  } else {
    (a + 0.5).floor()
  }
}

///|
/// ERFA_DSIGN: magnitude of a with sign of b.
fn dsign(a : Double, b : Double) -> Double {
  if b < 0.0 {
    -a.abs()
  } else {
    a.abs()
  }
}

///|
/// C fmod: result has the sign of the dividend.
fn fmod(a : Double, b : Double) -> Double {
  a % b
}

///|
fn sin(x : Double) -> Double {
  @math.sin(x)
}

///|
fn cos(x : Double) -> Double {
  @math.cos(x)
}

///|
fn atan2(y : Double, x : Double) -> Double {
  @math.atan2(y, x)
}

///|
fn sqrt(x : Double) -> Double {
  x.sqrt()
}
