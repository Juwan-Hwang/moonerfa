// Vector and matrix library (ERFA "VectorMatrix" group).
//
// Shapes follow ERFA: a p-vector is `FixedArray[Double]` of length 3, a
// pv-vector is 2x3 (`FixedArray[FixedArray[Double]]`, position then
// velocity) and an r-matrix is 3x3. Outputs are written into caller-supplied
// arrays exactly as in C, and an output may be the same array as an input.

///|
/// Allocate a zero p-vector (length 3).
pub fn new_p() -> FixedArray[Double] {
  FixedArray::make(3, 0.0)
}

///|
/// Allocate a zero pv-vector (2x3).
pub fn new_pv() -> FixedArray[FixedArray[Double]] {
  FixedArray::makei(2, fn(_) { FixedArray::make(3, 0.0) })
}

///|
/// Allocate a zero r-matrix (3x3).
pub fn new_r() -> FixedArray[FixedArray[Double]] {
  FixedArray::makei(3, fn(_) { FixedArray::make(3, 0.0) })
}

// ---- Initialization ----

///|
/// Zero a p-vector. (eraZp)
pub fn zp(p : FixedArray[Double]) -> Unit {
  p[0] = 0.0
  p[1] = 0.0
  p[2] = 0.0
}

///|
/// Zero a pv-vector. (eraZpv)
pub fn zpv(pv : FixedArray[FixedArray[Double]]) -> Unit {
  zp(pv[0])
  zp(pv[1])
}

///|
/// Initialize an r-matrix to the null matrix. (eraZr)
pub fn zr(r : FixedArray[FixedArray[Double]]) -> Unit {
  for i in 0..<3 {
    for j in 0..<3 {
      r[i][j] = 0.0
    }
  }
}

///|
/// Initialize an r-matrix to the identity matrix. (eraIr)
pub fn ir(r : FixedArray[FixedArray[Double]]) -> Unit {
  for i in 0..<3 {
    for j in 0..<3 {
      r[i][j] = if i == j { 1.0 } else { 0.0 }
    }
  }
}

// ---- Copy and extend ----

///|
/// Copy a p-vector. (eraCp)
pub fn cp(p : FixedArray[Double], c : FixedArray[Double]) -> Unit {
  c[0] = p[0]
  c[1] = p[1]
  c[2] = p[2]
}

///|
/// Copy a pv-vector. (eraCpv)
pub fn cpv(
  pv : FixedArray[FixedArray[Double]],
  c : FixedArray[FixedArray[Double]],
) -> Unit {
  cp(pv[0], c[0])
  cp(pv[1], c[1])
}

///|
/// Copy an r-matrix. (eraCr)
pub fn cr(
  r : FixedArray[FixedArray[Double]],
  c : FixedArray[FixedArray[Double]],
) -> Unit {
  cp(r[0], c[0])
  cp(r[1], c[1])
  cp(r[2], c[2])
}

///|
/// Extend a p-vector to a pv-vector by appending a zero velocity. (eraP2pv)
pub fn p2pv(
  p : FixedArray[Double],
  pv : FixedArray[FixedArray[Double]],
) -> Unit {
  cp(p, pv[0])
  zp(pv[1])
}

///|
/// Discard velocity component of a pv-vector. (eraPv2p)
pub fn pv2p(
  pv : FixedArray[FixedArray[Double]],
  p : FixedArray[Double],
) -> Unit {
  cp(pv[0], p)
}

// ---- Build rotations ----

///|
/// Rotate an r-matrix about the x-axis (in place). (eraRx)
pub fn rx(phi : Double, r : FixedArray[FixedArray[Double]]) -> Unit {
  let s = sin(phi)
  let c = cos(phi)
  let a10 = c * r[1][0] + s * r[2][0]
  let a11 = c * r[1][1] + s * r[2][1]
  let a12 = c * r[1][2] + s * r[2][2]
  let a20 = -s * r[1][0] + c * r[2][0]
  let a21 = -s * r[1][1] + c * r[2][1]
  let a22 = -s * r[1][2] + c * r[2][2]
  r[1][0] = a10
  r[1][1] = a11
  r[1][2] = a12
  r[2][0] = a20
  r[2][1] = a21
  r[2][2] = a22
}

///|
/// Rotate an r-matrix about the y-axis (in place). (eraRy)
pub fn ry(theta : Double, r : FixedArray[FixedArray[Double]]) -> Unit {
  let s = sin(theta)
  let c = cos(theta)
  let a00 = c * r[0][0] - s * r[2][0]
  let a01 = c * r[0][1] - s * r[2][1]
  let a02 = c * r[0][2] - s * r[2][2]
  let a20 = s * r[0][0] + c * r[2][0]
  let a21 = s * r[0][1] + c * r[2][1]
  let a22 = s * r[0][2] + c * r[2][2]
  r[0][0] = a00
  r[0][1] = a01
  r[0][2] = a02
  r[2][0] = a20
  r[2][1] = a21
  r[2][2] = a22
}

///|
/// Rotate an r-matrix about the z-axis (in place). (eraRz)
pub fn rz(psi : Double, r : FixedArray[FixedArray[Double]]) -> Unit {
  let s = sin(psi)
  let c = cos(psi)
  let a00 = c * r[0][0] + s * r[1][0]
  let a01 = c * r[0][1] + s * r[1][1]
  let a02 = c * r[0][2] + s * r[1][2]
  let a10 = -s * r[0][0] + c * r[1][0]
  let a11 = -s * r[0][1] + c * r[1][1]
  let a12 = -s * r[0][2] + c * r[1][2]
  r[0][0] = a00
  r[0][1] = a01
  r[0][2] = a02
  r[1][0] = a10
  r[1][1] = a11
  r[1][2] = a12
}

// ---- Spherical/Cartesian conversions ----

///|
/// Convert spherical coordinates to Cartesian (unit vector). (eraS2c)
pub fn s2c(theta : Double, phi : Double, c : FixedArray[Double]) -> Unit {
  let cp_ = cos(phi)
  c[0] = cos(theta) * cp_
  c[1] = sin(theta) * cp_
  c[2] = sin(phi)
}

///|
/// P-vector to spherical coordinates. (eraC2s) Returns `(theta, phi)`.
pub fn c2s(p : FixedArray[Double]) -> (Double, Double) {
  let x = p[0]
  let y = p[1]
  let z = p[2]
  let d2 = x * x + y * y
  let theta = if d2 == 0.0 { 0.0 } else { atan2(y, x) }
  let phi = if z == 0.0 { 0.0 } else { atan2(z, sqrt(d2)) }
  (theta, phi)
}

///|
/// Convert spherical polar coordinates to p-vector. (eraS2p)
pub fn s2p(
  theta : Double,
  phi : Double,
  r : Double,
  p : FixedArray[Double],
) -> Unit {
  let u = new_p()
  s2c(theta, phi, u)
  sxp(r, u, p)
}

///|
/// P-vector to spherical polar coordinates. (eraP2s)
/// Returns `(theta, phi, r)`.
pub fn p2s(p : FixedArray[Double]) -> (Double, Double, Double) {
  let (theta, phi) = c2s(p)
  (theta, phi, pm(p))
}

///|
/// Convert position/velocity from spherical to Cartesian. (eraS2pv)
pub fn s2pv(
  theta : Double,
  phi : Double,
  r : Double,
  td : Double,
  pd : Double,
  rd : Double,
  pv : FixedArray[FixedArray[Double]],
) -> Unit {
  let st = sin(theta)
  let ct = cos(theta)
  let sp = sin(phi)
  let cp_ = cos(phi)
  let rcp = r * cp_
  let x = rcp * ct
  let y = rcp * st
  let rpd = r * pd
  let w = rpd * sp - cp_ * rd
  pv[0][0] = x
  pv[0][1] = y
  pv[0][2] = r * sp
  pv[1][0] = -y * td - w * ct
  pv[1][1] = x * td - w * st
  pv[1][2] = rpd * cp_ + sp * rd
}

///|
/// Convert position/velocity from Cartesian to spherical. (eraPv2s)
/// Returns `(theta, phi, r, td, pd, rd)`.
pub fn pv2s(
  pv : FixedArray[FixedArray[Double]],
) -> (Double, Double, Double, Double, Double, Double) {
  // Components of position/velocity vector.
  let mut x = pv[0][0]
  let mut y = pv[0][1]
  let mut z = pv[0][2]
  let xd = pv[1][0]
  let yd = pv[1][1]
  let zd = pv[1][2]
  // Component of r in XY plane squared.
  let mut rxy2 = x * x + y * y
  // Modulus squared.
  let mut r2 = rxy2 + z * z
  // Modulus.
  let rtrue = sqrt(r2)
  // If null vector, move the origin along the direction of movement.
  let mut rw = rtrue
  if rtrue == 0.0 {
    x = xd
    y = yd
    z = zd
    rxy2 = x * x + y * y
    r2 = rxy2 + z * z
    rw = sqrt(r2)
  }
  // Position and velocity in spherical coordinates.
  let rxy = sqrt(rxy2)
  let xyp = x * xd + y * yd
  let (theta, phi, td, pd) = if rxy2 != 0.0 {
    (
      atan2(y, x),
      atan2(z, rxy),
      (x * yd - y * xd) / rxy2,
      (zd * rxy2 - z * xyp) / (r2 * rxy),
    )
  } else {
    (0.0, if z != 0.0 { atan2(z, rxy) } else { 0.0 }, 0.0, 0.0)
  }
  let rd = if rw != 0.0 { (xyp + z * zd) / rw } else { 0.0 }
  (theta, phi, rtrue, td, pd, rd)
}

// ---- Operations on vectors ----

///|
/// P-vector inner (=scalar=dot) product. (eraPdp)
pub fn pdp(a : FixedArray[Double], b : FixedArray[Double]) -> Double {
  a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
}

///|
/// Modulus of p-vector. (eraPm)
pub fn pm(p : FixedArray[Double]) -> Double {
  sqrt(p[0] * p[0] + p[1] * p[1] + p[2] * p[2])
}

///|
/// P-vector subtraction. (eraPmp)
pub fn pmp(
  a : FixedArray[Double],
  b : FixedArray[Double],
  amb : FixedArray[Double],
) -> Unit {
  amb[0] = a[0] - b[0]
  amb[1] = a[1] - b[1]
  amb[2] = a[2] - b[2]
}

///|
/// P-vector addition. (eraPpp)
pub fn ppp(
  a : FixedArray[Double],
  b : FixedArray[Double],
  apb : FixedArray[Double],
) -> Unit {
  apb[0] = a[0] + b[0]
  apb[1] = a[1] + b[1]
  apb[2] = a[2] + b[2]
}

///|
/// P-vector plus scaled p-vector: a + s*b. (eraPpsp)
pub fn ppsp(
  a : FixedArray[Double],
  s : Double,
  b : FixedArray[Double],
  apsb : FixedArray[Double],
) -> Unit {
  let sb = new_p()
  sxp(s, b, sb)
  ppp(a, sb, apsb)
}

///|
/// Multiply a p-vector by a scalar. (eraSxp)
pub fn sxp(s : Double, p : FixedArray[Double], sp : FixedArray[Double]) -> Unit {
  sp[0] = s * p[0]
  sp[1] = s * p[1]
  sp[2] = s * p[2]
}

///|
/// P-vector outer (=vector=cross) product. (eraPxp)
pub fn pxp(
  a : FixedArray[Double],
  b : FixedArray[Double],
  axb : FixedArray[Double],
) -> Unit {
  let xa = a[0]
  let ya = a[1]
  let za = a[2]
  let xb = b[0]
  let yb = b[1]
  let zb = b[2]
  axb[0] = ya * zb - za * yb
  axb[1] = za * xb - xa * zb
  axb[2] = xa * yb - ya * xb
}

///|
/// Convert a p-vector into modulus and unit vector. (eraPn)
/// Writes the unit vector into `u` and returns the modulus.
pub fn pn(p : FixedArray[Double], u : FixedArray[Double]) -> Double {
  // Obtain the modulus and test for zero.
  let w = pm(p)
  if w == 0.0 {
    // Null vector.
    zp(u)
  } else {
    // Unit vector.
    sxp(1.0 / w, p, u)
  }
  w
}

///|
/// Inner (=scalar=dot) product of two pv-vectors. (eraPvdpv)
pub fn pvdpv(
  a : FixedArray[FixedArray[Double]],
  b : FixedArray[FixedArray[Double]],
  adb : FixedArray[Double],
) -> Unit {
  // a . b = constant part of result.
  adb[0] = pdp(a[0], b[0])
  // a . bdot
  let adbd = pdp(a[0], b[1])
  // adot . b
  let addb = pdp(a[1], b[0])
  // Velocity part of result.
  adb[1] = adbd + addb
}

///|
/// Modulus of pv-vector. (eraPvm) Returns `(r, s)`.
pub fn pvm(pv : FixedArray[FixedArray[Double]]) -> (Double, Double) {
  (pm(pv[0]), pm(pv[1]))
}

///|
/// Subtract one pv-vector from another. (eraPvmpv)
pub fn pvmpv(
  a : FixedArray[FixedArray[Double]],
  b : FixedArray[FixedArray[Double]],
  amb : FixedArray[FixedArray[Double]],
) -> Unit {
  pmp(a[0], b[0], amb[0])
  pmp(a[1], b[1], amb[1])
}

///|
/// Add one pv-vector to another. (eraPvppv)
pub fn pvppv(
  a : FixedArray[FixedArray[Double]],
  b : FixedArray[FixedArray[Double]],
  apb : FixedArray[FixedArray[Double]],
) -> Unit {
  ppp(a[0], b[0], apb[0])
  ppp(a[1], b[1], apb[1])
}

///|
/// Update a pv-vector by `dt` (no relativity). (eraPvu)
pub fn pvu(
  dt : Double,
  pv : FixedArray[FixedArray[Double]],
  upv : FixedArray[FixedArray[Double]],
) -> Unit {
  ppsp(pv[0], dt, pv[1], upv[0])
  cp(pv[1], upv[1])
}

///|
/// Update a pv-vector, discarding the velocity. (eraPvup)
pub fn pvup(
  dt : Double,
  pv : FixedArray[FixedArray[Double]],
  p : FixedArray[Double],
) -> Unit {
  p[0] = pv[0][0] + dt * pv[1][0]
  p[1] = pv[0][1] + dt * pv[1][1]
  p[2] = pv[0][2] + dt * pv[1][2]
}

///|
/// Outer (=vector=cross) product of two pv-vectors. (eraPvxpv)
pub fn pvxpv(
  a : FixedArray[FixedArray[Double]],
  b : FixedArray[FixedArray[Double]],
  axb : FixedArray[FixedArray[Double]],
) -> Unit {
  // Make copies of the inputs.
  let wa = new_pv()
  let wb = new_pv()
  cpv(a, wa)
  cpv(b, wb)
  // a x b = position part of result.
  pxp(wa[0], wb[0], axb[0])
  // a x bdot + adot x b = velocity part of result.
  let axbd = new_p()
  let adxb = new_p()
  pxp(wa[0], wb[1], axbd)
  pxp(wa[1], wb[0], adxb)
  ppp(axbd, adxb, axb[1])
}

///|
/// Multiply a pv-vector by two scalars. (eraS2xpv)
pub fn s2xpv(
  s1 : Double,
  s2 : Double,
  pv : FixedArray[FixedArray[Double]],
  spv : FixedArray[FixedArray[Double]],
) -> Unit {
  sxp(s1, pv[0], spv[0])
  sxp(s2, pv[1], spv[1])
}

///|
/// Multiply a pv-vector by a scalar. (eraSxpv)
pub fn sxpv(
  s : Double,
  pv : FixedArray[FixedArray[Double]],
  spv : FixedArray[FixedArray[Double]],
) -> Unit {
  s2xpv(s, s, pv, spv)
}

///|
/// Angular separation between two p-vectors. (eraSepp)
pub fn sepp(a : FixedArray[Double], b : FixedArray[Double]) -> Double {
  // Sine of angle between the vectors, multiplied by the two moduli.
  let axb = new_p()
  pxp(a, b, axb)
  let ss = pm(axb)
  // Cosine of the angle, multiplied by the two moduli.
  let cs = pdp(a, b)
  // The angle.
  if ss != 0.0 || cs != 0.0 {
    atan2(ss, cs)
  } else {
    0.0
  }
}

///|
/// Angular separation between two sets of spherical coordinates. (eraSeps)
pub fn seps(al : Double, ap : Double, bl : Double, bp : Double) -> Double {
  let ac = new_p()
  let bc = new_p()
  s2c(al, ap, ac)
  s2c(bl, bp, bc)
  sepp(ac, bc)
}

// ---- Operations on matrices ----

///|
/// Multiply two r-matrices. (eraRxr)
pub fn rxr(
  a : FixedArray[FixedArray[Double]],
  b : FixedArray[FixedArray[Double]],
  atb : FixedArray[FixedArray[Double]],
) -> Unit {
  let wm = new_r()
  for i in 0..<3 {
    for j in 0..<3 {
      let mut w = 0.0
      for k in 0..<3 {
        w += a[i][k] * b[k][j]
      }
      wm[i][j] = w
    }
  }
  cr(wm, atb)
}

///|
/// Transpose an r-matrix. (eraTr)
pub fn tr(
  r : FixedArray[FixedArray[Double]],
  rt : FixedArray[FixedArray[Double]],
) -> Unit {
  let wm = new_r()
  for i in 0..<3 {
    for j in 0..<3 {
      wm[i][j] = r[j][i]
    }
  }
  cr(wm, rt)
}

///|
/// Multiply a p-vector by an r-matrix. (eraRxp)
pub fn rxp(
  r : FixedArray[FixedArray[Double]],
  p : FixedArray[Double],
  rp : FixedArray[Double],
) -> Unit {
  let wrp = new_p()
  for j in 0..<3 {
    let mut w = 0.0
    for i in 0..<3 {
      w += r[j][i] * p[i]
    }
    wrp[j] = w
  }
  cp(wrp, rp)
}

///|
/// Multiply a pv-vector by an r-matrix. (eraRxpv)
pub fn rxpv(
  r : FixedArray[FixedArray[Double]],
  pv : FixedArray[FixedArray[Double]],
  rpv : FixedArray[FixedArray[Double]],
) -> Unit {
  rxp(r, pv[0], rpv[0])
  rxp(r, pv[1], rpv[1])
}

///|
/// Multiply a p-vector by the transpose of an r-matrix. (eraTrxp)
pub fn trxp(
  r : FixedArray[FixedArray[Double]],
  p : FixedArray[Double],
  trp : FixedArray[Double],
) -> Unit {
  let tr_ = new_r()
  tr(r, tr_)
  rxp(tr_, p, trp)
}

///|
/// Multiply a pv-vector by the transpose of an r-matrix. (eraTrxpv)
pub fn trxpv(
  r : FixedArray[FixedArray[Double]],
  pv : FixedArray[FixedArray[Double]],
  trpv : FixedArray[FixedArray[Double]],
) -> Unit {
  let tr_ = new_r()
  tr(r, tr_)
  rxpv(tr_, pv, trpv)
}

// ---- Rotation vectors ----

///|
/// Express an r-matrix as an r-vector. (eraRm2v)
pub fn rm2v(r : FixedArray[FixedArray[Double]], w : FixedArray[Double]) -> Unit {
  let x = r[1][2] - r[2][1]
  let y = r[2][0] - r[0][2]
  let z = r[0][1] - r[1][0]
  let s2 = sqrt(x * x + y * y + z * z)
  if s2 > 0.0 {
    let c2 = r[0][0] + r[1][1] + r[2][2] - 1.0
    let phi = atan2(s2, c2)
    let f = phi / s2
    w[0] = x * f
    w[1] = y * f
    w[2] = z * f
  } else {
    w[0] = 0.0
    w[1] = 0.0
    w[2] = 0.0
  }
}

///|
/// Form the r-matrix corresponding to a given r-vector. (eraRv2m)
pub fn rv2m(w : FixedArray[Double], r : FixedArray[FixedArray[Double]]) -> Unit {
  // Euler angle (magnitude of rotation vector) and functions.
  let mut x = w[0]
  let mut y = w[1]
  let mut z = w[2]
  let phi = sqrt(x * x + y * y + z * z)
  let s = sin(phi)
  let c = cos(phi)
  let f = 1.0 - c
  // Euler axis (direction of rotation vector), perhaps null.
  if phi > 0.0 {
    x /= phi
    y /= phi
    z /= phi
  }
  // Form the rotation matrix.
  r[0][0] = x * x * f + c
  r[0][1] = x * y * f + z * s
  r[0][2] = x * z * f - y * s
  r[1][0] = y * x * f - z * s
  r[1][1] = y * y * f + c
  r[1][2] = y * z * f + x * s
  r[2][0] = z * x * f + y * s
  r[2][1] = z * y * f - x * s
  r[2][2] = z * z * f + c
}
