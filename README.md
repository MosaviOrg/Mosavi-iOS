# Mosavi iOS

The Mosavi iOS client, built on the Nostr protocol. It provides DMs, group chats, channels, Moments and audio/video calls.

## Getting Started

### Requirements

- An Xcode version compatible with the project's Swift Package dependencies and build workflow
- App target: iOS 16.0+
- Network access to the GitHub repositories used as Swift Package dependencies

### Setup

All dependencies are managed by Swift Package Manager; there is no need to run `pod install`.

MossKit, MossClientCore, MossClientUI and MossWebKit are pinned to the `MosaviOrg` remote tags `2.0.2`, `0.8.12`, `0.3.6` and `0.2.4` respectively, and MossNostrKit requires `0.3.2` or a later `0.x` release (resolved to `0.3.2` in `Package.resolved`). After cloning, open `MOSS.xcworkspace` directly; no local SDK repositories are required. For dependency constraints and local debugging, see [Componentization](./docs/Componentization.README.md).

Prepare the app configuration before building:

```bash
cp MOSS/Resource/Config/AppConfig.example.plist MOSS/Resource/Config/AppConfig.plist
```

`AppConfig.plist` is listed in `.gitignore`. The official Mosavi services are operated for the official app only; builds from this source need to be pointed at services you run yourself. Fill in your own service settings; the app targets a single production environment, so every build configuration reads the same keys:

| Key | Description |
| --- | --- |
| `baseDomain` | Entry domain for business APIs and resources. HTTP, resource, Gateway, Relay and call URLs are all derived from it |
| `apiKey` | API token used to sign Gateway requests |
| `clientKey` | Client private key (hex) used by features such as groups |
| `relayServiceServerPubkey` | Server public key of the Relay service for voice call messages |
| `encryptedFileSalt` | Hex salt for encrypted-file key derivation; must match the server. File uploads fail when it is empty |
| `crowdinDistributionHash` | Crowdin OTA distribution hash; Crowdin is disabled when empty |
| `appStoreURL` | Default App Store page opened by upgrade prompts; may be left empty |
| `messageVersionRulesDecryptKey` | Decryption key for the message version rules file; when empty, the rules are not loaded and the default configuration is used |

Message version rules are downloaded at build time by `ci_scripts/ci_fetch_msg_ver_rules.sh`. The API address and token are read from the `MSG_VER_RULES_BASE_URL` and `MSG_VER_RULES_TOKEN` environment variables; if either is not set, the download is skipped and the build is not affected.

Signing identity (team, Bundle ID and App Group) is configured in `Config/Base.xcconfig` with placeholder values. To use your own, copy `Config/Local.example.xcconfig` to `Config/Local.xcconfig` (git-ignored); see [Target Configuration](./docs/Target.README.md).

Push notifications use Firebase Cloud Messaging. To enable them, download `GoogleService-Info.plist` for your own Firebase project and place it at `MOSS/Base/Mosavi/GoogleService-Info.plist` (git-ignored; see `GoogleService-Info.example.plist` for the expected keys). A build phase copies it into the app when present; without it the app runs with Firebase and push notifications disabled.

On the first build, Xcode resolves the Swift Package dependencies. If a Package Plugin security prompt appears, trust `SwiftLintBuildToolPlugin`.
Xcode Cloud cannot show this interactive prompt, so `ci_post_clone.sh` enables Package Plugins for unattended builds, provided the dependencies are already locked by `Package.resolved`.

### SwiftLint

- Local builds run SwiftLint automatically through the Swift Package Manager `SwiftLintBuildToolPlugin`; no separate Homebrew installation is needed.
- The plugin may be upgraded from `0.65.0` to any compatible `0.65.x`; the resolved version is locked by `Package.resolved`.
- SwiftLint rules are configured in `.swiftlint.yml`. Violations are currently reported as build warnings and do not block compilation.
- If the plugin cannot load `sourcekitdInProc`, select the full Xcode you are using under `Settings > Locations > Command Line Tools` in Xcode.
- GitHub Actions reads the same SwiftLint version from `Package.resolved` and runs a separate strict check with `.swiftlint.yml`.

## Targets and Build Configurations

| App Target | Purpose | Common Schemes |
| --- | --- | --- |
| `Mosavi` | Release app | `Mosavi` |

- `Mosavi` has two extension targets, `MosaviNotificationService` and `MosaviShareExtension`. The unit test target `MOSSTests` is hosted by `Mosavi`.
- Only the `Debug` and `Release` build configurations exist, and both use the same production service settings from `AppConfig.plist`.
- For the detailed mapping, see [Target Configuration](./docs/Target.README.md).

## Architecture

```text
MOSS/
├── App/           # Host configuration, request metadata, routing, logging and SDK integration
├── Base/          # AppDelegate/, SceneDelegate and target configuration
├── Contracts/     # Cross-module service protocols and shared models
├── Extension/     # Capabilities shared by the main app and extensions
├── Module/        # Business modules such as Account, Chat, Contact, Discover
└── Resource/      # Assets, localization, remote rules and other resources
```

- [Business modules](./MOSS/Module/README.md)
- [App host and SDK integration](./MOSS/App/README.md)
- [Cross-module contracts](./MOSS/Contracts/README.md)

## Dependencies

- All direct dependencies are managed by Swift Package Manager; CocoaPods is no longer used.
- This repository is the source of the native iOS app (1.9.x). It links no analytics or crash-reporting SDK and contains no in-app debugging tools. `GoogleAppMeasurement` and `google-ads-on-device-conversion-ios-sdk` appear in `Package.resolved` only because the Firebase package declares them; they are not linked (the app links only `FirebaseCore` and `FirebaseMessaging`, for push notifications). The current Mosavi app (2.0) sends usage statistics and crash reports as described in its privacy policy.
- Business SDKs and runtime dependencies are all managed by Swift Package Manager, including `MossWebKit`, `MossKit`, `MossClientCore`, `MossClientUI`, `MossNostrKit`, `CYLTabBarController`, `FSPagerView`, `SCIndexView` and `LEEAlert`.
- `SwiftLintBuildToolPlugin` is also integrated through Swift Package Manager and does not need to be installed through Homebrew.
- First-party SDKs and forked dependencies use repositories under `MosaviOrg`. Exact versions and branches are defined by `project.pbxproj` and `Package.resolved`.
- For local component debugging, see [Componentization](./docs/Componentization.README.md).

## Key Development Patterns

### Service Protocol Decoupling

Cross-module calls should go through the protocols in `MOSS/Contracts`. Concrete implementations are registered in `AppDelegate.registerService()`:

```swift
ServiceCenter.shared.register(ChatService.self, for: ChatServiceProtocol.self)

let config = PushMessageConfiguration(chatId: chatId)
ChatServiceInstance()?.pushChatMessage(config: config)
```

The registration order matters: register `AccountService` and `SettingsService` first, immediately call `SettingsServiceInstance.appRegisterService()` to initialize the theme and language, and then register the remaining business services.

### Database (MossClientDB)

`MossClientDB` provides database entities, operators, FTS and the user database lifecycle. The main app configures the runtime environment and initializes the user database in the account flow.

```swift
userDatabaseHelper.initialize(
    pubkey: keyPair.publicKeyHex,
    privateKey: keyPair.privateKeyHex
)
userDatabaseHelper.createTables()
```

- Data is stored per user at `Documents/wcdb/<pubkey>/database.db`.
- The app enables the WCDB cipher with the user's private key and falls back to legacy plaintext databases.
- When adding a table, update the entity, `DatabaseTableName` / `DatabaseVirtualTableName`, the `UserDatabaseHelper` table registration and the corresponding operator in `MossClientDB`.

### Localization and Dark Mode

- Use `"localization_key".localized` for user-facing text.
- Observe `AppLanguageDidChangedNotification` for runtime language changes.
- Prefer the generated color assets in `Assets.xcassets/ThemeColor` for theme colors.
- See [i18n](./docs/i18n.README.md) and [Dark Mode](./docs/DarkMode.README.md) for details.

## Third-Party Services

Depending on configuration, the app talks to the following third-party services:

- **Stream** ([getstream.io](https://getstream.io)): audio and video calls through the Stream Video SDK.
- **Firebase Cloud Messaging**: push notifications, enabled only when `GoogleService-Info.plist` is present.
- **Apple NTP** (`time.apple.com`): network time synchronization through Kronos.
- **Crowdin OTA** (optional): over-the-air translation updates, disabled when `crowdinDistributionHash` is empty.

## Trademarks

"Mosavi", the Mosavi logo and app icons are trademarks and are not licensed under the AGPL. If you distribute a fork, change the app name, icons, bundle identifier, App Group and URL scheme so that your build cannot be confused with the official app. See [TRADEMARKS.md](TRADEMARKS.md) for details.

## Contributing

- `main` is the default branch. Create a separate branch for each change and merge it back through a pull request.
- Common branch name prefixes: `feature/...`, `fix/...`, `refactor/...`, `docs/...`.
- See [CONTRIBUTING.md](CONTRIBUTING.md) for commit messages, validation and merge policy, [SECURITY.md](SECURITY.md) for reporting vulnerabilities, and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) for community expectations.

## Repository Layout

- `MOSSTests/`: the `MOSSTests` unit test target.
- `NotificationService/`: source and resources of the Notification Service Extension.
- `ShareExtension/`: source and resources of the Share Extension.
- `docs/`: development docs on targets, componentization, Dark Mode, i18n and more.
- `.github/workflows/swiftlint.yml`: standalone SwiftLint CI using `.swiftlint.yml`.
- `ci_scripts/ci_post_clone.sh`: after an Xcode Cloud clone, validates the workspace and the Swift Package lock file and enables the locked Package Plugins.
- `ci_scripts/ci_fetch_msg_ver_rules.sh`: downloads the message version rules.

## Key Constraints

1. Generic capabilities belong to the SDKs, host configuration belongs to `App`, and business modules communicate through the `Contracts` protocols and `ServiceCenter`.
2. After replacing a local Swift Package, check every app and extension target that consumes it.
3. The Share Extension and the main app share data through the corresponding App Group. The target mapping is in `MOSS/Extension/ExtensionBase.swift`.
4. When changing Relay, WebSocket, Call or history tasks, also verify login, logout, account switching, foreground/background recovery and the database lifecycle.

## License

Copyright (C) 2026 Mosavi

Mosavi iOS is licensed under the [GNU Affero General Public License v3.0](LICENSE),
with an [additional permission under section 7](LICENSE-EXCEPTION) that allows
the app to be linked with the Stream Video SDK, which is distributed under
Stream's own license.

Third-party code and the app's own assets are listed in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
