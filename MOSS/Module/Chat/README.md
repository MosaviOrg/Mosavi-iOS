# Chat Module

The Chat module provides DMs, groups, channels, team account conversations and the full message pipeline, including conversation recovery, message sending/receiving and storage, member management, detail pages, forwarding, previews and burn after reading.

## Public Interface

`ChatServiceProtocol` is obtained through `ChatServiceInstance()` and is mainly responsible for:

- Configuring the Chat lifecycle for the current account.
- Opening the message page and chat detail pages.
- Group/channel applications, the notification page and unread counts.
- Login history tasks, awaken tasks, channel message sync and group upgrade tasks.
- Burn-after-reading retries and expired message cleanup.

## Directory Layout

```text
Chat/
├── BurnAfterRead/  # Burn-after-reading settings, state and cleanup service
├── Channel/        # Channel creation, members, management, notices, subscriptions and DB coordinator
├── Detail/         # DM, Group and Channel detail pages and shared remark/alias pages
├── Forward/        # Message and Share Extension content forwarding
├── Group/          # Group creation, members, management, notices, subscriptions and DB coordinator
├── Message/        # Message page, Store, Sender, Fetcher, Operator
├── Model/          # Chat, Member, Message and layout models
├── Preview/        # File, media, text and team account content previews
├── Relay/          # Pages for relay unavailable and similar link states
├── Root/           # Conversation list and managers
├── Utils/          # Chat utilities
└── View/           # Member, search and notification UI shared by groups/channels
```

## Message Page

`Message` is layered into Store, View and ViewController:

- `Store/Manager`: message state and business management for one chat page.
- `Store/Fetcher`: first-screen, history and located-message loading for each conversation type.
- `Store/Sender`: `ChatMsgSender` / `ChatMsgSendService` and sending for each message type.
- `Store/Operator`: message operations such as delete, recall, retry and read.
- `ViewController/Base`: shared lifecycle and interactions of the message page.
- `ViewController/DM`, `Group`, `Channel`, `Team`: pages for each conversation type.
- `View`: message list, cells, input bar, voice, emoji, more panel and top banners.

Message data is ultimately written to `MessageEntity`, `ChatEntity`, `ChatMetadataEntity` and the corresponding FTS tables; the UI refreshes through database notifications and service publishers.

## Groups and Channels

- [Group README](./Group/README.md): group API, events, members, management and DB coordinator.
- [Channel README](./Channel/README.md): channel API, Gateway business messages, member paging, conversation recovery and DB coordinator.
- Shared member cells, selection state and `ChatMemberSearchView` live in `Chat/View`; permissions and data filtering are provided by Group / Channel.

## Other Features

- `Root`: Chat tab conversation list, pinning, unread counts and conversation recovery.
- `Detail`: DM, group and channel details; the remark and my-alias pages are shared by groups/channels.
- `Forward`: supports DM, group and channel targets and many message types; see [Forward README](./Forward/README.md).
- `Utils/AudioPlayer` / `Utils/AudioRecorder`: chat voice playback and recording, including permissions, playback preferences, audio session and call coordination.
- `Preview/File`: Quick Look file preview.
- `Preview/Media`: image, video and encrypted media preview and download.
- `Preview/Text/ChatTextPreviewView`: full-text chat preview, text selection and link taps.
- `Preview/Content`: structured content previews such as team accounts.
- `BurnAfterRead`: settings, request retries, TTL handling and expired message cleanup.

File type icons, download states and loading animations used by file messages and file forwarding live in `View/FileLogo` and are for the Chat module only.

## Lifecycle Notes

- `ChatService.configService(old:new:)` creates or cleans up the Group / Channel services as the account switches.
- The login history tasks and the login-state realtime Gateway are two separate paths; do not create a shared Gateway in history tasks.
- Channel conversation recovery depends on the my-channels list, channel metadata, membership and message sync together; inserting only a `ChatEntity` is not enough.
- When changing a message type, also check entity encoding, Sender, Fetcher, Cell, forwarding, notifications, history tasks and version compatibility rules.
