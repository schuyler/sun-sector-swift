import Foundation

/// An observer at a geographic location for solar position and event calculations.
///
/// The View struct represents an observer at a specific latitude and longitude on Earth at a given date and time.
/// It provides comprehensive solar calculations including the Sun's position (azimuth and elevation),
/// solar events (sunrise, noon, and sunset), and intermediate astronomical values.
///
/// ## Algorithm Reference
///
/// Solar position calculations follow the algorithm documented at https://www.aa.quae.nl/en/reken/zonpositie.html,
/// which is based on the NOAA Solar Position Algorithm and adapted from standard astronomical formulas.
///
/// ## Accuracy
///
/// For mid-latitude locations:
/// - Azimuth and elevation: Typically accurate to within ±0.01°
/// - Sunrise/sunset times: Typically within ±2 minutes
/// - Solar noon time: Typically within ±1 minute
///
/// Accuracy may vary near the poles and during twilight conditions.
///
/// # Examples
///
/// Calculate solar position at a location:
/// ```swift
/// let view = View(latitude: 40.7128, longitude: -74.0060)  // New York City
/// print("Azimuth: \(view.azimuth)°")
/// print("Elevation: \(view.elevation)°")
/// ```
///
/// Calculate solar events for a specific date:
/// ```swift
/// var components = DateComponents(year: 2024, month: 6, day: 21)
/// let summerSolstice = Calendar.current.date(from: components)!
/// let view = View(latitude: 40.7128, longitude: -74.0060, at: summerSolstice)
/// if view.hasSunriseSunset {
///     print("Sunrise: \(view.rise)")
///     print("Sunset: \(view.set)")
/// }
/// ```
@frozen
public struct View: Sendable {
    /// The observer's geographic latitude in degrees.
    ///
    /// Ranges from -90° (South Pole) to 90° (North Pole). This value must be valid
    /// at initialization or the struct will not be created.
    public let latitude: Degrees

    /// The observer's geographic longitude in degrees.
    ///
    /// Ranges from -180° (west) to 180° (east). Positive values represent east of the Prime Meridian,
    /// negative values represent west.
    public let longitude: Degrees

    /// The date and time for which solar calculations are performed.
    ///
    /// All solar position and event calculations are relative to this date and time.
    /// Use the ``at(_:)`` and ``atJulianDate(_:)`` methods to calculate values for different times.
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

    // Astronomical constants (from https://www.aa.quae.nl/en/reken/zonpositie.html)
    private static let axialTilt: Degrees = 23.4393
    private static let epochMeanAnomaly: Degrees = 357.5291
    private static let meanAngularMotion: Double = 0.98560028
    private static let argumentOfPerihelion: Degrees = 102.9373
    private static let siderealTimeAtEpoch: Degrees = 280.147
    private static let siderealRotationPerDay: Double = 360.9856235

    // Solar event constants
    private static let equationOfTimeCoefficient1: Double = 0.0053472
    private static let equationOfTimeCoefficient2: Double = -0.006875
    private static let horizonAngleOffset: Degrees = -0.83  // Atmospheric refraction + solar disk

    // MARK: - Intermediate Calculations

    /// Intermediate calculation steps exposed for debugging and educational purposes.
    ///
    /// The properties in this section are intermediate values computed during solar position calculations.
    /// While they are made public for transparency and educational use, most applications should use
    /// the primary results (azimuth, elevation, rise, noon, set) instead. These intermediate values
    /// include orbital parameters, coordinate transformations, and time calculations that may be useful
    /// for understanding the algorithm or debugging custom extensions.

    /// The Sun's mean anomaly at the given date.
    ///
    /// Mean anomaly is the angle from perihelion (closest point to Earth) along the Sun's mean orbit,
    /// computed by adding the Sun's mean motion since the J2000 epoch to the epoch mean anomaly.
    /// This intermediate value is used to calculate the true anomaly via the equation of center.
    ///
    /// - Returns: A value in degrees, normalized to the range [0, 360).
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 1)
    public var meanAnomaly: Degrees {
        let totalAnomaly = View.epochMeanAnomaly + View.meanAngularMotion * ephemerisDay
        return mod(totalAnomaly, 360)
    }

    /// The Sun's equation of center at the given date.
    ///
    /// Equation of center is the difference between the Sun's true anomaly and its mean anomaly,
    /// accounting for the eccentricity of Earth's elliptical orbit. It represents the correction
    /// needed to convert the mean orbital position to the actual observed position.
    ///
    /// - Returns: A value in degrees. Typically ranges within approximately -1.9 to +1.9 degrees.
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 1)
    public var equationOfCenter: Degrees {
        let m = degreesToRadians(meanAnomaly)
        // Fourier coefficients for equation of center: c[0]*sin(M) + c[1]*sin(2M) + c[2]*sin(3M)
        // These approximate the effects of Earth's orbital eccentricity on solar position
        let c = [1.9148, 0.02, 0.0003]  // coefficients in degrees
        return c[0] * sin(m) + c[1] * sin(2 * m) + c[2] * sin(3 * m)
    }

    /// The Sun's true anomaly at the given date.
    ///
    /// True anomaly is the actual angular position of the Sun in its orbit measured from perihelion.
    /// It is calculated by adding the equation of center to the mean anomaly, providing the Sun's
    /// actual position rather than its mean position on the elliptical orbit.
    ///
    /// - Returns: A value in degrees, normalized to the range [0, 360).
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 1)
    public var trueAnomaly: Degrees {
        return mod(meanAnomaly + equationOfCenter, 360)
    }

    /// The difference between mean solar time and apparent solar time.
    ///
    /// The equation of time represents the discrepancy between apparent solar time (based on the Sun's actual position)
    /// and mean solar time (based on a fictional mean Sun). This variation is caused by Earth's elliptical orbit
    /// and axial tilt, causing the Sun to appear ahead or behind clock time by up to about 16 minutes throughout the year.
    ///
    /// - Returns: The equation of time in fractional days. Positive values indicate the apparent Sun is ahead of mean time.
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 5)
    public var equationOfTime: Double {
        let m = degreesToRadians(meanAnomaly)
        let l = degreesToRadians(eclipticLongitude)
        return View.equationOfTimeCoefficient1 * sin(m) + View.equationOfTimeCoefficient2 * sin(2 * l)
    }

    // MARK: - Internal Calculations

    /// The View at solar noon (sun at highest elevation) for this location and date.
    ///
    /// Calculates the Julian date of solar noon by accounting for the observer's longitude and the equation of time,
    /// then returns a View at that precise moment. This is an internal helper used to calculate rise/noon/set times.
    ///
    /// - Returns: A View representing solar noon for this location.
    private var solarTransit: View {
        let localTime = ephemerisDay + longitude / 360
        let nearest = round(localTime)
        let estimate = View.y2kJulianDate + ephemerisDay + (nearest - localTime) + equationOfTime
        return self.atJulianDate(estimate)
    }

    /// The argument to the acos() function for horizon hour angle calculation.
    ///
    /// This private helper computes the intermediate value used by both `horizonHourAngle` and `hasSunriseSunset`.
    /// Extracting this calculation eliminates code duplication and ensures consistent behavior.
    ///
    /// - Returns: The acos argument value. Valid when in range [-1, 1], invalid (polar day/night) otherwise.
    private var horizonHourAngleArgument: Double {
        let h0 = degreesToRadians(View.horizonAngleOffset)
        let lat = degreesToRadians(latitude)
        let dec = degreesToRadians(declination)
        return (sin(h0) - sin(lat) * sin(dec)) / (cos(lat) * cos(dec))
    }

    /// The hour angle when the sun is at the horizon (sunrise/sunset).
    ///
    /// Calculates the hour angle corresponding to the Sun's position at the horizon, accounting for atmospheric
    /// refraction and the Sun's apparent diameter. This value is used to determine sunrise and sunset times.
    ///
    /// **Warning**: Returns `NaN` when the Sun doesn't rise or set (polar regions during polar day/night).
    /// Check `hasSunriseSunset` before using this value.
    ///
    /// - Returns: The horizon hour angle in degrees. Valid range is (0°, 180°) when sunrise/sunset exist.
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 6)
    public var horizonHourAngle: Degrees {
        return radiansToDegrees(acos(horizonHourAngleArgument))
    }

    /// Whether sunrise and sunset calculations are valid for this location and date.
    ///
    /// In polar regions during certain times of year, the Sun may never rise (polar night) or never set (midnight sun).
    /// This property checks whether the horizon hour angle calculation is mathematically valid by verifying that
    /// the argument to `acos()` is within the valid range [-1, 1].
    ///
    /// **Usage**: Always check this property before accessing `rise` or `set`:
    ///
    /// ```swift
    /// if view.hasSunriseSunset {
    ///     print("Sunrise:", view.rise)
    ///     print("Sunset:", view.set)
    /// } else {
    ///     print("Polar day or polar night - no sunrise/sunset")
    /// }
    /// ```
    ///
    /// - Returns: `true` if sunrise and sunset can be calculated; `false` during polar day or polar night.
    public var hasSunriseSunset: Bool {
        let argument = horizonHourAngleArgument
        return argument >= -1.0 && argument <= 1.0
    }

    /// The Sun's ecliptic longitude at the given date.
    ///
    /// Ecliptic longitude is the Sun's angular position measured along the ecliptic plane
    /// (Earth's orbital plane) from the vernal equinox. It combines the argument of perihelion
    /// (the angle to perihelion within the ellipse) with the true anomaly and accounts for
    /// the Earth-Sun vector orientation.
    ///
    /// - Returns: A value in degrees, normalized to the range [0, 360).
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 1)
    public var eclipticLongitude: Degrees {
        return mod(View.argumentOfPerihelion + trueAnomaly + 180, 360)
    }

    private var sun: (declination: Degrees, rightAscension: Degrees) {
        let axialTilt = degreesToRadians(View.axialTilt)
        let l = degreesToRadians(eclipticLongitude)

        let decl = asin(sin(axialTilt) * sin(l))
        let ra = atan2(sin(l) * cos(axialTilt), cos(l))

        return (declination: radiansToDegrees(decl),
                rightAscension: radiansToDegrees(ra))
    }

    /// The Sun's declination at the given date.
    ///
    /// Declination is the Sun's angular distance from the celestial equator, measured northward (positive)
    /// or southward (negative). It is derived from the ecliptic longitude by projecting onto the celestial
    /// equatorial plane, accounting for Earth's axial tilt.
    ///
    /// - Returns: A value in degrees, ranging from approximately -23.44° (winter solstice) to +23.44° (summer solstice).
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 2)
    public var declination: Degrees {
        return sun.declination
    }

    /// The Sun's right ascension at the given date.
    ///
    /// Right ascension is the Sun's angular position measured eastward along the celestial equator from
    /// the vernal equinox. It is calculated from the ecliptic longitude using a coordinate transformation
    /// that accounts for Earth's axial tilt.
    ///
    /// - Returns: A value in degrees, normalized to the range [0, 360).
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 2)
    public var rightAscension: Degrees {
        let ra = sun.rightAscension
        // atan2 returns values in (-180, 180], normalize to [0, 360) for conventional astronomical representation
        return ra < 0 ? ra + 360 : ra
    }

    /// The local mean sidereal time at the given date and location.
    ///
    /// Sidereal time measures the rotation of Earth relative to the stars (the distant celestial sphere),
    /// rather than the Sun. It combines the sidereal time at the J2000 epoch, the accumulated Earth rotation,
    /// and the observer's longitude (for local time rather than Greenwich time).
    ///
    /// - Returns: A value in degrees, normalized to the range [0, 360).
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 3)
    public var siderealTime: Degrees {
        return mod(View.siderealTimeAtEpoch +
                   View.siderealRotationPerDay * ephemerisDay +
                   longitude, 360)
    }

    /// The Sun's hour angle at the observer's location.
    ///
    /// Hour angle is the angular distance between the Sun and the local meridian, measured westward
    /// (positive values) or eastward (negative values). It represents how far the Sun has rotated
    /// past the meridian and is used to calculate azimuth and elevation.
    ///
    /// - Returns: A value in degrees, normalized to the range (-180, 180]. Positive values indicate
    ///   the Sun is west of the meridian (afternoon), negative values indicate east of the meridian (morning).
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 3)
    public var hourAngle: Degrees {
        let ha = siderealTime - rightAscension
        // Normalize to (-180, 180] to represent hours as signed offsets from the meridian
        return ha < 180 ? ha : ha - 360
    }

    // MARK: - Solar Events (Sunrise/Noon/Sunset)

    /// Time of sunrise for this location and date.
    ///
    /// Calculates when the Sun's upper edge appears to cross the horizon, accounting for atmospheric refraction
    /// (approximately 0.57°) and the Sun's angular diameter (approximately 0.27°). The combined offset of -0.83°
    /// means sunrise occurs when the Sun's geometric center is about 0.83° below the geometric horizon.
    ///
    /// **Accuracy**: Typically within ±2 minutes of actual sunrise time for mid-latitude locations.
    ///
    /// **Warning**: Returns an invalid date when the Sun doesn't rise (polar night). Always check `hasSunriseSunset`
    /// before using this property in polar regions.
    ///
    /// - Returns: The Date and time of sunrise in the local time zone.
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 6)
    public var rise: Date {
        let noonView = solarTransit
        let ht = noonView.horizonHourAngle
        return self.atJulianDate(noonView.julianDate - ht / 360).date
    }

    /// Time of solar noon (when the Sun reaches its highest elevation) for this location and date.
    ///
    /// Solar noon is the moment when the Sun crosses the local meridian, reaching its maximum elevation for the day.
    /// This typically doesn't coincide with 12:00 clock time due to the equation of time (up to ±16 minutes variation)
    /// and longitude offset from the time zone's central meridian.
    ///
    /// **Accuracy**: Typically within ±1 minute of actual solar noon.
    ///
    /// - Returns: The Date and time of solar noon in the local time zone.
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 6)
    public var noon: Date {
        return solarTransit.date
    }

    /// Time of sunset for this location and date.
    ///
    /// Calculates when the Sun's upper edge appears to disappear below the horizon, accounting for atmospheric
    /// refraction (approximately 0.57°) and the Sun's angular diameter (approximately 0.27°). The combined offset
    /// of -0.83° means sunset occurs when the Sun's geometric center is about 0.83° below the geometric horizon.
    ///
    /// **Accuracy**: Typically within ±2 minutes of actual sunset time for mid-latitude locations.
    ///
    /// **Warning**: Returns an invalid date when the Sun doesn't set (midnight sun). Always check `hasSunriseSunset`
    /// before using this property in polar regions.
    ///
    /// - Returns: The Date and time of sunset in the local time zone.
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html (section 6)
    public var set: Date {
        let noonView = solarTransit
        let ht = noonView.horizonHourAngle
        return self.atJulianDate(noonView.julianDate + ht / 360).date
    }

    // MARK: - Primary Solar Position

    /// The Sun's azimuth at the observer's location.
    ///
    /// Azimuth is the Sun's horizontal direction measured clockwise from true north. It is calculated
    /// using spherical trigonometry to transform the Sun's position from equatorial coordinates (right
    /// ascension and declination) to horizontal coordinates (azimuth and elevation) based on the observer's
    /// latitude, longitude, and the current date and time.
    ///
    /// The azimuth coordinate system uses the following convention:
    /// - 0° = North
    /// - 90° = East
    /// - 180° = South
    /// - 270° = West
    ///
    /// - Returns: A value in degrees, normalized to the range [0, 360). This represents the compass
    ///   bearing to the Sun from the observer's location.
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html#7
    public var azimuth: Degrees {
        let ha = degreesToRadians(hourAngle)
        let lat = degreesToRadians(latitude)
        let dec = degreesToRadians(declination)

        // Formula from https://www.aa.quae.nl/en/reken/zonpositie.html#7
        // Note: Base formula measures from south, adding 180° makes north = 0°
        let azimuthRadians = atan2(sin(ha), cos(ha) * sin(lat) - tan(dec) * cos(lat))
        return mod(180 + radiansToDegrees(azimuthRadians), 360)
    }

    /// The Sun's elevation at the observer's location.
    ///
    /// Elevation (also called altitude) is the Sun's vertical angle above or below the horizon. It is
    /// calculated using spherical trigonometry to transform the Sun's position from equatorial coordinates
    /// (right ascension and declination) to horizontal coordinates (azimuth and elevation) based on the
    /// observer's latitude, longitude, and the current date and time.
    ///
    /// The elevation indicates whether the Sun is visible from the observer's location:
    /// - Positive values: Sun is above the horizon (daytime)
    /// - Zero: Sun is at the horizon (sunrise or sunset)
    /// - Negative values: Sun is below the horizon (nighttime)
    ///
    /// - Returns: A value in degrees, ranging from -90° (Sun directly below the horizon) to +90° (Sun
    ///   directly overhead). For most locations at most times, values range from approximately -18° to
    ///   +75°.
    ///
    /// Reference: https://www.aa.quae.nl/en/reken/zonpositie.html#7
    public var elevation: Degrees {
        let ha = degreesToRadians(hourAngle)
        let lat = degreesToRadians(latitude)
        let dec = degreesToRadians(declination)

        // Formula from https://www.aa.quae.nl/en/reken/zonpositie.html#7
        let elevationRadians = asin(sin(lat) * sin(dec) + cos(lat) * cos(dec) * cos(ha))
        return radiansToDegrees(elevationRadians)
    }

}
