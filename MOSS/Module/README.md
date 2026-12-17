# Business Modules

`MOSS/Module` organizes pages, services and state management by product area. Cross-module calls should go through the capabilities exposed in `MOSS/Contracts`; concrete implementations are registered by `AppDelegate.registerService()` in `MOSS/Base/AppDelegate/`.

## Directory

```text
Module/
├── Account/       # Login, sign-up, multiple accounts and account lifecycle
├── AppRoot/       # Launch screen, signed-in root container, TabBar and global lifecycle orchestration
├── AppService/    # Shared app services: push, version migration, team accounts, link preview
├── Call/          # DM/group audio and video calls, Stream, CallKit, Gateway adaptation
├── Chat/          # Conversations, messages, groups, channels, forwarding and burn after reading
├── Contact/       # Contacts, group/channel lists, new friends and profile pages
├── Discover/      # Discover tab and Moments
├── Mine/          # Profile center, settings and QR codes
├── Search/        # Global and in-module search
```

## Module Overview

### Account

- `AccountServiceProtocol` exposes the login state, account list, logout and page entry points.
- `AccountService` manages the current account lifecycle, and `AccountManager` manages the multi-account list.
- The current signed-in nsec is stored in the Keychain. Before an account switch, AppRoot is notified to clean up the old account's database and realtime connections.
- See the [Account README](./Account/README.md).

### AppRoot

- `StartUp`: welcome page and login/sign-up entry.
- `Tabbar`: `MainTabBarViewController` and the root page of each tab.
- `AppRootViewController`: configures the database, AppConfig, Gateway, Relay, Call, push and account-related services.

### AppService

- `Push`: push routing for DMs, groups and channels.
- `Version`: device/user version migration and upgrade prompts.
- `Team`: team account data updates.
- `Link`: invitation links and QR code scheme preview.

### Chat

Provides DM, group chat, channel and team account message pages, as well as the conversation list, details, forwarding, preview and burn after reading. See the [Chat README](./Chat/README.md).

### Contact

Provides contacts, new friends, contact/group/channel selection lists and profile pages. See the [Contact README](./Contact/README.md).

### Discover

`Root` is the Discover tab; `Moments` provides the feed, publishing, details, interactions and messages. See the [Moments README](./Discover/Moments/README.md).

### Mine

Includes the profile, settings, Relay management and privacy configuration, as well as user/group/channel QR codes and scan routing. See the [Mine README](./Mine/README.md).

### Search

Provides contact, group, channel, message and Pubkey search, and several general search result pages. See the [Search README](./Search/README.md).

### Call

Reuses the shared Gateway to carry the Call business protocol, provides media through Stream Video, and integrates CallKit / PushKit. See the [Call README](./Call/README.md).

## Dependency Boundaries

- Use the SDKs such as `MossKit`, `MossClientCore`, `MossClientNet`, `MossClientUI` and `MossNostrKit` for generic capabilities.
- When one Module calls another, it goes through the business service protocols in `Contracts` and `ServiceCenter`, and does not depend directly on the other's pages or internal Services.
- Account-bound objects are created and destroyed by AppRoot on login, logout and account switching, so that no singleton keeps holding an old `KeyPair` or database.
- Member UI shared by groups and channels lives in `Chat/View`; permission filtering and data sources remain the responsibility of each business module.
