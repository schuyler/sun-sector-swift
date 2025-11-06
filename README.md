# SunSector

A Swift library for calculating solar position (azimuth and elevation) and solar event times (sunrise, solar noon, sunset) for any location on Earth.

## Overview

SunSector is a Swift port of the [sun-sector](https://github.com/schuyler/sun-sector) TypeScript library. It implements solar position calculations based on the algorithms described in Louis Strous's [Astronomy Answers - Solar Position](https://www.aa.quae.nl/en/reken/zonpositie.html).

The library provides precise calculations of the sun's position relative to an observer on Earth, including its azimuth (compass direction) and elevation (height above the horizon), as well as the times of sunrise, solar noon, and sunset.

## Features

- **Solar Position**: Calculate azimuth and elevation angles for any location and time
- **Solar Events**: Determine sunrise, solar noon, and sunset times
- **Polar Region Handling**: Validate calculations for locations with midnight sun or polar night
- **Intermediate Calculations**: Access intermediate astronomical values for debugging and educational purposes
- **Multi-Platform Support**: iOS, macOS, watchOS, and tvOS
- **Concurrency Safe**: All types conform to `Sendable` for Swift concurrency
- **No Dependencies**: Uses only the Foundation framework

## Quick Start

### Installation

Add SunSector to your Swift package manifest:

```swift
dependencies: [
    .package(url: "https://github.com/schuyler/sun-sector-swift", from: "1.0.0")
]
```

Add it to your target's dependencies:

```swift
.target(
    name: "YourTarget",
    dependencies: ["SunSector"]
)
```

### Basic Usage

```swift
import SunSector

// Create a view for a specific location and time
let sun = View(
    latitude: 40.7128,
    longitude: -74.0060,
    at: Date()
)

// Get solar position
print("Azimuth: \(sun.azimuth)°")
print("Elevation: \(sun.elevation)°")

// Get solar event times
print("Sunrise: \(sun.rise)")
print("Noon: \(sun.noon)")
print("Sunset: \(sun.set)")
```

### Using Current Time

```swift
// If no date is specified, the current time is used
let sun = View(latitude: 40.7128, longitude: -74.0060)
print("Current solar elevation: \(sun.elevation)°")
```

### Different Times for the Same Location

```swift
let location = View(latitude: 50.4501, longitude: 30.5234)

let morning = location.at(Date().addingTimeInterval(-3600 * 6))
let afternoon = location.at(Date())
let evening = location.at(Date().addingTimeInterval(3600 * 6))

print("Morning elevation: \(morning.elevation)°")
print("Afternoon elevation: \(afternoon.elevation)°")
print("Evening elevation: \(evening.elevation)°")
```

### Polar Region Handling

```swift
let arctic = View(latitude: 80, longitude: 0)

if arctic.hasSunriseSunset {
    print("Sunrise: \(arctic.rise)")
    print("Sunset: \(arctic.set)")
} else {
    print("No sunrise/sunset (midnight sun or polar night)")
}
```

## Accuracy

The implementation provides measurements within the following tolerances:

- **Azimuth**: ±0.5°
- **Elevation**: ±0.5°
- **Sunrise/Sunset Times**: ±90 seconds
- **Solar Noon**: ±60 seconds

This accuracy is sufficient for most practical applications including solar energy calculations, photography planning, and general astronomical observations. It is not suitable for high-precision astronomical work requiring sub-degree accuracy.

## Platform Support

- iOS 13+
- macOS 10.15+
- watchOS 6+
- tvOS 13+

## Requirements

- Swift 5.9 or later
- Foundation framework

## Documentation

For detailed API documentation, see the inline documentation in the source code. The `View` struct is the main entry point, with properties for solar position and event calculations.

Key properties:

- `azimuth`: Compass direction of the sun (0° = north, 90° = east, 180° = south, 270° = west)
- `elevation`: Height of the sun above the horizon (negative if below horizon)
- `rise`, `noon`, `set`: Times of solar events
- `hasSunriseSunset`: Boolean indicating if sunrise/sunset calculations are valid for the location and date

## Credits

- **Original TypeScript Implementation**: [sun-sector](https://github.com/schuyler/sun-sector) by [Schuyler Erle](https://github.com/schuyler)
- **Algorithm Source**: Louis Strous's [Astronomy Answers - Solar Position](https://www.aa.quae.nl/en/reken/zonpositie.html)
- **Validation**: Algorithms validated against [NREL Solar Position Calculator](https://midcdmz.nrel.gov/solpos/spa.html) and [NOAA Solar Calculator](https://gml.noaa.gov/grad/solcalc/)

## License

This project is licensed under the 3-clause BSD License. See the [LICENSE.md](LICENSE.md) file for the complete license text.

The Swift port maintains the same license as the original TypeScript implementation.
