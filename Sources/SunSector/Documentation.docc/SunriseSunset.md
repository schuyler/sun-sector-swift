# Checking Sunrise and Sunset Times

Calculate when the Sun rises and sets for a given location and date.

## Overview

Solar events include sunrise (when the Sun appears on the horizon), solar noon (when the Sun reaches its highest point), and sunset (when the Sun disappears below the horizon). These calculations account for atmospheric refraction and the Sun's angular diameter.

## Get Sunrise, Noon, and Sunset Times

Create a View for your location and date, then access the rise, noon, and set properties:

```swift
import SunSector
import Foundation

// Create a view for London on the summer solstice
var components = DateComponents(year: 2024, month: 6, day: 21)
let summerDate = Calendar.current.date(from: components)!
let london = View(latitude: 51.5074, longitude: -0.1278, at: summerDate)

// Get solar event times
print("Sunrise: \(london.rise)")
print("Solar Noon: \(london.noon)")
print("Sunset: \(london.set)")
```

## Format Times for Display

The rise, noon, and set properties return Date objects. Use DateFormatter to display them readably:

```swift
import SunSector
import Foundation

let london = View(latitude: 51.5074, longitude: -0.1278)

// Create a formatter for local time
let formatter = DateFormatter()
formatter.timeStyle = .short
formatter.dateStyle = .none

print("Sunrise: \(formatter.string(from: london.rise))")
print("Solar Noon: \(formatter.string(from: london.noon))")
print("Sunset: \(formatter.string(from: london.set))")
```

## Calculate Daylight Duration

The difference between sunset and sunrise gives the total daylight duration:

```swift
import SunSector
import Foundation

let location = View(latitude: 40.7128, longitude: -74.0060)  // NYC

// Calculate daylight duration
let daylightDuration = location.set.timeIntervalSince(location.rise)
let hours = Int(daylightDuration / 3600)
let minutes = Int((daylightDuration.truncatingRemainder(dividingBy: 3600)) / 60)

print("Daylight duration: \(hours) hours \(minutes) minutes")
```

## Track Solar Events Throughout the Year

Create Views for different dates to see how sunrise and sunset times change:

```swift
import SunSector
import Foundation

let location = View(latitude: 40.7128, longitude: -74.0060)  // NYC

let dates = [
    DateComponents(year: 2024, month: 3, day: 20),  // Spring equinox
    DateComponents(year: 2024, month: 6, day: 21),  // Summer solstice
    DateComponents(year: 2024, month: 9, day: 22),  // Fall equinox
    DateComponents(year: 2024, month: 12, day: 21)  // Winter solstice
]

let formatter = DateFormatter()
formatter.timeStyle = .short
formatter.dateStyle = .none

for components in dates {
    if let date = Calendar.current.date(from: components) {
        let view = location.at(date)
        let daylightMinutes = Int(view.set.timeIntervalSince(view.rise) / 60)

        print("\(components.month ?? 0)/\(components.day ?? 0): Rise \(formatter.string(from: view.rise)), Set \(formatter.string(from: view.set)), Duration \(daylightMinutes) min")
    }
}
```

Expected output for New York City:
```
3/20: Rise 07:11, Set 19:21, Duration 732 min
6/21: Rise 05:29, Set 20:56, Duration 927 min
9/22: Rise 06:48, Set 19:07, Duration 739 min
12/21: Rise 07:35, Set 16:54, Duration 559 min
```

## Check for Polar Day or Polar Night

Near the poles, the Sun may not rise (polar night) or not set (midnight sun/polar day) on certain dates. Always check `hasSunriseSunset` before accessing sunrise and sunset:

```swift
import SunSector
import Foundation

let location = View(latitude: 78.0, longitude: 15.0)  // Northern Norway

if location.hasSunriseSunset {
    print("Sunrise: \(location.rise)")
    print("Sunset: \(location.set)")
} else {
    print("No sunrise or sunset on this date (polar day or polar night)")
}
```

See the "Polar Regions" documentation section for more details on handling these edge cases.

## Find the Latest Sunrise and Earliest Sunset

Sunrise times get later and sunset times get earlier as winter approaches in the Northern Hemisphere. The latest sunrise and earliest sunset don't occur on the same day:

```swift
import SunSector
import Foundation

let location = View(latitude: 40.7128, longitude: -74.0060)  // NYC

var latestRise: Date?
var latestRiseDate: DateComponents?
var earliestSet: Date?
var earliestSetDate: DateComponents?

// Check each day in December
for day in 1...31 {
    let components = DateComponents(year: 2024, month: 12, day: day)
    if let date = Calendar.current.date(from: components) {
        let view = location.at(date)

        if let last = latestRise, view.rise.timeIntervalSince1970 > last.timeIntervalSince1970 {
            latestRise = view.rise
            latestRiseDate = components
        } else if latestRise == nil {
            latestRise = view.rise
            latestRiseDate = components
        }

        if let early = earliestSet, view.set.timeIntervalSince1970 < early.timeIntervalSince1970 {
            earliestSet = view.set
            earliestSetDate = components
        } else if earliestSet == nil {
            earliestSet = view.set
            earliestSetDate = components
        }
    }
}

let formatter = DateFormatter()
formatter.timeStyle = .short
formatter.dateStyle = .none

if let rise = latestRise, let date = latestRiseDate {
    print("Latest sunrise: \(formatter.string(from: rise)) on 12/\(date.day ?? 0)")
}
if let set = earliestSet, let date = earliestSetDate {
    print("Earliest sunset: \(formatter.string(from: set)) on 12/\(date.day ?? 0)")
}
```

## Accuracy of Solar Event Times

SunSector calculates sunrise and sunset times to within ±2 minutes for most locations at mid-latitudes. The calculation accounts for:
- Atmospheric refraction (approximately 0.57°)
- The Sun's angular diameter (approximately 0.27°)
- The observer's longitude relative to the time zone
- The equation of time variation
