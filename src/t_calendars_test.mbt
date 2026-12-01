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
