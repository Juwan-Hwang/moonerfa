// Validators mirroring vvd / viv in ERFA's t_erfa_c.c.

///|
/// Validate a double result: |val - valok| <= |dval|.
fn vvd(
  val : Double,
  valok : Double,
  dval : Double,
  func : String,
  name : String,
) -> Unit raise {
  let a = val - valok
  if a != 0.0 && a.abs() > dval.abs() {
    fail("\{func} failed: \{name} want \{valok} got \{val}")
  }
}

///|
/// Validate an integer result.
fn viv(
  ival : Int32,
  ivalok : Int32,
  func : String,
  name : String,
) -> Unit raise {
  if ival != ivalok {
    fail("\{func} failed: \{name} want \{ivalok} got \{ival}")
  }
}
