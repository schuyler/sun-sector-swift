# Testing Documentation

Quick reference for verifying SunSector implementation phases.

## DO NOT WASTE TIME SEARCHING

### TypeScript Reference Files - Exact Locations

DO NOT search. Read these directly:

**Implementation:**
- `/Users/sderle/code/sun-sector-swift/sun-sector/src/math.ts`
- `/Users/sderle/code/sun-sector-swift/sun-sector/src/sun-sector.ts`
- `/Users/sderle/code/sun-sector-swift/sun-sector/src/index.ts`

**Tests:**
- `/Users/sderle/code/sun-sector-swift/sun-sector/tests/math.ts`
- `/Users/sderle/code/sun-sector-swift/sun-sector/tests/sun-sector.ts`

### What NOT to Search For

These patterns return ZERO files. DO NOT try them:
- `**/*.spec.ts` (doesn't exist)
- `**/*.test.ts` (doesn't exist)
- `**/spec/**/*.ts` (doesn't exist)

Test files are named `math.ts` and `sun-sector.ts` in the `sun-sector/tests/` directory.

## TypeScript to Swift File Mapping

| TypeScript | Swift |
|-----------|-------|
| `sun-sector/src/math.ts` | `Sources/SunSector/Angles.swift` |
| `sun-sector/src/sun-sector.ts` | `Sources/SunSector/View.swift` |
| `sun-sector/tests/math.ts` | `Tests/SunSectorTests/AngleTests.swift` |
| `sun-sector/tests/sun-sector.ts` | `Tests/SunSectorTests/ViewTests.swift` |

## Fast Verification (7-9 tool uses vs 32+)

1. Read `/Users/sderle/code/sun-sector-swift/docs/tasks.md` (phase checklist)
2. Read `/Users/sderle/code/sun-sector-swift/sun-sector/src/sun-sector.ts` (TS implementation)
3. Read `/Users/sderle/code/sun-sector-swift/sun-sector/tests/sun-sector.ts` (TS test data)
4. Read `/Users/sderle/code/sun-sector-swift/Sources/SunSector/View.swift` (Swift impl)
5. Read `/Users/sderle/code/sun-sector-swift/Tests/SunSectorTests/ViewTests.swift` (Swift tests)
6. Read `/Users/sderle/code/sun-sector-swift/Tests/SunSectorTests/TestFixtures.swift` (test data)
7. Run: `cd /Users/sderle/code/sun-sector-swift && swift test`

## Project-Specific Notes

- Test data is for 3 locations: Hemphill TX, Philadelphia PA, Kyiv UA
- TypeScript test timestamps are in milliseconds (multiply by 1000 from Unix seconds)
- Phase status tracked in `/Users/sderle/code/sun-sector-swift/docs/tasks.md`
