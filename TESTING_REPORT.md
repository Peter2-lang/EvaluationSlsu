# Testing Report: Extension Services Evaluation System

**Project:** SLSU-Hinunangan Extension Services Evaluation System with Data Analytics
**Test Date:** 2026-11-28
**Environment:** Local Development (Node 24.21.0, npm 11.19.0)
**Tester:** Capstone Development Team

---

## Test Summary

| Test Category | Status | Passed | Failed | Skipped |
|---------------|--------|--------|--------|---------|
| Unit Tests | ⏳ Pending | — | — | — |
| TypeScript Compilation | ⏳ Pending | — | — | — |
| Production Build | ⏳ Pending | — | — | — |
| Database Schema Audit | ⏳ Pending | — | — | — |
| Authentication Flow | ⏳ Pending | — | — | — |
| CRUD Operations | ⏳ Pending | — | — | — |
| Public Evaluation Flow | ⏳ Pending | — | — | — |
| Offline Sync | ⏳ Pending | — | — | — |
| AI Reports | ⏳ Pending | — | — | — |
| Theme Persistence | ⏳ Pending | — | — | — |
| Responsive Design | ⏳ Pending | — | — | — |
| Accessibility | ⏳ Pending | — | — | — |
| Security (RLS, Auth) | ⏳ Pending | — | — | — |

> **Note:** Tests require `npm install` and Supabase project setup. Run commands in [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) first.

---

## Test Procedures

### 1. Static Analysis & Build

```bash
# TypeScript type checking
npm run lint
# Expected: Exit code 0, no errors

# Production build
npm run build
# Expected: dist/ created, no errors

# Unit tests
npm test
# Expected: All test suites pass
```

**Test Files:**
- `src/utils/evaluationXlsx.test.ts` — XLSX import/export
- `src/utils/publicEvaluation.test.ts` — Public form validation
- `src/utils/publicEvaluationApi.test.ts` — Public API integration
- `src/utils/systemTestingSurvey.test.ts` — Survey logic
- `src/utils/surveyPersistence.test.ts` — Survey persistence

---

### 2. Database Schema Validation

```sql
-- In Supabase SQL Editor
-- Run supabase/schema_audit.sql

-- Expected: 0 rows returned (all checks pass)
-- If rows returned, see DATABASE_DOCUMENTATION.md for interpretation
```

**Checks Performed:**
- All 10 tables exist
- All columns correct type + nullability
- All 6 indexes created
- All 7 functions exist + service_role EXECUTE grants
- Primary keys on all tables
- FK: evaluations.activityId → activities.id
- Unique index: evaluations.controlNumber
- RLS enabled on all 10 tables
- Auth trigger: auth.users.on_auth_user_created
- Service role: schema usage + table grants

---

### 3. Authentication Testing

| Test Case | Steps | Expected |
|-----------|-------|----------|
| Admin Login | Email/password → `/api/auth/login` | 200 + JWT + user (role=admin) |
| Invalid Password | Wrong password | 401 "Wrong password" |
| Non-existent User | Unknown email | 401 "User does not exist" |
| Participant Login | Participant credentials | 403 "Only administrator accounts" |
| Session Validation | `GET /api/auth/me` with JWT | 200 + user |
| Expired Token | Old JWT | 401 "Session expired" |
| Google OAuth | Click "Sign in with Google" | Redirects to Google → back to app |
| Logout | `POST /api/auth/logout` | 200 + token cleared |

---

### 4. Activity Management (CRUD)

| Test Case | API | Expected |
|-----------|-----|----------|
| Create Activity | `POST /api/activities` | 201 + activity + auto-generated form |
| List Activities | `GET /api/activities` | 200 + array with eval counts + avg rating |
| Update Activity | `PUT /api/activities/:id` | 200 + updated activity + regenerated form |
| Delete Activity | `DELETE /api/activities/:id` | 200 + archived |
| Duplicate Activity | `POST /api/activities/:id/duplicate` | 201 + cloned activity + form |
| Filter by Type | `?filterType=training` | Only training activities |
| Filter by Status | `?filterStatus=active` | Only active activities |

**Validation Rules Tested:**
- Title required, 1-200 chars
- Date required, valid format
- Venue required
- Survey mode: online/offline only
- Target participants: 5-500

---

### 5. Evaluation Form Builder

| Test Case | Steps | Expected |
|-----------|-------|----------|
| Create Form | `POST /api/forms` or builder UI | Draft form with sections/questions |
| Add Section | Click "Add Section" | New section appears |
| Add Question | Click "Add Question" → configure | Question added with validation |
| 18 Question Types | Test each type in builder | All render + validate correctly |
| Required Fields | Submit without required | Error: "A response is required for..." |
| Rating Scale | 1-5, custom labels | Values constrained to range |
| Rubric Table | Criteria × rating levels | Grid renders, each cell radio |
| Likert Scale | Custom labels per point | Labels render correctly |
| Multiple Choice Grid | Rows × options | Checkboxes per cell |
| Drag-Drop Reorder | Move questions/sections | Order persists |
| Preview Form | Click "Live Preview" | Modal shows participant view |
| Publish Form | Status: draft → published | Public link generated |
| Public Link | Copy `/evaluate/{formId}` | Accessible without auth |
| Print Blank Form | Click printer icon | Print dialog with formatted form |

---

### 6. Public Evaluation Submission

| Test Case | Steps | Expected |
|-----------|-------|----------|
| List Forms | `GET /api/public/forms` | Only published + publicEnabled + active activity |
| Get Form | `GET /api/public/forms/:id` | Form + activity details |
| Valid Submission | POST with all required | 201 + submissionId |
| Duplicate Prevention | Same Idempotency-Key | 200 + existing submissionId |
| Rate Limit | 9 submissions same IP | 429 "Too many submissions" |
| Missing Required | Skip required question | 400 "Please complete required..." |
| Invalid Option | Submit non-listed option | 400 "Not an allowed option" |
| Rating Out of Range | Submit 6 on 1-5 scale | 400 "Must be whole number 1-5" |
| Consent Required | Submit without checkbox | 400 "Please confirm privacy notice" |
| Expired Form | Form expiresAt < today | 410 "This evaluation is closed" |
| Offline Activity | surveyMode=offline | 410 "This evaluation is closed" |

---

### 7. Admin Evaluation Management

| Test Case | Steps | Expected |
|-----------|-------|----------|
| List Evaluations | `GET /api/evaluations` | All evaluations with activity titles |
| Filter by Activity | `?activityId=act-xxx` | Only that activity |
| Filter by Source | `?source=online` | Only online submissions |
| PII Masking ON | Default view | Names: "J***", Emails: "j***@***.***" |
| PII Unmask | Click lock icon + reason | Audit log + unmasked for session |
| Follow-up Status | PATCH `/api/evaluations/:id/status` | Status updated + audit log |
| Export CSV | Click "Export CSV" | Downloads anonymized CSV |
| Export Full PII | Check "Include PII" + export | Audit log + full data CSV |

---

### 8. Offline Sync

| Test Case | Steps | Expected |
|-----------|-------|----------|
| Enable Offline | Toggle "Offline Mode" | Submissions queued locally |
| Create Offline Evals | Submit in offline mode | Added to localStorage queue |
| View Queue | Open Sync Modal | Shows queued count |
| Go Online + Sync | Click "Sync Now" | POST `/api/sync` → 200 + syncedCount |
| Duplicate Handling | Sync already-synced | duplicateCount incremented |
| Queue Cleared | After successful sync | localStorage cleared |

---

### 9. AI Executive Reports

| Test Case | Steps | Expected |
|-----------|-------|----------|
| No Evaluations | Generate report with 0 evals | 400 "No evaluations available" |
| With Evaluations | Select activity + focus → Generate | 200 + structured JSON report |
| Report Structure | Check JSON keys | All 8 sections present |
| KPIs | Check keyPerformanceIndicators | Metrics with status + benchmark |
| Strengths/Weaknesses | Check recurringStrengths, criticalWeaknesses | Populated from comments |
| Recommendations | Check aiActionableRecommendations | Category + priority + unit |
| Evidence Quotes | Check evidenceQuotes | Direct excerpts from comments |
| Policy Notice | Check policyNotice | Accreditation disclaimer |
| Quick Insights | POST `/api/ai/quick-insights` | Natural language answer |

---

### 10. Configuration Persistence

| Test Case | Steps | Expected |
|-----------|-------|----------|
| Theme Changes | Modify colors/typography → Save | Persists to Supabase + version++ |
| Settings Changes | Modify benchmarks → Save | Persists to Supabase + version++ |
| Cross-Device Sync | Open another browser | Loads latest config (30s refresh) |
| Version Conflict | Edit same setting on 2 devices | 409 "Settings changed on another device" |
| Reset Theme | Click "Reset to Default" | Defaults saved + version++ |
| Config Load | App startup | Waits for config before render |

---

### 11. Surveys

| Test Case | Steps | Expected |
|-----------|-------|----------|
| Create Survey | Draft → Publish | Status changes, dates set |
| Respond | Submit answers | 200 + recorded |
| Anonymous | isAnonymous=true | No name/email stored |
| Date Range | Before startDate / after endDate | 400 "Survey not available" |
| Archive | Status: published → closed | Responses retained |

---

### 12. Audit Logs (RA 10173)

| Test Case | Steps | Expected |
|-----------|-------|----------|
| Auto-Logged Actions | Create activity, publish form, etc. | Audit entry created |
| PII Unmask | Request unmask + reason | `UNMASK_BENEFICIARY_PII` logged |
| User Role Change | Promote/demote | `USER_ROLE_MODIFIED` logged |
| Settings Change | Save theme/settings | `SYSTEM_SETTINGS_UPDATED` / `THEME_UPDATED` |
| Immutable | Attempt DELETE audit_logs | No policy for DELETE |
| Export | View audit page | All entries readable |

---

### 13. Responsive Design

| Breakpoint | Test | Expected |
|------------|------|----------|
| Mobile (375px) | Admin dashboard | Sidebar → drawer, tables scroll |
| Tablet (768px) | Form builder | Two-column layout |
| Desktop (1024px) | All views | Full layout, sidebar fixed |
| Large (1440px) | Dashboard | Max-width container centered |

---

### 14. Accessibility (WCAG 2.1 AA)

| Criterion | Test | Expected |
|-----------|------|----------|
| Color Contrast | All text/background | ≥ 4.5:1 normal, ≥ 3:1 large |
| Keyboard Navigation | Tab through all interactive | Focus visible, logical order |
| ARIA Labels | Form inputs, buttons | Labels present |
| Heading Structure | h1 → h2 → h3 | Proper hierarchy |
| Alt Text | UniversityLogo | Descriptive alt |
| Form Validation | Error messages | Linked to inputs via aria-describedby |

---

### 15. Security Testing

| Test | Expected |
|------|----------|
| RLS Enabled | `SELECT rowsecurity FROM pg_tables WHERE schemaname='public'` → all true |
| No Anon Table Access | Anon key cannot SELECT users/activities/evaluations |
| Service Role Only | All mutations via server.ts with service_role |
| JWT Validation | Expired/invalid token → 401/403 |
| RBAC Enforced | Participant JWT → 403 on admin routes |
| Rate Limiting | Public submissions → 429 after 8/15min |
| Idempotency | Duplicate Idempotency-Key → 200 existing |
| No Secrets in Build | `grep -r "SUPABASE_SECRET_KEY" dist/` → no matches |
| HTTPS Only | Vercel enforces HTTPS |
| CORS | API only accepts same-origin + configured origins |

---

## Test Execution Commands

```bash
# Full local test suite
cd C:\Users\Admin\Downloads\evaluation

# 1. Install & build
npm install
npm run lint
npm run build

# 2. Run unit tests
npm test

# 3. Start dev server for manual testing
npm run dev

# 4. In Supabase SQL Editor
#    Run supabase/schema_audit.sql → must return 0 rows

# 5. Manual test checklist (use browser)
#    Follow test cases in sections 3-15 above
```

---

## Known Issues / Limitations

| Issue | Severity | Workaround |
|-------|----------|------------|
| Google OAuth requires Supabase config | Medium | Use email/password for testing |
| AI Reports need Gemini API key | Low | Optional feature |
| Offline sync requires manual toggle | Low | UI indicates mode |
| No automated E2E tests | Medium | Manual testing documented |
| Print styles may vary by browser | Low | Test Chrome/Edge/Firefox |

---

## Sign-Off

| Role | Name | Date | Signature |
|------|------|------|-----------|
| Lead Developer | | | |
| QA Engineer | | | |
| Capstone Adviser | | | |

---

**Document Version:** 1.0
**Generated:** 2026-11-28
**Next Update:** After `npm test` execution and Supabase schema audit