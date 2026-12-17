# Mine Module

The Mine module includes the Mine tab, user profile, settings and QR code features.

## Directory

```text
Mine/
├── Profile/   # Profile display/editing, avatar and ViewModel
├── QRCode/
│   ├── User/      # User QR code
│   ├── Group/     # Group QR code
│   ├── Channel/   # Channel QR code
│   └── Scan/      # Camera/album scanning and business routing
├── Root/      # Mine tab home page
└── Settings/
    ├── About/         # Version, terms, privacy policy
    ├── Account/       # Account info and account deletion entry
    ├── Feedback/      # Feedback
    ├── General/       # Language, Dark Mode, text size
    ├── Notification/  # System notification and preview settings
    ├── Privacy/       # Blocklist and channel invitation permission
    ├── RelayManager/  # Relay list, add, details and connectivity
    └── Root/          # Settings home page
```

## SettingsService

`SettingsService` implements `SettingsServiceProtocol` and is initialized first when services are registered at app launch:

- Language and `AppLanguageDidChangedNotification`.
- Follow-system / light / dark theme and `DarkModeDidChangedNotification`.
- Message text size.
- Notification preview settings.
- The privacy setting requiring permission for channel invitations, and its remote preference sync.
- Settings sync on account changes and app foreground/background transitions.

Other modules should read settings through `SettingsServiceInstance` and not read or write the internal cache keys directly.

`StepSlider.h/.m`, used by the text size setting, is located in `Settings/General/TextSize/View`. `TextSizeBottomBar` configures its steps and style, and it is used only by the Mine module.

## QRCodeService

`QRCodeService` implements `QRCodeServiceProtocol` and provides:

- Showing the QR code of the current user, a specified user, a group or a channel.
- Opening the camera/album scan page.
- Parsing user npubs, app business QR codes, groups and channels.
- Handling external URLs and unknown schemes with a remote preview fallback.

Scanning only parses and routes; joining a group/channel or opening a profile is done by the corresponding Service.

## Profile

- `Profile/Controller`: profile and edit pages.
- `Profile/ViewModel`: profile saving, avatar cropping/uploading and loading state.
- `Profile/View`: views for avatar, bio, gender, etc.

Profile updates sync the Account, the Database and the remote Profile API. When changing them, check the current account cache, the multi-account list and avatar temporary file cleanup.
