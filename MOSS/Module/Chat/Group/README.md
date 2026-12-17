# Group Chat Module

The group module handles group creation, joining, members and admins, group profile, notices, group notifications, event handling, and database coordination. `GroupService` is created per logged-in account, and its lifecycle is managed by `ChatService`.

## Directory Layout

```text
Group/
├── Api/          # Group API requests and responses
├── BaseUI/       # Shared group UI constants and components
├── EditInfo/     # Editing group name, avatar and other profile info
├── Manage/       # Admins, owner transfer, group notifications and management pages
├── Member/       # Create, add, apply, list, mention and multi-select
├── Notice/       # Group notices
└── Service/
    ├── Coordinator/  # GroupChatDBCoordinator, the single write path from API/push to DB
    ├── GroupHelper/  # Group helper tasks
    ├── Subscriber/   # GroupChat business message subscription and action parsing
    └── GroupService*.swift
```

## Service Layer

`GroupService` is split by responsibility:

- `Api`: group API calls.
- `Event`: handling of Nostr group events.
- `Join`: join/apply flow.
- `Member`, `Admin`, `Manager`: members, admins and management capabilities.
- `Metadata`: reading and updating group profile.
- `Key`: group keys and related sync.
- `DataHandle`: handling of API results and business data.
- `Subscriber`: consumes GroupChat business actions from the shared Gateway.
- `GroupChatDBCoordinator`: single entry point for persisting members, admins, applications, notifications, transfers and metadata.

## Members and Management

- `Member/Create`: create a group.
- `Member/Add`: add members.
- `Member/Apply`: join applications and the approval list.
- `Member/MemberList`: member list.
- `Member/MemberSelect`: mention, owner selection and transfer selection.
- `Member/MultiSelect`: multi-select scenarios such as admins, removing members and group call members.
- `Manage/Admin`: admin list and configuration.
- `Manage/ChangeOwner`: owner transfer.
- `Manage/Notification`: group notification entry and management.

Chat details, group remarks and "my alias in the group" live in the upper-level `Chat/Detail`, and group call media capabilities live in `Module/Call`; the Group module only keeps the related selection and business entry points.

## Data and Lifecycle

- Group metadata, members, applications and keys are written to `GroupMetadataEntity`, `GroupMemberEntity`, `GroupApplyEntity` and `GroupKeyEntity`.
- Real-time business actions, HTTP APIs and Nostr events should all go through Group Service / Coordinator, so pages never assemble incomplete database state themselves.
- Login history, wake-up sync and legacy group upgrades are triggered by `ChatServiceProtocol` / Relay tasks.
- When changing member or owner logic, also check permission filtering, notification messages, conversation state, group keys and account switching.
