# Search Module

This module provides global and in-feature search across contacts, groups, channels, messages and more. It supports multiple entry points, tiered pages, shared UI components and protocol-based decoupling.

## Directory Structure
```
Search/
├── Api/                 # Search API requests and responses
├── Chat/                # First-level search page for contacts, groups and channels
├── ChatMessage/         # Chat message search result page
├── GenericSearch/       # Generic search result page (blocklist, groups, channels, etc.)
├── Pubkey/              # Pubkey search
├── Root/                # Full-text search entry and base classes
│   └── Base/            # Search page base classes
├── SearchMore/          # "More results" page
├── Store/               # Search data layer: Model/Manager/Operator
│   ├── Manager/         # Search result aggregation and model conversion
│   ├── Model/           # Search models (contacts, groups, channels, messages, etc.)
│   └── Operator/        # Local and remote data queries
├── View/                # Search-specific display components
│   └── Cell/            # Search result cells (BaseCell/BizCell)
├── SearchService+Protocol.swift # Public protocol implementation and service initialization entry
├── SearchService.swift           # Search result handling and page navigation
└── README.md
```

## Submodules
- **Chat/**: First-level search page for contacts, groups and channels, including `SearchChatRootViewController`.
- **ChatMessage/**: Chat message search result page, with multiple entry points plus data and delegate extensions.
- **GenericSearch/**: Generic search result page supporting contacts, blocklist, groups, channels and other types.
- **Pubkey/**: Public-key based search, commonly used for new friends and adding friends.
- **Root/**: Main entry for full-text search, including base classes and `SearchAllRootViewController`.
- **SearchMore/**: "More results" page (second-level page).
- **Store/**: Data layer, including search models (such as `SearchUserModel`, `SearchGroupModel`, `SearchChannelModel`, `SearchMessageModel`), protocols and managers.
- **View/**: Search-specific display components and result cells. The generic search bar uses ClientUI's `MossSearchBar`.

## Key Files and Typical Entry Points
- `SearchServiceProtocol`: Public protocol of the search module; defines all exposed capabilities
- `SearchService`: Protocol implementation, called by other modules
- `Root/Base/SearchRootBaseViewController.swift`: Base class of all search pages
- `Root/SearchAllRootViewController.swift`: Main entry for full-text search
- `Chat/SearchChatRootViewController.swift`: Search entry for contacts, groups and channels
- `ChatMessage/SearchChatMessageViewController.swift`: Chat message search result page
- `GenericSearch/GenericSearchResultView.swift`: Generic search result page
- `Store/Model/`: Search data models
- `View/Cell/`: Search result cells

## Typical Usage
- Use `SearchServiceProtocol` in `MOSS/Contracts/SearchServiceProtocol.swift` to call search pages and capabilities
- Supports multiple entry points (top of the tab, chat details, adding friends, etc.)
- Supports multiple data models and UI presentations

## Data Layer Responsibilities
- `SearchManager`: Business-facing entry for search aggregation and model conversion; converts local DB / remote API results into `SearchBaseModel` subclasses.
- `SearchOperator`: Data-source query wrapper; handles local FTS / DB queries and light data preparation before and after remote search API calls.
- `SearchProtocol`: Declares unified search display protocols for data from different sources, such as `SearchMetadataProtocol` / `SearchUserProtocol`.
- `Store/Model`: Display models used by the search UI. Common models include `SearchUserModel`, `SearchGroupModel`, `SearchChannelModel`, `SearchMessageModel`.

## Channel Search
- Joined channels: searched locally via channel FTS; entry points are `SearchOperator+Channel.searchChannelJoining` / `searchChannelList`.
- Unjoined channels, first screen: `/api/v1/search`, returns only `unjoinedChannelList`, used for the first screen of the aggregated search page.
- Unjoined channels, more: `/api/v1/search/channels`, returns `page / pageSize / hasMore / list`; the "more" page uses `hasMore` to control load more.
- Channel member search: `/v1/channels/{channelId}/members/search`, returns `page / pageSize / hasMore / list`.
- Channel blocklist search: `/v1/channels/{channelId}/blacklist/search`, returns `page / pageSize / hasMore / list`.
- The UI entry for channel member and blocklist search is `ChatMemberSearchView` in the Chat module; the Search module only provides data capabilities and search models.

## Pagination Conventions
- Remote channel search pagination always relies on the `hasMore` returned by the API, not on inferring from `models.count >= limit`.
- Aggregated search does not return `hasMore` and only serves the first page; subsequent unjoined channel pages continue from the paged channel search.
- Local chat history search uses FTS `limit / offset` and has no server-side `hasMore` field, so it still decides whether to keep loading by the returned count.
- `SearchMoreViewController` currently supports footer load more only for chat history and unjoined channels.
- `ChatMemberSearchView` in the Chat module supports footer load more only for remote channel member / blocklist search.

## Module Boundaries
- The Search module owns search data capabilities, search pages and generic search result models.
- The Chat module owns chat member selection/search UI, such as `ChatMemberSearchView`, member selection state, role permission filtering, and channel member/blocklist business filtering.
- `ChatMemberSearchView` should not be moved into the Search module, because it depends on Chat member cells, member roles, channel/group permissions and selection logic.

## Use Cases
- Global search (contacts, groups, channels, messages)
- Single-domain search (contacts only, groups only, channels only, messages only)
- Generic search for blocklist, groups, channels, etc.
- Public-key search for new friends / adding friends
