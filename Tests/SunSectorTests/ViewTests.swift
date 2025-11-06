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

    // Date conversion precision (seconds)
    static let dateRoundTrip: TimeInterval = 0.001  // ±1 millisecond
    static let unixTimeMatch: TimeInterval = 0.001  // ±1 millisecond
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

    // MARK: - Swift-Specific Foundation Tests

    /// Tests View initialization with default date parameter
    func testViewInitializationWithDefaultDate() {
        let beforeInit = Date()
        let view = View(latitude: 40.0, longitude: -75.0)
        let afterInit = Date()

        // The default date should be approximately now
        XCTAssertGreaterThanOrEqual(view.date, beforeInit)
        XCTAssertLessThanOrEqual(view.date, afterInit)
        XCTAssertEqual(view.latitude, 40.0)
        XCTAssertEqual(view.longitude, -75.0)
    }

    /// Tests View accepts boundary latitude values
    func testViewLatitudeBoundaryValues() {
        // Should succeed for -90° (South Pole)
        let southPole = View(latitude: -90.0, longitude: 0.0, at: Date())
        XCTAssertEqual(southPole.latitude, -90.0)

        // Should succeed for 90° (North Pole)
        let northPole = View(latitude: 90.0, longitude: 0.0, at: Date())
        XCTAssertEqual(northPole.latitude, 90.0)
    }

    // NOTE: Testing precondition failures requires special test configuration
    // and is not easily done with standard XCTest. The precondition is verified
    // to exist in the implementation, but runtime testing is skipped.
    // Precondition: latitude must be in range [-90, 90]

    /// Tests .at() method returns new View with same location, different time
    func testAtMethodPreservesLocation() {
        let originalDate = Date(timeIntervalSince1970: 1000000000) // 2001-09-09
        let newDate = Date(timeIntervalSince1970: 1500000000)      // 2017-07-14

        let original = View(latitude: 40.0, longitude: -75.0, at: originalDate)
        let updated = original.at(newDate)

        // Location should be preserved
        XCTAssertEqual(updated.latitude, original.latitude)
        XCTAssertEqual(updated.longitude, original.longitude)

        // Date should be updated
        XCTAssertEqual(updated.date, newDate)
        XCTAssertNotEqual(updated.date, original.date)
    }

    /// Tests .atJulianDate() method correctly converts known Julian dates
    func testAtJulianDateConvertsCorrectly() {
        let view = View(latitude: 40.0, longitude: -75.0, at: Date())

        // Known Julian dates for validation:
        // Unix epoch (1970-01-01 00:00:00 UTC) = JD 2440587.5
        // J2000 epoch (2000-01-01 12:00:00 UTC) = JD 2451545.0

        let unixEpochJD: JulianDate = 2440587.5
        let unixEpochView = view.atJulianDate(unixEpochJD)
        XCTAssertEqual(unixEpochView.date.timeIntervalSince1970, 0.0, accuracy: 1.0,
                       "Unix epoch Julian date conversion")

        let j2000JD: JulianDate = 2451545.0
        let j2000View = view.atJulianDate(j2000JD)
        let j2000UnixTime = Date(timeIntervalSince1970: 946728000).timeIntervalSince1970
        XCTAssertEqual(j2000View.date.timeIntervalSince1970, j2000UnixTime, accuracy: 1.0,
                       "J2000 epoch Julian date conversion")

        // Location should be preserved
        XCTAssertEqual(unixEpochView.latitude, view.latitude)
        XCTAssertEqual(unixEpochView.longitude, view.longitude)
    }

    /// Tests .atJulianDate() method with round-trip conversion
    func testAtJulianDateRoundTrip() {
        let originalDate = Date(timeIntervalSince1970: 1000000000) // 2001-09-09
        let view = View(latitude: 40.0, longitude: -75.0, at: originalDate)

        // Convert to Julian date and back
        let jd = view.julianDate
        let roundTrip = view.atJulianDate(jd)

        // Should get approximately the same date (within millisecond precision)
        XCTAssertEqual(roundTrip.date.timeIntervalSince1970,
                       originalDate.timeIntervalSince1970,
                       accuracy: ExpectedPrecision.dateRoundTrip)

        // Location should be preserved
        XCTAssertEqual(roundTrip.latitude, view.latitude)
        XCTAssertEqual(roundTrip.longitude, view.longitude)
    }

    /// Tests Julian date ↔ Date conversions are reversible
    func testJulianDateConversionsReversible() {
        let testDates = [
            Date(timeIntervalSince1970: 0),           // Unix epoch (1970-01-01)
            Date(timeIntervalSince1970: 946684800),   // Y2K (2000-01-01)
            Date(timeIntervalSince1970: 1000000000),  // 2001-09-09
            Date(timeIntervalSince1970: 1672531200)   // 2023-01-01
        ]

        for testDate in testDates {
            let view = View(latitude: 0.0, longitude: 0.0, at: testDate)
            let jd = view.julianDate
            let backToDate = view.atJulianDate(jd)

            XCTAssertEqual(backToDate.date.timeIntervalSince1970,
                          testDate.timeIntervalSince1970,
                          accuracy: ExpectedPrecision.dateRoundTrip,
                          "Round-trip failed for date: \(testDate)")
        }
    }

    /// Tests unixTime matches Date.timeIntervalSince1970
    func testUnixTimeMatchesDateTimeInterval() {
        let testDate = Date(timeIntervalSince1970: 1000000000)
        let view = View(latitude: 40.0, longitude: -75.0, at: testDate)

        // unixTime should be in milliseconds
        let expectedUnixTimeMs = testDate.timeIntervalSince1970 * 1000.0
        XCTAssertEqual(view.unixTime, expectedUnixTimeMs, accuracy: ExpectedPrecision.unixTimeMatch)
    }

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
        XCTAssertEqual(view.meanAnomaly, loc.internal.meanAnomaly,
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
        XCTAssertEqual(view.eclipticLongitude, loc.internal.eclipticLongitude,
                       accuracy: ExpectedPrecision.eclipticLongitude,
                       "Ecliptic longitude for \(loc.name)")
    }

    func testHemphillDeclination() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.declination, loc.internal.declination,
                       accuracy: ExpectedPrecision.declination,
                       "Declination for \(loc.name)")
    }

    func testHemphillSiderealTime() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.siderealTime, loc.internal.siderealTime,
                       accuracy: ExpectedPrecision.siderealTime,
                       "Sidereal time for \(loc.name)")
    }

    func testHemphillHourAngle() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.hourAngle, loc.internal.hourAngle,
                       accuracy: ExpectedPrecision.hourAngle,
                       "Hour angle for \(loc.name)")
    }

    func testHemphillAzimuth() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.azimuth, loc.internal.azimuth,
                       accuracy: ExpectedPrecision.azimuth,
                       "Azimuth for \(loc.name)")
    }

    func testHemphillElevation() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.elevation, loc.internal.elevation,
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
        XCTAssertEqual(view.meanAnomaly, loc.internal.meanAnomaly,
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
        XCTAssertEqual(view.eclipticLongitude, loc.internal.eclipticLongitude,
                       accuracy: ExpectedPrecision.eclipticLongitude,
                       "Ecliptic longitude for \(loc.name)")
    }

    func testPhiladelphiaDeclination() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.declination, loc.internal.declination,
                       accuracy: ExpectedPrecision.declination,
                       "Declination for \(loc.name)")
    }

    func testPhiladelphiaRightAscension() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        if let expected = loc.internal.rightAscension {
            XCTAssertEqual(view.rightAscension, expected,
                           accuracy: ExpectedPrecision.rightAscension,
                           "Right ascension for \(loc.name)")
        }
    }

    func testPhiladelphiaSiderealTime() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.siderealTime, loc.internal.siderealTime,
                       accuracy: ExpectedPrecision.siderealTime,
                       "Sidereal time for \(loc.name)")
    }

    func testPhiladelphiaHourAngle() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.hourAngle, loc.internal.hourAngle,
                       accuracy: ExpectedPrecision.hourAngle,
                       "Hour angle for \(loc.name)")
    }

    func testPhiladelphiaAzimuth() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.azimuth, loc.internal.azimuth,
                       accuracy: ExpectedPrecision.azimuth,
                       "Azimuth for \(loc.name)")
    }

    func testPhiladelphiaElevation() {
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.elevation, loc.internal.elevation,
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
        XCTAssertEqual(view.meanAnomaly, loc.internal.meanAnomaly,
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
        XCTAssertEqual(view.eclipticLongitude, loc.internal.eclipticLongitude,
                       accuracy: ExpectedPrecision.eclipticLongitude,
                       "Ecliptic longitude for \(loc.name)")
    }

    func testKyivDeclination() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.declination, loc.internal.declination,
                       accuracy: ExpectedPrecision.declination,
                       "Declination for \(loc.name)")
    }

    func testKyivRightAscension() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        if let expected = loc.internal.rightAscension {
            XCTAssertEqual(view.rightAscension, expected,
                           accuracy: ExpectedPrecision.rightAscension,
                           "Right ascension for \(loc.name)")
        }
    }

    func testKyivSiderealTime() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.siderealTime, loc.internal.siderealTime,
                       accuracy: ExpectedPrecision.siderealTime,
                       "Sidereal time for \(loc.name)")
    }

    func testKyivHourAngle() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.hourAngle, loc.internal.hourAngle,
                       accuracy: ExpectedPrecision.hourAngle,
                       "Hour angle for \(loc.name)")
    }

    func testKyivAzimuth() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.azimuth, loc.internal.azimuth,
                       accuracy: ExpectedPrecision.azimuth,
                       "Azimuth for \(loc.name)")
    }

    func testKyivElevation() {
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        XCTAssertEqual(view.elevation, loc.internal.elevation,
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

    // MARK: - Phase 3: Swift-specific tests for solar position calculations

    func testMeanAnomalyRangeNormalization() {
        // Test that mean anomaly is normalized to [0, 360)
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        let meanAnomaly = view.meanAnomaly
        XCTAssertGreaterThanOrEqual(meanAnomaly, 0.0, "Mean anomaly should be >= 0")
        XCTAssertLessThan(meanAnomaly, 360.0, "Mean anomaly should be < 360")
    }

    func testMeanAnomalyWrapping() {
        // Test that mean anomaly wraps correctly (e.g., 360.1° → 0.1°)
        // Using a date far in the future to test wrapping
        let futureDate = Date(timeIntervalSince1970: 4102444800) // 2100-01-01
        let view = View(latitude: 30.0, longitude: -100.0, at: futureDate)
        let meanAnomaly = view.meanAnomaly
        XCTAssertGreaterThanOrEqual(meanAnomaly, 0.0, "Mean anomaly should wrap to >= 0")
        XCTAssertLessThan(meanAnomaly, 360.0, "Mean anomaly should wrap to < 360")
    }

    func testEquationOfCenterBounds() {
        // Equation of center should have reasonable bounds (sanity check)
        // Maximum value is approximately ±1.9148° (the first coefficient)
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        let eoc = view.equationOfCenter
        XCTAssertGreaterThan(eoc, -2.0, "Equation of center should be > -2°")
        XCTAssertLessThan(eoc, 2.0, "Equation of center should be < 2°")
    }

    func testTrueAnomalyRelationship() {
        // Test that trueAnomaly = meanAnomaly + equationOfCenter (modulo 360)
        let loc = TestLocation.kyiv
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        let expected = (view.meanAnomaly + view.equationOfCenter).truncatingRemainder(dividingBy: 360)
        let normalized = expected < 0 ? expected + 360 : expected
        XCTAssertEqual(view.trueAnomaly, normalized, accuracy: 1e-10,
                       "True anomaly should equal mean anomaly + equation of center")
    }

    func testEclipticLongitudeRange() {
        // Test that ecliptic longitude is normalized to [0, 360)
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        let el = view.eclipticLongitude
        XCTAssertGreaterThanOrEqual(el, 0.0, "Ecliptic longitude should be >= 0")
        XCTAssertLessThan(el, 360.0, "Ecliptic longitude should be < 360")
    }

    func testDeclinationRange() {
        // Test that declination is in range [-90, 90]
        let testLocations = [TestLocation.hemphill, TestLocation.philadelphia, TestLocation.kyiv]
        for loc in testLocations {
            let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
            let decl = view.declination
            XCTAssertGreaterThanOrEqual(decl, -90.0, "Declination should be >= -90° for \(loc.name)")
            XCTAssertLessThanOrEqual(decl, 90.0, "Declination should be <= 90° for \(loc.name)")
        }
    }

    func testRightAscensionRange() {
        // Test that right ascension is in range [0, 360)
        let testLocations = [TestLocation.hemphill, TestLocation.philadelphia, TestLocation.kyiv]
        for loc in testLocations {
            let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
            let ra = view.rightAscension
            XCTAssertGreaterThanOrEqual(ra, 0.0, "Right ascension should be >= 0° for \(loc.name)")
            XCTAssertLessThan(ra, 360.0, "Right ascension should be < 360° for \(loc.name)")
        }
    }

    func testCalculationsDeterministic() {
        // Test that calculations are deterministic (same inputs = same outputs)
        let loc = TestLocation.philadelphia
        let view1 = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
        let view2 = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)

        XCTAssertEqual(view1.meanAnomaly, view2.meanAnomaly, accuracy: 1e-12)
        XCTAssertEqual(view1.equationOfCenter, view2.equationOfCenter, accuracy: 1e-12)
        XCTAssertEqual(view1.trueAnomaly, view2.trueAnomaly, accuracy: 1e-12)
        XCTAssertEqual(view1.eclipticLongitude, view2.eclipticLongitude, accuracy: 1e-12)
        XCTAssertEqual(view1.declination, view2.declination, accuracy: 1e-12)
        XCTAssertEqual(view1.rightAscension, view2.rightAscension, accuracy: 1e-12)
        XCTAssertEqual(view1.siderealTime, view2.siderealTime, accuracy: 1e-12)
        XCTAssertEqual(view1.hourAngle, view2.hourAngle, accuracy: 1e-12)
    }

    // MARK: - Phase 4: Swift-specific tests for observer angles

    func testAzimuthRange() {
        // Test that azimuth is always in range [0, 360)
        let testLocations = [TestLocation.hemphill, TestLocation.philadelphia, TestLocation.kyiv]
        for loc in testLocations {
            let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
            let azimuth = view.azimuth
            XCTAssertGreaterThanOrEqual(azimuth, 0.0, "Azimuth should be >= 0° for \(loc.name)")
            XCTAssertLessThan(azimuth, 360.0, "Azimuth should be < 360° for \(loc.name)")
        }
    }

    func testElevationRange() {
        // Test that elevation is in range [-90, 90]
        let testLocations = [TestLocation.hemphill, TestLocation.philadelphia, TestLocation.kyiv]
        for loc in testLocations {
            let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)
            let elevation = view.elevation
            XCTAssertGreaterThanOrEqual(elevation, -90.0, "Elevation should be >= -90° for \(loc.name)")
            XCTAssertLessThanOrEqual(elevation, 90.0, "Elevation should be <= 90° for \(loc.name)")
        }
    }

    func testAzimuthElevationAtDifferentTimesOfDay() {
        // Test azimuth/elevation at different times of day (sunrise, noon, sunset)
        // Note: This test depends on Phase 5 implementation (rise/noon/set properties)
        let loc = TestLocation.philadelphia
        let baseView = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)

        // Get times for sunrise, noon, and sunset
        let sunriseView = baseView.at(baseView.rise)
        let noonView = baseView.at(baseView.noon)
        let sunsetView = baseView.at(baseView.set)

        // At sunrise, elevation should be near 0°
        XCTAssertEqual(sunriseView.elevation, 0.0, accuracy: 1.0,
                      "Elevation at sunrise should be approximately 0°")

        // At noon, elevation should be at its maximum for the day
        XCTAssertGreaterThan(noonView.elevation, sunriseView.elevation,
                            "Noon elevation should be greater than sunrise elevation")
        XCTAssertGreaterThan(noonView.elevation, sunsetView.elevation,
                            "Noon elevation should be greater than sunset elevation")

        // At sunset, elevation should be near 0°
        XCTAssertEqual(sunsetView.elevation, 0.0, accuracy: 1.0,
                      "Elevation at sunset should be approximately 0°")

        // Azimuth should increase from sunrise to sunset (for northern hemisphere mid-latitude)
        XCTAssertLessThan(sunriseView.azimuth, sunsetView.azimuth,
                         "Azimuth should increase from sunrise to sunset")
    }

    func testAzimuthMonotonicDuringDaylight() {
        // Test that azimuth changes monotonically during daylight hours
        // Note: Tests Northern Hemisphere mid-latitude behavior
        // Note: This test depends on Phase 5 implementation (rise/set properties)
        let loc = TestLocation.philadelphia
        let baseView = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)

        // Sample times from sunrise to sunset at 1-hour intervals
        let sunrise = baseView.rise
        let sunset = baseView.set
        let dayLength = sunset.timeIntervalSince(sunrise)
        let intervalCount = 6 // Test 6 intervals during the day

        var previousAzimuth: Double?
        for i in 0...intervalCount {
            let fraction = Double(i) / Double(intervalCount)
            let time = sunrise.addingTimeInterval(dayLength * fraction)
            let view = baseView.at(time)
            let azimuth = view.azimuth

            if let prev = previousAzimuth {
                // Azimuth should increase monotonically (sun moves from east to west)
                XCTAssertGreaterThan(azimuth, prev,
                                    "Azimuth should increase monotonically during daylight at interval \(i)")
            }
            previousAzimuth = azimuth
        }
    }

    func testAzimuthElevationFormulas() {
        // Test that azimuth/elevation formulas produce consistent results
        // by verifying the calculations against the expected values from fixtures
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)

        // Get the intermediate values
        let ha = degreesToRadians(view.hourAngle)
        let lat = degreesToRadians(view.latitude)
        let dec = degreesToRadians(view.declination)

        // Manually calculate azimuth using the formula
        let azimuthRadians = atan2(sin(ha), cos(ha) * sin(lat) - tan(dec) * cos(lat))
        let expectedAzimuth = mod(180 + radiansToDegrees(azimuthRadians), 360)

        // Manually calculate elevation using the formula
        let elevationRadians = asin(sin(lat) * sin(dec) + cos(lat) * cos(dec) * cos(ha))
        let expectedElevation = radiansToDegrees(elevationRadians)

        // Verify the formulas match the implementation
        XCTAssertEqual(view.azimuth, expectedAzimuth, accuracy: 1e-10,
                      "Azimuth formula should match implementation")
        XCTAssertEqual(view.elevation, expectedElevation, accuracy: 1e-10,
                      "Elevation formula should match implementation")

        // Also verify against the test fixture expected values
        XCTAssertEqual(view.azimuth, loc.internal.azimuth, accuracy: ExpectedPrecision.azimuth,
                      "Azimuth should match fixture expected value")
        XCTAssertEqual(view.elevation, loc.internal.elevation, accuracy: ExpectedPrecision.elevation,
                      "Elevation should match fixture expected value")
    }

    // MARK: - Phase 5: Solar Events (Swift-Specific Tests)

    /// Tests that noon is the highest elevation point of the day
    func testNoonIsHighestElevationPointOfDay() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)

        let noonView = view.at(view.noon)
        let noonElevation = noonView.elevation

        // Sample elevations at multiple hours around noon
        let hoursToTest = [-6, -5, -4, -3, -2, -1, 0, 1, 2, 3, 4, 5, 6]
        for hourOffset in hoursToTest where hourOffset != 0 {
            let testTime = Calendar.current.date(byAdding: .hour, value: hourOffset, to: view.noon)!
            let testView = view.at(testTime)
            let testElevation = testView.elevation

            XCTAssertGreaterThanOrEqual(noonElevation, testElevation,
                                       "Noon elevation (\(noonElevation)°) should be >= elevation at \(hourOffset)h offset (\(testElevation)°)")
        }
    }

    /// Tests that elevation at sunrise is approximately -0.83° (accounting for atmospheric refraction)
    func testElevationAtRiseIsApproximatelyZero() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)

        // Verify location has valid sunrise/sunset
        XCTAssertTrue(view.hasSunriseSunset, "Test location should have valid sunrise/sunset")

        let riseView = view.at(view.rise)
        let elevationAtRise = riseView.elevation

        // Elevation at sunrise should be approximately -0.83° (horizon angle offset for refraction + solar disk)
        XCTAssertEqual(elevationAtRise, -0.83, accuracy: 1.0,
                      "Elevation at sunrise should be approximately -0.83° (within 1°), got \(elevationAtRise)°")
    }

    /// Tests that elevation at sunset is approximately -0.83° (accounting for atmospheric refraction)
    func testElevationAtSetIsApproximatelyZero() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)

        // Verify location has valid sunrise/sunset
        XCTAssertTrue(view.hasSunriseSunset, "Test location should have valid sunrise/sunset")

        let setView = view.at(view.set)
        let elevationAtSet = setView.elevation

        // Elevation at sunset should be approximately -0.83° (horizon angle offset for refraction + solar disk)
        XCTAssertEqual(elevationAtSet, -0.83, accuracy: 1.0,
                      "Elevation at sunset should be approximately -0.83° (within 1°), got \(elevationAtSet)°")
    }

    /// Tests that solar events occur in the correct time order: rise < noon < set
    func testRiseNoonSetTimeOrdering() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)

        // Verify location has valid sunrise/sunset
        XCTAssertTrue(view.hasSunriseSunset, "Test location should have valid sunrise/sunset")

        let rise = view.rise
        let noon = view.noon
        let set = view.set

        XCTAssertLessThan(rise, noon, "Sunrise (\(rise)) should occur before noon (\(noon))")
        XCTAssertLessThan(noon, set, "Noon (\(noon)) should occur before sunset (\(set))")
    }

    /// Tests that day length at the equator is approximately 12 hours
    func testDayLengthAtEquatorIsApproximately12Hours() {
        // Use equinox date (March 20) when day length should be closest to 12 hours everywhere
        let calendar = Calendar(identifier: .gregorian)
        var components = DateComponents()
        components.year = 2024
        components.month = 3
        components.day = 20
        components.hour = 12
        components.minute = 0
        components.second = 0
        components.timeZone = TimeZone(secondsFromGMT: 0)
        let equinoxDate = calendar.date(from: components)!

        let equator = View(latitude: 0.0, longitude: 0.0, at: equinoxDate)

        let dayLength = equator.set.timeIntervalSince(equator.rise)
        let hoursOfDaylight = dayLength / 3600.0

        // Day length should be approximately 12 hours (within 30 minutes)
        XCTAssertEqual(hoursOfDaylight, 12.0, accuracy: 0.5,
                      "Day length at equator on equinox should be ~12 hours, got \(hoursOfDaylight) hours")
    }

    /// Tests that hasSunriseSunset returns true for mid-latitude locations
    func testHasSunriseSunsetTrueForMidLatitude() {
        // Use Philadelphia fixture (39.95° N) - validated mid-latitude location
        let loc = TestLocation.philadelphia
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)

        XCTAssertTrue(view.hasSunriseSunset,
                     "Mid-latitude locations should have sunrise and sunset")
    }

    /// Tests that hasSunriseSunset returns false for Arctic regions in winter (polar night)
    func testHasSunriseSunsetFalseForArcticCircleInWinter() {
        // December 21 (winter solstice) at high Arctic latitude (80° N)
        // At this latitude, the sun definitely doesn't rise during winter solstice
        let calendar = Calendar(identifier: .gregorian)
        var components = DateComponents()
        components.year = 2024
        components.month = 12
        components.day = 21
        components.hour = 12
        components.minute = 0
        components.second = 0
        components.timeZone = TimeZone(secondsFromGMT: 0)
        let winterSolstice = calendar.date(from: components)!

        let arctic = View(latitude: 80.0, longitude: 0.0, at: winterSolstice)

        XCTAssertFalse(arctic.hasSunriseSunset,
                      "High Arctic latitudes in winter should not have sunrise/sunset (polar night)")
    }

    /// Tests that hasSunriseSunset returns false for Arctic regions in summer (midnight sun)
    func testHasSunriseSunsetFalseForArcticCircleInSummer() {
        // June 21 (summer solstice) at high Arctic latitude (80° N)
        // At this latitude, the sun definitely doesn't set during summer solstice
        let calendar = Calendar(identifier: .gregorian)
        var components = DateComponents()
        components.year = 2024
        components.month = 6
        components.day = 21
        components.hour = 12
        components.minute = 0
        components.second = 0
        components.timeZone = TimeZone(secondsFromGMT: 0)
        let summerSolstice = calendar.date(from: components)!

        let arctic = View(latitude: 80.0, longitude: 0.0, at: summerSolstice)

        XCTAssertFalse(arctic.hasSunriseSunset,
                      "High Arctic latitudes in summer should not have sunrise/sunset (midnight sun)")
    }

    /// Tests that horizonHourAngle calculation is valid (acos argument in range [-1, 1])
    func testHorizonHourAngleCalculationValidation() {
        // For mid-latitude locations, the horizonHourAngle calculation should be valid
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)

        // If hasSunriseSunset is true, horizonHourAngle should be a valid number (not NaN)
        if view.hasSunriseSunset {
            let ht = view.horizonHourAngle
            XCTAssertFalse(ht.isNaN, "Horizon hour angle should not be NaN when hasSunriseSunset is true")
            XCTAssertGreaterThan(ht, 0, "Horizon hour angle should be positive")
            XCTAssertLessThan(ht, 180, "Horizon hour angle should be less than 180°")
        }
    }

    /// Tests rise/set calculations when horizonHourAngle is valid
    func testRiseSetCalculationsWhenHorizonHourAngleValid() {
        let loc = TestLocation.hemphill
        let view = View(latitude: loc.latitude, longitude: loc.longitude, at: loc.when)

        // Only test if sunrise/sunset are valid for this location/date
        XCTAssertTrue(view.hasSunriseSunset,
                     "Test location should have valid sunrise/sunset")

        // Get the horizon hour angle
        let ht = view.horizonHourAngle
        XCTAssertFalse(ht.isNaN, "Horizon hour angle should be valid")

        // Rise and set should be valid dates (not distant past/future indicating invalid calculation)
        let rise = view.rise
        let set = view.set

        // Verify dates are reasonable (within 24 hours of the view's date)
        let dayInSeconds: TimeInterval = 86400
        XCTAssertLessThan(abs(rise.timeIntervalSince(view.date)), dayInSeconds,
                         "Rise time should be within 24 hours of view date")
        XCTAssertLessThan(abs(set.timeIntervalSince(view.date)), dayInSeconds,
                         "Set time should be within 24 hours of view date")
    }
}
