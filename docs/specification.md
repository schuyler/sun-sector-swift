# SunSector Swift Port - Technical Specification

## 1. Project Overview

This document specifies the Swift port of the `sun-sector` TypeScript library, which implements solar position calculations (azimuth and elevation) and solar event times (sunrise, solar noon, sunset) for any location on Earth at any given time.

### Source Material

- **Original Library**: [sun-sector](https://github.com/schuyler/sun-sector) (TypeScript)
- **Algorithm Source**: Louis Strous's [Astronomy Answers - Solar Position](https://www.aa.quae.nl/en/reken/zonpositie.html)
- **Validation**: NREL Solar Position Calculator and NOAA Solar Calculator

### Accuracy

The implementation provides:
- Azimuth and elevation within 0.5°
- Solar noon within 1 minute
- Sunrise/sunset times within 2 minutes

This is sufficient for most practical applications but not suited for high-precision astronomical work.

## 2. Goals and Non-Goals

### Goals

- Feature-for-feature port of the TypeScript implementation
- Maintain identical API semantics where Swift conventions allow
- Port all existing unit tests with equivalent validation
- Use Swift best practices and idioms
- Provide comprehensive DocC documentation
- Support all Apple platforms (iOS, macOS, watchOS, tvOS)

### Non-Goals

- Adding new features beyond the TypeScript version
- Improving calculation accuracy
- Supporting alternative astronomical algorithms
- Providing UI components or visualizations
- Configuration of astronomical constants

## 3. Technical Decisions

### 3.1 Swift Version

**Target**: Swift 5.9+

**Rationale**: Provides modern language features while maintaining broad compatibility.

### 3.2 Package Management

**Distribution**: Swift Package Manager (SPM) only

**Rationale**: Modern standard for Swift packages; built into Xcode and Swift toolchain.

### 3.3 Dependencies

**Core**: Foundation framework only

**Rationale**: Provides `Date` type and mathematical functions. Standard dependency for Swift.

### 3.4 Platform Support

**Targets**: iOS 13+, macOS 10.15+, watchOS 6+, tvOS 13+

**Rationale**: Minimum versions supporting modern Swift and Foundation APIs.

### 3.5 Type System

**Value Type**: Use `struct` for `View`

**Rationale**: Immutable data with value semantics. The `.at()` method naturally returns new instances.

**Type Safety**: Distinct `struct` types for `Degrees` and `Radians`

**Rationale**: Compile-time safety preventing unit confusion without heavy syntax overhead.

### 3.6 Numeric Precision

**Type**: `Double` throughout

**Rationale**: Astronomical calculations require precision. Generic floating-point types add complexity without clear benefit.

### 3.7 Error Handling

**Strategy**: Preconditions for clearly invalid inputs (latitude outside ±90°), otherwise accept values

**Rationale**: Keep it simple. This is a mathematical library, not production infrastructure. Matches TypeScript version's approach.

### 3.8 API Visibility

**Public Surface**: Expose all intermediate calculation properties (e.g., `meanAnomaly`, `eclipticLongitude`)

**Rationale**:
- Useful for debugging
- Educational purposes (library based on tutorial)
- Testing intermediate values
- Matches TypeScript version

### 3.9 Testing Framework

**Framework**: XCTest

**Rationale**: Standard for Swift projects; integrates with SPM and Xcode; target is iOS app integration.

### 3.10 Concurrency

**Strategy**: All types conform to `Sendable`

**Rationale**: All types are value types with no references, making `Sendable` conformance trivial. Future-proofs the library for Swift 6 and modern concurrency.

## 4. Architecture

### 4.1 Module Structure

```
SunSector/
├── Sources/
│   └── SunSector/
│       ├── View.swift                // Core View type and calculations
│       ├── Angles.swift              // Degrees/Radians types and math utilities
│       └── Documentation.docc/       // DocC catalog
│           └── SunSector.md          // Module overview
├── Tests/
│   └── SunSectorTests/
│       ├── AngleTests.swift          // Angle type and math tests
│       └── ViewTests.swift           // View calculation tests
├── Package.swift
├── README.md
└── LICENSE.md
```

**Rationale**: Consolidate into fewer files for easier navigation. The library is ~500 lines in TypeScript; 2-3 Swift files is sufficient.

### 4.2 Type Definitions

#### Angle Types (Angles.swift)

```swift
/// Represents an angle measured in degrees
@frozen
public struct Degrees: Sendable, Equatable, Hashable, Codable, Comparable {
    public var value: Double

    @inlinable
    public init(_ value: Double) {
        self.value = value
    }

    /// Convert to radians
    @inlinable
    public var radians: Radians {
        Radians(value * .pi / 180.0)
    }

    // Comparable conformance
    @inlinable
    public static func < (lhs: Degrees, rhs: Degrees) -> Bool {
        lhs.value < rhs.value
    }

    // Numeric operators
    @inlinable
    public static func + (lhs: Degrees, rhs: Degrees) -> Degrees {
        Degrees(lhs.value + rhs.value)
    }

    @inlinable
    public static func - (lhs: Degrees, rhs: Degrees) -> Degrees {
        Degrees(lhs.value - rhs.value)
    }

    @inlinable
    public static func * (lhs: Degrees, rhs: Double) -> Degrees {
        Degrees(lhs.value * rhs)
    }

    @inlinable
    public static func / (lhs: Degrees, rhs: Double) -> Degrees {
        Degrees(lhs.value / rhs)
    }
}

extension Degrees: CustomStringConvertible {
    public var description: String {
        "\(value)°"
    }
}

extension Degrees: ExpressibleByFloatLiteral, ExpressibleByIntegerLiteral {
    public init(floatLiteral value: Double) {
        self.init(value)
    }

    public init(integerLiteral value: Int) {
        self.init(Double(value))
    }
}

/// Represents an angle measured in radians
@frozen
public struct Radians: Sendable, Equatable, Hashable, Codable, Comparable {
    public var value: Double

    @inlinable
    public init(_ value: Double) {
        self.value = value
    }

    /// Convert to degrees
    @inlinable
    public var degrees: Degrees {
        Degrees(value * 180.0 / .pi)
    }

    // Comparable conformance
    @inlinable
    public static func < (lhs: Radians, rhs: Radians) -> Bool {
        lhs.value < rhs.value
    }
}

extension Radians: CustomStringConvertible {
    public var description: String {
        "\(value) rad"
    }
}
```

**Rationale**:
- `@frozen`: Commits to ABI stability, allows performance optimizations
- `@inlinable`: Enables optimizer to eliminate wrapper overhead
- `Sendable`: Future-proof for Swift 6 concurrency
- `Comparable`: Enables range checks and sorting
- `CustomStringConvertible`: Better printing (`print(sun.azimuth)` outputs "126.17°")
- `ExpressibleByFloatLiteral`: Convenience for literals (optional, used carefully)
- Numeric operators: Natural arithmetic on angles

#### Julian Date Type

```swift
public typealias JulianDate = Double
```

**Rationale**: Simple numeric type alias. No need for wrapper type.

### 4.3 Core API

#### View Type (View.swift)

```swift
/// Represents the sun's position as observed from a specific location at a specific time
@frozen
public struct View: Sendable {
    public let latitude: Degrees
    public let longitude: Degrees
    public let date: Date

    /// Create a view for the specified location and time
    /// - Parameters:
    ///   - latitude: Latitude in decimal degrees (negative for south, must be in range [-90, 90])
    ///   - longitude: Longitude in decimal degrees (negative for west)
    ///   - date: Date and time for the calculation (defaults to current time)
    public init(latitude: Degrees, longitude: Degrees, at date: Date = Date()) {
        precondition(latitude.value >= -90 && latitude.value <= 90,
                     "Latitude must be between -90° and 90°, got \(latitude)")
        self.latitude = latitude
        self.longitude = longitude
        self.date = date
    }

    // MARK: - Time Operations

    /// Returns a new view for the same location at a different time
    public func at(_ date: Date) -> View

    /// Returns a new view for the same location at the specified Julian date
    public func atJulianDate(_ jd: JulianDate) -> View

    // MARK: - Time Representations

    public var unixTime: TimeInterval { get }
    public var julianDate: JulianDate { get }
    public var ephemerisDay: JulianDate { get }

    // MARK: - Primary Solar Position (Observer Angles)

    /// Azimuth in degrees, clockwise from due north (0°)
    public var azimuth: Degrees { get }

    /// Elevation in degrees above the horizon (negative if below horizon)
    public var elevation: Degrees { get }

    // MARK: - Solar Events

    /// Time of sunrise for this location and date
    public var rise: Date { get }

    /// Time of solar noon (sun at highest elevation) for this location and date
    public var noon: Date { get }

    /// Time of sunset for this location and date
    public var set: Date { get }

    /// Check if sunrise/sunset are valid for this location and date
    /// Returns false in polar regions during certain times of year when the sun doesn't rise or set
    public var hasSunriseSunset: Bool { get }

    // MARK: - Intermediate Calculations
    // These properties expose intermediate calculation steps for debugging and educational purposes

    public var meanAnomaly: Degrees { get }
    public var equationOfCenter: Degrees { get }
    public var trueAnomaly: Degrees { get }
    public var eclipticLongitude: Degrees { get }
    public var declination: Degrees { get }
    public var rightAscension: Degrees { get }
    public var siderealTime: Degrees { get }
    public var hourAngle: Degrees { get }
    public var equationOfTime: Double { get }
    public var horizonHourAngle: Degrees { get }

    // MARK: - Internal

    private var solarTransit: View { get }
}
```

**Rationale**:
- Direct initializer is more idiomatic than factory function
- Parameter label `at date:` reads naturally: `View(latitude: ..., at: someDate)`
- Precondition validates latitude (programming error if invalid)
- `@frozen` for ABI stability and performance
- `Sendable` for concurrency safety
- MARK comments organize the API surface
- `hasSunriseSunset` validates calculations for polar regions

### 4.4 Mathematical Utilities (Math.swift)

Type-safe wrappers around Foundation math functions:

```swift
public func sin(_ radians: Radians) -> Double
public func cos(_ radians: Radians) -> Double
public func tan(_ radians: Radians) -> Double
public func asin(_ value: Double) -> Radians
public func acos(_ value: Double) -> Radians
public func atan2(y: Double, x: Double) -> Radians
public func mod(_ m: Double, _ n: Double) -> Double
```

### 4.5 Constants

All astronomical constants abstracted into clearly-named static/computed properties:

```swift
extension View {
    private static let msPerDay: Double = 8.64e7
    private static let unixEpochJulianDate: JulianDate = 2440587.5
    private static let y2kJulianDate: JulianDate = 2451545.0
    private static let terrestrialTime: Double = 69184 / msPerDay

    // Astronomical constants
    private static let axialTilt: Degrees = Degrees(23.4393)
    private static let epochMeanAnomaly: Degrees = Degrees(357.5291)
    private static let meanAngularMotion: Double = 0.98560028
    private static let argumentOfPerihelion: Degrees = Degrees(102.9373)
    // ... etc
}
```

## 5. Usage Examples

### Basic Usage

```swift
import SunSector

let sun = View(
    latitude: Degrees(31.34635),
    longitude: Degrees(-93.82015),
    at: Date(timeIntervalSince1970: 1044108540) // 2003-02-01T08:59:00-06:00
)

// Clean printing thanks to CustomStringConvertible
print("Azimuth:", sun.azimuth)      // "126.17°"
print("Elevation:", sun.elevation)  // "20.19°"
print("Sunrise:", sun.rise)
print("Noon:", sun.noon)
print("Sunset:", sun.set)

// Access raw values if needed
print("Azimuth value:", sun.azimuth.value)
```

### Current Time

```swift
// Uses current time by default
let sun = View(
    latitude: Degrees(40.7128),
    longitude: Degrees(-74.0060)
)
print("Current solar elevation:", sun.elevation)
```

### Different Times for Same Location

```swift
let location = View(
    latitude: Degrees(50.4501),
    longitude: Degrees(30.5234)
)

// Calculate for different times
let morning = location.at(Date().addingTimeInterval(-3600 * 6))
let now = location
let evening = location.at(Date().addingTimeInterval(3600 * 6))

print("Morning elevation:", morning.elevation)
print("Current elevation:", now.elevation)
print("Evening elevation:", evening.elevation)
```

### Inspecting Intermediate Values

```swift
let sun = View(
    latitude: Degrees(50.4501),
    longitude: Degrees(30.5234),
    at: someDate
)

// Useful for debugging or educational purposes
print("Mean Anomaly:", sun.meanAnomaly)
print("Ecliptic Longitude:", sun.eclipticLongitude)
print("Hour Angle:", sun.hourAngle)
print("Declination:", sun.declination)
```

### Polar Region Validation

```swift
let northPole = View(latitude: Degrees(89), longitude: Degrees(0))

if northPole.hasSunriseSunset {
    print("Sunrise:", northPole.rise)
    print("Sunset:", northPole.set)
} else {
    print("No sunrise/sunset (polar day or night)")
}
```

## 6. Testing Strategy

### 6.0 Test Porting Principles

**IMPORTANT**: This is a TDD port, not a blind transcription of TypeScript tests.

**Do NOT port:**
- Tests for trivial wrappers around Foundation functions (e.g., `sin()`, `cos()` wrappers)
- Tests that would pass before any implementation code is written
- TypeScript-specific concerns (e.g., type checking that Swift's type system handles at compile-time)
- Tests for JavaScript/TypeScript runtime behavior that don't apply to Swift

**DO port:**
- Tests validating calculation results against reference data (NREL, NOAA calculators)
- Tests for actual business logic (coordinate conversions, solar position algorithms)
- Tests for behavior that must be verified at runtime

**Rationale**: The goal is to validate our solar calculation algorithms, not to test Foundation's math library or Swift's type system. Tests should fail until we implement the actual logic.

### 6.1 Test Categories

#### 6.1.1 Type Tests (AngleTests.swift)

**Basic functionality**:
- Test Degrees ↔ Radians conversions (actual business logic)
- Verify protocol conformances (Equatable, Comparable, etc.)
- Test numeric operators and arithmetic behavior

**Property-based tests**:
```swift
func testRoundTripConversions() {
    // Conversions should be reversible
    let testValues = stride(from: -180.0, to: 180.0, by: 15.0)
    for value in testValues {
        let degrees = Degrees(value)
        let radians = degrees.radians
        let backToDegrees = radians.degrees
        XCTAssertEqual(degrees.value, backToDegrees.value, accuracy: 1e-10)
    }
}

func testNumericOperators() {
    // Test arithmetic operators
    XCTAssertEqual((Degrees(45) + Degrees(45)).value, 90, accuracy: 1e-10)
    XCTAssertEqual((Degrees(90) - Degrees(45)).value, 45, accuracy: 1e-10)
    XCTAssertEqual((Degrees(45) * 2).value, 90, accuracy: 1e-10)
}
```

#### 6.1.2 Location-Based Tests (ViewTests.swift)

Port all tests from TypeScript version with three validation locations:
- **Hemphill, TX** (2003-02-01) - Mid-latitude, northern hemisphere
- **Philadelphia, PA** (1976-07-04) - Mid-latitude, summer
- **Kyiv, Ukraine** (2022-08-24) - High latitude, eastern hemisphere

For each location, validate:
- All intermediate calculations against reference values from NREL
- Final azimuth/elevation against NREL calculator
- Sunrise/noon/sunset times against NREL calculator
- Precision within specified tolerances

#### 6.1.3 Invariant Tests

Test mathematical invariants that should always hold:

```swift
func testNoonIsHighestElevation() {
    let view = View(latitude: Degrees(40), longitude: Degrees(-74))
    let noon = view.noon
    let noonView = view.at(noon)

    // Elevation should be higher at noon than 1 hour before/after
    let before = view.at(noon.addingTimeInterval(-3600))
    let after = view.at(noon.addingTimeInterval(3600))

    XCTAssertGreaterThan(noonView.elevation.value, before.elevation.value)
    XCTAssertGreaterThan(noonView.elevation.value, after.elevation.value)
}

func testAzimuthRange() {
    // Azimuth should always be in range [0, 360)
    let view = View(latitude: Degrees(40), longitude: Degrees(-74))
    XCTAssertGreaterThanOrEqual(view.azimuth.value, 0)
    XCTAssertLessThan(view.azimuth.value, 360)
}

func testElevationAtRiseAndSet() {
    // Elevation should be approximately 0 at rise and set
    let view = View(latitude: Degrees(40), longitude: Degrees(-74))
    let riseElevation = view.at(view.rise).elevation.value
    let setElevation = view.at(view.set).elevation.value

    XCTAssertEqual(riseElevation, 0, accuracy: 1.0)
    XCTAssertEqual(setElevation, 0, accuracy: 1.0)
}
```

#### 6.1.4 Edge Case Tests

```swift
func testPolarRegions() {
    // Should not crash at extreme latitudes
    let northPole = View(latitude: Degrees(90), longitude: Degrees(0))
    XCTAssertNoThrow(northPole.azimuth)
    XCTAssertNoThrow(northPole.elevation)

    // Test hasSunriseSunset validation
    let highLatSummer = View(
        latitude: Degrees(80),
        longitude: Degrees(0),
        at: Date(timeIntervalSince1970: 1656633600) // July 1, 2022
    )
    // Arctic circle in summer - may have midnight sun
}

func testEquator() {
    // Equator is a special case (equal day/night)
    let equator = View(
        latitude: Degrees(0),
        longitude: Degrees(0),
        at: Date(timeIntervalSince1970: 1648771200) // April 1, 2022
    )
    let dayLength = equator.set.timeIntervalSince(equator.rise)
    // Should be approximately 12 hours
    XCTAssertEqual(dayLength, 43200, accuracy: 600) // within 10 minutes
}

func testInvalidLatitude() {
    // Should fail precondition for invalid latitude
    XCTAssertThrows {
        _ = View(latitude: Degrees(91), longitude: Degrees(0))
    }
}
```

#### 6.1.5 Performance Tests

```swift
func testCalculationPerformance() {
    let view = View(latitude: Degrees(40), longitude: Degrees(-74))
    measure {
        for _ in 0..<1000 {
            _ = view.azimuth
            _ = view.elevation
            _ = view.rise
            _ = view.noon
            _ = view.set
        }
    }
}
```

### 6.2 Expected Precision

```swift
struct ExpectedPrecision {
    static let julianDate: Double = 1e-4
    static let ephemerisDay: Double = 1e-4
    static let meanAnomaly: Double = 1e-2
    static let equationOfTime: Double = 1e-3
    static let eclipticLongitude: Double = 0.5
    static let solarTransit: Double = 1e-5
    static let declination: Double = 0.2
    static let rightAscension: Double = 0.5
    static let siderealTime: Double = 0.2
    static let hourAngle: Double = 0.5
    static let azimuth: Double = 0.5
    static let elevation: Double = 0.5
    static let noon: TimeInterval = 60.0  // seconds
    static let rise: TimeInterval = 90.0  // seconds
    static let set: TimeInterval = 90.0   // seconds
}
```

## 7. Implementation Phases

### Phase 0: Project Setup
- Create Package.swift with proper structure and platform targets
- Set up basic file structure (View.swift, Angles.swift)
- Add README.md and LICENSE.md
- Create .gitignore
- Initialize git repository
- Verify package builds on all platforms

### Phase 1: Angle Types
- Implement `Degrees` struct with:
  - Basic properties and initializers
  - Protocol conformances (Sendable, Equatable, Hashable, Comparable, Codable)
  - CustomStringConvertible
  - ExpressibleByFloatLiteral and ExpressibleByIntegerLiteral
  - Numeric operators (+, -, *, /)
  - Conversion to Radians
- Implement `Radians` struct (similar conformances)
- Implement math utility functions (sin, cos, tan, asin, acos, atan2, mod)
- Write comprehensive angle type tests
- Write math utility tests
- All tests pass

### Phase 2: View Foundation
- Implement View struct skeleton with:
  - Stored properties (latitude, longitude, date)
  - Initializer with latitude validation
  - Sendable and @frozen attributes
- Implement time operation methods (`.at()`, `.atJulianDate()`)
- Implement time conversion properties (unixTime, julianDate, ephemerisDay)
- Write tests for initialization and time conversions
- All tests pass

### Phase 3: Solar Position Calculations (TDD)
Implement one property at a time, write test, verify:
- Mean anomaly
- Equation of center
- True anomaly
- Ecliptic longitude
- Declination and right ascension
- Sidereal time
- Hour angle
- Validate each against test data from TypeScript tests

### Phase 4: Observer Angles
- Implement azimuth calculation
- Implement elevation calculation
- Write tests validating against NREL data
- All precision requirements met

### Phase 5: Solar Events
- Implement equation of time
- Implement solar transit (noon) calculation
- Implement horizon hour angle
- Implement sunrise/sunset calculations
- Implement `hasSunriseSunset` validation property
- Write tests for all three test locations
- Write edge case tests (polar regions, equator)
- All tests pass

### Phase 6: Enhanced Testing
- Add property-based tests (round-trip conversions)
- Add invariant tests (noon is highest elevation, etc.)
- Add performance benchmarks
- Verify all edge cases handled correctly

### Phase 7: Documentation & Polish
- Add comprehensive DocC comments to all public APIs
- Create DocC catalog with module overview
- Add MARK comments to organize code
- Review public API surface
- Generate and review documentation
- Final code review
- Update README with examples

### Phase 8: Final Validation
- Run complete test suite
- Verify tests pass on all platforms (iOS, macOS, watchOS, tvOS)
- Cross-check sample calculations against online NREL/NOAA calculators
- Verify example code in specification runs correctly
- Performance validation (if needed)

## 8. Validation Criteria

The port is complete when:

1. All TypeScript unit tests have Swift equivalents
2. All tests pass within specified precision tolerances
3. Public API matches TypeScript version semantics
4. All public APIs have DocC documentation
5. Package builds successfully on all target platforms
6. Example code in this spec runs correctly

## 9. Additional Features

Beyond the TypeScript implementation, the Swift port adds:

### 9.1 Enhanced Type Safety
- `Degrees` and `Radians` are distinct types (TypeScript uses "flavor" types)
- Protocol conformances (Comparable, CustomStringConvertible, Sendable)
- Numeric operators for natural arithmetic

### 9.2 Polar Region Validation
- `hasSunriseSunset` property checks if sunrise/sunset are valid
- Helps detect polar day/night conditions
- Example:
  ```swift
  let arctic = View(latitude: Degrees(80), longitude: Degrees(0))
  if !arctic.hasSunriseSunset {
      print("Midnight sun or polar night")
  }
  ```

### 9.3 Better API Ergonomics
- Direct initializer instead of factory function
- Parameter label `at date:` reads naturally
- CustomStringConvertible for clean printing
- Sendable for concurrency safety

### 9.4 Comprehensive Testing
- Property-based tests
- Invariant tests
- Edge case tests
- Performance benchmarks

## 10. Known Limitations

From the original TypeScript implementation:

1. **Accuracy**: Within 0.5° for angles, 2 minutes for times (not suitable for high-precision astronomy)
2. **Polar regions**: While `hasSunriseSunset` validates calculations, the library doesn't prevent calculations in polar regions—it documents the limitation
3. **No atmospheric refraction**: Calculations use geometric positions (refraction can shift apparent position by up to 0.5°)
4. **Fixed constants**: Astronomical constants are hard-coded for current epoch (appropriate for century-scale accuracy)
5. **No timezone handling**: Dates are timezone-agnostic (caller responsible for timezone conversion)

## 11. References

- **Original TypeScript library**: https://github.com/schuyler/sun-sector
- **Algorithm tutorial**: https://www.aa.quae.nl/en/reken/zonpositie.html
- **NREL Solar Calculator**: https://midcdmz.nrel.gov/solpos/spa.html
- **NOAA Solar Calculator**: https://gml.noaa.gov/grad/solcalc/
- **Swift Package Manager**: https://swift.org/package-manager/
- **Swift Evolution**: https://github.com/apple/swift-evolution

## 12. License

Port maintains the original 3-clause BSD license. See LICENSE.md.

---

**Document Version**: 2.0 (Revised after architectural review)
**Date**: 2025-11-05
**Status**: Ready for Implementation
