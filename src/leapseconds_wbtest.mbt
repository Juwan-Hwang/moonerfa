// moonerfa's own tests for the runtime leap-second table (not in t_erfa_c).

///|
test "leap seconds: builtin table" {
  let t = get_leap_seconds()
  inspect(t.length(), content="42")
  inspect(t[t.length() - 1].delat, content="37")
}

///|
test "leap seconds: append a hypothetical one and restore" {
  let t = get_leap_seconds()
  t.push({ iyear: 2030, month: 1, delat: 38.0, })
  set_leap_seconds(t)
  let (_, before) = dat(2029, 12, 31, 0.0)
  let (_, after) = dat(2030, 1, 1, 0.0)
  inspect(before, content="37")
  inspect(after, content="38")
  // UTC 2029-12-31 23:59:60 is now a valid time.
  let (j, _, _) = dtf2d("UTC", 2029, 12, 31, 23, 59, 60.5)
  inspect(j, content="1")
  set_leap_seconds([])
  let (_, restored) = dat(2030, 1, 1, 0.0)
  inspect(restored, content="37")
}
