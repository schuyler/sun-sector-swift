import Foundation
@testable import SunSector

/// Helper function to parse ISO 8601 date strings with timezone offsets.
/// Matches JavaScript's `new Date("2003-02-01T08:59:00-06:00")` behavior.
fileprivate func date(_ iso8601String: String) -> Date {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    if let date = formatter.date(from: iso8601String) {
        return date
    }
    // Fallback without fractional seconds
    formatter.formatOptions = [.withInternetDateTime]
    guard let date = formatter.date(from: iso8601String) else {
        fatalError("Invalid ISO 8601 date string: \(iso8601String)")
    }
    return date
}

/// Test fixture data matching the TypeScript `places` structure.
/// Reference: sun-sector/tests/sun-sector.ts lines 23-98
///
/// All expected values are derived from NREL Solar Position Algorithm (SPA) calculator:
/// https://midcdmz.nrel.gov/solpos/spa.html
/// Test data structure matching the TypeScript reference implementation.
///
/// Encapsulates all test parameters and expected values for a location:
/// coordinates, observation time, and intermediate/final calculation results.
/// All expected values are derived from NREL SPA reference implementations.
struct TestLocation {
    let name: String
    let latitude: Degrees
    let longitude: Degrees
    let when: Date
    let tz: Int  // Timezone offset for documentation

    /// Expected values for intermediate calculations in the solar position algorithm.
    /// All angular values are stored as raw Double (degrees), not wrapped in Degrees type,
    /// to match the raw algorithm outputs before any type conversion.
    struct InternalCalculations {
        let julianDate: Double
        let ephemerisDay: Double
        let meanAnomaly: Double  // Normalized to [0, 360) range
        let equationOfTime: Double  // Fractional days
        let eclipticLongitude: Double  // Degrees
        let declination: Double  // Degrees
        let rightAscension: Double?  // Degrees - Optional: not all locations test this
        let siderealTime: Double  // Degrees - local sidereal time (GMST + longitude)
        let hourAngle: Double  // Degrees - may be negative
        let azimuth: Double  // Degrees [0, 360)
        let elevation: Double  // Degrees [-90, 90]
    }

    /// Solar event times: sunrise, solar noon, and sunset.
    struct Times {
        let rise: Date
        let noon: Date
        let set: Date
    }

    let `internal`: InternalCalculations
    let times: Times

    // MARK: - Test Fixtures

    /// Hemphill, TX test data
    /// Reference: sun-sector/tests/sun-sector.ts lines 25-47
    /// Date: 2003-02-01T08:59:00-06:00 (CST)
    /// Coordinates: 31º20'46.8"N, 93º29'12.5"W
    ///
    /// Used to validate calculations across low latitudes and winter conditions.
    static let hemphill = TestLocation(
        name: "Hemphill, TX",
        latitude: Degrees(31.34635),
        longitude: Degrees(-93.82015),
        when: date("2003-02-01T08:59:00-06:00"),
        tz: -6,
        internal: InternalCalculations(
            julianDate: 2452672.124305,
            ephemerisDay: 1127.125106,
            meanAnomaly: 1468.422494.truncatingRemainder(dividingBy: 360),  // mod(1468.422494, 360)
            equationOfTime: 0.00941,
            eclipticLongitude: 312.33087,
            declination: -17.103528,
            rightAscension: nil,  // Not tested for Hemphill per TypeScript reference (line 35-46)
            siderealTime: 356.157722 - 93.82015,  // GMST - longitude (western hemisphere)
            hourAngle: 307.539449 - 360,
            azimuth: 126.171556,
            elevation: 20.19
        ),
        times: Times(
            rise: date("2003-02-01T07:08:00-06:00"),
            noon: date("2003-02-01T12:28:00-06:00"),
            set: date("2003-02-01T17:50:00-06:00")
        )
    )

    /// Philadelphia, PA test data
    /// Reference: sun-sector/tests/sun-sector.ts lines 48-70
    /// Date: 1976-07-04T12:00:00-04:00 (EDT)
    /// Coordinates: 39.949444°N, 75.150278°W
    ///
    /// Used to validate calculations across mid-latitudes and summer conditions.
    /// Tests historical date far from epoch (1976) and high elevation angle.
    static let philadelphia = TestLocation(
        name: "Philadelphia, PA",
        latitude: Degrees(39.949444),
        longitude: Degrees(-75.150278),
        when: date("1976-07-04T12:00:00-04:00"),
        tz: -4,
        internal: InternalCalculations(
            julianDate: 2442964.166667,
            ephemerisDay: -8580.83253,
            meanAnomaly: (-8099.743312).truncatingRemainder(dividingBy: 360),  // mod(-8099.743312, 360)
            equationOfTime: 4.400671 / 1440,  // Convert from minutes to fractional days
            eclipticLongitude: 102.781967,
            declination: 22.82522,
            rightAscension: 103.889441,
            siderealTime: 162.784864 - 75.150278,
            hourAngle: 343.748087 - 360,
            azimuth: 136.392115,
            elevation: 68.044698
        ),
        times: Times(
            rise: date("1976-07-04T05:37:13-04:00"),
            noon: date("1976-07-04T13:05:00-04:00"),
            set: date("1976-07-04T20:32:46-04:00")
        )
    )

    /// Kyiv, Ukraine test data
    /// Reference: sun-sector/tests/sun-sector.ts lines 75-97
    /// Date: 2022-08-24T12:00:00+03:00 (EEST)
    /// Coordinates: 50.4501°N, 30.5234°E
    ///
    /// CSV data from NREL calculator:
    /// Date (M/D/YYYY),Time (H:MM:SS),Top. azimuth angle (eastward from N),Local sunrise time,Local sun transit time,Local sunset time,Julian day,Julian ephemeris day,Mean anomaly (sun),Apparent sun longitude,Greenwich mean sidereal time,Topocentric sun declination,Topocentric sun right ascension,Topocentric local hour angle,Top. elevation angle (uncorrected),Equation of time
    /// 8/24/2022,12:00:00,157.239910,5.995393,13.005222,19.997578,2459815.875000,2459815.875750,8509.305192,151.194254,107.626799,11.048136,153.228887,344.918450,48.693250,-2.414949
    ///
    /// Used to validate calculations across high latitudes and Eastern Hemisphere
    /// (positive longitude). Tests modern date and positive equation of time.
    static let kyiv = TestLocation(
        name: "Kyiv, Ukraine",
        latitude: Degrees(50.4501),
        longitude: Degrees(30.5234),
        when: date("2022-08-24T12:00:00+03:00"),
        tz: 3,
        internal: InternalCalculations(
            julianDate: 2459815.875,
            ephemerisDay: 2459815.87575 - 2451545.0,
            meanAnomaly: 8509.305192.truncatingRemainder(dividingBy: 360),  // mod(8509.305192, 360)
            equationOfTime: 2.414949 / 1440,  // Convert from minutes to fractional days
            eclipticLongitude: 151.194254,
            declination: 11.048136,
            rightAscension: 153.228887,
            siderealTime: 107.626799 + 30.5234,  // GMST + longitude
            hourAngle: 344.91845 - 360,
            azimuth: 157.23991,
            elevation: 48.69325
        ),
        times: Times(
            rise: date("2022-08-24T05:59:43+03:00"),
            noon: date("2022-08-24T13:00:19+03:00"),
            set: date("2022-08-24T19:59:51+03:00")
        )
    )

    /// All test locations for iteration
    static let allLocations: [TestLocation] = [hemphill, philadelphia, kyiv]
}
