# SunSector Swift Port - Implementation Checklist

> **Original TypeScript code**: `sun-sector/` -- **THE ENTIRE TYPESCRIPT CODEBASE IS IN THAT DIRECTORY**
>
> **Test Porting Principle**: Only port tests for actual business logic and calculations. Do NOT port tests for trivial Foundation wrappers or tests that would pass before implementation.

## Test Porting Phase (TDD Setup)

**Port calculation validation tests from TypeScript, verify they fail**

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

- [x] Verify Swift version is 5.9+ with `swift --version` (6.0.2 ✓)
- [x] Create `Package.swift` with Swift 5.9+ tools version
- [x] Configure package targets (SunSector library, SunSectorTests test target)
- [x] Set platform requirements in Package.swift (iOS 13+, macOS 10.15+, watchOS 6+, tvOS 13+)
- [x] Create directory: `Sources/SunSector/`
- [x] Create directory: `Tests/SunSectorTests/`
- [x] Create `Sources/SunSector/View.swift` (empty file)
- [x] Create `Sources/SunSector/Angles.swift` (renamed from Math.swift)
- [x] Add `README.md` with basic project description and reference to original library
- [x] Add `LICENSE.md` with 3-clause BSD license from original project
- [x] Create `.gitignore` for Swift projects (include .swiftpm, .build, etc.)
- [x] Initialize git repository
- [x] Verify package builds with `swift build`
- [x] Verify tests compile with `swift test` (expect no tests to run yet)
- [x] Verify package metadata with `swift package dump-package`

---

## Phase 1: Type Aliases and Math Utilities

**Simple type aliases and conversion functions**

### Implementation
- [x] Add `typealias Degrees = Double` to Angles.swift
- [x] Add `typealias Radians = Double` to Angles.swift
- [x] Add `typealias JulianDate = Double` to Angles.swift
- [x] Implement `degreesToRadians(_ degrees: Degrees) -> Radians` function
- [x] Implement `radiansToDegrees(_ radians: Radians) -> Degrees` function
- [x] Implement `mod(_ m: Double, _ n: Double) -> Double` utility function
- [x] Added comprehensive tests for mod() including fractional values
- [x] Added inline documentation to all public APIs
- [x] Verify package builds with `swift build` - all 10 AngleTests pass

---

## Phase 2: View Foundation

**Add Swift-specific tests, then implement to make tests pass**

### Swift-Specific Tests
- [x] Add test for View initialization with default date (`Date()`)
- [x] Add test for View latitude boundary values (-90° and 90° should succeed)
- [x] Add test for View latitude validation precondition (documented as skipped - XCTest limitation)
- [x] Add test for `.at()` method returns new View with same location, different time
- [x] Add test for `.atJulianDate()` method correctness with known Julian dates
- [x] Add test for `.atJulianDate()` method with round-trip (Date → JulianDate → Date)
- [x] Add test for Julian date ↔ Date conversions are reversible
- [x] Add test for unixTime matches Date.timeIntervalSince1970

### Implementation
- [x] Implement `View` struct with stored properties (latitude, longitude, date)
- [x] Add `@frozen` attribute to View
- [x] Implement View `init(latitude:longitude:at:)` with latitude validation precondition
- [x] Add default parameter `at date: Date = Date()` to initializer
- [x] Implement `Sendable` conformance for View
- [x] Add private time conversion constants (msPerDay, unixEpochJulianDate, y2kJulianDate, terrestrialTime)
- [x] Implement `unixTime` computed property (returns Double in milliseconds)
- [x] Implement `julianDate` computed property with Unix epoch → Julian date conversion
- [x] Implement `ephemerisDay` computed property (days since J2000.0 epoch)
- [x] Implement `.at(_ date: Date) -> View` method
- [x] Implement `.atJulianDate(_ jd: JulianDate) -> View` method with Julian → Date conversion
- [x] Add comprehensive DocC documentation for all public APIs
- [x] Refactor TestFixtures.swift to use ISO 8601 date strings (corrects timezone bugs)
- [x] Verify View initialization tests pass (default date, boundary values)
- [x] Verify time conversion round-trip tests pass
- [x] Verify unixTime property test passes
- [x] Verify ported julianDate tests pass (Hemphill, Philadelphia, Kyiv)
- [x] Verify ported ephemerisDay tests pass (all three locations)

---

## Phase 3: Solar Position Calculations

**Add Swift-specific tests, then implement calculations to make tests pass**

### Swift-Specific Tests
- [x] Add test for mean anomaly range normalization [0, 360)
- [x] Add test for mean anomaly wrapping (e.g., 360.1° → 0.1°)
- [x] Add test for equationOfCenter has reasonable bounds (sanity check)
- [x] Add test for trueAnomaly = meanAnomaly + equationOfCenter relationship
- [x] Add test for ecliptic longitude range normalization [0, 360)
- [x] Add test for declination range [-90, 90]
- [x] Add test for right ascension range [0, 360)
- [x] Add test for calculations are deterministic (same inputs = same outputs)

### Implementation
- [x] Add astronomical constants to View: axialTilt, epochMeanAnomaly, meanAngularMotion, argumentOfPerihelion (per spec section 4.5)
- [x] Verify constants match spec values exactly
- [x] Implement `meanAnomaly` computed property
- [x] Verify ported meanAnomaly tests pass (Hemphill, Philadelphia, Kyiv)
- [x] Implement `equationOfCenter` computed property
- [x] Implement `trueAnomaly` computed property
- [x] Verify trueAnomaly = meanAnomaly + equationOfCenter relationship test passes
- [x] Implement `eclipticLongitude` computed property
- [x] Verify ported eclipticLongitude tests pass (all three locations)
- [x] Implement `declination` computed property
- [x] Verify ported declination tests pass (all three locations)
- [x] Implement `rightAscension` computed property
- [x] Verify ported rightAscension tests pass (all three locations)
- [x] Implement `siderealTime` computed property
- [x] Verify ported siderealTime tests pass (all three locations)
- [x] Implement `hourAngle` computed property
- [x] Verify ported hourAngle tests pass (all three locations)
- [x] Verify all Phase 3 Swift-specific tests pass

---

## Phase 4: Observer Angles

**Add Swift-specific tests, then implement to make tests pass**

### Swift-Specific Tests
- [x] Add test for azimuth range is [0, 360)
- [x] Add test for elevation range is [-90, 90]
- [x] Add test for azimuth/elevation at different times of day (sunrise, noon, sunset) - requires Phase 5 implementation
- [x] Add test for azimuth changes monotonically during daylight hours - requires Phase 5 implementation
- [x] Add test for azimuth/elevation formulas (verify atan2 calculations from hourAngle, declination, latitude)

### Implementation
- [x] Implement `azimuth` computed property using atan2(sin(hourAngle), cos(hourAngle)*sin(latitude) - tan(declination)*cos(latitude))
- [x] Verify ported azimuth tests pass for all three locations (Hemphill, Philadelphia, Kyiv) in ViewTests.swift
- [x] Verify Swift-specific azimuth range test passes
- [x] Implement `elevation` computed property using asin(sin(latitude)*sin(declination) + cos(latitude)*cos(declination)*cos(hourAngle))
- [x] Verify ported elevation tests pass for all three locations in ViewTests.swift
- [x] Verify Swift-specific elevation range test passes
- [x] Verify all observer angle tests meet precision requirements (ExpectedPrecision.azimuth = 0.5°, elevation = 0.5°)
- [x] Add comprehensive DocC documentation for azimuth and elevation properties

---

## Phase 5: Solar Events

**Add Swift-specific tests, then implement to make tests pass**

### Swift-Specific Tests
- [x] Add test for noon is highest elevation point of day (sample multiple hours)
- [x] Add test for elevation at rise ≈ -0.83° (accounting for atmospheric refraction)
- [x] Add test for elevation at set ≈ -0.83° (accounting for atmospheric refraction)
- [x] Add test for rise < noon < set (time ordering for mid-latitudes)
- [x] Add test for day length at equator ≈ 12 hours (within 30 minutes)
- [x] Add test for `hasSunriseSunset` returns true for mid-latitude locations (using Philadelphia fixture)
- [x] Add test for `hasSunriseSunset` returns false for high Arctic in winter (latitude 80° N, December - polar night)
- [x] Add test for `hasSunriseSunset` returns false for high Arctic in summer (latitude 80° N, June - midnight sun)
- [x] Add test for horizonHourAngle calculation validation (verifies not NaN when hasSunriseSunset is true)
- [x] Add test for rise/set calculations when horizonHourAngle is valid

### Implementation
- [x] Implement `equationOfTime` computed property using formula from spec
- [x] Verify ported equationOfTime tests pass for all three locations (Hemphill, Philadelphia, Kyiv)
- [x] Implement `solarTransit` private computed property (returns View at solar noon)
- [x] Implement `horizonHourAngleArgument` private helper (eliminates code duplication)
- [x] Implement `horizonHourAngle` computed property using acos formula
- [x] Implement `hasSunriseSunset` computed property (validates acos argument in range [-1, 1])
- [x] Verify `hasSunriseSunset` test passes for mid-latitude (should be true)
- [x] Verify `hasSunriseSunset` test passes for high Arctic winter (should be false)
- [x] Verify `hasSunriseSunset` test passes for high Arctic summer (should be false)
- [x] Implement `noon` computed property using solarTransit date
- [x] Verify ported noon tests pass for all three locations (within 60 second tolerance)
- [x] Verify Swift-specific noon invariant test passes
- [x] Implement `rise` computed property using noon - horizonHourAngle conversion to time
- [x] Verify ported rise tests pass for all three locations (within 90 second tolerance)
- [x] Verify elevation at rise test passes (≈ -0.83°)
- [x] Implement `set` computed property using noon + horizonHourAngle conversion to time
- [x] Verify ported set tests pass for all three locations (within 90 second tolerance)
- [x] Verify elevation at set test passes (≈ -0.83°)
- [x] Verify time ordering test passes (rise < noon < set)
- [x] Verify all solar event tests pass for all three test locations (81 tests pass)

---

## Phase 6: Enhanced Testing

**Add comprehensive test coverage**

### Round-Trip and Conversion Tests
- [ ] Add parametric test: degreesToRadians/radiansToDegrees conversions are reversible for range [-360, 360] by 15° steps
- [ ] Add parametric test: Julian date ↔ Date conversions are reversible for date range (1970-2100)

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

### Type Documentation (Math.swift)
- [ ] Add DocC comment to `Degrees` typealias explaining it represents angles in degrees
- [ ] Add DocC comment to `Radians` typealias explaining it represents angles in radians
- [ ] Add DocC comment to `JulianDate` typealias explaining it represents days since January 1, 4713 BCE
- [ ] Add DocC comment to `degreesToRadians(_:)` function with formula
- [ ] Add DocC comment to `radiansToDegrees(_:)` function with formula
- [ ] Add DocC comment to `mod(_:_:)` function explaining its use in angle calculations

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
