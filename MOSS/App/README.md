# App Host Configuration and SDK Integration

`MOSS/App` holds the main project's runtime configuration, request metadata, routing, logging, error presentation and global UIKit adaptation.
This file describes the responsibilities of that code and the entry points where the main app configures the SDKs. The SDK configuration entry points remain in `MOSS/Base/AppDelegate/`, and account-related lifecycles are orchestrated by `MOSS/Module/AppRoot/`.

## Dependency Boundaries

* Business pages, state and flows belong to their owning Module. Cross-module calls go through the protocols in [Contracts](../Contracts/README.md) and `ServiceCenter`.
* The app provides branding, account, language, appearance and business policies. SDKs do not depend on the app or Contracts.
* Use the SDKs for generic capabilities; see each SDK's README for components and internals.

## Directory Responsibilities

```text
App/
├── Configuration/      # AppTool and runtime configuration
│   └── AppSettings/    # Settings split by App, Call, Chat, Moments, Upload, etc.
├── Network/            # App User-Agent
├── Routing/            # App scheme parsing and building
├── Telemetry/          # Log mode
├── Error/              # API error code mapping and error messages
├── Validation/         # Brand name validation
└── UIKit/              # Host status bar tap and navigation button background adaptation
```

* `Configuration/AppTool.swift` and its extensions provide app info, resource paths, system interaction and build configuration checks.
* `Configuration/AppSettings/` holds local defaults; no remote config source is connected, so the defaults always apply. Business code reads them from the owning configuration.
* `Network/AppUserAgent.swift` assembles request metadata such as language, brand, build configuration and foreground/background state.
* `Routing/AppScheme.swift` provides the app URL scheme request model, parsing and building. Dispatching is handled by AppDelegate.
* `Telemetry/MSLogger+Configuration.swift` selects the log mode for Debug and Release; the MSLogger implementation is provided by Core. The App Group log directory, switching and rotation live in `MOSS/Extension/MSLogger+AppGroupLogging.swift`.
* `Error/` converts business API error codes into errors and messages. `Validation/RegexTool.swift` validates names according to the current brand configuration.
* `UIKit/UIStatusBarManager+CAPHandleTapAction` posts a notification on status bar taps. `UIBarButtonItem+SharedBackground` installs an initializer swizzle in `+load` to set the navigation button background policy on iOS 26 and later.

## SDK Configuration Entry Points

Paths in the table below are relative to `MOSS/Base/AppDelegate/`:

| File and entry point | Host responsibility |
| --- | --- |
| `AppDelegate+Env.swift` / `initializeEnv()` | Binds the network delegate; domains and keys are read from `AppConfig.plist` by `MOSS/App/Configuration/AppConfig.swift` |
| `AppDelegate+Network.swift` / `configureNetworkEnvironment()` | Configures the network environment, host-added request plugins, and the Gateway ping and reconnect intervals |
| `AppDelegate+SDK.swift` / `configureDatabaseEnvironment()` | Configures the database encryption switch and logs database errors |
| `AppDelegate+Relay.swift` / `configureRelayEnvironment()` | Configures the Relay timestamp, query mode, server public key and fetch limits, and loads message version rules per product |
| `AppDelegate+Upload.swift` / `configureFileUploadEnvironment()` | Configures the encrypted media chunk size, upload part size and concurrency limit |
| `AppDelegate+SDK.swift` / `configureClientUI()` | Binds the current appearance, language, camera business conditions and the Web external-open rules |

In `AppDelegate.swift`, `willFinishLaunchingWithOptions` selects the log mode before the first log, binds the network environment first, then configures each SDK environment and registers the business services.
When registering, Account and Settings are registered first, `SettingsServiceInstance.appRegisterService()` is called immediately to initialize the theme and language, and then the other services are registered. Keep this ordering when moving the integration points.

### Network and Gateway

`NetworkEnvironmentDelegate` is implemented by AppDelegate and dynamically provides:

* `networkEnvironmentApiEncryptEnabled`: the current API encryption setting.
* `currentKeyPair`: the current account identity.
* `userAgent`, `deviceID`: host request metadata.

Domain building, Gateway signing and the default request plugins are provided by Net. Business APIs belong to the `Api` directory of the owning Module and reuse `MossApiService`; the network base layer is not re-implemented in the App directory.

### ClientUI, Media and Web

`configureClientUI()` binds the following providers in one place; components read the current values when used:

* `isDarkInterfaceStyleProvider`: reads the current appearance from Settings.
* `languageCodeProvider`: reads the app language code; component strings come from the SDK's own resources.
* `canOpenCamera`: checks the current call state to decide whether the camera may be opened.
* `webExternalPathExtensionsProvider`: reads `AppSettings.Web.externalPathExtensions`, so call sites do not need to pass it again.

QR code business handling is plugged in through the one-shot `PhotoSelectSheetViewController.Configuration.handleQRCodeContent` or the default preview menu callback. The caller chooses the size specification, and the chat message media preview keeps its own business long-press menu.
`LoadingImageView` receives `AppTool.resourceLoadingAnimationFilePath` through its initializer; the brand animation file stays in the main project.
The terms page subclasses the SDK's `WebViewController` to customize the exit entry.
Navigation bar height adaptation is handled by `AppDelegate.setupConfiguration()`, which explicitly registers the host and SDK navigation controller types and configures NXNavigationExtension.

Images, colors and strings of shared components are provided by the ClientUI bundle itself. Business strings, brand resources and page flows are still maintained by the owning business modules.

## Account Lifecycle

SDK environment configuration and account session creation are two separate entry points: the former is done during AppDelegate launch, and the latter is handled by AppRoot on login, logout and account switching.

* `AppRootViewController+DB.swift` initializes the user database and creates tables, and clears the Relay fetch queue before releasing the old database.
* `AppRootViewController+Socket.swift` creates and holds the current account's Gateway environment, configures Relay, the fetch queue, recovery tasks and the call service, and then triggers the first physical connection. On logout it cleans up recovery tasks, calls, Relay and Gateway.
* `AppRoot/AwakenTask/` handles login-state recovery tasks, and `Account/HistoryEvent/` orchestrates history tasks during login and sign-up.

When changing configuration or dependencies, also check the call paths for launch, login, logout, account switching and foreground/background recovery.

## Related Docs

* [Contracts](../Contracts/README.md) and [Business Modules](../Module/README.md): cross-module calls and concrete business responsibilities.
* [Componentization](../../docs/Componentization.README.md): SDK versions, local debugging and Product / Target mapping.
* [ClientCore README](https://github.com/MosaviOrg/MossClientCore/blob/0.8.0/README.md): capabilities and integration of Core, Net, DB and Relay.
* [ClientUI README](https://github.com/MosaviOrg/MossClientUI/blob/0.3.0/README.md): components, resources and configuration interfaces.
* [MossKit README](https://github.com/MosaviOrg/MossKit/blob/2.0.0/README.md): general utilities and App Extension integration.
* [Target Configuration](../../docs/Target.README.md), [i18n](../../docs/i18n.README.md), [Dark Mode](../../docs/DarkMode.README.md): product configuration and page adaptation conventions.
