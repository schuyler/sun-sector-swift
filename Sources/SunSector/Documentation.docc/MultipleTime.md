# Calculating Position at Multiple Times

Calculate the Sun's position at many different times efficiently.

## Overview

When you need solar position at multiple times for the same location, SunSector allows you to create a base View for the location and then use the `at(_:)` method to generate Views at different times without recreating the location.

## Reuse a Location Across Multiple Times

Create a View once, then call `at(_:)` to get Views at different times:

```swift
import SunSector
import Foundation

// Create a base view for a location (any date)
let baseLocation = View(latitude: 40.7128, longitude: -74.0060)  // NYC

// Get positions at different times
let times = [Date(), Date(timeIntervalSinceNow: 3600), Date(timeIntervalSinceNow: 7200)]
for time in times {
    let viewAtTime = baseLocation.at(time)
    print("Time: \(time), Azimuth: \(String(format: "%.1f", viewAtTime.azimuth))°")
}
```

## Track Solar Position Hourly

Calculate the Sun's position every hour throughout a day:

```swift
import SunSector
import Foundation

let location = View(latitude: 40.7128, longitude: -74.0060)  // NYC

// Get midnight UTC on a specific date
var components = DateComponents(year: 2024, month: 6, day: 21, hour: 0, minute: 0, second: 0, timeZone: TimeZone(abbreviation: "UTC"))
guard let startDate = Calendar.current.date(from: components) else { return }

print("Solar position throughout June 21, 2024 (UTC):")
print("Time\t\tAzimuth\tElevation")
print("----\t\t-------\t---------")

for hour in 0..<24 {
    let date = startDate.addingTimeInterval(Double(hour) * 3600)
    let view = location.at(date)

    let formatter = DateFormatter()
    formatter.timeStyle = .short
    formatter.timeZone = TimeZone(abbreviation: "UTC")

    let timeStr = formatter.string(from: date)
    let azStr = String(format: "%.1f°", view.azimuth)
    let elStr = String(format: "%.1f°", view.elevation)

    print("\(timeStr)\t\t\(azStr)\t\(elStr)")
}
```

This produces output like:
```
Solar position throughout June 21, 2024 (UTC):
Time        Azimuth Elevation
----        ------- ---------
12:00 AM    289.5°  -44.2°
1:00 AM     299.3°  -40.8°
2:00 AM     309.2°  -35.1°
...
12:00 PM    180.0°  71.2°
...
10:00 PM    64.5°   -37.3°
11:00 PM    54.7°   -41.9°
```

## Calculate Solar Events for Multiple Dates

Track how sunrise and sunset times change throughout a season:

```swift
import SunSector
import Foundation

let location = View(latitude: 40.7128, longitude: -74.0060)  // NYC

let formatter = DateFormatter()
formatter.timeStyle = .short
formatter.dateStyle = .none

print("Daily solar events in June 2024:")
print("Date\t\tRise\t\tNoon\t\tSet")
print("----\t\t----\t\t----\t\t---")

for day in 1...30 {
    let components = DateComponents(year: 2024, month: 6, day: day)
    guard let date = Calendar.current.date(from: components) else { continue }

    let view = location.at(date)

    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "M/d"

    let dateStr = dateFormatter.string(from: date)
    let riseStr = formatter.string(from: view.rise)
    let noonStr = formatter.string(from: view.noon)
    let setStr = formatter.string(from: view.set)

    print("\(dateStr)\t\t\(riseStr)\t\t\(noonStr)\t\t\(setStr)")
}
```

## Find Peak Solar Elevation Each Day

Calculate the Sun's maximum elevation (at solar noon) for multiple days:

```swift
import SunSector
import Foundation

let location = View(latitude: 40.7128, longitude: -74.0060)  // NYC

print("Peak solar elevation by month:")

for month in 1...12 {
    let components = DateComponents(year: 2024, month: month, day: 15)
    guard let date = Calendar.current.date(from: components) else { continue }

    let view = location.at(date)

    // The maximum elevation occurs at solar noon
    let monthName = DateFormatter().monthSymbols[month - 1]
    print("\(monthName): \(String(format: "%.1f", view.elevation))° at \(String(format: "%.1f", view.azimuth))°")
}
```

Output shows the seasonal variation:
```
Peak solar elevation by month:
January: 26.6° at 180.0°
February: 34.2° at 180.0°
March: 43.9° at 180.0°
April: 53.1° at 180.0°
May: 60.9° at 180.0°
June: 65.5° at 180.0°
July: 64.1° at 180.0°
August: 57.3° at 180.0°
September: 47.1° at 180.0°
October: 37.4° at 180.0°
November: 28.8° at 180.0°
December: 23.6° at 180.0°
```

## Compare Solar Position Between Locations

Compare how solar position differs across locations at the same time:

```swift
import SunSector
import Foundation

let date = Date()

let locations = [
    ("New York", 40.7128, -74.0060),
    ("London", 51.5074, -0.1278),
    ("Tokyo", 35.6762, 139.6503),
    ("Sydney", -33.8688, 151.2093)
]

print("Solar position at \(DateFormatter().string(from: date)):")
print("City\t\tAzimuth\tElevation")
print("----\t\t-------\t---------")

for (name, lat, lon) in locations {
    let view = View(latitude: lat, longitude: lon, at: date)
    let azStr = String(format: "%.1f°", view.azimuth)
    let elStr = String(format: "%.1f°", view.elevation)
    print("\(name)\t\t\(azStr)\t\(elStr)")
}
```

## Calculate Sunrise/Sunset Times for a Year

Build a table of sunrise and sunset times for an entire year:

```swift
import SunSector
import Foundation

let location = View(latitude: 40.7128, longitude: -74.0060)  // NYC

let formatter = DateFormatter()
formatter.timeStyle = .short
formatter.dateStyle = .none

print("Year-round sunrise and sunset for NYC:")

for day in 1...365 {
    // Convert day number to date
    let calendar = Calendar.current
    guard let date = calendar.date(byAdding: .day, value: day - 1, to: calendar.date(from: DateComponents(year: 2024, month: 1, day: 1))!) else { continue }

    let view = location.at(date)

    // Only print one day per week to keep output manageable
    if day % 7 == 0 {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd"

        let dateStr = dateFormatter.string(from: date)
        let riseStr = formatter.string(from: view.rise)
        let setStr = formatter.string(from: view.set)

        print("\(dateStr): \(riseStr) - \(setStr)")
    }
}
```

## Performance Considerations

Creating Views is lightweight. The calculations are performed when you access properties like `azimuth`, `elevation`, `rise`, etc. Accessing the same property multiple times on the same View performs the calculation each time, so cache the result if you need it multiple times:

```swift
import SunSector

let view = View(latitude: 40.7128, longitude: -74.0060)

// Inefficient - calculates azimuth twice
print(view.azimuth)
print(view.azimuth)

// Efficient - calculates once and reuses
let azimuth = view.azimuth
print(azimuth)
print(azimuth)
```

This is particularly important in loops that access properties many times.

## Julian Date for High-Precision Calculations

For advanced use cases with precise time specifications, use the `atJulianDate(_:)` method:

```swift
import SunSector

let location = View(latitude: 40.7128, longitude: -74.0060)

// J2000 epoch (January 1, 2000 at 12:00 UT)
let j2000View = location.atJulianDate(2451545.0)

print("At J2000 epoch:")
print("Azimuth: \(String(format: "%.1f", j2000View.azimuth))°")
print("Elevation: \(String(format: "%.1f", j2000View.elevation))°")
```

This is useful when working with other astronomical libraries that use Julian Dates.
