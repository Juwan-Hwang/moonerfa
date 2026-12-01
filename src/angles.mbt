///|
/// Normalize angle into the range 0 <= a < 2pi. (eraAnp)
pub fn anp(a : Double) -> Double {
  let mut w = fmod(a, D2PI)
  if w < 0.0 {
    w += D2PI
  }
  w
}

///|
/// Normalize angle into the range -pi <= a < +pi. (eraAnpm)
pub fn anpm(a : Double) -> Double {
  let mut w = fmod(a, D2PI)
  if w.abs() >= DPI {
    w -= dsign(D2PI, a)
  }
  w
}
