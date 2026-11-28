# Database Documentation: Extension Services Evaluation System

**Project:** SLSU-Hinunangan Extension Services Evaluation System with Data Analytics
**Database:** Supabase PostgreSQL (PostgreSQL 15+)
**Schema Version:** 1.0 (defined in `supabase/schema.sql`)

---

## Entity Relationship Diagram

```
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│    users        │       │   activities    │       │ evaluation_forms│
├─────────────────┤       ├─────────────────┤       ├─────────────────┤
│ id (PK)         │◄──────│ id (PK)         │◄──────│ id (PK)         │
│ name            │       │ title           │       │ title           │
│ email (UQ)      │       │ activityType    │       │ description     │
│ role            │       │ description     │       │ instructions    │
│ department      │       │ date            │       │ status          │
│ title           │       │ surveyMode      │       │ publicEnabled   │
│ status          │       │ assignedFormId──┼───────│ expiresAt       │
│ lastLogin       │       │ ...             │       │ sections (JSONB)│
│ createdAt       │       └────────┬────────┘       └────────┬────────┘
└─────────────────┘                │                       │
                                   │                       │
                    ┌──────────────┴──────────────┐        │
                    ▼                             ▼        ▼
┌─────────────────────────────────────────────────────────────────────┐
│                        evaluations                                  │
├─────────────────────────────────────────────────────────────────────┤
│ id (PK)                    │ activityId (FK) ──► activities.id      │
│ formId (FK) ──► eval_forms.id│ formSnapshot (JSONB)                │
│ participantName            │ customAnswers (JSONB)                 │
│ participantEmail           │ coreRatings (JSONB)                   │
│ participantPhone           │ specificRatings (JSONB)               │
│ participantCategory        │ meanRating                            │
│ controlNumber (UQ)         │ comments (JSONB)                      │
│ verificationMethod         │ sentiment (JSONB)                     │
│ submissionSource           │ submittedAt                           │
│ verified                   │ consentAccepted                       │
│ adminFollowUpStatus        │ adminNotes                            │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│    surveys      │       │ survey_responses│       │  audit_logs     │
├─────────────────┤       ├─────────────────┤       ├─────────────────┤
│ id (PK)         │◄──────│ id (PK)         │       │ id (PK)         │
│ title           │       │ surveyId (FK)   │       │ timestamp       │
│ description     │       │ respondentName  │       │ adminName       │
│ questions (JSONB)│       │ respondentEmail │       │ action          │
│ status          │       │ answers (JSONB) │       │ resourceId      │
│ isAnonymous     │       │ isAnonymous     │       │ participantCtrl │
│ startDate       │       │ submittedAt     │       │ reason          │
│ endDate         │       └─────────────────┘       │ ipAddress       │
└─────────────────┘                                   │ status          │
                                                      └─────────────────┘

┌─────────────────┐       ┌─────────────────┐
│ system_settings │       │ website_themes  │
├─────────────────┤       ├─────────────────┤
│ id (PK, 'default')│       │ id (PK, 'default')│
│ data (JSONB)    │       │ data (JSONB)    │
│ version (BIGINT)│       │ version (BIGINT)│
│ updatedAt       │       │ updatedAt       │
└─────────────────┘       └─────────────────┘

┌─────────────────────────────────────┐
│ public_evaluation_submission_limits │
├─────────────────────────────────────┤
│ rate_limit_key (PK)                 │
│ window_started_at                   │
│ request_count                       │
└─────────────────────────────────────┘
```

---

## Table Definitions

### 1. `public.users` — Application User Profiles

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | `text` | `PK` | Supabase Auth user ID |
| `name` | `text` | `NOT NULL` | Display name |
| `email` | `text` | `NOT NULL, UNIQUE` | Login email |
| `role` | `text` | `NOT NULL, CHECK ('admin','participant')` | RBAC role |
| `department` | `text` | `NOT NULL DEFAULT ''` | Organizational unit |
| `title` | `text` | `NOT NULL DEFAULT ''` | Position/designation |
| `status` | `text` | `NOT NULL, CHECK ('active','inactive')` | Account status |
| `lastLogin` | `timestamptz` | | Last successful sign-in |
| `createdAt` | `timestamptz` | | Profile creation timestamp |
| `__position` | `integer` | `NOT NULL DEFAULT 0` | Manual ordering |

**RLS Policies:** Enabled. Service role has full access. Anon/authenticated have no direct access (all via server API).

**Trigger:** `on_auth_user_created` → Auto-creates profile on Supabase Auth signup.

---

### 2. `public.activities` — Extension Activities

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | `text` | `PK` | UUID prefixed `act-` |
| `title` | `text` | `NOT NULL` | Activity name |
| `activityType` | `text` | `NOT NULL, CHECK` | `training\|livelihood\|seminar\|outreach\|community_service` |
| `description` | `text` | `NOT NULL DEFAULT ''` | Program description |
| `instructions` | `text` | | Evaluation instructions for participants |
| `date` | `date` | `NOT NULL` | Conduct date |
| `startDate` | `date` | | Multi-day start |
| `deadline` | `date` | | Evaluation submission deadline |
| `venue` | `text` | `NOT NULL DEFAULT ''` | Location |
| `targetBeneficiaries` | `text` | `NOT NULL DEFAULT ''` | Beneficiary description |
| `organizingDepartment` | `text` | `NOT NULL DEFAULT ''` | Host department |
| `leadCoordinator` | `text` | `NOT NULL DEFAULT ''` | Faculty coordinator |
| `trainerOrSpeaker` | `text` | `NOT NULL DEFAULT ''` | Resource person |
| `status` | `text` | `NOT NULL, CHECK` | `active\|completed\|upcoming\|draft\|archived` |
| `surveyMode` | `text` | `NOT NULL DEFAULT 'online', CHECK` | `online\|offline` |
| `totalTargetParticipants` | `integer` | `NOT NULL DEFAULT 0` | Expected turnout |
| `assignedFormId` | `text` | `FK → evaluation_forms.id` | Linked evaluation form |
| `createdAt` | `timestamptz` | | Creation timestamp |
| `__position` | `integer` | `NOT NULL DEFAULT 0` | Manual ordering |

**Indexes:** `evaluations_activity_id_idx` on `evaluations.activityId`

---

### 3. `public.evaluation_forms` — Dynamic Evaluation Forms

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | `text` | `PK` | UUID prefixed `form-` |
| `title` | `text` | `NOT NULL` | Form name |
| `description` | `text` | `NOT NULL DEFAULT ''` | Form description |
| `instructions` | `text` | | Respondent instructions |
| `status` | `text` | `NOT NULL, CHECK` | `draft\|published\|archived` |
| `publicEnabled` | `boolean` | `NOT NULL DEFAULT true` | Allow anonymous submissions |
| `expiresAt` | `date` | | Form expiration date |
| `version` | `integer` | `NOT NULL DEFAULT 1` | Incremented on publish |
| `targetActivityType` | `text` | | `training\|livelihood\|...\|all` |
| `activityId` | `text` | `FK → activities.id` | Single-activity form |
| `targetRespondent` | `text` | | Beneficiary group label |
| `purpose` | `text` | | Evaluation purpose |
| `originalFileName` | `text` | | Source file if imported |
| `sections` | `jsonb` | `NOT NULL DEFAULT '[]'` | Form structure (see below) |
| `createdAt` | `timestamptz` | `NOT NULL DEFAULT now()` | |
| `updatedAt` | `timestamptz` | `NOT NULL DEFAULT now()` | |
| `__position` | `integer` | `NOT NULL DEFAULT 0` | Manual ordering |

**Sections JSONB Structure:**
```json
[
  {
    "id": "sec-1",
    "title": "Section I. Content Quality",
    "description": "Rate the following aspects",
    "questions": [
      {
        "id": "q-1",
        "label": "Clarity of presentation",
        "type": "rating_scale",
        "required": true,
        "scaleMin": 1,
        "scaleMax": 5,
        "scaleMinLabel": "Very Unclear",
        "scaleMaxLabel": "Very Clear",
        "weight": 20
      }
    ]
  }
]
```

**Question Types (18 supported):**
`short_text`, `paragraph`, `single_choice`, `multiple_choice`, `dropdown`, `linear_scale`, `rating_scale`, `star_rating`, `likert_scale`, `multiple_choice_grid`, `checkbox_grid`, `date`, `time`, `number`, `yes_no`, `rubric_table`, `section_title`, `instructions`, `long_text`, `email`

---

### 4. `public.evaluations` — Evaluation Submissions

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | `text` | `PK` | UUID prefixed `eval-` |
| `activityId` | `text` | `NOT NULL, FK → activities.id CASCADE` | Linked activity |
| `formId` | `text` | `FK → evaluation_forms.id` | Form used |
| `formSnapshot` | `jsonb` | | Form structure at submission time |
| `customAnswers` | `jsonb` | | All question responses |
| `participantName` | `text` | `NOT NULL` | Respondent name |
| `participantEmail` | `text` | `NOT NULL` | Respondent email |
| `participantPhone` | `text` | | Contact number |
| `participantCategory` | `text` | `NOT NULL` | `farmer_fisherfolk\|women_cooperative\|youth_student\|lgu_official\|msme_owner\|community_member` |
| `controlNumber` | `text` | `NOT NULL, UNIQUE` | `SLSU-YYYY-NNNN` or `PUB-<uuid>` |
| `verificationMethod` | `text` | `NOT NULL, CHECK` | `student_id\|sms_code\|signed_attendance\|offline_form\|public_link` |
| `coreRatings` | `jsonb` | `NOT NULL DEFAULT '{}'` | Fixed 6 core dimensions |
| `specificRatings` | `jsonb` | `NOT NULL DEFAULT '{}'` | Dynamic form question scores |
| `meanRating` | `numeric` | `NOT NULL DEFAULT 0` | Computed weighted average |
| `comments` | `jsonb` | `NOT NULL DEFAULT '{}'` | `{strengths, improvements, suggestions}` |
| `sentiment` | `jsonb` | `NOT NULL DEFAULT '{}'` | AI/heuristic analysis |
| `submissionSource` | `text` | `NOT NULL, CHECK` | `online\|offline_synced` |
| `submittedAt` | `timestamptz` | `NOT NULL DEFAULT now()` | Submission timestamp |
| `syncedAt` | `timestamptz` | | Offline sync timestamp |
| `deviceInfo` | `text` | `NOT NULL DEFAULT ''` | User agent / device |
| `verified` | `boolean` | `NOT NULL DEFAULT false` | Admin verification |
| `consentAccepted` | `boolean` | `NOT NULL DEFAULT false` | Privacy consent |
| `adminFollowUpStatus` | `text` | | `none\|pending\|in_progress\|resolved` |
| `adminNotes` | `text` | | Follow-up notes |
| `__position` | `integer` | `NOT NULL DEFAULT 0` | Manual ordering |

**Indexes:**
- `evaluations_activity_id_idx` on `activityId`
- `evaluations_participant_email_idx` on `lower(participantEmail)`
- `evaluations_control_number_uidx` UNIQUE on `controlNumber`

**Core Ratings (Fixed 6 Dimensions):**
```json
{
  "satisfaction": 5,
  "objectives": 4,
  "relevance": 5,
  "facilities": 3,
  "timeManagement": 4,
  "organization": 5
}
```

**Sentiment JSONB Structure:**
```json
{
  "overall": "positive",
  "score": 0.75,
  "topics": ["facilities", "speaker_mastery"],
  "concernUrgency": "low"
}
```

---

### 5. `public.audit_logs` — RA 10173 Compliance Trail

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | `text` | `PK` | UUID prefixed `log-` |
| `timestamp` | `timestamptz` | `NOT NULL DEFAULT now()` | Event time |
| `adminName` | `text` | `NOT NULL` | Administrator name |
| `action` | `text` | `NOT NULL` | Action code (e.g., `UNMASK_BENEFICIARY_PII`) |
| `resourceId` | `text` | `NOT NULL` | Affected record ID |
| `participantControlNumber` | `text` | | Related evaluation control # |
| `reason` | `text` | `NOT NULL` | Justification |
| `ipAddress` | `text` | | Request IP |
| `status` | `text` | | `success\|failed` |
| `__position` | `integer` | `NOT NULL DEFAULT 0` | Manual ordering |

**Index:** `audit_logs_timestamp_idx` on `timestamp DESC`

**Immutable:** No UPDATE/DELETE policies for service_role. Append-only.

**Key Actions Logged:**
- `USER_CREATED`, `USER_ROLE_MODIFIED`
- `ACTIVITY_CREATED`, `ACTIVITY_UPDATED`, `ACTIVITY_ARCHIVED`
- `FORM_IMPORTED`, `FORM_PUBLISHED`
- `EVALUATION_SUBMITTED`, `EVALUATION_SYNCED`
- `UNMASK_BENEFICIARY_PII` (requires justification)
- `SYSTEM_SETTINGS_UPDATED`, `THEME_UPDATED`

---

### 6. `public.surveys` — Stakeholder Surveys

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | `text` | `PK` | UUID |
| `title` | `text` | `NOT NULL` | Survey name |
| `description` | `text` | `NOT NULL DEFAULT ''` | |
| `instructions` | `text` | | |
| `status` | `text` | `NOT NULL, CHECK` | `draft\|published\|closed` |
| `isAnonymous` | `boolean` | `NOT NULL DEFAULT true` | |
| `targetAudience` | `text` | `NOT NULL DEFAULT ''` | |
| `startDate` | `date` | `NOT NULL` | |
| `endDate` | `date` | `NOT NULL` | |
| `questions` | `jsonb` | `NOT NULL DEFAULT '[]'` | Survey questions |
| `createdAt` | `timestamptz` | `NOT NULL DEFAULT now()` | |
| `__position` | `integer` | `NOT NULL DEFAULT 0` | |

---

### 7. `public.survey_responses` — Survey Responses

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | `text` | `PK` | UUID |
| `surveyId` | `text` | `NOT NULL` | FK to surveys |
| `respondentName` | `text` | | Optional if anonymous |
| `respondentEmail` | `text` | | Optional if anonymous |
| `isAnonymous` | `boolean` | `NOT NULL DEFAULT true` | |
| `answers` | `jsonb` | `NOT NULL DEFAULT '{}'` | Question responses |
| `submittedAt` | `timestamptz` | `NOT NULL DEFAULT now()` | |
| `__position` | `integer` | `NOT NULL DEFAULT 0` | |

**Index:** `survey_responses_survey_id_idx` on `surveyId`

---

### 8. `public.system_settings` — Institutional Configuration

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | `text` | `PK, CHECK (id = 'default')` | Singleton |
| `data` | `jsonb` | `NOT NULL` | Settings object |
| `updatedAt` | `timestamptz` | `NOT NULL DEFAULT now()` | |
| `version` | `bigint` | `NOT NULL DEFAULT 1` | Optimistic locking |

**Settings JSON Structure:**
```json
{
  "institutionName": "Southern Leyte State University - Hinunangan Campus",
  "campusCode": "SLSU-HIN",
  "leadDepartment": "Faculty of Computer Studies and Information Technology (FCSIT)",
  "minimumTurnoutTargetPct": 80,
  "targetSatisfactionMean": 4.00,
  "autoSyncOnReconnect": true,
  "enableDataPrivacyMasking": true,
  "accreditationCycle": "AACCUP Level III Re-Accreditation (May 2026)",
  "academicYear": "2025-2026"
}
```

**Versioned Save Function:** `save_system_settings(jsonb, jsonb, bigint)` — prevents lost updates across devices.

---

### 9. `public.website_themes` — Appearance Configuration

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | `text` | `PK, CHECK (id = 'default')` | Singleton |
| `data` | `jsonb` | `NOT NULL` | Theme object |
| `updatedAt` | `timestamptz` | `NOT NULL DEFAULT now()` | |
| `version` | `bigint` | `NOT NULL DEFAULT 1` | Optimistic locking |

**Theme JSON Structure:** (100+ properties — see `DEFAULT_THEME` in `src/context/AppContext.tsx`)

Key categories:
- Colors: `primaryColor`, `secondaryColor`, `accentColor`, `pageBgColor`, `cardBgColor`, etc.
- Typography: `typography` (baseFontSize, pageTitleSize, font colors, etc.)
- Sidebar: `sidebarBgColor`, `sidebarLogoColor`, `sidebarLogoIcon`, `sidebarLogoShape`, etc.
- Header: `headerEnabled`, `headerBackgroundColor`, `headerFontFamily`, etc.
- Footer: `footerEnabled`, `footerBackgroundColor`, `footerContent[]`, etc.
- Buttons: `buttonPrimaryBg`, `buttonPrimaryText`, `linkTextColor`
- Content: `pageContent` (managed blocks per page), `footerContent[]`

**Versioned Save Function:** `save_website_theme(jsonb, jsonb, bigint)` — prevents lost updates.

**Load Function:** `load_application_configuration()` — returns both theme + settings in one call.

---

### 10. `public.public_evaluation_submission_limits` — Rate Limiting

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `rate_limit_key` | `text` | `PK` | SHA256 hash of `formId:IP` |
| `window_started_at` | `timestamptz` | `NOT NULL` | Window start |
| `request_count` | `integer` | `NOT NULL, CHECK (> 0)` | Submissions in window |

**Index:** `public_evaluation_submission_limits_window_idx` on `window_started_at`

**Function:** `reserve_public_evaluation_submission(text, integer, integer)` → `boolean`
- Parameters: `p_key`, `p_limit` (default 8), `p_window_seconds` (default 900)
- Returns `true` if under limit, `false` if rate limited
- Auto-cleans windows older than 1 day

---

## Row Level Security (RLS) Summary

| Table | RLS Enabled | Policies |
|-------|-------------|----------|
| `users` | ✅ | Service role: ALL. Anon/Authenticated: NONE (server-mediated) |
| `activities` | ✅ | Service role: ALL. Anon/Authenticated: NONE |
| `evaluation_forms` | ✅ | Service role: ALL. Anon/Authenticated: NONE |
| `evaluations` | ✅ | Service role: ALL. Anon/Authenticated: NONE |
| `audit_logs` | ✅ | Service role: ALL. Anon/Authenticated: NONE |
| `surveys` | ✅ | Service role: ALL. Anon/Authenticated: NONE |
| `survey_responses` | ✅ | Service role: ALL. Anon/Authenticated: NONE |
| `system_settings` | ✅ | Service role: ALL. Anon/Authenticated: NONE |
| `website_themes` | ✅ | Service role: ALL. Anon/Authenticated: NONE |
| `public_evaluation_submission_limits` | ✅ | Service role: ALL. Anon/Authenticated: NONE |

**Architecture Note:** All data access goes through Express API (`server.ts`) using `service_role` key. Frontend never connects directly to Supabase for data mutations. Public form reads use server-side API with `service_role`.

---

## Key Functions

| Function | Purpose | Security |
|----------|---------|----------|
| `reserve_public_evaluation_submission(text, integer, integer)` | Rate limit public submissions | `SECURITY DEFINER`, `service_role` EXECUTE |
| `save_website_theme(jsonb, jsonb, bigint)` | Versioned theme save + audit log | `SECURITY DEFINER`, `service_role` EXECUTE |
| `save_system_settings(jsonb, jsonb, bigint)` | Versioned settings save + audit log | `SECURITY DEFINER`, `service_role` EXECUTE |
| `load_application_configuration()` | Single-call theme + settings load | `SECURITY DEFINER`, `service_role` EXECUTE |
| `create_application_profile()` | Auth trigger → auto-create user profile | `SECURITY DEFINER`, trigger on `auth.users` |
| `save_app_snapshot(jsonb)` | Bulk data import (admin snapshot) | `SECURITY DEFINER`, `service_role` EXECUTE |
| `load_app_snapshot()` | Export all data as JSON | `SECURITY DEFINER`, `service_role` EXECUTE |

---

## Data Validation Rules

### Evaluation Submission Validation (Server-Side)

1. **Duplicate Prevention:** One submission per participant per activity (email, phone, or control number)
2. **Form Assignment:** `activity.assignedFormId` must match `formId`
3. **Form Status:** Must be `published` for online submissions
4. **Activity Mode:** `offline` activities reject online submissions
5. **Question Validation:** All required questions answered, options valid, ratings in range
6. **Idempotency:** Public submissions use `Idempotency-Key` header (UUID v4)
7. **Rate Limiting:** 8 submissions per 15 min per IP per form

### Configuration Versioning

- `system_settings.version` and `website_themes.version` use `BIGINT`
- Saves require `If-Match: "<version>"` header
- Conflict returns `409 CONFIGURATION_VERSION_CONFLICT`
- Client refreshes and retries automatically

---

## Backup & Recovery

### Automated (Supabase)
- Daily point-in-time recovery (PITR) on Pro plan
- 7-day backup retention on Free tier

### Manual Export
```sql
-- Full data export (run in SQL Editor)
SELECT public.load_app_snapshot();
```

### Schema Audit (Pre/Post Migration)
```sql
-- Run supabase/schema_audit.sql
-- Must return 0 rows for healthy schema
```

---

## Performance Indexes

| Index | Table | Columns | Purpose |
|-------|-------|---------|---------|
| `evaluations_activity_id_idx` | evaluations | `activityId` | Activity → submissions |
| `evaluations_participant_email_idx` | evaluations | `lower(participantEmail)` | Participant lookup |
| `evaluations_control_number_uidx` | evaluations | `controlNumber` (UNIQUE) | Duplicate prevention |
| `survey_responses_survey_id_idx` | survey_responses | `surveyId` | Survey → responses |
| `audit_logs_timestamp_idx` | audit_logs | `timestamp DESC` | Recent audit trail |
| `public_evaluation_submission_limits_window_idx` | rate_limits | `window_started_at` | Cleanup old windows |

---

## Migration History

| Version | Date | Description |
|---------|------|-------------|
| 1.0 | 2026-11-28 | Initial schema from `supabase/schema.sql` — all tables, RLS, functions, indexes |

**Future migrations:** Additive only. Use `ALTER TABLE ... ADD COLUMN IF NOT EXISTS`, `CREATE INDEX IF NOT EXISTS`, `CREATE OR REPLACE FUNCTION`.

---

## Compliance Notes (RA 10173 / Data Privacy Act)

1. **PII Masking:** Default enabled (`system_settings.enableDataPrivacyMasking = true`). Frontend masks names/emails unless admin requests unmask with justification.
2. **Audit Trail:** Every PII access logged in `audit_logs` with `UNMASK_BENEFICIARY_PII` action and required `reason`.
3. **Consent:** `evaluations.consentAccepted` required for public submissions.
4. **Data Minimization:** Public forms collect minimal PII (anonymous option available).
5. **Retention:** No automated deletion. Admin controls archival.
6. **Access Control:** RBAC — only `admin` role accesses dashboard and raw data.

---

## Testing Queries

```sql
-- Verify all tables exist
SELECT table_name FROM information_schema.tables WHERE table_schema = 'public';

-- Check RLS enabled
SELECT schemaname, tablename, rowsecurity FROM pg_tables WHERE schemaname = 'public';

-- Verify service_role grants
SELECT table_name, grantee, privilege_type
FROM information_schema.role_table_grants
WHERE table_schema = 'public' AND grantee = 'service_role';

-- Count records per table
SELECT 'users' AS table, count(*) FROM public.users
UNION ALL SELECT 'activities', count(*) FROM public.activities
UNION ALL SELECT 'evaluation_forms', count(*) FROM public.evaluation_forms
UNION ALL SELECT 'evaluations', count(*) FROM public.evaluations
UNION ALL SELECT 'audit_logs', count(*) FROM public.audit_logs
UNION ALL SELECT 'surveys', count(*) FROM public.surveys
UNION ALL SELECT 'survey_responses', count(*) FROM public.survey_responses
UNION ALL SELECT 'system_settings', count(*) FROM public.system_settings
UNION ALL SELECT 'website_themes', count(*) FROM public.website_themes;

-- Recent evaluations with activity titles
SELECT e.controlNumber, e.participantName, e.meanRating, e.submittedAt, a.title
FROM public.evaluations e
JOIN public.activities a ON a.id = e.activityId
ORDER BY e.submittedAt DESC
LIMIT 20;

-- Audit trail for PII access
SELECT timestamp, adminName, action, participantControlNumber, reason
FROM public.audit_logs
WHERE action = 'UNMASK_BENEFICIARY_PII'
ORDER BY timestamp DESC;
```

---

**Document Version:** 1.0
**Generated From:** `supabase/schema.sql` + `supabase/schema_audit.sql` + `server.ts` + `src/types/index.ts`
**Last Updated:** 2026-11-28
**For:** SLSU-Hinunangan BSIT Capstone Defense