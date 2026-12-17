# Componentization

All direct dependencies are managed by Swift Package Manager; CocoaPods is no longer used. Dependency sources and versions are defined by `MOSS.xcodeproj/project.pbxproj` and `MOSS.xcworkspace/xcshareddata/swiftpm/Package.resolved`. After cloning, open `MOSS.xcworkspace` directly. Local component debugging uses the Swift Package Manager Local Package feature.

## Swift Package Manager

### Core Components

| Component | Managed by | Repository |
| --- | --- | --- |
| `MossWebKit` | Swift Package Manager | `MosaviOrg/MossWebKit` |
| `MossKit` / `MossKitExtension` | Swift Package Manager | `MosaviOrg/MossKit` |
| MMKV | Swift Package Manager | `Tencent/MMKV` |
| `MossClientCore` / `MossClientNet` / `MossClientDB` / `MossClientRelay` | Swift Package Manager | `MosaviOrg/MossClientCore` |
| `MossClientUI` | Swift Package Manager | `MosaviOrg/MossClientUI` |
| `MossNostrKit` / `MossNostrKitRelay` | Swift Package Manager | `MosaviOrg/MossNostrKit` |

The following adapted components are also integrated only through Swift Package Manager:

- `CYLTabBarController`, `CrowdinSDK`, `AlertToast`, `ISEmojiView`, `HXPhotoPicker`.
- `FSPagerView`, `SCIndexView`, `LEEAlert`.
- `YYText`, `SheetViewController`, `FWPopupView`.
- `SnapKit`, `UITextView-Placeholder`, `CryptoSwift` and other public dependencies.

The complete list of direct dependencies and their requirements is defined by `MOSS.xcodeproj/project.pbxproj`; the resolved versions or branch commits are defined by `Package.resolved`.

The following remote versions are currently used:

* MossKit: `2.0.0`, pinned by the app, Core and ClientUI.
* MossClientCore: `0.8.0`, pinned by the app and ClientUI.
* MossClientUI: `0.3.0`, depending on remote Core `0.8.0` and MossWebKit `0.2.0`.
* MossWebKit: `0.2.0`, pinned by the app and ClientUI.
* MossNostrKit: `0.3.0` or a later `0.x` release, required by the app, Core and ClientUI.

The app, Core and ClientUI all use the remote source for a given package; the exact commit is locked by the main project's `Package.resolved`. After cloning, no adjacent local SDK repositories are needed. To modify an SDK locally, replace the dependency as described below.

## Main Project Responsibilities

* `MOSS/App`: host runtime configuration, request metadata, routing, logging, error presentation, global UIKit adaptation and SDK integration. See the [App README](../MOSS/App/README.md).
* `MOSS/Contracts`: cross-module service protocols and shared models. Concrete implementations stay in their owning modules. See the [Contracts README](../MOSS/Contracts/README.md).

This directory reorganization keeps the original types, call patterns and target membership, and adds no new build target or SDK dependency.

## Debugging a Swift Package Locally

All Swift Packages use the same local debugging flow. Taking `MossKit`, `MossClientCore` or `MossNostrKit` as an example:

1. Clone the component repository locally.
2. Remove the corresponding remote package in Xcode's Package Dependencies.
3. Use **Add Package Dependency > Add Local** and select the local repository.
4. Check that every target consuming the component is still linked to the correct product.

Current main product-to-target mapping:

- `MossWebKit`, `MossKit`, MMKV: `Mosavi`.
- `MossKitExtension`, `MossClientCore`: `Mosavi`, `MosaviNotificationService`, `MosaviShareExtension`; `MossClientCore` is also used by `MOSSTests`.
- `MossClientNet`, `MossClientDB`: `Mosavi` and `MOSSTests`.
- Core keeps file encryption, chunked read/write, general app/network observers and MSLogger. Net provides networking and resource access and depends one-way on Core. Relay and ClientUI use Net.
- Video cache task coordination belongs to `MossClientNet`; there is no separate `MossClientMedia` product anymore.
- `MossClientUI`: `Mosavi`. A standalone package providing basic UI components, table cells, navigation containers, VC lifecycle and navigation styles, year picker, touch and text gestures, ring progress, haptic feedback, web pages and transitions, and the resources these components need. It is not linked to the Notification Service or Share Extension.
- `MossNostrKit`: `Mosavi` and `MosaviNotificationService`.
- `MossNostrKitRelay`, `MossClientRelay`: `Mosavi`.
- `SnapKit`: `Mosavi` and `MosaviShareExtension`.
- `CYLTabBarController`, `CrowdinSDK`, `AlertToast`, `ISEmojiView`, `HXPhotoPicker`, `FSPagerView`, `SCIndexView`, `LEEAlert`, `YYText`, `FWPopupView`: `Mosavi`.

After replacing a local package, do not verify only the current scheme.

After restoring the remote dependency:

- Remove the local package reference and re-add the remote repository from the project configuration.
- Check that `Package.resolved` contains only the expected changes.
- Compare the Frameworks / Package Product linkage of the app target and the related extensions.

## Dependency Guidelines

- First-party SDKs and forked dependencies use repositories under `MosaviOrg`.
- For SDK versions, see "The following remote versions are currently used" above. When debugging locally or restoring remote dependencies, update the host and the related SDK manifests together, and update `Package.resolved` accordingly.
- Direct dependencies are integrated only through Swift Package Manager. Changes to dependency sources should be made in the corresponding source repository and then synced through the normal dependency flow.
- Before adding a component, check the product's linkage to all consuming targets to avoid importing the same product twice.
