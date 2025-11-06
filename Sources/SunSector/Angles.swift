import Foundation

// MARK: - Type Aliases

/// An angle measurement in degrees (0-360).
///
/// Degrees represent a unit of angular measurement where a full circle is 360 degrees.
public typealias Degrees = Double

/// An angle measurement in radians (0-2π).
///
/// Radians represent a unit of angular measurement where a full circle is 2π radians.
/// This is the standard unit for trigonometric calculations.
public typealias Radians = Double

/// A time measurement in Julian Date format.
///
/// Julian Date is a continuous count of days since noon on January 1, 4713 BCE in the Julian calendar.
/// This is the standard time scale used in astronomical calculations for precise time representation.
public typealias JulianDate = Double

// MARK: - Conversion Functions

/// Converts an angle from degrees to radians.
///
/// Uses the formula: radians = degrees × π / 180
///
/// - Parameter degrees: The angle in degrees.
/// - Returns: The equivalent angle in radians.
public func degreesToRadians(_ degrees: Degrees) -> Radians {
    return degrees * .pi / 180
}

/// Converts an angle from radians to degrees.
///
/// Uses the formula: degrees = radians × 180 / π
///
/// - Parameter radians: The angle in radians.
/// - Returns: The equivalent angle in degrees.
public func radiansToDegrees(_ radians: Radians) -> Degrees {
    return radians * 180 / .pi
}

// MARK: - Math Utilities

/// Computes the modulo operation with a positive result.
///
/// This function returns the mathematical modulo of `m` divided by `n`, which is always
/// non-negative. Unlike Swift's `%` operator, which can return negative remainders,
/// this function always returns a value in the range [0, n).
///
/// - Parameters:
///   - m: The dividend.
///   - n: The divisor.
/// - Returns: The modulo of `m` divided by `n`, in the range [0, n).
///
/// - Note: This function is commonly used in angle calculations to normalize values
///   to a specific range, such as angles to the range [0, 360) degrees or [0, 2π) radians.
///
/// # Examples
///
/// ```swift
/// mod(10, 3)      // 1
/// mod(-10, 3)     // 2 (not -1)
/// mod(360, 360)   // 0
/// mod(-90, 360)   // 270
/// ```
public func mod(_ m: Double, _ n: Double) -> Double {
    return ((m.truncatingRemainder(dividingBy: n)) + n).truncatingRemainder(dividingBy: n)
}
