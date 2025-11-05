# SunSector Swift Port - Implementation Checklist

> **Original TypeScript code**: `sun-sector/`
>
> **Test Porting Principle**: Only port tests for actual business logic and calculations. Do NOT port tests for trivial Foundation wrappers or tests that would pass before implementation.

## Test Porting Phase (TDD Setup)

**Port calculation validation tests from TypeScript, verify they fail**

- [x] Create `Tests/SunSectorTests/AngleTests.swift` (empty file)
- [x] Create `Tests/SunSectorTests/ViewTests.swift` (empty file)
- [x] Define `ExpectedPrecision` struct in `ViewTests.swift` with tolerance values from `sun-sector/tests/sun-sector.ts`
- [x] Port View calculation tests from `sun-sector/tests/sun-sector.ts` for "Hemphill, TX" location
- [x] Port View calculation tests for "Philadelphia, PA" location
- [x] Port View calculation tests for "Kyiv, Ukraine" location (with corrected sidereal time calculation)
- [x] Verify all ported tests fail with compilation errors (no types exist yet)
- [x] Document test data sources (NREL calculator) in test file comments
- [x] Create `Tests/SunSectorTests/TestFixtures.swift` with structured test location data

---

## Phase 0: Project Setup

- [ ] Verify Swift version is 5.9+ with `swift --version`
- [ ] Create `Package.swift` with Swift 5.9+ tools version
- [ ] Configure package targets (SunSector library, SunSectorTests test target)
- [ ] Set platform requirements in Package.swift (iOS 13+, macOS 10.15+, watchOS 6+, tvOS 13+)
- [ ] Create directory: `Sources/SunSector/`
- [ ] Create directory: `Tests/SunSectorTests/`
- [ ] Create `Sources/SunSector/View.swift` (empty file)
- [ ] Create `Sources/SunSector/Angles.swift` (empty file)
- [ ] Add `README.md` with basic project description and reference to original library
- [ ] Add `LICENSE.md` with 3-clause BSD license from original project
- [ ] Create `.gitignore` for Swift projects (include .swiftpm, .build, etc.)
- [ ] Initialize git repository
- [ ] Verify package builds with `swift build`
- [ ] Verify tests compile with `swift test` (expect no tests to run yet)
- [ ] Verify package metadata with `swift package dump-package`

---

## Phase 1: Angle Types

**Add Swift-specific tests, then implement to make tests pass**

### Swift-Specific Tests
- [ ] Add test for Degrees → Radians → Degrees round-trip conversion
- [ ] Add test for Radians → Degrees → Radians round-trip conversion
- [ ] Add test for angle conversions with edge cases (0, 180, 360, -180, negative values)
- [ ] Add test for Degrees numeric operators (+, -, *, /)
- [ ] Add test for Degrees Comparable conformance (sorting, <, >, etc.)
- [ ] Add test for Degrees Equatable conformance
- [ ] Add test for Degrees CustomStringConvertible output format
- [ ] Add test for Radians CustomStringConvertible output format
- [ ] Add test for Degrees ExpressibleByFloatLiteral and ExpressibleByIntegerLiteral

### Implementation
- [ ] Implement `Degrees` struct with `value: Double` property
- [ ] Add `@frozen` attribute to Degrees
- [ ] Implement Degrees `init(_ value: Double)` initializer
- [ ] Implement Degrees `Sendable` conformance
- [ ] Implement Degrees `Equatable` conformance
- [ ] Implement Degrees `Hashable` conformance
- [ ] Implement Degrees `Comparable` conformance with `<` operator
- [ ] Implement Degrees `Codable` conformance
- [ ] Implement Degrees `CustomStringConvertible` (format: "value°")
- [ ] Implement Degrees `ExpressibleByFloatLiteral`
- [ ] Implement Degrees `ExpressibleByIntegerLiteral`
- [ ] Implement Degrees numeric operators: `+`, `-`, `*`, `/`
- [ ] Implement Degrees `radians` computed property with conversion formula
- [ ] Implement `Radians` struct with `value: Double` property
- [ ] Add `@frozen` attribute to Radians
- [ ] Implement Radians `init(_ value: Double)` initializer
- [ ] Implement Radians protocol conformances (Sendable, Equatable, Hashable, Comparable, Codable)
- [ ] Implement Radians `CustomStringConvertible` (format: "value rad")
- [ ] Implement Radians `degrees` computed property with conversion formula
- [ ] Implement type-safe math utilities: `sin`, `cos`, `tan` (Radians → Double)
- [ ] Implement type-safe math utilities: `asin`, `acos`, `atan2` (Double → Radians)
- [ ] Implement `mod(_ m: Double, _ n: Double) -> Double` utility function
- [ ] Verify Degrees round-trip conversion tests pass
- [ ] Verify Degrees numeric operator tests pass
- [ ] Verify Degrees protocol conformance tests pass (Equatable, Comparable, Codable, etc.)
- [ ] Verify Radians protocol conformance tests pass
- [ ] Verify angle edge case tests pass
- [ ] Verify literal expression tests pass for Degrees

---

## Phase 2: View Foundation

**Add Swift-specific tests, then implement to make tests pass**

### Swift-Specific Tests
- [ ] Add test for View initialization with default date (`Date()`)
- [ ] Add test for View latitude boundary values (-90° and 90° should succeed)
- [ ] Add test for View latitude validation precondition (< -90° or > 90° should fail)
- [ ] Add test for `.at()` method returns new View with same location, different time
- [ ] Add test for `.atJulianDate()` method with round-trip (Date → JulianDate → Date)
- [ ] Add test for Julian date ↔ Date conversions are reversible
- [ ] Add test for unixTime matches Date.timeIntervalSince1970

### Implementation
- [ ] Add `typealias JulianDate = Double` to Angles.swift or View.swift
- [ ] Implement `View` struct with stored properties (latitude, longitude, date)
- [ ] Add `@frozen` attribute to View
- [ ] Implement View `init(latitude:longitude:at:)` with latitude validation precondition
- [ ] Add default parameter `at date: Date = Date()` to initializer
- [ ] Implement `Sendable` conformance for View
- [ ] Add private time conversion constants (msPerDay, unixEpochJulianDate, y2kJulianDate, terrestrialTime)
- [ ] Implement `unixTime` computed property
- [ ] Implement `julianDate` computed property with Unix epoch → Julian date conversion
- [ ] Implement `ephemerisDay` computed property (days since J2000.0 epoch)
- [ ] Implement `.at(_ date: Date) -> View` method
- [ ] Implement `.atJulianDate(_ jd: JulianDate) -> View` method with Julian → Date conversion
- [ ] Verify View initialization tests pass (default date, boundary values, validation)
- [ ] Verify time conversion round-trip tests pass
- [ ] Verify unixTime property test passes
- [ ] Verify ported julianDate tests pass (Hemphill, Philadelphia, Kyiv)
- [ ] Verify ported ephemerisDay tests pass (all three locations)

---

## Phase 3: Solar Position Calculations

**Add Swift-specific tests, then implement calculations to make tests pass**

### Swift-Specific Tests
- [ ] Add test for mean anomaly range normalization [0, 360)
- [ ] Add test for mean anomaly wrapping (e.g., 360.1° → 0.1°)
- [ ] Add test for equationOfCenter has reasonable bounds (sanity check)
- [ ] Add test for trueAnomaly = meanAnomaly + equationOfCenter relationship
- [ ] Add test for ecliptic longitude range normalization [0, 360)
- [ ] Add test for declination range [-90, 90]
- [ ] Add test for right ascension range [0, 360)
- [ ] Add test for calculations are deterministic (same inputs = same outputs)

### Implementation
- [ ] Add astronomical constants to View: axialTilt, epochMeanAnomaly, meanAngularMotion, argumentOfPerihelion (per spec section 4.5)
- [ ] Verify constants match spec values exactly
- [ ] Implement `meanAnomaly` computed property
- [ ] Verify ported meanAnomaly tests pass (Hemphill, Philadelphia, Kyiv)
- [ ] Implement `equationOfCenter` computed property
- [ ] Implement `trueAnomaly` computed property
- [ ] Verify trueAnomaly = meanAnomaly + equationOfCenter relationship test passes
- [ ] Implement `eclipticLongitude` computed property
- [ ] Verify ported eclipticLongitude tests pass (all three locations)
- [ ] Implement `declination` computed property
- [ ] Verify ported declination tests pass (all three locations)
- [ ] Implement `rightAscension` computed property
- [ ] Verify ported rightAscension tests pass (all three locations)
- [ ] Implement `siderealTime` computed property
- [ ] Verify ported siderealTime tests pass (all three locations)
- [ ] Implement `hourAngle` computed property
- [ ] Verify ported hourAngle tests pass (all three locations)
- [ ] Verify all Phase 3 Swift-specific tests pass

---

## Phase 4: Observer Angles

**Add Swift-specific tests, then implement to make tests pass**

### Swift-Specific Tests
- [ ] Add test for azimuth range is [0, 360)
- [ ] Add test for elevation range is [-90, 90]
- [ ] Add test for azimuth/elevation at different times of day (sunrise, noon, sunset)
- [ ] Add test for azimuth changes monotonically during daylight hours
- [ ] Add test for azimuth/elevation formulas (verify atan2 calculations from hourAngle, declination, latitude)

### Implementation
- [ ] Implement `azimuth` computed property using atan2(sin(hourAngle), cos(hourAngle)*sin(latitude) - tan(declination)*cos(latitude))
- [ ] Verify ported azimuth tests pass for all three locations (Hemphill, Philadelphia, Kyiv) in ViewTests.swift
- [ ] Verify Swift-specific azimuth range test passes
- [ ] Implement `elevation` computed property using asin(sin(latitude)*sin(declination) + cos(latitude)*cos(declination)*cos(hourAngle))
- [ ] Verify ported elevation tests pass for all three locations in ViewTests.swift
- [ ] Verify Swift-specific elevation range test passes
- [ ] Verify all observer angle tests meet precision requirements (ExpectedPrecision.azimuth = 0.5°, elevation = 0.5°)

---

## Phase 5: Solar Events

**Add Swift-specific tests, then implement to make tests pass**

### Swift-Specific Tests
- [ ] Add test for noon is highest elevation point of day (sample multiple hours)
- [ ] Add test for elevation at rise ≈ 0° (within 1° tolerance)
- [ ] Add test for elevation at set ≈ 0° (within 1° tolerance)
- [ ] Add test for rise < noon < set (time ordering for mid-latitudes)
- [ ] Add test for day length at equator ≈ 12 hours (within 30 minutes)
- [ ] Add test for `hasSunriseSunset` returns true for mid-latitude locations (40° N)
- [ ] Add test for `hasSunriseSunset` returns false for Arctic Circle in winter (latitude 67° N, December)
- [ ] Add test for `hasSunriseSunset` returns false for Arctic Circle in summer (midnight sun condition)
- [ ] Add test for horizonHourAngle calculation validation: abs(sin(declination)/cos(latitude)) <= 1.0
- [ ] Add test for rise/set calculations when horizonHourAngle is valid

### Implementation
- [ ] Implement `equationOfTime` computed property using formula from spec
- [ ] Verify ported equationOfTime tests pass for all three locations (Hemphill, Philadelphia, Kyiv)
- [ ] Implement `solarTransit` private computed property (days since J2000 epoch)
- [ ] Implement `horizonHourAngle` computed property using acos(-tan(latitude) * tan(declination))
- [ ] Implement `hasSunriseSunset` computed property: returns abs(sin(declination.radians.value) / cos(latitude.radians.value)) <= 1.0
- [ ] Verify `hasSunriseSunset` test passes for mid-latitude (should be true)
- [ ] Verify `hasSunriseSunset` test passes for Arctic winter (should be false)
- [ ] Verify `hasSunriseSunset` test passes for Arctic summer (should be false)
- [ ] Implement `noon` computed property using solarTransit + equationOfTime
- [ ] Verify ported noon tests pass for all three locations (within 60 second tolerance)
- [ ] Verify Swift-specific noon invariant test passes
- [ ] Implement `rise` computed property using noon - horizonHourAngle conversion to time
- [ ] Verify ported rise tests pass for all three locations (within 90 second tolerance)
- [ ] Verify elevation at rise test passes (≈ 0°)
- [ ] Implement `set` computed property using noon + horizonHourAngle conversion to time
- [ ] Verify ported set tests pass for all three locations (within 90 second tolerance)
- [ ] Verify elevation at set test passes (≈ 0°)
- [ ] Verify time ordering test passes (rise < noon < set)
- [ ] Verify all solar event tests pass for all three test locations

---

## Phase 6: Enhanced Testing

**Add comprehensive test coverage**

### Round-Trip and Conversion Tests
- [ ] Add parametric test: Degrees ↔ Radians conversions are reversible for range [-360, 360] by 15° steps
- [ ] Add parametric test: Julian date ↔ Date conversions are reversible for date range (1970-2100)
- [ ] Add test: Degrees Codable encoding/decoding round-trip
- [ ] Add test: Radians Codable encoding/decoding round-trip

### Invariant Tests
- [ ] Add invariant test: Noon is always highest elevation of the day (sample 24 hours at 1-hour intervals)
- [ ] Add invariant test: Azimuth always in range [0, 360) for 100 random date/location combinations
- [ ] Add invariant test: Elevation always in range [-90, 90] for 100 random date/location combinations
- [ ] Add invariant test: For mid-latitudes, rise.elevation ≈ 0, noon.elevation > 0, set.elevation ≈ 0

### Edge Case Tests
- [ ] Add edge case test: Equator location (0° lat) on March equinox (day length ≈ 12 hours)
- [ ] Add edge case test: Equator location on September equinox
- [ ] Add edge case test: North pole (90° N) in summer solstice (midnight sun, hasSunriseSunset = false)
- [ ] Add edge case test: South pole (90° S) in winter solstice (polar night, hasSunriseSunset = false)
- [ ] Add edge case test: Arctic circle (66.5° N) edge cases
- [ ] Add edge case test: Invalid latitude > 90 triggers precondition failure
- [ ] Add edge case test: Invalid latitude < -90 triggers precondition failure
- [ ] Add edge case test: Longitude edge values (-180°, 0°, 180°) produce valid results
- [ ] Add edge case test: Date at Unix epoch (1970-01-01)
- [ ] Add edge case test: Date far in future (2100-12-31)
- [ ] Add edge case test: Angle arithmetic with negative values
- [ ] Add edge case test: Angle arithmetic with values > 360°

### Performance Tests
- [ ] Add performance test: Calculate azimuth/elevation for 1000 positions (should complete < 100ms)
- [ ] Add performance test: Calculate rise/noon/set for 1000 dates (should complete < 200ms)

### Verification
- [ ] Run all enhanced tests with `swift test`
- [ ] Verify all parametric conversion tests pass
- [ ] Verify all invariant tests pass for test dataset
- [ ] Verify all edge case tests pass or properly handle invalid input
- [ ] Verify performance tests meet time targets on development machine

---

## Phase 7: Documentation & Polish

**Add comprehensive documentation**

### Type Documentation (Angles.swift)
- [ ] Add DocC comment to `Degrees` struct with overview and usage example
- [ ] Add DocC comment to `Degrees.value` property
- [ ] Add DocC comment to `Degrees.radians` computed property with conversion formula
- [ ] Add DocC comment to `Degrees.init(_:)` initializer
- [ ] Add DocC comment to `Radians` struct with overview
- [ ] Add DocC comment to `Radians.value` property
- [ ] Add DocC comment to `Radians.degrees` computed property
- [ ] Add DocC comment to `Radians.init(_:)` initializer
- [ ] Add DocC comments to math utility functions: `sin`, `cos`, `tan`, `asin`, `acos`, `atan2`, `mod`
- [ ] Add DocC comment explaining why these wrappers exist (type safety)

### View Type Documentation (View.swift)
- [ ] Add DocC comment to `View` struct with overview, algorithm reference, and accuracy statement
- [ ] Add DocC comment to `View.init(latitude:longitude:at:)` with parameter descriptions and precondition note
- [ ] Add DocC comment to `View.latitude` property
- [ ] Add DocC comment to `View.longitude` property
- [ ] Add DocC comment to `View.date` property
- [ ] Add DocC comment to `View.at(_:)` method with usage example
- [ ] Add DocC comment to `View.atJulianDate(_:)` method
- [ ] Add DocC comment to `View.azimuth` property with definition (clockwise from north)
- [ ] Add DocC comment to `View.elevation` property with definition (angle above horizon)
- [ ] Add DocC comment to `View.rise` property with accuracy note (±2 minutes)
- [ ] Add DocC comment to `View.noon` property with accuracy note (±1 minute)
- [ ] Add DocC comment to `View.set` property with accuracy note (±2 minutes)
- [ ] Add DocC comment to `View.hasSunriseSunset` property explaining polar day/night conditions and usage pattern

### Intermediate Calculation Documentation
- [ ] Add DocC comment to `View.julianDate` property with definition
- [ ] Add DocC comment to `View.ephemerisDay` property with J2000 reference
- [ ] Add DocC comment to `View.meanAnomaly` property
- [ ] Add DocC comment to `View.equationOfCenter` property
- [ ] Add DocC comment to `View.trueAnomaly` property
- [ ] Add DocC comment to `View.eclipticLongitude` property
- [ ] Add DocC comment to `View.declination` property with definition
- [ ] Add DocC comment to `View.rightAscension` property
- [ ] Add DocC comment to `View.siderealTime` property
- [ ] Add DocC comment to `View.hourAngle` property with definition
- [ ] Add DocC comment to `View.equationOfTime` property with units (fractional days)
- [ ] Add DocC comment to `View.horizonHourAngle` property with note about polar regions
- [ ] Add note in intermediate calculation section: "These properties expose calculation steps for debugging and educational purposes"

### Code Organization (MARK comments)
- [ ] Add `// MARK: - Time Operations` before `at(_:)` and `atJulianDate(_:)`
- [ ] Add `// MARK: - Time Representations` before `unixTime`, `julianDate`, `ephemerisDay`
- [ ] Add `// MARK: - Primary Solar Position` before `azimuth` and `elevation`
- [ ] Add `// MARK: - Solar Events` before `rise`, `noon`, `set`, `hasSunriseSunset`
- [ ] Add `// MARK: - Intermediate Calculations` before all intermediate properties
- [ ] Add `// MARK: - Internal` before private properties

### DocC Catalog
- [ ] Create directory: `Sources/SunSector/Documentation.docc/`
- [ ] Create `Sources/SunSector/Documentation.docc/SunSector.md` with module overview
- [ ] Add "Getting Started" section with basic usage example
- [ ] Add "Understanding Solar Position" section explaining azimuth and elevation
- [ ] Add "Solar Events" section explaining rise/noon/set calculations
- [ ] Add "Accuracy and Limitations" section documenting precision bounds
- [ ] Add "Polar Regions" section explaining `hasSunriseSunset` and when calculations are invalid
- [ ] Add "Intermediate Calculations" section explaining educational/debugging properties
- [ ] Add "Algorithm Reference" section linking to source material (Astronomy Answers)
- [ ] Add code example: Basic position calculation
- [ ] Add code example: Checking sunrise/sunset times
- [ ] Add code example: Handling polar regions with `hasSunriseSunset`
- [ ] Add code example: Calculating position at multiple times

### README Updates
- [ ] Update README.md with Swift Package Manager installation instructions
- [ ] Add "Quick Start" section with basic example matching spec section 5
- [ ] Add "Features" section listing key capabilities
- [ ] Add "Accuracy" section with precision bounds from spec
- [ ] Add "Credits" section referencing original TypeScript library and algorithm source
- [ ] Add link to generated documentation (if hosted)
- [ ] Add "License" section with BSD license reference

### Final Documentation Build
- [ ] Generate documentation with `swift package generate-documentation` (or `xcodebuild docbuild`)
- [ ] Review generated documentation in DocC viewer for completeness
- [ ] Verify all public APIs have documentation
- [ ] Verify code examples in DocC compile and run correctly
- [ ] Verify documentation links work correctly
- [ ] Check for any missing parameter documentation warnings

---

## Notes

- **Test-Driven Development**: Each phase adds Swift-specific tests first, then implements functionality
- **Ported Tests**: Tests from `sun-sector/` validate compatibility with original TypeScript implementation
- **Validation**: All tests must pass within precision tolerances defined in spec
