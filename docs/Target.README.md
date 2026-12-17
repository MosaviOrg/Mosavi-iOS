# App Target and Build Configuration

The project has a single App target, `Mosavi`, with two app extensions and one unit test target.

## Targets

| Target | Type | Bundle ID |
| --- | --- | --- |
| `Mosavi` | App | `$(APP_BUNDLE_IDENTIFIER)` |
| `MosaviNotificationService` | Notification Service Extension | `$(APP_BUNDLE_IDENTIFIER).NotificationService` |
| `MosaviShareExtension` | Share Extension | `$(APP_BUNDLE_IDENTIFIER).ShareExtension` |
| `MOSSTests` | Unit Tests (hosted by `Mosavi`) | `$(APP_BUNDLE_IDENTIFIER).tests` |

Signing identity comes from `Config/Base.xcconfig`, which every build configuration of the project uses:

| Setting | Placeholder | Used by |
| --- | --- | --- |
| `DEVELOPMENT_TEAM` | empty | Signing of all targets |
| `APP_BUNDLE_IDENTIFIER` | `com.example.moss` | Bundle IDs above |
| `APP_GROUP_IDENTIFIER` | `group.com.example.moss` | App Group and Keychain access group in the entitlements, and the `AppGroupIdentifier` Info.plist key read by `GROUP_NAME` in `MOSS/Extension/ExtensionBase.swift` |

To build with your own Apple developer account, copy `Config/Local.example.xcconfig` to `Config/Local.xcconfig` (git-ignored) and set your values; `Base.xcconfig` includes it when present. CI can generate the same file or pass the settings to `xcodebuild` directly.

Target-level files live in `MOSS/Base/Mosavi/`, `NotificationService/Mosavi/` and `ShareExtension/Mosavi/`. `GoogleService-Info.plist` is git-ignored and, when present, copied into the App target by the `Copy Firebase Config` build phase.

## Build Configurations and Schemes

| Scheme | Target | Run / Test | Archive |
| --- | --- | --- | --- |
| `Mosavi` | `Mosavi` | `Debug` | `Release` |

Only the `Debug` and `Release` build configurations exist. The app supports only the production environment: both read the same keys from `AppConfig.plist`, and `AppTool.buildConfig` only distinguishes the build type.

Business code should use `AppTool` for build configuration checks instead of inferring them from scheme names or Bundle IDs.

## Image Resources

| Asset catalog | Used by |
| --- | --- |
| `MOSS/Resource/Assets.xcassets` | Shared business icons and colors of the App |
| `MOSS/Resource/MosaviBrand.xcassets` | Brand images of the App and the Share Extension |
| `MOSS/Resource/MosaviIcon.xcassets` | Home screen App Icon |
| `ShareExtension/Resource/Assets.xcassets` | File icons and colors of the Share Extension |

The Notification Service Extension does not reference these images.

## Checklist

1. When adding sources or resources, check the target membership of the App and both extensions.
2. When adding an App capability, check whether the extensions need the same dependency or shared model.
3. When changing a Swift Package dependency, check every App, Test and Extension target that consumes it.
4. When changing a scheme, check the Build Configuration used by Run, Test, Profile, Analyze and Archive.
