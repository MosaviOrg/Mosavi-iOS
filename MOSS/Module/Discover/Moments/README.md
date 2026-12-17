# Moments Module

Moments provides the Moments square, user Moments, publishing, detail pages, likes/comments, interaction messages, privacy settings and media handling.

## Public Interface

`MomentsServiceProtocol` is obtained through `MomentsServiceInstance` and mainly provides:

- Configuring the Moments lifecycle for the current account.
- Opening the Moments square and a given user's Moments page.
- Getting a user's Moments preview.
- Getting the unread interaction count and new-post state.

## Service and Real-Time Data

`MomentsService` builds the following after login:

- `MossApiService`: Moments HTTP API.
- `MomentsPublishService`: Drafts, media and the publishing flow.
- `MomentsUserManager`: State related to user Moments.
- `MomentsSubscriber`: Consumes Moments business messages from the shared Gateway, handles new posts, likes, replies and deletions, and writes them to the database.

On logout or account switch, the publish service is ended and the Subscriber and page cache are released, so the old account's data never enters the new account's database.

## Directory Structure

```text
Moments/
├── Api/       # Moments API models and requests
├── Detail/    # Moments detail View / ViewModel / ViewController
├── Feed/      # Square and user Moments feeds, cells, managers
├── Manager/   # Event building, media URLs, user and local operations
├── Message/   # Interaction message list and models
├── Model/     # Display/business models: Post, Reply, Layout, Local, etc.
├── Publish/   # Publish page, drafts, queue, media preview and ViewModel
├── Service/   # MomentsService, Privacy, Relations, Subscriber
└── View/      # Input bar and shared components
```

## Business Components and Previews

* `View/Components/MossMenu`: Copy/delete menu and selected-background interaction for Moments body text and comments; used by Moments only.
* `Feed/ViewController/MomentsReplyTextPreviewViewController`: Full-text preview of a Moments comment.
* `Publish/View/Cell/MomentsPublishVideoPreviewCell`: Video playback in the publish page's media preview.

## Data Layer

- `PostEntity`: Post entity used by the square/user Moments tables.
- `LocalPostEntity`: Local publishing state.
- `PostReplyEntity`, `PostLikesEntity`: Replies and likes.
- `MomentsPrivacyEntity`: Moments privacy configuration.
- `MomentsInteractionEntity`: Interaction messages.
- `MomentsPostOperator` and the Database Operator handle local queries, merging and state updates.

## Publishing Flow

- `MomentsPublishService` manages the publishing lifecycle.
- `Publish/Queue` manages upload and publish tasks.
- Images, GIFs, videos and background images all reuse the file upload capability, and display URLs are built with `MomentsMediaURLBuilder`.
- Temporary files and upload tasks must be cleaned up when leaving the page, switching accounts and cancelling tasks.

When changing the Moments protocol, also check the API, Gateway Subscriber, database entities, Feed/Detail models, interaction unread counts and deletion semantics.
