import XCTest
@testable import SunSector

/// Expected precision tolerances for solar position algorithm validation.
/// Values derived from NREL Solar Position Algorithm (SPA) validation:
/// https://midcdmz.nrel.gov/solpos/spa.html
/// Reference: sun-sector/tests/sun-sector.ts lines 5-21
///
/// Tolerances match the original TypeScript implementation's accuracy targets:
/// ±0.5° for solar angles, ±0.2° for critical angles (declination, sidereal time),
/// and ±1-2 minutes for solar event times (rise, noon, set).
struct ExpectedPrecision {
    // Time conversions (fractional days)
    static let julianDate: Double = 1e-4
    static let ephemerisDay: Double = 1e-4

    // Angular calculations (degrees)
    static let meanAnomaly: Double = 1e-2        // ±0.01°
    static let equationOfTime: Double = 1e-3     // ±0.001 days
    static let eclipticLongitude: Double = 0.5   // ±0.5°
    static let solarTransit: Double = 1e-5       // ±0.00001 days (intermediate)
    static let declination: Double = 0.2         // ±0.2° (critical for rise/set)
    static let rightAscension: Double = 0.5      // ±0.5°
    static let siderealTime: Double = 0.2        // ±0.2° (critical for hour angle)
    static let hourAngle: Double = 0.5           // ±0.5°
    static let azimuth: Double = 0.5             // ±0.5° (final position)
    static let elevation: Double = 0.5           // ±0.5° (final position)

    // Solar event times (seconds)
    static let noon: TimeInterval = 60.0         // ±1 minute (solar transit)
    static let rise: TimeInterval = 90.0         // ±1.5 minutes
    static let set: TimeInterval = 90.0          // ±1.5 minutes
}

/// Tests for View calculations including solar position (azimuth, elevation) and solar events (rise, noon, set).
///
/// Test data sources:
/// - All test fixtures are defined in TestFixtures.swift
/// - Expected values validated against NREL Solar Position Algorithm (SPA)
/// - Reference: https://midcdmz.nrel.gov/solpos/spa.html
///
/// Test strategy:
/// - Three geographic locations (low/mid/high latitude, Western/Eastern hemispheres)
/// - Four distinct seasons and years (1976, 2003, 2022) to test various epochs
/// - Each location tests all intermediate calculations (Julian date, anomaly, declination, etc.)
///   and final results (azimuth, elevation, rise/noon/set times)
/// - Optional calculations (right ascension) tested only where expected values exist
///
/// Intermediate calculations are checked to ensure algorithm correctness at each step.
/// Final results (position and times) are checked with relaxed tolerances matching NREL accuracy.
final class ViewTests: XCTestCase {

    // MARK: - Hemphill, TX Tests

    /// Tests intermediate and final calculations for Hemphill, TX (low latitude, winter).
    /// All angular values in degrees, times as Unix timestamps.

    /// Tests Julian date calculation: fractional day count from epoch (JD 2000.0).
    func testHemphillJulianDate() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.julianDate, loc.internal.julianDate,
                       accuracy: ExpectedPrecision.julianDate,
                       "Julian date for \(loc.name)")
    }

    func testHemphillEphemerisDay() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.ephemerisDay, loc.internal.ephemerisDay,
                       accuracy: ExpectedPrecision.ephemerisDay,
                       "Ephemeris day for \(loc.name)")
    }

    func testHemphillMeanAnomaly() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.meanAnomaly.value, loc.internal.meanAnomaly,
                       accuracy: ExpectedPrecision.meanAnomaly,
                       "Mean anomaly for \(loc.name)")
    }

    func testHemphillEquationOfTime() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.equationOfTime, loc.internal.equationOfTime,
                       accuracy: ExpectedPrecision.equationOfTime,
                       "Equation of time for \(loc.name)")
    }

    func testHemphillEclipticLongitude() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.eclipticLongitude.value, loc.internal.eclipticLongitude,
                       accuracy: ExpectedPrecision.eclipticLongitude,
                       "Ecliptic longitude for \(loc.name)")
    }

    func testHemphillDeclination() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.declination.value, loc.internal.declination,
                       accuracy: ExpectedPrecision.declination,
                       "Declination for \(loc.name)")
    }

    func testHemphillSiderealTime() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.siderealTime.value, loc.internal.siderealTime,
                       accuracy: ExpectedPrecision.siderealTime,
                       "Sidereal time for \(loc.name)")
    }

    func testHemphillHourAngle() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.hourAngle.value, loc.internal.hourAngle,
                       accuracy: ExpectedPrecision.hourAngle,
                       "Hour angle for \(loc.name)")
    }

    func testHemphillAzimuth() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.azimuth.value, loc.internal.azimuth,
                       accuracy: ExpectedPrecision.azimuth,
                       "Azimuth for \(loc.name)")
    }

    func testHemphillElevation() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.elevation.value, loc.internal.elevation,
                       accuracy: ExpectedPrecision.elevation,
                       "Elevation for \(loc.name)")
    }

    func testHemphillRise() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.rise.timeIntervalSince1970, loc.times.rise.timeIntervalSince1970,
                       accuracy: ExpectedPrecision.rise,
                       "Rise time for \(loc.name)")
    }

    func testHemphillNoon() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.noon.timeIntervalSince1970, loc.times.noon.timeIntervalSince1970,
                       accuracy: ExpectedPrecision.noon,
                       "Noon time for \(loc.name)")
    }

    func testHemphillSet() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.set.timeIntervalSince1970, loc.times.set.timeIntervalSince1970,
                       accuracy: ExpectedPrecision.set,
                       "Set time for \(loc.name)")
    }

    // MARK: - Philadelphia, PA Tests

    /// Tests intermediate and final calculations for Philadelphia, PA (mid-latitude, summer).
    /// Validates correctness with a historical date (1976) far from epoch.

    func testPhiladelphiaJulianDate() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.julianDate, loc.internal.julianDate,
                       accuracy: ExpectedPrecision.julianDate,
                       "Julian date for \(loc.name)")
    }

    func testPhiladelphiaEphemerisDay() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.ephemerisDay, loc.internal.ephemerisDay,
                       accuracy: ExpectedPrecision.ephemerisDay,
                       "Ephemeris day for \(loc.name)")
    }

    func testPhiladelphiaMeanAnomaly() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.meanAnomaly.value, loc.internal.meanAnomaly,
                       accuracy: ExpectedPrecision.meanAnomaly,
                       "Mean anomaly for \(loc.name)")
    }

    func testPhiladelphiaEquationOfTime() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.equationOfTime, loc.internal.equationOfTime,
                       accuracy: ExpectedPrecision.equationOfTime,
                       "Equation of time for \(loc.name)")
    }

    func testPhiladelphiaEclipticLongitude() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.eclipticLongitude.value, loc.internal.eclipticLongitude,
                       accuracy: ExpectedPrecision.eclipticLongitude,
                       "Ecliptic longitude for \(loc.name)")
    }

    func testPhiladelphiaDeclination() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.declination.value, loc.internal.declination,
                       accuracy: ExpectedPrecision.declination,
                       "Declination for \(loc.name)")
    }

    func testPhiladelphiaRightAscension() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        if let expected = loc.internal.rightAscension {
            XCTAssertEqual(view.rightAscension.value, expected,
                           accuracy: ExpectedPrecision.rightAscension,
                           "Right ascension for \(loc.name)")
        }
    }

    func testPhiladelphiaSiderealTime() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.siderealTime.value, loc.internal.siderealTime,
                       accuracy: ExpectedPrecision.siderealTime,
                       "Sidereal time for \(loc.name)")
    }

    func testPhiladelphiaHourAngle() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.hourAngle.value, loc.internal.hourAngle,
                       accuracy: ExpectedPrecision.hourAngle,
                       "Hour angle for \(loc.name)")
    }

    func testPhiladelphiaAzimuth() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.azimuth.value, loc.internal.azimuth,
                       accuracy: ExpectedPrecision.azimuth,
                       "Azimuth for \(loc.name)")
    }

    func testPhiladelphiaElevation() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.elevation.value, loc.internal.elevation,
                       accuracy: ExpectedPrecision.elevation,
                       "Elevation for \(loc.name)")
    }

    func testPhiladelphiaRise() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.rise.timeIntervalSince1970, loc.times.rise.timeIntervalSince1970,
                       accuracy: ExpectedPrecision.rise,
                       "Rise time for \(loc.name)")
    }

    func testPhiladelphiaNoon() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.noon.timeIntervalSince1970, loc.times.noon.timeIntervalSince1970,
                       accuracy: ExpectedPrecision.noon,
                       "Noon time for \(loc.name)")
    }

    func testPhiladelphiaSet() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.set.timeIntervalSince1970, loc.times.set.timeIntervalSince1970,
                       accuracy: ExpectedPrecision.set,
                       "Set time for \(loc.name)")
    }

    // MARK: - Kyiv, Ukraine Tests

    /// Tests intermediate and final calculations for Kyiv, Ukraine (high latitude, late summer).
    /// Validates correctness with Eastern Hemisphere (positive longitude) and modern date (2022).
    /// Tests both positive and negative equation of time values.

    func testKyivJulianDate() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.julianDate, loc.internal.julianDate,
                       accuracy: ExpectedPrecision.julianDate,
                       "Julian date for \(loc.name)")
    }

    func testKyivEphemerisDay() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.ephemerisDay, loc.internal.ephemerisDay,
                       accuracy: ExpectedPrecision.ephemerisDay,
                       "Ephemeris day for \(loc.name)")
    }

    func testKyivMeanAnomaly() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.meanAnomaly.value, loc.internal.meanAnomaly,
                       accuracy: ExpectedPrecision.meanAnomaly,
                       "Mean anomaly for \(loc.name)")
    }

    func testKyivEquationOfTime() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.equationOfTime, loc.internal.equationOfTime,
                       accuracy: ExpectedPrecision.equationOfTime,
                       "Equation of time for \(loc.name)")
    }

    func testKyivEclipticLongitude() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.eclipticLongitude.value, loc.internal.eclipticLongitude,
                       accuracy: ExpectedPrecision.eclipticLongitude,
                       "Ecliptic longitude for \(loc.name)")
    }

    func testKyivDeclination() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.declination.value, loc.internal.declination,
                       accuracy: ExpectedPrecision.declination,
                       "Declination for \(loc.name)")
    }

    func testKyivRightAscension() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        if let expected = loc.internal.rightAscension {
            XCTAssertEqual(view.rightAscension.value, expected,
                           accuracy: ExpectedPrecision.rightAscension,
                           "Right ascension for \(loc.name)")
        }
    }

    func testKyivSiderealTime() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.siderealTime.value, loc.internal.siderealTime,
                       accuracy: ExpectedPrecision.siderealTime,
                       "Sidereal time for \(loc.name)")
    }

    func testKyivHourAngle() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.hourAngle.value, loc.internal.hourAngle,
                       accuracy: ExpectedPrecision.hourAngle,
                       "Hour angle for \(loc.name)")
    }

    func testKyivAzimuth() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.azimuth.value, loc.internal.azimuth,
                       accuracy: ExpectedPrecision.azimuth,
                       "Azimuth for \(loc.name)")
    }

    func testKyivElevation() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.elevation.value, loc.internal.elevation,
                       accuracy: ExpectedPrecision.elevation,
                       "Elevation for \(loc.name)")
    }

    func testKyivRise() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.rise.timeIntervalSince1970, loc.times.rise.timeIntervalSince1970,
                       accuracy: ExpectedPrecision.rise,
                       "Rise time for \(loc.name)")
    }

    func testKyivNoon() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.noon.timeIntervalSince1970, loc.times.noon.timeIntervalSince1970,
                       accuracy: ExpectedPrecision.noon,
                       "Noon time for \(loc.name)")
    }

    func testKyivSet() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.set.timeIntervalSince1970, loc.times.set.timeIntervalSince1970,
                       accuracy: ExpectedPrecision.set,
                       "Set time for \(loc.name)")
    }
}
