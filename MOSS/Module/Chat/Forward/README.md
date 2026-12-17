# Message Forwarding Module

The forwarding module handles both chat messages and content imported from the Share Extension. It can send to DMs, groups the user is still in, and channels the user can post in, with multi-target selection and an optional note.

## Supported Content

`ForwardSharedItem` currently supports:

- Text and URLs.
- Local/remote images, videos and files.
- Encrypted remote images, videos and files (keeps metadata such as `fileKey` and thumbnails; the body is not downloaded during preview).
- Contact, group and channel cards.

`ForwardSharedData.items` is the message list in the original conversation order. It supports both single-message and ordered multi-message forwarding.

## Directory Layout

```text
Forward/
├── Manager/
│   ├── ChatForwardManager.swift       # Target conversations, availability and send orchestration
│   └── ChatForwardManager+Send.swift  # Conversion of each content type to SendMsgParams
├── Model/
│   └── ForwardChatModel.swift         # Target conversation and disabled reason
├── View/
│   ├── ListView/                      # Recent conversations and target selection
│   └── SendView/                      # Content preview, note and send confirmation
├── ViewController/                    # Forwarding flow controllers
├── ForwardService*.swift              # Page entry points and message conversion
└── ForwardSharedData.swift            # Unified forwarding data model
```

## Public Entry Points

`ForwardServiceProtocol` provides:

- `presentShareForwardPage()`: reads the Share Extension data from the App Group and presents the forward page.

Chat messages are converted to `ForwardSharedItem` via `ForwardService.presentMessageForwardPage(messageID:)` and then enter the same flow.

## Target Filtering and Sending

- DMs can be targets directly.
- Groups require the current user to still be a member.
- Channels require the current user to still be a member; the disabled reason is recomputed before sending is confirmed, to handle permission changes while the page is shown.
- Conversations that cannot be forward targets, such as team accounts, are filtered out.
- Each target receives the `items` in order, and the note is sent last as a text message.

## Encrypted Media Notes

- Encrypted remote resources must carry a valid 32-byte Base64 `fileKey`.
- Images/videos must keep their dimensions; videos must also keep duration and thumbnail.
- The encrypted video cover and body share the same `fileKey`.
- Forwarding reuses the remote ciphertext resource; it must not degrade to a plaintext URL or download the full file during the forward preview.
