import XCTest
@testable import SunSector

/// Tests for angle conversion and manipulation functionality (Degrees, Radians).
final class AngleTests: XCTestCase {

    // MARK: - Modulo Function Tests

    func testModPositiveDividend() {
        XCTAssertEqual(mod(7, 3), 1, accuracy: 1e-10)
        XCTAssertEqual(mod(10, 360), 10, accuracy: 1e-10)
        XCTAssertEqual(mod(370, 360), 10, accuracy: 1e-10)
    }

    func testModNegativeDividend() {
        XCTAssertEqual(mod(-1, 360), 359, accuracy: 1e-10)
        XCTAssertEqual(mod(-10, 360), 350, accuracy: 1e-10)
        XCTAssertEqual(mod(-370, 360), 350, accuracy: 1e-10)
    }

    func testModZero() {
        XCTAssertEqual(mod(0, 360), 0, accuracy: 1e-10)
        XCTAssertEqual(mod(0, 180), 0, accuracy: 1e-10)
    }

    func testModExactMultiple() {
        XCTAssertEqual(mod(360, 360), 0, accuracy: 1e-10)
        XCTAssertEqual(mod(720, 360), 0, accuracy: 1e-10)
        XCTAssertEqual(mod(-360, 360), 0, accuracy: 1e-10)
    }

    func testModFractionalValues() {
        XCTAssertEqual(mod(7.5, 3.0), 1.5, accuracy: 1e-10)
        XCTAssertEqual(mod(370.25, 360.0), 10.25, accuracy: 1e-10)
        XCTAssertEqual(mod(-1.75, 360.0), 358.25, accuracy: 1e-10)
    }

    func testModSmallDivisor() {
        XCTAssertEqual(mod(5.5, 2.0), 1.5, accuracy: 1e-10)
        XCTAssertEqual(mod(-5.5, 2.0), 0.5, accuracy: 1e-10)
    }

    // MARK: - Conversion Round-Trip Tests

    func testDegreesRadiansRoundTrip() {
        let testAngles: [Degrees] = [0, 45, 90, 180, 270, 360, -45, -90]

        for angle in testAngles {
            let radians = degreesToRadians(angle)
            let result = radiansToDegrees(radians)
            XCTAssertEqual(result, angle, accuracy: 1e-10,
                          "Round-trip failed for \(angle) degrees")
        }
    }

    func testRadiansDegreesRoundTrip() {
        let testAngles: [Radians] = [0, .pi/4, .pi/2, .pi, 3 * .pi / 2, 2 * .pi, -.pi/4, -.pi/2]

        for angle in testAngles {
            let degrees = radiansToDegrees(angle)
            let result = degreesToRadians(degrees)
            XCTAssertEqual(result, angle, accuracy: 1e-10,
                          "Round-trip failed for \(angle) radians")
        }
    }

    // MARK: - Specific Conversion Tests

    func testDegreesToRadiansKnownValues() {
        XCTAssertEqual(degreesToRadians(0), 0, accuracy: 1e-10)
        XCTAssertEqual(degreesToRadians(90), .pi/2, accuracy: 1e-10)
        XCTAssertEqual(degreesToRadians(180), .pi, accuracy: 1e-10)
        XCTAssertEqual(degreesToRadians(360), 2 * .pi, accuracy: 1e-10)
    }

    func testRadiansToDegreesKnownValues() {
        XCTAssertEqual(radiansToDegrees(0), 0, accuracy: 1e-10)
        XCTAssertEqual(radiansToDegrees(.pi/2), 90, accuracy: 1e-10)
        XCTAssertEqual(radiansToDegrees(.pi), 180, accuracy: 1e-10)
        XCTAssertEqual(radiansToDegrees(2 * .pi), 360, accuracy: 1e-10)
    }

    // MARK: - Phase 6: Parametric Range Tests

    /// Parametric test: Degrees ↔ Radians round-trip conversions across a wide range
    /// Tests every 15° from -360° to +360° to ensure reversibility.
    func testDegreesRadiansParametricRange() {
        for degrees in stride(from: -360.0, through: 360.0, by: 15.0) {
            let radians = degreesToRadians(degrees)
            let roundTrip = radiansToDegrees(radians)
            XCTAssertEqual(roundTrip, degrees, accuracy: 1e-10,
                          "Round-trip failed for \(degrees)°")
        }
    }

    /// Parametric test: Julian Date ↔ Date round-trip conversions across historical range
    /// Tests dates every 10 years from 1970 to 2100 to ensure reversibility.
    func testJulianDateRoundTripParametric() {
        var year = 1970

        while year <= 2100 {
            let calendar = Calendar(identifier: .gregorian)
            let components = DateComponents(year: year, month: 1, day: 1)
            guard let testDate = calendar.date(from: components) else {
                XCTFail("Failed to create date for year \(year)")
                year += 10
                continue
            }

            let view = View(latitude: 0, longitude: 0, at: testDate)
            let jd = view.julianDate
            let roundTrip = view.atJulianDate(jd)

            // Allow 1ms tolerance for round-trip conversion
            let tolerance = 0.001  // milliseconds
            XCTAssertEqual(roundTrip.date.timeIntervalSince1970,
                          testDate.timeIntervalSince1970,
                          accuracy: tolerance,
                          "Julian date round-trip failed for year \(year)")
            year += 10
        }
    }
}
