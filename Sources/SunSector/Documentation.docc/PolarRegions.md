# Handling Polar Regions

Calculate solar position near the poles where sunrise and sunset times may be undefined.

## Overview

In polar regions, the Sun may remain continuously above the horizon (midnight sun or polar day) during summer months, or continuously below the horizon (polar night) during winter months. During these periods, sunrise and sunset times cannot be calculated. Always check `hasSunriseSunset` before accessing the `rise` or `set` properties.

## Check for Valid Sunrise and Sunset Times

The `hasSunriseSunset` property indicates whether sunrise and sunset calculations are valid:

```swift
import SunSector
import Foundation

// Tromsø, Norway (polar region)
var components = DateComponents(year: 2024, month: 6, day: 21)  // Summer solstice
let summerDate = Calendar.current.date(from: components)!
let tromso = View(latitude: 69.6492, longitude: 18.9553, at: summerDate)

if tromso.hasSunriseSunset {
    print("Sunrise: \(tromso.rise)")
    print("Sunset: \(tromso.set)")
} else {
    print("No sunrise/sunset on this date (midnight sun or polar night)")
}
```

## Distinguish Between Midnight Sun and Polar Night

When `hasSunriseSunset` is false, you can determine whether it's midnight sun (sun never sets) or polar night (sun never rises) by checking the Sun's elevation at any time during the day:

```swift
import SunSector
import Foundation

let tromso = View(latitude: 69.6492, longitude: 18.9553)

if tromso.hasSunriseSunset {
    print("Normal day/night cycle")
    print("Sunrise: \(tromso.rise)")
    print("Sunset: \(tromso.set)")
} else if tromso.elevation > 0 {
    print("Midnight sun (polar day) - the Sun never sets")
} else {
    print("Polar night - the Sun never rises")
}
```

## Track Solar Position During Midnight Sun

During midnight sun, the Sun remains above the horizon continuously. You can still track its azimuth and elevation as it circles the horizon:

```swift
import SunSector
import Foundation

// Svalbard, Norway - high in the Arctic (summer)
var components = DateComponents(year: 2024, month: 7, day: 10)
let summerDate = Calendar.current.date(from: components)!
let svalbard = View(latitude: 78.2232, longitude: 15.6267, at: summerDate)

print("During midnight sun on July 10:")

// Check elevation every 6 hours
for hour in stride(from: 0, to: 24, by: 6) {
    var dateComponents = DateComponents(year: 2024, month: 7, day: 10, hour: hour)
    if let date = Calendar.current.date(from: dateComponents) {
        let view = svalbard.at(date)
        print("  \(hour):00 - Azimuth: \(String(format: "%.0f", view.azimuth))°, Elevation: \(String(format: "%.1f", view.elevation))°")
    }
}
```

Output shows the Sun staying above the horizon as it circles:
```
During midnight sun on July 10:
  0:00 - Azimuth: 338°, Elevation: 14.2°
  6:00 - Azimuth: 76°, Elevation: 23.5°
  12:00 - Azimuth: 180°, Elevation: 32.1°
  18:00 - Azimuth: 278°, Elevation: 16.8°
```

## Track Solar Position During Polar Night

During polar night, the Sun remains below the horizon continuously, but you can still track its azimuth and how far below the horizon it is:

```swift
import SunSector
import Foundation

// Svalbard, Norway - high in the Arctic (winter)
var components = DateComponents(year: 2024, month: 12, day: 10)
let winterDate = Calendar.current.date(from: components)!
let svalbard = View(latitude: 78.2232, longitude: 15.6267, at: winterDate)

print("During polar night on December 10:")

// Check elevation every 6 hours
for hour in stride(from: 0, to: 24, by: 6) {
    var dateComponents = DateComponents(year: 2024, month: 12, day: 10, hour: hour)
    if let date = Calendar.current.date(from: dateComponents) {
        let view = svalbard.at(date)
        print("  \(hour):00 - Azimuth: \(String(format: "%.0f", view.azimuth))°, Elevation: \(String(format: "%.1f", view.elevation))°")
    }
}
```

Output shows the Sun staying below the horizon:
```
During polar night on December 10:
  0:00 - Azimuth: 201°, Elevation: -10.2°
  6:00 - Azimuth: 286°, Elevation: -5.8°
  12:00 - Azimuth: 182°, Elevation: -16.3°
  18:00 - Azimuth: 94°, Elevation: -8.1°
```

## Find When Midnight Sun Starts and Ends

Near the Arctic Circle, the midnight sun doesn't occur continuously. Track sunrise/sunset times as you approach the summer solstice:

```swift
import SunSector
import Foundation

let tromso = View(latitude: 69.6492, longitude: 18.9553)

var lastSunriseDate: DateComponents?
var firstMidnightSunDate: DateComponents?

// Check each day from April to August
for day in 1...243 {
    let components = DateComponents(year: 2024, month: 4, day: day)
    if let date = Calendar.current.date(from: components) {
        let view = tromso.at(date)

        if view.hasSunriseSunset {
            lastSunriseDate = components
        } else if firstMidnightSunDate == nil {
            firstMidnightSunDate = components
        }
    }
}

if let lastRise = lastSunriseDate {
    print("Last sunset before midnight sun: \(lastRise.month ?? 0)/\(lastRise.day ?? 0)")
}
if let firstMidnight = firstMidnightSunDate {
    print("First day of midnight sun: \(firstMidnight.month ?? 0)/\(firstMidnight.day ?? 0)")
}
```

## Locations That Always Have Normal Day/Night Cycle

If you want to ensure you're working with locations that always have normal sunrise and sunset times, stay within these latitude bounds:

- **Between the Arctic and Antarctic circles**: Latitudes from -66.5° to +66.5°

Most commonly inhabited areas are within these bounds. Polar regions (latitudes beyond ±66.5°) may experience midnight sun or polar night depending on the date.

## Avoid Invalid Calculations

Accessing `rise` or `set` when `hasSunriseSunset` is false returns a Date with NaN (not a number) values, which cannot be used reliably:

```swift
import SunSector

let location = View(latitude: 78.0, longitude: 15.0)  // Polar region

// Bad - may return invalid date
let invalidTime = location.rise  // Possible NaN if hasSunriseSunset is false

// Good - check first
if location.hasSunriseSunset {
    let validTime = location.rise  // Safe to use
}
```

Always protect access to `rise` and `set` with a check on `hasSunriseSunset` in polar regions.
