# Contact Module

The Contact module provides friend relationships, new friends, contact profiles, and contact/group/channel list selection.

## Public Interface

`ContactServiceProtocol` is obtained through `ContactServiceInstance()` and mainly provides:

- The unread count of new friends.
- Adding contacts, the new friends list and the friend request flow.
- Present entry points for the contact, group and channel lists.
- Entry points for user profile and team account profile pages.

## Directory

```text
Contact/
├── Add/          # Entry points for adding contacts: Pubkey search, QR scan, etc.
├── ChannelList/  # Channel list, search and selection
├── ContactList/  # Contact list, contact cards and forward selection
├── GroupList/    # Group list and selection
├── NewFriends/   # Friend request list
├── Profile/
│   ├── About/         # Bio details
│   ├── Confirm&Edit/  # Request confirmation and contact info editing
│   ├── Contact/       # Contact profile
│   ├── Request/       # Sending friend requests
│   ├── Settings/      # Settings such as remark, block and delete
│   ├── Team/          # Team account profile
│   └── View/          # Shared views of the profile pages
└── Root/         # Contacts tab, Manager and list Views
```

## Data and Relationships

- `ContactEntity` stores contact data.
- `ContactRelationshipEntity` stores relationship states such as request, friend, deleted and blocked.
- `UserMetadataEntity` / `ServerMetadataEntity` provide user and team account profiles.
- `ContactService.searchAndPushProfile` fetches the user profile through Relay/API when the local profile is insufficient, and then opens the Profile.

After relationship events are written to the database, the UI is refreshed through notifications such as `.ContactRelationShipDidUpserted` and `.ContactDidUpserted`. The new friends badge is maintained by `ContactService` / the Contact Manager.

## List Boundaries

- `ContactList`, `GroupList` and `ChannelList` can all be shown as business pickers through configuration.
- The Forward module can reuse this data, but whether sending is allowed is still checked again by Chat/Forward based on membership and channel permissions.
- Search is provided by the Search module; the Contact module is responsible for the concrete list scenarios, selection configuration and page navigation.

When changing the friend relationship flow, also check Nostr events, database state, profile page buttons, the new friends badge and account switching.
