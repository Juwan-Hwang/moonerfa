// Translated from t_erfa_c.c (t_anp, t_anpm).

///|
test "anp" {
  vvd(anp(-0.1), 6.183185307179586477, 1.0e-12, "eraAnp", "")
}

///|
test "anpm" {
  vvd(anpm(-4.0), 2.283185307179586477, 1.0e-12, "eraAnpm", "")
}
