# Native hosting — initial document boundary

## Evidence and scope

The pinned standalone Hype build succeeded on the target Mac. The EP Desktop
synthetic AppKit package/SwiftUI editor probe passed all 14 assertions, whereas
hosted SwiftUI DocumentGroup actions did not present documents. The candidate
is therefore a vendor-local NSDocument adapter; the host's existing lazy
dynamic bundle lifecycle remains unchanged. No replacement of the Hype
editor, runtime, SQLite store or document format is intended.

This first source stage shares the existing FileDocument codec with an
inactive HypeHostedDocument class, with synchronized value snapshots for
nonisolated file callbacks. The normal standalone package remains the default;
HYPE_NATIVE_MODULE=1 switches the Hype target to a dynamic library and
suppresses the standalone @main. Nothing registers or opens a native document
yet, and no new app entry point or principal class is exposed.

## Qualification

From this branch, use separate build directories:

- `swift build --product Hype --jobs 4`
- `swift test --jobs 4 --filter HostedDocumentBoundaryTests`
- `HYPE_NATIVE_MODULE=1 swift build --scratch-path .build-native --product HypeNative --jobs 4`

The narrow tests cover actual Hype SQLite package round trips, independent
stack identities and failed-read preservation. Full native Mac qualification,
the upstream mpd verification gates, and broader regression suite remain
pending. No installation, public status notification, or upstream merge is
part of this private coordination workflow.

## Conditions for Builder

Before activation, preserve the existing MainContentView binding and
mutation coordinator, including undo/redo, dirty tracking (including
session-only mutations and coalesced gestures), autosave and external revert.
Verify safe document close/quit, multi-window focus and menus, import and
resources, isolated hosted defaults/recovery/log/debug state, and no
standalone data migration. Scope observers and document actions to Hype
rather than every window/document in the host. Preserve standalone build
and behavior. Any host-wide architectural change requires explicit approval.
