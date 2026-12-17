# Channel Chat Module

The Channel module handles channel creation and joining, profile maintenance, members/admins/blacklist, announcements, management settings, real-time business actions, message sync, and database coordination. `ChannelService` is created per current account, and its lifecycle is managed by `ChatService`.

## Directory

```text
Channel/
├── Api/         # Channel profile, member, and announcement APIs
├── EditInfo/    # Channel creation and profile editing
├── Guide/       # Channel guide page
├── Manage/      # Management page, admins, owner transfer, channel notifications
├── Member/
│   ├── Add/     # Add members
│   ├── Apply/   # Join requests
│   ├── Block/   # Blacklist add, list, and remove
│   ├── Data/    # Pagination state and remote data providers
│   ├── List/    # Member, mention, and owner-selection lists
│   ├── Select/  # Selection pages such as admin / remove member
│   └── View/    # List, filter, and search entry views
├── Notice/      # Channel announcements
└── Service/
    ├── ChannelDBCoordinator/  # Persists metadata, members, messages, and conversation state
    ├── Subscriber/            # Parses Gateway channel business actions
    ├── ChannelMyListSyncTask.swift
    └── ChannelService*.swift
```

The channel chat page and detail page live in `Chat/Message/ViewController/Channel` and `Chat/Detail/Channel`; the channel QR code lives in `Mine/QRCode/Channel`. They are not duplicated in this directory.

## Service and Real-time Pipeline

`ChannelService` holds the following for the current account:

- `MossApiService`: channel HTTP APIs.
- `ChannelDBCoordinator`: writes API responses, history tasks, and real-time actions to the database in one place.
- `ChannelChatSubscriber`: consumes channel business messages from `GatewayWebSocketPublisher.channelChatPublisher` and handles actions such as create, join, profile, member, blacklist, transfer, and notification.

On the relay side, `ChannelAggregateSubscriber` receives Nostr events through the channel aggregate subscription. Both message streams must keep `ChannelMetadataEntity`, `ChannelMemberEntity`, messages, and `ChatEntity` state consistent.

## My Channels and Conversation Recovery

`ChannelMyListSyncTask` syncs "My Channels" through a paginated API:

- Reads the last cursor from `SettingsOpr(.sinceOfMyChannelList)`.
- Fetches all pages according to the server's `hasMore`.
- Uses the maximum `maxUpdatedAt` across all responses as the next `since`.
- The Coordinator restores, hides, or removes channel conversations based on metadata and the current membership.

Conversation recovery cannot rely on the member table alone: the channel list requires valid channel metadata, and after rejoining, history messages and unread state must be synced as well.

## Members and Search

- The main member list is built on `BaseChannelMemberListViewController` and `ChannelMemberListView`.
- Selection scenarios are built on `BaseChannelMemberSelectViewController`, including remove member, add admin, and blacklist.
- Remote member lists maintain pagination state through a Data Provider.
- The search UI reuses `Chat/View/MemberSearch/ChatMemberSearchView`; the data layer is provided by the Search module.
- Member search: `/v1/channels/{channelId}/members/search`.
- Blacklist search: `/v1/channels/{channelId}/blacklist/search`.
- Pagination always follows the server's `hasMore`, never inferred from the number of returned items.

## Module Boundaries

- Channel: pages, role permissions, channel lifecycle, business actions, and DB coordination.
- Search: search APIs, search models, `SearchManager` / `SearchOperator`.
- Shared Chat views: member cells, search view, and selection state reused by groups and channels.
- Mine: channel QR code display and scan routing.
- MossClientRelay: channel Nostr aggregate subscription and shared relay event handling.
- AppRoot / Account: orchestration of channel awaken tasks and login history tasks.

When changing channel logic, also check the page pop-back, conversation recovery, unread counts, history messages, current logged-in account, and shared Gateway state after join / leave / blacklist / transfer.
