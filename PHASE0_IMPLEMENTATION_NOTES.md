# UniMind Phase 0 implementation overlay

This ZIP contains changed/new files only. Extract it into the repository root (`C:\\unihub\\UniHub`) and allow the files to merge/overwrite the matching paths.

## Included changes

- Added optional structured response metadata to `AssistantReply`: `suggestions`, `sources`, nullable `status`, `actions`, `steps`, and `locationId`. Text-only backend and Mock responses remain compatible. The new `status` intentionally remains `null` unless a real backend response supplies it; the client does not guess that a response is grounded or verified.
- Added an app-scoped in-memory `AssistantConversationStore`. It preserves messages, reply metadata, retry state, and language while navigating away from and back to UniMind. New Chat clears the conversation but keeps the selected language. End Session and inactivity timeout clear the store and the session manager.
- Added Stop Generation behind a compile-time feature flag. The controller invalidates late responses, asks cancellable repositories to abort the active request, and provides a retryable stopped message. The Groq repository uses `http.AbortableRequest` and owns/closes its HTTP client. The Dart `http` package documents abort support for `IOClient` (the default non-browser client used by Windows Flutter) and `RequestAbortedException`.
- Added request-disconnect propagation in the NestJS AI chat controller/service so a disconnected kiosk request aborts the upstream Groq fetch.
- Added an optional longer typing window behind a compile-time feature flag: 2 minutes idle plus a 15-second warning countdown. The default remains the existing 90-second timeout plus 10-second warning.
- Added tests for the response contract, app-scoped conversation store, scope injection, new-session reset behavior, and late-response suppression after Stop Generation.

## Feature flags (all closed by default)

Enable these locally only while testing the new behavior on a development kiosk:

- `UNIMIND_SESSION_CONVERSATION=true`: share the in-memory conversation across navigation away from and back to UniMind.
- `UNIMIND_STOP_GENERATION=true`: show the Stop button and enable request cancellation.
- `UNIMIND_STRUCTURED_REPLY=true`: parse optional structured fields returned by the backend. Existing text-only responses still work.
- `UNIMIND_LONGER_INPUT_TIMEOUT=true`: use the 2-minute inactivity timeout and 15-second warning.

For a direct Flutter run, append each flag as `--dart-define=NAME=true`. For the existing PowerShell launcher, put the same names with string values `true` in the local, git-ignored `apps/kiosk/dart_defines.json`. Do not add secrets or this local config to Git.

## Important behavior and current limitations

- Conversation persistence is in-memory for the current kiosk app process/session. It is not written to disk or a shared backend.
- The current NestJS chat endpoint still returns text-only `reply`; source/suggestion/step metadata will be empty until a real retrieval pipeline returns those fields. `status` is nullable for the same reason.
- Stop Generation aborts a normal non-streaming chat request. This is not streaming/token-by-token output. Provider billing for work already processed before cancellation is controlled by the provider and is not guaranteed to be zero.
- The backend files in this ZIP are the AI controller and service source files only. The archive does not include `apps/backend/package.json`, `tsconfig`, or the full NestJS project, so a backend build cannot be run against this ZIP in isolation.

## Verification commands on the Windows development machine

```powershell
cd C:\unihub\UniHub\apps\kiosk
& "C:\src\flutter\bin\dart.bat" format lib test
& "C:\src\flutter\bin\flutter.bat" analyze
& "C:\src\flutter\bin\flutter.bat" test test/features/assistant

cd C:\unihub\UniHub\apps\backend
& "C:\Program Files\nodejs\npm.cmd" run build
```

Run the tests before committing/merging. This environment used to prepare the overlay did not have the Flutter/Dart SDK or the full backend package manifest, so those tool-driven checks have not been run here.
