# Basic Position Calculation

Calculate the Sun's position in the sky for a given location and date.

## Overview

The most common use case for SunSector is calculating where the Sun appears in the sky. The Sun's position is specified by two angles: azimuth (compass direction) and elevation (height above the horizon).

## Calculate Current Solar Position

To get the Sun's current position, create a View with your location using the default date (current time):

```swift
import SunSector

// Create a view for a location (current date/time is used by default)
let denver = View(latitude: 39.7392, longitude: -104.9903)

// Get solar position
print("Azimuth: \(denver.azimuth)°")    // Compass bearing (0=N, 90=E, 180=S, 270=W)
print("Elevation: \(denver.elevation)°") // Height above horizon
```

## Calculate Solar Position at a Specific Time

To calculate the Sun's position at a specific date and time, pass a Date to the View initializer:

```swift
import SunSector
import Foundation

// Create a date for June 21, 2024 at noon UTC
var components = DateComponents(
    year: 2024,
    month: 6,
    day: 21,
    hour: 12,
    minute: 0,
    second: 0,
    timeZone: TimeZone(abbreviation: "UTC")
)
let summerDate = Calendar.current.date(from: components)!

// Create a view for New York
let nyc = View(latitude: 40.7128, longitude: -74.0060, at: summerDate)

print("June 21 at noon (UTC):")
print("Azimuth: \(String(format: "%.1f", nyc.azimuth))°")
print("Elevation: \(String(format: "%.1f", nyc.elevation))°")
```

## Track Solar Position Throughout the Day

Create multiple Views at different times to track how the Sun's position changes:

```swift
import SunSector
import Foundation

let location = View(latitude: 40.7128, longitude: -74.0060)  // NYC

// Create dates for morning, noon, and evening (local time)
let times = ["06:00", "12:00", "18:00"]
for timeString in times {
    let parts = timeString.split(separator: ":")
    let hour = Int(parts[0])!
    let minute = Int(parts[1])!

    var components = DateComponents(year: 2024, month: 6, day: 21, hour: hour, minute: minute)
    if let date = Calendar.current.date(from: components) {
        let view = location.at(date)

        print("\(timeString): Azimuth \(String(format: "%.0f", view.azimuth))°, Elevation \(String(format: "%.0f", view.elevation))°")
    }
}
```

Expected output on June 21 (summer solstice) in New York:
```
06:00: Azimuth 68°, Elevation -1°   (Sun approaching horizon)
12:00: Azimuth 180°, Elevation 73°  (Sun nearly overhead)
18:00: Azimuth 290°, Elevation -1°  (Sun at horizon)
```

## Understand the Values

**Azimuth** ranges from 0° to 360°:
- 0° = North
- 90° = East (sun rising)
- 180° = South (sun at highest point)
- 270° = West (sun setting)

**Elevation** ranges from -90° to +90°:
- Positive values = Sun is above the horizon (daytime)
- 0° = Sun is at the horizon (sunrise or sunset)
- Negative values = Sun is below the horizon (nighttime)

The elevation increases as the Sun rises through the morning, reaches a maximum near solar noon (when azimuth is close to 180° in the Northern Hemisphere), and decreases as the Sun sets in the evening.

## Format Values for Display

The azimuth and elevation are Double values with many decimal places. Format them for display:

```swift
let view = View(latitude: 40.7128, longitude: -74.0060)

// Show one decimal place
print(String(format: "Azimuth: %.1f°", view.azimuth))
print(String(format: "Elevation: %.1f°", view.elevation))

// Or use NumberFormatter
let formatter = NumberFormatter()
formatter.minimumFractionDigits = 1
formatter.maximumFractionDigits = 1

if let azStr = formatter.string(from: NSNumber(value: view.azimuth)),
   let elStr = formatter.string(from: NSNumber(value: view.elevation)) {
    print("Azimuth: \(azStr)°, Elevation: \(elStr)°")
}
```
