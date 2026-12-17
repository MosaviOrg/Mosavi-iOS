# NewData Call Code Reading Guide

This describes the current implementation, to help locate code and understand the call order. The entry point is the `NewCallService` registered by the App. A single call is orchestrated by `CallSessionController`, with resources held in `CallSessionRuntime`. Read the three main flows below first, then look at Push, group presentation and media control as needed.

## Model Categories

| Directory | Content |
| --- | --- |
| `Model/API` | HTTP requests and responses, WebSocket events and Push payloads |
| `Model/Business` | Business state such as Session, invitations and members |
| `Model/Media` | Stream media settings, participants, video sources and connection state |
| `Model/Error` | Error definitions used across files |

Private state internal to an implementation stays next to its owning type, for example Deadline entries and CallKit request records, so that the implementation is not split up just for categorization.

## 1. Three Separate Kinds of State

| Question | Data source | Maintained by |
| --- | --- | --- |
| What state does the server think this call is in? | `CallSnapshot.state / stateVersion`, the state and version in HTTP responses | `Service` routes realtime events, the Controller requests the active-calls API, and the current account Controller's `CallStateStore` stores the snapshot and version |
| Where is this device in the flow, and what may it do next? | `CallSessionContext.localPhase` | `CallSessionController` |
| Are this device and the other users actually in the room? | `media.isJoined`, `members.participants` | `StreamCallMediaController` callbacks, handed to the Session |

Receiving a `CONNECTED` snapshot does not mean this device has joined the room, and getting a token does not mean the call is connected. This device enters `connected` only when it has joined and at least one actual remote user other than this account has been observed.

`CallStatus` is only a mapping used by the legacy chat UI, derived by the current account Controller from the local phase: no session is `.free`, `connected` is `.calling`, and every other phase (including `ending`) is `.waiting`. The Service only forwards state change notifications and does not store state again.

Members have two kinds of data: `participants` is the set of actual instances in the current Stream call; `displayed` is the UI list, which may include people who are still ringing. The DM end-of-call check examines actual remote users and pending users separately and must not rely on the number of people shown on the page alone. Group calls do not end on their own based on headcount after members leave the room; they wait for the server's end notification.

## 2. Class Responsibilities and Lifecycles

| Object | Responsibility | Lifecycle |
| --- | --- | --- |
| [NewCallService](Service/NewCallService.swift) | App entry point, account configuration, signaling routing, chat state notifications | Long-lived service, points to the current account Controller |
| [CallSessionController](Session/CallSessionController.swift) | Decides creating, answering, joining and ending; maintains group banner derived data; coordinates media and pages | Exists while an account is configured; reset and released on logout or account switch; holds at most one Runtime at a time |
| [CallSessionRuntime](Session/CallSessionRuntime.swift) | Holds the Context, members, media, pages and tasks that must be cancelled together | Created per local session, released after reset |
| [StreamCallMediaController](Stream/StreamCallMediaController.swift) | Permissions, joining/leaving, media control, members and network state | Exclusive to each Runtime; creates the Stream client and Call after receiving API credentials; not reused after cleanup |
| The two implementations of [CallSessionPresenting](View/CallSessionPresenting.swift) | Reuse the DM/group UI and hand user actions back to the Session | Exclusive to each Runtime |
| [CallStateStore](Session/Store/CallStateStore.swift) | Stores business snapshots, versions, group presentation state and publish records | Exclusive to the account Controller, kept across Runtimes, released with the Controller on account switch |
| [CallSystemCallManager](VoIP/CallSystemCallManager.swift) | CallKit reporting, Actions, waiting for system audio activation | Exclusive to the account Controller; on account switch records are ended and it is released with the Controller |

When created, `CallSessionController` fixes the current account's HTTP service and creates its own exclusive state store and CallKit Manager. `NewCallService` derives the account from the current Controller and no longer keeps a duplicate account property. The Controller requests the active-calls API and applies the result directly to its own Store; the Service only keeps the outward forwarding entry point. The failure page is also held by the account-level Controller and is cleaned up with it on account switch. Before the old Controller is released, its account context is marked invalid, and the Session, CallKit records and group banner results are cleared, so that late recovery responses, system Actions and chat UI cannot enter the new account's flow.

Computations that depend only on session fields live in `CallSessionContext`: call ID matching, camera permission requirements and the media settings submitted to Stream. `CallOutgoingFailureReason` identifies failure reasons and converts them to text, and `CallToastPresenter` shows call prompts and group invitation feedback. `CallSessionController` invokes this logic, advances phases and coordinates side effects.

HTTP adaptation is centralized in [MossApiService+Call](HTTP/MossApiService+Call.swift): 001 create, 002 answer/join, 003 end/decline, 005 invite, 006 report joined, 007 query active calls. When reading the flow, treat these methods as network requests first; there is no need to expand the Target and encoding implementation up front.

## 3. Caller: Dial → Create → Join → Connect

Read [Service+Protocol](Service/NewCallService+Protocol.swift), [Session+Outgoing](Session/CallSessionController+Outgoing.swift) and [Session+Media](Session/CallSessionController+Media.swift) in order.

1. `startDMCall / startGroupCall` pass the chat type and parameters to `startOutgoing`.
2. Check that there is no current Runtime, the account is valid and the network is available, create the Runtime, and enter `preparing`. There is no server `callID` yet.
3. After permissions pass, start listening to the system audio route. The Stream client is not created here; it has to wait for API credentials.
4. Enter `creating`, show a cancellable waiting page, and send the create-call API.
5. After the create-call API succeeds, a normal caller plays the ringback tone immediately. `applyAndJoin` binds the `callID`, enters `joining`, saves `ringDeadlineAt`, records the response version and checks any end snapshot already received, then updates the page and registers the join Deadline.
6. If a system call is bound, complete the system answer first and wait for audio activation; then run Stream `join()`.
7. The **Stream joined callback** enters `streamCallMediaControllerDidJoin`: switch to `waitingRemote`, cancel the join Deadline and register the caller ringback deadline. It prefers `ringDeadlineAt` from the create-call API, and if missing uses the local joined time plus 45 seconds. Then mark this device as in the room and send the state-verify API once.
8. After `evaluateConnection` confirms another actual user is in the room, it cancels the caller ringback deadline and enters `connected`, stops the ringback, and starts the page timer and network quality monitoring. A DM caller timeout goes to the failure page; a group caller timeout only ends the local call and does not modify the banner cache.

Group calls also follow this chain, differing only in permissions, the initial member list and the page.

## 4. Callee: Incoming → User Answers → Join

Read [Service+Subscriber](Service/NewCallService+Subscriber.swift) and [Session+Incoming](Session/CallSessionController+Incoming.swift) in order, then reuse `applyAndJoin`.

1. A WS incoming call first validates the account, chat type and invitation, then goes through the business version check. A normal Push also enters this business entry point.
2. The Session checks the existing Runtime, updates for the same call, mutual-dial replacement and the invitation deadline, and decides whether to create an `incomingRinging` session.
3. Show the incoming call. A normal in-app incoming call starts the ringtone and vibration; a call bound to CallKit is rung by the system. Register the ring Deadline and start the permission task.
4. Answering from the page or the system ends up in `acceptIncoming()`. It cancels the ring Deadline and enters `preparing`; a normal in-app incoming call keeps ringing until this device joins the Stream call, after which the audio session is handed to media.
5. `startAcceptRequest` starts listening to the system audio route and sends the answer API; on success it enters `applyAndJoin` with the media type from the response.

Note: the incoming-call permission task and the user's answer are two separate async paths. `acceptIncoming()` itself does not re-request or wait for permissions, and does not re-validate the invitation deadline; when a permission denial result comes back, it requests ending the original session.

For a user joining from a group banner, see [Session+Group](Session/CallSessionController+Group.swift): if the same incoming call exists, it is reused for answering; if an in-room session exists, its page is restored; otherwise a `preparing` session is created and, once permissions pass, the same `startAcceptRequest` is called.

## 5. Ending: Three Entry Points

The core code is in [Session+Ending](Session/CallSessionController+Ending.swift) and [SessionController.reset](Session/CallSessionController.swift).

| Entry | When used | Current call order |
| --- | --- | --- |
| `endCurrentCall(reason:)` | User ends, answer failure, join timeout, headcount recheck after leaving, etc. | With callID: `prepareEnding → send the end-call API notification independently → Stream leave → finishEnding → reset`; without callID: reset directly |
| `beginPassiveEnding` | An applicable end snapshot is received, or this device has already left the Stream call | `prepareEnding → leave if needed → finishEnding → reset`, does not send the end-call API |
| `reset` | Final cleanup, account switch, failure before creation, invitation expiry, mutual-dial replacement, etc. | Cancel tasks and deadlines, close pages/ringtone/system records, clean up media, release the Runtime; does not send the end-call API |

`prepareEnding` first cancels regular operations, deadlines and monitoring, enters `ending`, and keeps the page until media wrap-up completes. An active end sends the end-call API notification independently and runs leave immediately within the same MainActor call stack, without waiting for the API to return. After receiving the SDK's `callEnded` notification, the client is disconnected and then calls back into the Session to run the reset cleanup of the page.

The end-call API notification task is not saved in the Runtime and does not hold a CallKit background task; on account switch it continues to be sent best-effort with the account service captured when the task was created. Its response does not update the Session, members, banner, version or page, and while pending it does not prevent rejoining the same group call. `media.cleanup()` initiates leaving for an old client that is still joining/joined but does not wait for completion, so reset and a full end request are not interchangeable.

A normal `finishEnding` lets a new invitation with the same callID that was held during ending continue to be consumed; a direct reset clears it by default. Before recovery, the version, state and deadline are rechecked.

## 6. Why Validate After Every await?

`@MainActor` guarantees serial access, but an await yields execution. While waiting for HTTP, permissions or the SDK, the user may hang up, redial or switch accounts. The checks address different problems:

| Check | What it prevents |
| --- | --- |
| `isCurrent(current)` / media and page instance comparison | A result from an old local session acting on a new Runtime, or a normal result acting on an ending session |
| `Task.isCancelled` | A cancelled task continuing the flow; cancellation does not mean the underlying network operation was revoked |
| `isAccountContextActive` | A Controller that has logged out or switched accounts applying a late the active-calls API response |
| `stateVersion` | Duplicate or out-of-order business events for the same server callID |
| `presentationVersion` | Group member presentation being overwritten by an old list; kept separate from the business version |
| `registrationID / loopToken` | Callbacks from an old system record or an old ringtone loop wrongly acting on the current operation |

These identifiers cannot substitute for each other: the server callID may be the same while the local Runtime has already been replaced.

## 7. Three Easily Confused Side Paths

### PushKit and CallKit

When `NewCallService` initializes, it creates the account Controller from the current login state. After receiving a PushKit callback, [Service+Push](Service/NewCallService+Push.swift) only parses the raw dictionary into a system identifier and a business snapshot and routes it to the current Controller. [Session+SystemCall](Session/CallSessionController+SystemCall.swift) handles name resolution, CallKit reporting and incoming/cancel processing. A valid payload uses the original UUID; when the envelope or UUID is invalid, a temporary UUID is used and the call is ended as failed after reporting. The PushKit completion is always completed by the system report callback; when no account is available, no Manager detached from a Controller is created and the callback is completed directly.

`CALL_INITIATED` runs business snapshot validation and deduplication after reporting; if WS has already created the same session, `adoptSystemCall` binds the existing Runtime. `CALL_CANCEL` likewise reports with the original UUID first, then applies the terminal snapshot and ends the system record, so that CallKit converges even if the cancel arrives first or this device has no Session. A normal answer calls `completeAnswer` after the answer API succeeds, then waits for system audio activation, and finally joins. A late Push that binds to a session already joining/in the room takes a separate handoff branch and does not recreate the session.

### Group Banner and Recovery

[Session+GroupPresentation](Session/CallSessionController+GroupPresentation.swift) handles group snapshot validation, banner add/remove, Store and Runtime member list updates, presentation data composition and publish deduplication; the banner does not start an incoming call directly. Both incoming and the active-calls API reuse this entry point, and presentation updates may precede the business version check. The Controller delegate of `NewCallService` only converts confirmed changes into `.GroupCallDidUpdated` notifications.

`recoverActiveCalls()` in [Service+Protocol](Service/NewCallService+Protocol.swift) only forwards the recovery call to the current account Controller at call time; [Session+Recovery](Session/CallSessionController+Recovery.swift) issues the active-calls API request and checks, before and after the request, whether the task was cancelled and the account context is still valid. The response first clears business snapshots and group banner caches not returned, based on the full set of `callID`s, then recovers per entry: a valid incoming call can be shown again, and an already connected snapshot only reconciles media instances in which this device is still in the room. During batch recovery, group presentation callbacks are deferred and only the final result is published after it finishes. This reconciliation does not end the current Session, Stream or CallKit, and does not automatically rejoin the room.

### Media Toggles and Ringtone

[Session+Controls](Session/CallSessionController+Controls.swift) uses `context.mediaSettings` as the user's selection shared by the page and Stream. Microphone and camera are updated through `syncInputSettings`; audio output takes a separate path, and switching input does not reset the output. Permission is checked separately before enabling the camera; while the caller is waiting for the other party, only the microphone choice is saved, and it is synced to Stream after connecting.

[CallRingtonePlayer](Session/Support/CallRingtonePlayer.swift) configures and activates the audio session before ringing and uses the official `CallSoundsPlayer` to play the existing `call_ringing.m4r`. The ringtone loops continuously in the official way, and the vibration interval remains 1 second.

* Before the SDK starts, the ringtone is played with `.playAndRecord / .default`, and the voice processing mode is configured by Stream.
* While joining, the user's latest output selection is kept and synced again after the SDK join returns. The output override notification from join initialization is not written back to the page, and external device changes are still updated by system route.
* A normal incoming call rings at normal volume with vibration, and after this device joins the room the audio session is handed to Stream.
* A normal caller plays ringback immediately after the create-call API succeeds and stops it once the other party joins. The player uses the default volume and does not adjust it around joining.
* `stop()` tries to deactivate the shared audio session it activated, while `stopForMediaSessionHandoff()` only stops the ringtone. reset and prepareEnding use the normal stop.

## 8. Where to Start When Troubleshooting

| Symptom | Look first at |
| --- | --- |
| Tapping dial does nothing, or the room is not joined after creation | `+Outgoing.startOutgoing / applyAndJoin` |
| A push arrives but no incoming call, or duplicate incoming calls | `Service+Push / +Subscriber`, then `+Incoming.prepareForIncomingSession` |
| This device joined the room but the timer does not start | `+Media.streamCallMediaControllerDidJoin / evaluateConnection` and the actual participant set |
| The page is slow to disappear after hanging up | `StreamCallMediaController+Lifecycle.handleCallEnded / completeLeave` and `+Ending.finishEnding` |
| Group banner or member list is wrong | `CallRoomMembers`, `Session/Store/CallStateStore` and `Session+GroupPresentation` |
| Microphone/camera buttons are inconsistent with the actual state | `+Controls.setMicrophoneEnabled / setCameraEnabled / syncInputSettings`, `StreamCallMediaController` |
| No sound after answering, or stopping the ringtone affects audio | `+SystemCall`, `CallSystemCallManager+Audio`, `StreamCallMediaController`, `CallRingtonePlayer` |

Also keep in mind the boundaries of the current implementation: a late response is discarded after creation is cancelled; a group presentation remove deletes its version record; the empty-room recheck is currently started only by the callback of an actual member leaving. Do not treat the responsibility descriptions in this guide as a guarantee that these boundaries have been fixed.

## 9. Stream Media Configuration

`CallSessionRuntime` creates `StreamCallMediaController` directly.

HTTP requests uniformly use `/chat-callsvc-stream/api/v1/calls`. The response must provide the Stream `apiKey / callType / callId` through `mediaConfig`; `token` is used as the `UserToken` and the local `localPubkey` as `User.id`. The client uses the call type and call ID from the response to join the call already created by the server, and keeps `join(create: false)`.

The existing WebSocket, PushKit, CallKit, pages and business state machine are unchanged, and Stream's ringing, Push or CallKit integration is not used. Participants use `sessionId` as the media instance ID and `user.id` as the Moss pubkey; pages render through the official Stream `VideoRenderer` via `StreamCallVideoSource` and `CallVideoRendererView`.
