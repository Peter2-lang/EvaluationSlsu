# Database Persistence Verification

## Verification scope

The code audit and local tests are complete for the changes listed below. No Supabase credentials, production test account, or deployed application URL were provided, so no operation in this report is marked `PASS`. Production records were not created, changed, or deleted for testing.

The current API loads normalized Supabase tables through `load_app_snapshot()` and commits application mutations through the transactional `save_app_snapshot()` RPC. That RPC upserts complete in-memory collections on each mutation rather than persisting only the changed record. This leaves stale-write and cross-instance concurrency risk and does not meet the requested incremental-write behavior. It needs a separately tested database migration and API change before the persistence architecture can be considered complete.

## Form and operation checklist

`IMPLEMENTED` means a corresponding API/database path is present in the code; it is not proof of a live Supabase write. `NOT VERIFIED` means the operation has not been exercised against the actual Supabase database and deployment.

| Module / Form | Create | Read | Update | Delete / Archive | Verified |
|---|---|---|---|---|---|
| Administrator login / session | Supabase Auth | Supabase Auth | Session refresh | Supabase Auth logout | NOT VERIFIED |
| User management / invitations | Auth invite + user record | User API | Role, status, department, title | Deactivate; retain profile/history | NOT VERIFIED |
| Administrator profile | User record API | Auth profile | Name, department, title | N/A | NOT VERIFIED |
| Password change / reset | N/A | Auth verification | Supabase Auth password | N/A | NOT VERIFIED |
| Activities | Activity API | Activity API | Activity API | Archive status | NOT VERIFIED |
| Evaluation forms | Form API / import API | Form API | Form API | Archive status | NOT VERIFIED |
| Evaluation questions and publishing | Form API | Form API | Form definition/status | Archive with public access disabled | NOT VERIFIED |
| Public online evaluation submissions | Public submission API | Evaluation API | Follow-up status API | N/A | NOT VERIFIED |
| Offline evaluation capture | Browser queue while offline | Browser queue | N/A | N/A | NOT VERIFIED |
| Offline evaluation synchronization | Sync API after reconnect | Evaluation API | N/A | N/A | NOT VERIFIED |
| Survey definitions | Survey API | Survey API | Survey API | Close/archive; retain responses | NOT VERIFIED |
| Survey responses / feedback | Survey response API | Survey responses API | N/A | Retained with archived survey | NOT VERIFIED |
| Evaluation follow-up and admin notes | N/A | Evaluation API | Follow-up API | N/A | NOT VERIFIED |
| Audit log / PII access actions | Audit log API | Audit log API | N/A | N/A | NOT VERIFIED |
| Website theme / appearance | Versioned theme RPC | Public config/theme API | Versioned theme RPC | Reset via versioned RPC | NOT VERIFIED |
| System settings / academic year | Versioned settings RPC | Settings API | Versioned settings RPC | N/A | NOT VERIFIED |
| XLSX/OCR-assisted form import | Form import API | Form API after import | Form API | Archive form | NOT VERIFIED |
| Analytics / report options | No saved configuration record found; options are request inputs | Analytics API | N/A | N/A | NOT VERIFIED |
| Department management | No dedicated department CRUD or table found; department values are fields on users, activities, and settings | Those owning records | Those owning records | N/A | NOT VERIFIED |
| Two-factor authentication setting | Not configured; the UI no longer presents a local-only toggle as an active security feature | Supabase Auth configuration | Requires institutional Supabase Auth setup | N/A | NOT VERIFIED |

## Local checks

- `npm test` — 13 tests passed, including survey-definition and response validation cases.
- `npm run lint` — passed.
- `npm run build` — passed. Vite emitted existing configuration and large-chunk warnings.
- `git diff --check` — passed.

## Required live verification before sign-off

Run create/read/update/archive and failed-request checks against a non-production Supabase project, then refresh and reauthenticate to confirm persistence. Repeat the smoke tests against the deployed application after applying the current `supabase/schema.sql`. Verify concurrent edits from separate API instances and replace the full-collection snapshot upsert with atomic changed-record persistence before claiming protection against stale writes.
