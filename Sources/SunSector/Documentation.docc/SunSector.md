# SunSector

Calculate solar position and solar event times for any location on Earth.

## Overview

SunSector is a Swift library for computing the Sun's position in the sky (azimuth and elevation) and the timing of solar events (sunrise, solar noon, and sunset) for any geographic location and date. It implements algorithms from Louis Strous's [Astronomy Answers - Solar Position](https://www.aa.quae.nl/en/reken/zonpositie.html).

This library is useful for:
- Solar energy applications that track panel orientation
- Weather or environmental monitoring that depends on daylight
- Amateur astronomy applications needing solar position
- Geographic information systems requiring solar calculations
- Educational applications demonstrating astronomical calculations

## Getting Started

Install SunSector via Swift Package Manager and import it in your code:

```swift
import SunSector

// Create a location and date
let nyc = View(latitude: 40.7128, longitude: -74.0060)

// Get the Sun's position
print("Azimuth: \(nyc.azimuth)°")    // Compass direction
print("Elevation: \(nyc.elevation)°") // Height above horizon
```

The `View` type represents an observer at a specific geographic location and date. All calculations are based on the View's latitude, longitude, and date.

### Creating Views

Create a View with your current location and the current time:

```swift
let location = View(latitude: 51.5074, longitude: -0.1278)  // London
```

Create a View at a specific date and time:

```swift
var components = DateComponents(year: 2024, month: 6, day: 21, hour: 12, minute: 0)
let date = Calendar.current.date(from: components)!
let view = View(latitude: 51.5074, longitude: -0.1278, at: date)
```

Switch a location to a different date:

```swift
let location = View(latitude: 40.7128, longitude: -74.0060)  // NYC
let afternoon = location.at(Date())  // Same location, different time
```

## Understanding Solar Position

Solar position describes where the Sun appears in the sky from the observer's location. It is specified using two angles:

**Azimuth** is the compass bearing to the Sun, measured clockwise from true north:
- 0° = North
- 90° = East
- 180° = South
- 270° = West

**Elevation** (also called altitude) is the height of the Sun above the horizon:
- 0° = Sun is at the horizon
- 90° = Sun is directly overhead (zenith)
- Negative values = Sun is below the horizon (nighttime)

Both azimuth and elevation change throughout the day as Earth rotates and throughout the year as Earth orbits the Sun.

Access solar position from a View:

```swift
let view = View(latitude: 40.7128, longitude: -74.0060)

let azimuth = view.azimuth      // Degrees, normalized to [0, 360)
let elevation = view.elevation  // Degrees, ranging from -90 to 90
```

## Solar Events

Solar events are specific times when notable solar phenomena occur. SunSector calculates three primary events:

**Sunrise** is when the Sun's upper edge appears on the horizon in the morning.

**Solar Noon** is when the Sun reaches its highest point in the sky for the day, crossing the local meridian.

**Sunset** is when the Sun's upper edge disappears below the horizon in the evening.

Access solar events from a View:

```swift
let view = View(latitude: 40.7128, longitude: -74.0060)

if view.hasSunriseSunset {
    print("Sunrise: \(view.rise)")
    print("Solar Noon: \(view.noon)")
    print("Sunset: \(view.set)")
}
```

Solar event times account for:
- **Atmospheric refraction**: Light bending through the atmosphere adds approximately 0.57° to the apparent altitude of the Sun.
- **Solar disk**: The Sun's angular diameter adds approximately 0.27°.
- **Longitude offset**: The observer's position relative to the time zone's central meridian.
- **Equation of time**: The variation between apparent solar time (based on the Sun's actual position) and mean solar time (based on clock time), which can vary by up to ±16 minutes.

## Accuracy and Limitations

SunSector provides the following accuracy:
- **Azimuth and elevation**: Within ±0.5°
- **Solar noon**: Within ±1 minute
- **Sunrise and sunset**: Within ±2 minutes

This level of accuracy is sufficient for most practical applications. It is not suitable for high-precision astronomical work.

The calculations assume:
- The observer is on Earth's surface
- Time zones are handled by the input Date (provide Date in UTC if needed)
- The location is specified with reasonable precision (within 0.001° is typical)

For locations very close to the poles or during certain dates, the calculations may behave unexpectedly. See the "Polar Regions" section for details.

## Polar Regions

In polar regions, the Sun may remain above the horizon continuously (polar day or midnight sun) or below the horizon continuously (polar night). During these periods, the sunrise and sunset times are undefined.

Before accessing sunrise or sunset times, always check `hasSunriseSunset`:

```swift
let view = View(latitude: 78.0, longitude: 15.0, at: summerDate)  // Northern Norway

if view.hasSunriseSunset {
    print("Sunrise: \(view.rise)")
    print("Sunset: \(view.set)")
} else {
    print("Polar day (midnight sun) or polar night")
}
```

`hasSunriseSunset` returns `false` when:
- The Sun doesn't rise (polar night): The observer is in darkness throughout the day.
- The Sun doesn't set (midnight sun): The observer has daylight throughout the day.

The property checks whether the mathematical calculation is valid by testing the argument to the inverse cosine function. When sunrise and sunset don't occur, attempting to access the `rise` or `set` properties returns a Date with NaN values, which is not valid for display or further calculations.

To determine whether it's polar day or polar night, you can check the elevation at solar noon:

```swift
if view.hasSunriseSunset {
    // Normal day/night cycle
    print("Sunrise: \(view.rise)")
} else if view.solarTransit.elevation > 0 {
    // Polar day (midnight sun)
    print("Sun never sets")
} else {
    // Polar night
    print("Sun never rises")
}
```

Note: `solarTransit` is a private helper method in the library. To check the elevation at solar noon, calculate the Sun's position at the noon time separately or use a location south of the Arctic Circle or north of the Antarctic Circle for predictable sunrise/sunset times.

## Intermediate Calculations

The library provides several intermediate values used in solar position calculations. These are useful for debugging, education, or specialized applications:

**Mean anomaly** (`meanAnomaly`) - The Sun's position in its elliptical orbit, measured from perihelion as a mean (average) value.

**Equation of center** (`equationOfCenter`) - The correction that accounts for the difference between the Sun's mean position and its true position due to Earth's elliptical orbit.

**True anomaly** (`trueAnomaly`) - The Sun's actual position in its elliptical orbit, measured from perihelion.

**Ecliptic longitude** (`eclipticLongitude`) - The Sun's angular position along the ecliptic plane (Earth's orbital plane).

**Declination** (`declination`) - The Sun's angular distance from the celestial equator, ranging from about -23.44° (winter solstice) to +23.44° (summer solstice).

**Right ascension** (`rightAscension`) - The Sun's angular position along the celestial equator, measured from the vernal equinox.

**Sidereal time** (`siderealTime`) - Earth's rotation relative to the stars (not the Sun), accounting for the observer's longitude.

**Hour angle** (`hourAngle`) - The Sun's angular distance west of the local meridian, used to determine if the Sun is before or after solar noon.

**Equation of time** (`equationOfTime`) - The difference between apparent solar time and mean solar time.

**Horizon hour angle** (`horizonHourAngle`) - The hour angle when the Sun is at the horizon, used to calculate sunrise and sunset times.

Example using intermediate values:

```swift
let view = View(latitude: 40.7128, longitude: -74.0060)

print("Mean anomaly: \(view.meanAnomaly)°")
print("True anomaly: \(view.trueAnomaly)°")
print("Declination: \(view.declination)°")
print("Hour angle: \(view.hourAngle)°")
```

## Algorithm Reference

SunSector implements algorithms from Louis Strous's comprehensive solar position calculation guide. For detailed mathematical background and derivations, see:

[Astronomy Answers - Solar Position](https://www.aa.quae.nl/en/reken/zonpositie.html)

The reference covers:
- Section 1: Mean anomaly, equation of center, true anomaly, and ecliptic longitude
- Section 2: Sun's declination and right ascension
- Section 3: Sidereal time and hour angle
- Section 5: Equation of time
- Section 6: Rise, transit (noon), and set times
- Section 7: Azimuth and elevation calculations

## Code Examples

<doc:BasicPosition>
<doc:SunriseSunset>
<doc:PolarRegions>
<doc:MultipleTime>
