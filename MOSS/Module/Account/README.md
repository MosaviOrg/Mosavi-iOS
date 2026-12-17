# Account Module

The Account module handles login, sign-up, the current login state, the multi-account list, account switching, profile caching and account removal.

## Public Interface

`AccountServiceProtocol` lives in `MOSS/Contracts` and is obtained through `AccountServiceInstance()`. It mainly provides:

- `userAccount`, `loginPubkey`, `isLogin`, `accountList`.
- Updating the current user's Metadata.
- Logout and account deletion.
- Opening the login, sign-up and account management pages.

## Core Objects

### AccountService

- Holds the current `loginNsec` and `loginUserAccount`.
- After login/sign-up completes, saves the account, updates the multi-account list and posts account change notifications.
- Before switching accounts, posts `.UserAccountBeforeSwitchNotification` so AppRoot first tears down the old account's Gateway, Relay, database and business services.
- After a successful switch, posts `.UserAccountDidChangedNotification`, and the logged-in root container rebuilds the new account environment.
- At launch, derives the pubkey from the nsec in the Keychain, then restores and validates the current `UserAccount` from the `AccountManager` account list, preventing incomplete caches from forming a fake login state.
- After the launch migration, if the account Metadata cache does not exist, cleans up Account Keychain credentials left over after uninstall and reinstall.

### AccountManager

- Manages the multi-account list; the most recently logged-in account comes first in the display list.
- Assembles account data from the Keychain private key list and the local Metadata cache.
- Adds, updates and removes accounts and posts `.AccountListDidUpdate` / `.UserAccountDidRemove`.
- When removing an account, also deletes the user database under `Documents/wcdb/<pubkey>`.
- Manages the account page tip state after a version upgrade.

### UserAccount

A non-serializable runtime account object that combines the `KeyPair` and `UserMetadata` provided by `MossNostrKit`. Its log description never prints the private key, and the whole object is never written to a cache.

## Caching

- Current login nsec: `AccountKeychainStore`, with Keychain accessibility `AfterFirstUnlockThisDeviceOnly`.
- Multi-account private keys: the `privateKeyHex` array is saved to `AccountKeychainStore` in account order.
- Multi-account profiles: a `[String: UserMetadata]` indexed by pubkey is saved to `KeyValueCache`; a decoding failure does not block restoring accounts from private keys.
- Current account: restored from the multi-account list by the pubkey matching the Keychain nsec; no duplicate cache is saved separately.
- User business data: WCDB databases isolated by pubkey.

When changing account storage, consider storage consistency, Extension access, logout cleanup and multi-account switching together.

## Directory Structure

```text
Account/
├── AccountManager/       # Multi-account list, add/remove and switching
├── Api/                  # Profile and account termination APIs
├── HistoryEvent/         # Login history event sync tasks
├── View/                 # Shared login/sign-up UI and Loading
├── ViewController/       # Login, sign-up, key and profile editing pages
├── ViewModel/            # Login, sign-up, avatar upload and Loading state
├── AccountKeychainStore.swift
├── AccountService*.swift
└── UserAccount.swift
```

## Key Notifications

- `.UserAccountBeforeSwitchNotification`: Clean up the old environment before switching accounts.
- `.UserAccountDidChangedNotification`: Login, sign-up, logout or switch completed.
- `.UserMetadataDidChangedNotification`: The current account's profile changed.
- `.UserAccountDidRemove`: An account was removed from account management.
- `.AccountListDidUpdate`: The multi-account list cache changed.
