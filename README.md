# SunSector

A Swift library for calculating solar position (azimuth and elevation) and solar event times (sunrise, solar noon, sunset) for any location on Earth.

## Overview

SunSector is a Swift port of the [sun-sector](https://github.com/schuyler/sun-sector) TypeScript library. It implements solar position calculations based on the algorithms described in Louis Strous's [Astronomy Answers - Solar Position](https://www.aa.quae.nl/en/reken/zonpositie.html).

## Accuracy

The implementation provides:
- Azimuth and elevation within 0.5°
- Solar noon within 1 minute
- Sunrise/sunset times within 2 minutes

This is sufficient for most practical applications but not suited for high-precision astronomical work.

## Platform Support

- iOS 13+
- macOS 10.15+
- watchOS 6+
- tvOS 13+

## Installation

Add SunSector to your project using Swift Package Manager:

```swift
dependencies: [
    .package(url: "https://github.com/YOUR_USERNAME/sun-sector-swift", from: "1.0.0")
]
```

## Requirements

- Swift 5.9 or later
- Foundation framework

## Credits

- Original TypeScript implementation by [Schuyler Erle](https://github.com/schuyler/sun-sector)
- Algorithm source: [Astronomy Answers - Solar Position](https://www.aa.quae.nl/en/reken/zonpositie.html)

## License

This project is licensed under the 3-clause BSD License - see the [LICENSE.md](LICENSE.md) file for details.
