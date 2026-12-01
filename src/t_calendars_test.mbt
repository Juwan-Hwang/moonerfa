// Translated from t_erfa_c.c (t_cal2jd, t_jd2cal, t_epj, t_epb).

///|
test "cal2jd" {
  let (j, djm0, djm) = cal2jd(2003, 6, 1)
  vvd(djm0, 2400000.5, 0.0, "eraCal2jd", "djm0")
  vvd(djm, 52791.0, 0.0, "eraCal2jd", "djm")
  viv(j, 0, "eraCal2jd", "j")
}

///|
test "jd2cal" {
  let (j, iy, im, id, fd) = jd2cal(2400000.5, 50123.9999)
  viv(iy, 1996, "eraJd2cal", "y")
  viv(im, 2, "eraJd2cal", "m")
  viv(id, 10, "eraJd2cal", "d")
  vvd(fd, 0.9999, 1.0e-7, "eraJd2cal", "fd")
  viv(j, 0, "eraJd2cal", "j")
}

///|
test "epj" {
  vvd(epj(2451545.0, -7392.5), 1979.760438056125941, 1.0e-12, "eraEpj", "")
}

///|
test "epb" {
  vvd(
    epb(2415019.8135, 30103.18648),
    1982.418424159278580,
    1.0e-12,
    "eraEpb",
    "",
  )
}

///|
test "jdcalf" {
  let (j, iydmf) = jdcalf(4, 2400000.5, 50123.9999)
  viv(iydmf[0], 1996, "eraJdcalf", "y")
  viv(iydmf[1], 2, "eraJdcalf", "m")
  viv(iydmf[2], 10, "eraJdcalf", "d")
  viv(iydmf[3], 9999, "eraJdcalf", "f")
  viv(j, 0, "eraJdcalf", "j")
}

///|
test "epb2jd" {
  let (djm0, djm) = epb2jd(1957.3)
  vvd(djm0, 2400000.5, 1.0e-9, "eraEpb2jd", "djm0")
  vvd(djm, 35948.1915101513, 1.0e-9, "eraEpb2jd", "mjd")
}

///|
test "epj2jd" {
  let (djm0, djm) = epj2jd(1996.8)
  vvd(djm0, 2400000.5, 1.0e-9, "eraEpj2jd", "djm0")
  vvd(djm, 50375.7, 1.0e-9, "eraEpj2jd", "mjd")
}

///|
test "d2dtf" {
  let (j, iy, im, id, ihmsf) = d2dtf("UTC", 5, 2400000.5, 49533.99999)
  viv(iy, 1994, "eraD2dtf", "y")
  viv(im, 6, "eraD2dtf", "mo")
  viv(id, 30, "eraD2dtf", "d")
  viv(ihmsf[0], 23, "eraD2dtf", "h")
  viv(ihmsf[1], 59, "eraD2dtf", "m")
  viv(ihmsf[2], 60, "eraD2dtf", "s")
  viv(ihmsf[3], 13599, "eraD2dtf", "f")
  viv(j, 0, "eraD2dtf", "j")
}

///|
test "dtf2d" {
  let (j, u1, u2) = dtf2d("UTC", 1994, 6, 30, 23, 59, 60.13599)
  vvd(u1 + u2, 2449534.49999, 1.0e-6, "eraDtf2d", "u")
  viv(j, 0, "eraDtf2d", "j")
}
