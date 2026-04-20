# AppVersionGate

Lightweight forced / optional update gate for iOS apps. Fetches a static JSON (e.g. from GitHub raw) and shows a sheet or full-screen cover if the running version is behind.

**Buy-once friendly**: judges within the same major version only, so existing v1 customers are never forced to re-purchase v2.

- Swift 6.1 / iOS 17+ / SwiftUI
- Zero backend — host your config JSON on GitHub raw, S3, Cloudflare Pages, etc.
- No third-party dependencies
- Silent on fetch failure (never blocks app launch)

## Install

`Package.swift`:

```swift
.package(url: "https://github.com/hiroooo/app-version-gate", from: "0.1.0"),
```

```swift
.product(name: "AppVersionGate", package: "AppVersionGate"),
```

## Config JSON

Host one JSON per bundle ID:

```json
{
  "storeUrl": "https://apps.apple.com/jp/app/id1234567890",
  "releaseNotes": { "ja": "...", "en": "..." },
  "updatedAt": "2026-04-20T12:00:00+09:00",
  "majors": {
    "1": { "latestVersion": "1.9.2", "minSupportedVersion": "1.5.0" },
    "2": { "latestVersion": "2.3.0", "minSupportedVersion": "2.2.0" }
  }
}
```

The gate looks up `majors[<current major>]` and compares against `latestVersion` / `minSupportedVersion`. If the current major has no entry in `majors`, the gate stays silent — this is the "buy-once" safety.

| Condition | Behavior |
|---|---|
| `current < minSupportedVersion` | **forced** (full-screen cover, App Store link only) |
| `min ≤ current < latestVersion` | **recommended** (sheet, "Later" dismisses for 24h) |
| `current ≥ latestVersion` | silent |
| major not in `majors` | silent |

## Usage

```swift
import SwiftUI
import AppVersionGate

@main
struct MyApp: App {
    @State private var versionGate = VersionGate(
        bundleId: Bundle.main.bundleIdentifier ?? "com.example.app",
        currentVersion: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0.0",
        configBaseURL: URL(string: "https://raw.githubusercontent.com/you/app-config/main")!
    )
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            MyRootView()
                .versionGate(versionGate)
                .task { await versionGate.check() }
                .onChange(of: scenePhase) { _, new in
                    if new == .active { Task { await versionGate.check() } }
                }
        }
    }
}
```

The gate fetches `\(configBaseURL)/\(bundleId).json`.

## License

MIT
