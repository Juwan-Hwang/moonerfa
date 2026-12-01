// Constants from ERFA erfam.h (ERFA 2.0.1, SOFA 20231011).

///|
/// Pi
pub const DPI : Double = 3.141592653589793238462643

///|
/// 2Pi
pub const D2PI : Double = 6.283185307179586476925287

///|
/// Radians to degrees
pub const DR2D : Double = 57.29577951308232087679815

///|
/// Degrees to radians
pub const DD2R : Double = 1.745329251994329576923691e-2

///|
/// Radians to arcseconds
pub const DR2AS : Double = 206264.8062470963551564734

///|
/// Arcseconds to radians
pub const DAS2R : Double = 4.848136811095359935899141e-6

///|
/// Seconds of time to radians
pub const DS2R : Double = 7.272205216643039903848712e-5

///|
/// Arcseconds in a full circle
pub const TURNAS : Double = 1296000.0

///|
/// Milliarcseconds to radians
pub let dmas2r : Double = DAS2R / 1.0e3

///|
/// Length of tropical year B1900 (days)
pub const DTY : Double = 365.242198781

///|
/// Seconds per day
pub const DAYSEC : Double = 86400.0

///|
/// Days per Julian year
pub const DJY : Double = 365.25

///|
/// Days per Julian century
pub const DJC : Double = 36525.0

///|
/// Days per Julian millennium
pub const DJM : Double = 365250.0

///|
/// Reference epoch (J2000.0), Julian Date
pub const DJ00 : Double = 2451545.0

///|
/// Julian Date of Modified Julian Date zero
pub const DJM0 : Double = 2400000.5

///|
/// Reference epoch (J2000.0), Modified Julian Date
pub const DJM00 : Double = 51544.5

///|
/// 1977 Jan 1.0 as MJD
pub const DJM77 : Double = 43144.0

///|
/// TT minus TAI (s)
pub const TTMTAI : Double = 32.184

///|
/// Astronomical unit (m, IAU 2012)
pub const DAU : Double = 149597870.7e3

///|
/// Speed of light (m/s)
pub const CMPS : Double = 299792458.0

///|
/// Light time for 1 au (s)
pub let ault : Double = DAU / CMPS

///|
/// Speed of light (au per day)
pub let dc : Double = DAYSEC / ault

///|
/// L_G = 1 - d(TT)/d(TCG)
pub const ELG : Double = 6.969290134e-10

///|
/// L_B = 1 - d(TDB)/d(TCB)
pub const ELB : Double = 1.550519768e-8

///|
/// TDB (s) at TAI 1977/1/1.0
pub const TDB0 : Double = -6.55e-5

///|
/// Schwarzschild radius of the Sun (au) = 2 * 1.32712440041e20 / (2.99792458e8)^2 / 1.49597870700e11
pub const SRS : Double = 1.97412574336e-8

///|
/// Reference ellipsoids
pub const WGS84 : Int32 = 1

///|
pub const GRS80 : Int32 = 2

///|
pub const WGS72 : Int32 = 3
