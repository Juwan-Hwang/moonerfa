// Translated from t_erfa_c.c (t_a2af, t_a2tf, t_af2a, t_d2tf, t_tf2a, t_tf2d).

///|
test "a2af" {
  let (s, idmsf) = a2af(4, 2.345)
  viv(s.to_int(), '+'.to_int(), "eraA2af", "s")
  viv(idmsf[0], 134, "eraA2af", "0")
  viv(idmsf[1], 21, "eraA2af", "1")
  viv(idmsf[2], 30, "eraA2af", "2")
  viv(idmsf[3], 9706, "eraA2af", "3")
}

///|
test "a2tf" {
  let (s, ihmsf) = a2tf(4, -3.01234)
  viv(s.to_int(), '-'.to_int(), "eraA2tf", "s")
  viv(ihmsf[0], 11, "eraA2tf", "0")
  viv(ihmsf[1], 30, "eraA2tf", "1")
  viv(ihmsf[2], 22, "eraA2tf", "2")
  viv(ihmsf[3], 6484, "eraA2tf", "3")
}

///|
test "af2a" {
  let (j, a) = af2a('-', 45, 13, 27.2)
  vvd(a, -0.7893115794313644842, 1.0e-12, "eraAf2a", "a")
  viv(j, 0, "eraAf2a", "j")
}

///|
test "d2tf" {
  let (s, ihmsf) = d2tf(4, -0.987654321)
  viv(s.to_int(), '-'.to_int(), "eraD2tf", "s")
  viv(ihmsf[0], 23, "eraD2tf", "0")
  viv(ihmsf[1], 42, "eraD2tf", "1")
  viv(ihmsf[2], 13, "eraD2tf", "2")
  viv(ihmsf[3], 3333, "eraD2tf", "3")
}

///|
test "tf2a" {
  let (j, a) = tf2a('+', 4, 58, 20.2)
  vvd(a, 1.301739278189537429, 1.0e-12, "eraTf2a", "a")
  viv(j, 0, "eraTf2a", "j")
}

///|
test "tf2d" {
  let (j, d) = tf2d(' ', 23, 55, 10.9)
  vvd(d, 0.9966539351851851852, 1.0e-12, "eraTf2d", "d")
  viv(j, 0, "eraTf2d", "j")
}
