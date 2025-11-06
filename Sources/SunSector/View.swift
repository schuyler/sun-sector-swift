import Foundation

@frozen
public struct View: Sendable {
    public let latitude: Degrees
    public let longitude: Degrees
    public let date: Date

    /// Creates a geographic location at a specific time for solar calculations.
    ///
    /// Initializes a View representing an observer at a given latitude and longitude,
    /// used as the reference point for all solar position and event calculations.
    ///
    /// - Parameters:
    ///   - latitude: The geographic latitude in degrees, ranging from -90° (South Pole) to 90° (North Pole).
    ///     Must be within the valid range or the initializer will assert.
    ///   - longitude: The geographic longitude in degrees, ranging from -180° (west) to 180° (east).
    ///   - date: The date and time for calculations. Defaults to the current date and time if not specified.
    ///
    /// - Precondition: `latitude` must be between -90 and 90 degrees, inclusive.
    ///   If violated, the initializer will terminate with an assertion message indicating the invalid value.
    ///
    /// # Examples
    ///
    /// Create a View for New York City at the current time:
    /// ```swift
    /// let nyc = View(latitude: 40.7128, longitude: -74.0060)
    /// ```
    ///
    /// Create a View for a specific date and time:
    /// ```swift
    /// var components = DateComponents(year: 2024, month: 6, day: 21, hour: 12, minute: 0)
    /// let summerSolstice = Date(timeIntervalSince1970: /* calculated timestamp */)
    /// let view = View(latitude: 0, longitude: 0, at: summerSolstice)
    /// ```
    public init(latitude: Degrees, longitude: Degrees, at date: Date = Date()) {
        precondition(latitude >= -90 && latitude <= 90,
                     "Latitude must be between -90° and 90°, got \(latitude)")
        self.latitude = latitude
        self.longitude = longitude
        self.date = date
    }

    // MARK: - Time Operations

    /// Returns a new View at a different date and time.
    ///
    /// Creates a copy of the current View with the same geographic location (latitude and longitude)
    /// but at a different date. Useful for calculating solar positions at multiple times without
    /// manually creating new View instances.
    ///
    /// - Parameter date: The new date and time for solar calculations.
    /// - Returns: A new View instance with the specified date and the same latitude and longitude.
    ///
    /// # Examples
    ///
    /// Calculate solar positions at multiple times for the same location:
    /// ```swift
    /// let location = View(latitude: 51.5074, longitude: -0.1278)  // London
    ///
    /// let morning = location.at(Date(timeIntervalSince1970: 1000000))
    /// let afternoon = location.at(Date(timeIntervalSince1970: 2000000))
    /// // Both have the same latitude and longitude, but different times
    /// ```
    public func at(_ date: Date) -> View {
        return View(latitude: self.latitude, longitude: self.longitude, at: date)
    }

    /// Returns a new View at a specific Julian Date.
    ///
    /// Creates a copy of the current View with the same geographic location but at a time
    /// specified using the Julian Date system. This is useful for interfacing with astronomical
    /// calculations that work directly with Julian Dates, which provide precise continuous time
    /// representation without discontinuities (unlike calendar dates with leap seconds or daylight
    /// saving time).
    ///
    /// The conversion from Julian Date to Unix timestamp is performed internally, accounting for
    /// the offset between the Julian Date epoch (January 1, 4713 BCE) and the Unix epoch
    /// (January 1, 1970).
    ///
    /// - Parameter jd: The Julian Date for the desired calculation time.
    /// - Returns: A new View instance with the specified Julian Date and the same latitude and longitude.
    ///
    /// # Examples
    ///
    /// Create a View at a specific Julian Date (e.g., J2000 epoch):
    /// ```swift
    /// let location = View(latitude: 0, longitude: 0)
    /// let j2000View = location.atJulianDate(2451545.0)  // January 1, 2000 at 12:00 UT
    /// ```
    public func atJulianDate(_ jd: JulianDate) -> View {
        let msSinceEpoch = (jd - View.unixEpochJulianDate) * View.msPerDay
        return self.at(Date(timeIntervalSince1970: msSinceEpoch / 1000.0))
    }

    // MARK: - Time Representations

    /// The date represented as Unix time in milliseconds since the epoch.
    ///
    /// This property converts the stored date to milliseconds elapsed since January 1, 1970 00:00:00 UTC.
    /// This is a non-standard unit: Foundation's `TimeInterval` conventionally represents seconds,
    /// but this property returns milliseconds for improved precision in astronomical calculations.
    ///
    /// - Returns: A Double value representing milliseconds since the Unix epoch (1970-01-01 00:00:00 UTC).
    ///
    /// # Examples
    ///
    /// ```swift
    /// let view = View(latitude: 0, longitude: 0, at: Date(timeIntervalSince1970: 0))
    /// print(view.unixTime)  // 0.0 (the Unix epoch itself)
    /// ```
    public var unixTime: Double {
        return date.timeIntervalSince1970 * 1000.0  // Milliseconds since epoch
    }

    /// The date represented in Julian Date format.
    ///
    /// Julian Date is a continuous count of days and fractions thereof since January 1, 4713 BCE
    /// (in the proleptic Gregorian calendar). Unlike calendar dates, Julian Dates have no discontinuities
    /// from leap seconds, leap years, or month boundaries, making them ideal for precise astronomical
    /// calculations.
    ///
    /// This value is computed by converting the Unix timestamp (milliseconds since 1970-01-01) to
    /// days and applying the offset between the Unix epoch and the Julian Date epoch.
    ///
    /// - Returns: The Julian Date as a Double. Each integer represents a full day starting at noon.
    ///
    /// # Examples
    ///
    /// ```swift
    /// // J2000 epoch (January 1, 2000 at 12:00 UT)
    /// let view = View(latitude: 0, longitude: 0)
    /// if view.julianDate == 2451545.0 {
    ///     print("This is the J2000 epoch")
    /// }
    /// ```
    public var julianDate: JulianDate {
        return unixTime / View.msPerDay + View.unixEpochJulianDate
    }

    /// The number of days since the J2000 epoch, adjusted for terrestrial time.
    ///
    /// The ephemeris day (or D value) measures time relative to the J2000 epoch (January 1, 2000 at 12:00 UT),
    /// which is the standard reference epoch used in solar position algorithms. This is calculated by subtracting
    /// the J2000 Julian Date from the current Julian Date and adding a terrestrial time adjustment.
    ///
    /// The terrestrial time (TT) adjustment accounts for the difference between Coordinated Universal Time (UTC)
    /// and Terrestrial Time, which is used in high-precision astronomical calculations. As of 2024, this adjustment
    /// is approximately 69.184 seconds.
    ///
    /// - Returns: The number of days (as a Double, potentially fractional) since J2000 epoch, with terrestrial time
    ///   adjustment applied. A value of 0 would represent the J2000 epoch itself.
    ///
    /// # Examples
    ///
    /// ```swift
    /// let j2000 = View(latitude: 0, longitude: 0, at: Date(timeIntervalSince1970: 946684800))
    /// // ephemerisDay will be close to 0 (within the terrestrial time offset)
    /// print(view.ephemerisDay)  // Approximately 8.0116e-4
    /// ```
    public var ephemerisDay: JulianDate {
        // Days since Jan 1 2000
        return julianDate - View.y2kJulianDate + View.terrestrialTime
    }

    // MARK: - Constants
    private static let msPerDay: Double = 8.64e7
    private static let unixEpochJulianDate: JulianDate = 2440587.5
    private static let y2kJulianDate: JulianDate = 2451545.0
    private static let terrestrialTime: Double = 69184 / msPerDay

    // MARK: - Intermediate Calculations
    public var meanAnomaly: Degrees { fatalError("Not implemented") }
    public var equationOfTime: Double { fatalError("Not implemented") }
    public var eclipticLongitude: Degrees { fatalError("Not implemented") }
    public var declination: Degrees { fatalError("Not implemented") }
    public var rightAscension: Degrees { fatalError("Not implemented") }
    public var siderealTime: Degrees { fatalError("Not implemented") }
    public var hourAngle: Degrees { fatalError("Not implemented") }

    // MARK: - Primary Solar Position
    public var azimuth: Degrees { fatalError("Not implemented") }
    public var elevation: Degrees { fatalError("Not implemented") }

    // MARK: - Solar Events
    public var rise: Date { fatalError("Not implemented") }
    public var noon: Date { fatalError("Not implemented") }
    public var set: Date { fatalError("Not implemented") }
}
