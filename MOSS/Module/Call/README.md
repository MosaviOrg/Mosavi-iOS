# Audio/Video Call Module

The Call module provides DM and group audio/video calls. Business signaling goes over HTTP and the WebSocket shared with the login session. Media uses the Stream Video SDK, and incoming VoIP calls are handled through CallKit / PushKit.

## Public Interface

`NewCallService` implements `ChatCallServiceProtocol` and is accessed through `ChatCallServiceInstance`. It mainly provides:

- Configuring or clearing the current account identity.
- Starting, receiving, answering and ending DM calls.
- Starting, joining, inviting to and maintaining group calls.
- Exposing the current call state and the group call presentation state.
- Blocking incompatible business operations during a call.

## Directory Layout

```text
Call/
├── NewData/
│   ├── HTTP/        # Call HTTP API
│   ├── Model/       # API, business, media and error models
│   ├── Service/     # NewCallService and signaling entry points
│   ├── Session/     # Account-level Controller, state store and per-call resource lifecycle
│   ├── Stream/      # Stream Video client, media control and delegates
│   ├── Subscriber/  # WebSocket Call event subscription
│   ├── View/        # DM / Group page adapters
│   └── VoIP/        # PushKit / CallKit
└── View/
    ├── Base/        # Shared call UI and alerts
    ├── Common/      # Floating window, background and other common components
    ├── DM/          # DM waiting / in-call screens
    └── Group/       # Group waiting / in-call screens
```

## Signaling and State

- All targets use `/chat-callsvc-stream/api/v1/calls`.
- The shared Gateway dispatches WebSocket Call events to `NewCallService`.
- `CallStateStore` holds the server snapshot, the state version and the group presentation version.
- `CallSessionController` manages at most one `CallSessionRuntime` at a time.
- On account switch or logout, AppRoot first clears the call service with a nil `KeyPair`, then tears down the Relay and Gateway environment.

## Stream Media

- `StreamCallMediaController` is exclusively owned by each Runtime. It joins an existing call using `mediaConfig.apiKey / callType / callId` and `token` from the response.
- Stream only handles joining/leaving the room, audio/video devices, participants and network state. Stream ringing, Push and CallKit integration are not enabled.
- Pages render Stream participant tracks through `StreamCallVideoSource` and `CallVideoRendererView`.
- When a call ends, tasks and ringtone are stopped, pages and the system call record are closed, and the Stream client is cleaned up in one place.

## VoIP / CallKit

`CallSystemCallManager` is created by the account-level `CallSessionController` and uses `CXProvider` to report incoming calls, answer, end and mute actions. On account switch the old record is ended and the manager is released along with the Controller. The PushKit entry point is `MOSS/Module/Call/NewData/VoIP/AppDelegate+VoIP.swift`; `NewCallService+Push.swift` handles account restoration and payload parsing; `CallSessionController+SystemCall.swift` orchestrates CallKit and the Session. For a cold-start incoming call, the account Controller is restored first and then the CallKit report is made.

When changing the VoIP flow, also check the UUID, incoming call timeout, account state, Session lifecycle and the Target Membership of the App targets.

## Code Reading

For the full state machine and call order, see the [NewData README](./NewData/README.md).
