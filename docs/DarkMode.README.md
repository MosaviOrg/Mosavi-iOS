# Dark Mode

The app implements Dark Mode through the dynamic colors/images of the Asset Catalog and the interface style control in `SettingsService`. Theme initialization happens early in business service registration, so pages should prefer dynamic resources and not cache fixed light or dark color values.

## Colors

- Dynamic theme colors are in `MOSS/Resource/Assets.xcassets/ThemeColor`.
- Fixed base colors are in `MOSS/Resource/Assets.xcassets/Color`.
- Business code should prefer the generated color resources, such as `.bgColorBrandLight` and `.textColorPrimary`.
- Brand images are in `MosaviBrand.xcassets`.

```swift
let container = UIView()
container.backgroundColor = .bgColorBrandLight

let titleLabel = UILabel()
titleLabel.textColor = .textColorPrimary
```

A dynamic `UIColor` assigned directly to a UIKit property updates with the trait collection. If a color is resolved early, written into an `NSAttributedString` or handed to a third-party component that does not support dynamic colors, use ClientUI's `.resolvedAppearanceColor` to resolve it to the current appearance, or MossKit's `.darkModeVariant` to get the dark value explicitly, and regenerate the content when the theme changes.

`resolvedAppearanceColor` reuses `ClientUIEnvironment.isDarkInterfaceStyleProvider`, which the app implements by returning `SettingsServiceInstance.isDarkInterfaceStyle`, following the manual-appearance and follow-system rules. It reads the current state on every access and does not cache the resolved result.

## Images

In Assets, set the image's Appearances to `Any, Dark`. Usage is the same as for regular resources:

![Dark Mode image configuration in Assets](../Resource/dark_mode1.png)

```swift
button.setImage(.eyeClose24, for: .normal)
```

If the design uses two different resource names instead of Any/Dark variants of a single imageset, choose between them uniformly based on `SettingsServiceInstance.isDarkInterfaceStyle` instead of scattering custom checks.

## Settings and Notifications

`SettingsService` maintains the following state:

- `darkModeEnableFollowSystem`: whether to follow the system.
- `darkModeEnableDark`: whether Dark Mode is enabled when not following the system.
- `isDarkInterfaceStyle`: whether the interface is currently dark.
- `updateDarkMode(followSystem:enableDark:)`: updates the cache and the window style, and posts a notification.

Observe `DarkModeDidChangedNotification` when custom cached content needs refreshing:

```swift
NotificationCenter.default.addObserver(
    self,
    selector: #selector(reloadData),
    name: DarkModeDidChangedNotification,
    object: nil
)
```

`SettingsGeneralViewController` is an example of notification-driven refresh.

## Special Components

`YYLabel` is no longer adapted through a global extension. Plain and rich text should be re-colored or rebuilt by the owning View / ViewController through its existing refresh flow when the theme changes.

* Always resolve `.resolvedAppearanceColor` from the original theme color; do not resolve an already-resolved static color again.
* The detail comment cell re-applies the nickname and time colors in `updateUI()`, reusing the detail page's existing theme reload flow.
* The login/sign-up page rebuilds the agreement rich text in `traitCollectionDidChange`:

```swift
override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
    super.traitCollectionDidChange(previousTraitCollection)
    protocolLabel.attributedText = AccountBaseUI.protocoloAttrStr()
}
```

When adapting third-party SDKs or custom-drawn components, first check whether they preserve the dynamic `UIColor`. Only observe the notification or override the trait callback when it cannot update automatically.
