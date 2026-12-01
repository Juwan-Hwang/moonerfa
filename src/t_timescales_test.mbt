// Translated from t_erfa_c.c (t_dat, t_dtdb and the time-scale tests).

///|
test "dat" {
  let (j1, d1) = dat(2003, 6, 1, 0.0)
  vvd(d1, 32.0, 0.0, "eraDat", "d1")
  viv(j1, 0, "eraDat", "j1")
  let (j2, d2) = dat(2008, 1, 17, 0.0)
  vvd(d2, 33.0, 0.0, "eraDat", "d2")
  viv(j2, 0, "eraDat", "j2")
  let (j3, d3) = dat(2017, 9, 1, 0.0)
  vvd(d3, 37.0, 0.0, "eraDat", "d3")
  viv(j3, 0, "eraDat", "j3")
}

///|
test "dtdb" {
  let dtdb = dtdb(2448939.5, 0.123, 0.76543, 5.0123, 5525.242, 3190.0)
  vvd(dtdb, -0.1280368005936998991e-2, 1.0e-15, "eraDtdb", "")
}

///|
test "utctai" {
  let (j, u1, u2) = utctai(2453750.5, 0.892100694)
  vvd(u1, 2453750.5, 1.0e-6, "eraUtctai", "u1")
  vvd(u2, 0.8924826384444444444, 1.0e-12, "eraUtctai", "u2")
  viv(j, 0, "eraUtctai", "j")
}

///|
test "taiutc" {
  let (j, u1, u2) = taiutc(2453750.5, 0.892482639)
  vvd(u1, 2453750.5, 1.0e-6, "eraTaiutc", "u1")
  vvd(u2, 0.8921006945555555556, 1.0e-12, "eraTaiutc", "u2")
  viv(j, 0, "eraTaiutc", "j")
}

///|
test "taitt" {
  let (j, t1, t2) = taitt(2453750.5, 0.892482639)
  vvd(t1, 2453750.5, 1.0e-6, "eraTaitt", "t1")
  vvd(t2, 0.892855139, 1.0e-12, "eraTaitt", "t2")
  viv(j, 0, "eraTaitt", "j")
}

///|
test "tttai" {
  let (j, a1, a2) = tttai(2453750.5, 0.892482639)
  vvd(a1, 2453750.5, 1.0e-6, "eraTttai", "a1")
  vvd(a2, 0.892110139, 1.0e-12, "eraTttai", "a2")
  viv(j, 0, "eraTttai", "j")
}

///|
test "tttdb" {
  let (j, b1, b2) = tttdb(2453750.5, 0.892855139, -0.000201)
  vvd(b1, 2453750.5, 1.0e-6, "eraTttdb", "b1")
  vvd(b2, 0.8928551366736111111, 1.0e-12, "eraTttdb", "b2")
  viv(j, 0, "eraTttdb", "j")
}

///|
test "tdbtt" {
  let (j, t1, t2) = tdbtt(2453750.5, 0.892855137, -0.000201)
  vvd(t1, 2453750.5, 1.0e-6, "eraTdbtt", "t1")
  vvd(t2, 0.8928551393263888889, 1.0e-12, "eraTdbtt", "t2")
  viv(j, 0, "eraTdbtt", "j")
}

///|
test "tcbtdb" {
  let (j, b1, b2) = tcbtdb(2453750.5, 0.893019599)
  vvd(b1, 2453750.5, 1.0e-6, "eraTcbtdb", "b1")
  vvd(b2, 0.8928551362746343397, 1.0e-12, "eraTcbtdb", "b2")
  viv(j, 0, "eraTcbtdb", "j")
}

///|
test "tdbtcb" {
  let (j, b1, b2) = tdbtcb(2453750.5, 0.892855137)
  vvd(b1, 2453750.5, 1.0e-6, "eraTdbtcb", "b1")
  vvd(b2, 0.8930195997253656716, 1.0e-12, "eraTdbtcb", "b2")
  viv(j, 0, "eraTdbtcb", "j")
}

///|
test "tcgtt" {
  let (j, t1, t2) = tcgtt(2453750.5, 0.892862531)
  vvd(t1, 2453750.5, 1.0e-6, "eraTcgtt", "t1")
  vvd(t2, 0.8928551387488816828, 1.0e-12, "eraTcgtt", "t2")
  viv(j, 0, "eraTcgtt", "j")
}

///|
test "tttcg" {
  let (j, g1, g2) = tttcg(2453750.5, 0.892482639)
  vvd(g1, 2453750.5, 1.0e-6, "eraTttcg", "g1")
  vvd(g2, 0.8924900312508587113, 1.0e-12, "eraTttcg", "g2")
  viv(j, 0, "eraTttcg", "j")
}

///|
test "ut1tai" {
  let (j, a1, a2) = ut1tai(2453750.5, 0.892104561, -32.6659)
  vvd(a1, 2453750.5, 1.0e-6, "eraUt1tai", "a1")
  vvd(a2, 0.8924826385462962963, 1.0e-12, "eraUt1tai", "a2")
  viv(j, 0, "eraUt1tai", "j")
}

///|
test "taiut1" {
  let (j, u1, u2) = taiut1(2453750.5, 0.892482639, -32.6659)
  vvd(u1, 2453750.5, 1.0e-6, "eraTaiut1", "u1")
  vvd(u2, 0.8921045614537037037, 1.0e-12, "eraTaiut1", "u2")
  viv(j, 0, "eraTaiut1", "j")
}

///|
test "ut1tt" {
  let (j, t1, t2) = ut1tt(2453750.5, 0.892104561, 64.8499)
  vvd(t1, 2453750.5, 1.0e-6, "eraUt1tt", "t1")
  vvd(t2, 0.8928551385462962963, 1.0e-12, "eraUt1tt", "t2")
  viv(j, 0, "eraUt1tt", "j")
}

///|
test "ttut1" {
  let (j, u1, u2) = ttut1(2453750.5, 0.892855139, 64.8499)
  vvd(u1, 2453750.5, 1.0e-6, "eraTtut1", "u1")
  vvd(u2, 0.8921045614537037037, 1.0e-12, "eraTtut1", "u2")
  viv(j, 0, "eraTtut1", "j")
}

///|
test "ut1utc" {
  let (j, u1, u2) = ut1utc(2453750.5, 0.892104561, 0.3341)
  vvd(u1, 2453750.5, 1.0e-6, "eraUt1utc", "u1")
  vvd(u2, 0.8921006941018518519, 1.0e-12, "eraUt1utc", "u2")
  viv(j, 0, "eraUt1utc", "j")
}

///|
test "utcut1" {
  let (j, u1, u2) = utcut1(2453750.5, 0.892100694, 0.3341)
  vvd(u1, 2453750.5, 1.0e-6, "eraUtcut1", "u1")
  vvd(u2, 0.8921045608981481481, 1.0e-12, "eraUtcut1", "u2")
  viv(j, 0, "eraUtcut1", "j")
}
