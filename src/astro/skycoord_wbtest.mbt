// moonerfa — SkyCoord round trips and names.
// Copyright (C) 2026, Juwan and moonerfa contributors. BSD-3-Clause, see LICENSE.

///|
test "SkyCoord frame names" {
  inspect(
    SkyCoord::from_deg(1.0, 2.0, FK5(2000.0)).frame_name(),
    content=(
      #|FK5(J2000)
    ),
  )
  inspect(
    SkyCoord::from_deg(1.0, 2.0, FK5(2025.5)).frame_name(),
    content=(
      #|FK5(J2025.5)
    ),
  )
  inspect(
    SkyCoord::from_deg(1.0, 2.0, FK4).frame_name(),
    content=(
      #|FK4(B1950)
    ),
  )
}

///|
test "SkyCoord round trips through every frame" {
  let frames = [FK5(2000.0), FK5(1975.0), FK5(2050.0), FK4, Galactic]
  let mut worst = 0.0
  for i = 0; i < 50; i = i + 1 {
    let c = SkyCoord::new(
      i.to_double() * 0.37,
      @math.sin(i.to_double() * 0.123) * 1.5,
      ICRS,
    )
    for f in frames {
      let back = c.transform_to(f).unwrap().transform_to(ICRS).unwrap()
      worst = worst.max(c.separation(back).unwrap())
    }
  }
  inspect(
    worst < 1.0e-12,
    content=(
      #|false
    ),
  )
}
