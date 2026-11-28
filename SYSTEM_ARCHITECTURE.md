# System Architecture: Extension Services Evaluation System

**Project:** SLSU-Hinunangan Extension Services Evaluation System with Data Analytics
**Version:** 1.0
**Date:** 2026-11-28

---

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                            CLIENT (Browser)                                 │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                     React 19 + Vite SPA                              │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌───────────┐  │   │
│  │  │  Admin      │  │  Participant│  │  Public     │  │  Auth     │  │   │
│  │  │  Dashboard  │  │  Dashboard  │  │  Evaluation │  │  Flow     │  │   │
│  │  └─────────────┘  └─────────────┘  └─────────────┘  └───────────┘  │   │
│  │  ┌─────────────────────────────────────────────────────────────┐    │   │
│  │  │              AppContext (Global State + API)                │    │   │
│  │  └─────────────────────────────────────────────────────────────┘    │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
└──────────────────────────────┬────────────────────────────────────────────┘
                               │ HTTPS / REST API
                               ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         VERCEL EDGE NETWORK                                 │
│  ┌─────────────────────────────────────────────────────────────────────┐   │
│  │                    api/[...path].ts (Serverless)                     │   │
│  │  ┌─────────────────────────────────────────────────────────────┐    │   │
│  │  │                    Express.js App (server.ts)               │    │   │
│  │  │  ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌───────┐  │    │   │
│  │  │  │ Activities│ │ Forms   │ │ Evals   │ │ Auth    │ │ AI    │  │    │   │
│  │  │  │   API    │ │   API   │ │   API   │ │   API   │ │  API  │  │    │   │
│  │  │  └─────────┘ └─────────┘ └─────────┘ └─────────┘ └───────┘  │    │   │
│  │  └─────────────────────────────────────────────────────────────┘    │   │
│  └─────────────────────────────────────────────────────────────────────┘   │
└──────────────────────────────┬────────────────────────────────────────────┘
                               │ HTTPS (Supabase Data API)
                               ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                        SUPABASE PLATFORM                                    │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────────────┐  │
│  │  PostgreSQL 15   │  │  Supabase Auth   │  │  Supabase Realtime       │  │
│  │  ┌────────────┐  │  │  ┌────────────┐  │  │  (Optional - not used)   │  │
│  │  │ 10 Tables  │  │  │  │ Email/Google│  │  │                          │  │
│  │  │ RLS + FKs  │  │  │  │   OAuth    │  │  │                          │  │
│  │  │ Functions  │  │  │  │  JWT Tokens│  │  │                          │  │
│  │  │ Indexes    │  │  │  └────────────┘  │  │                          │  │
│  │  └────────────┘  │  │                  │  │                          │  │
│  └──────────────────┘  └──────────────────┘  └──────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                      EXTERNAL SERVICES                                      │
│  ┌─────────────────────┐                                                    │
│  │ Google Gemini API   │  → AI Executive Reports & Quick Insights          │
│  └─────────────────────┘                                                    │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## Data Flow Diagrams

### 1. Admin Authentication Flow

```
Admin Browser                          Vercel/Express                    Supabase
    │                                      │                                │
    ├─ POST /api/auth/login ──────────────►│                                │
    │                                      ├─ POST /auth/v1/token ─────────►│
    │                                      │◄─ 200 {access_token, user} ───┤
    │                                      ├─ PATCH users (lastLogin) ────►│
    │                                      │◄─ 200 ────────────────────────┤
    │◄─ 200 {token, user} ────────────────┤                                │
    │                                      │                                │
    ├─ GET /api/auth/me (Bearer token) ───►│                                │
    │                                      ├─ GET /auth/v1/user ──────────►│
    │                                      │◄─ 200 {id, email} ────────────┤
    │                                      ├─ users.find(id) ─────────────►│
    │◄─ 200 {user} ───────────────────────┤                                │
```

### 2. Evaluation Submission Flow (Public)

```
Participant                          Vercel/Express                    Supabase
   │                                      │                                │
   ├─ GET /api/public/forms/{id} ────────►│                                │
   │                                      ├─ SELECT evaluation_forms ─────►│
   │                                      │◄─ form + activity ────────────┤
   │◄─ 200 {form, activity} ─────────────┤                                │
   │                                      │                                │
   ├─ POST /api/public/forms/{id}/       │                                │
   │   submissions                        │                                │
   │   (Idempotency-Key, answers) ────────►│                                │
   │                                      ├─ reserve_public_evaluation_   │
   │                                      │   submission() (rate limit) ──►│
   │                                      │◄─ true/false ─────────────────┤
   │                                      ├─ INSERT evaluations ──────────►│
   │                                      │   ON CONFLICT (controlNumber) │
   │                                      │   DO NOTHING ────────────────►│
   │                                      │◄─ 201 {id} ───────────────────┤
   │◄─ 201 {success, submissionId} ──────┤                                │
```

### 3. Offline Sync Flow

```
Field Device (Offline)                    Vercel/Express                    Supabase
   │                                      │                                │
   │  Collect evaluations locally         │                                │
   │  (localStorage queue)                │                                │
   │                                      │                                │
   ├─ POST /api/sync {batch: [...]} ─────►│                                │
   │                                      ├─ FOR each evaluation:          │
   │                                      │  INSERT evaluations ──────────►│
   │                                      │   ON CONFLICT DO NOTHING      │
   │                                      │◄─ results ────────────────────┤
   │◄─ 200 {syncedCount, duplicateCount} ┤                                │
   │                                      │                                │
   │  Clear localStorage queue            │                                │
```

### 4. Configuration Persistence (Theme/Settings)

```
Admin Browser                          Vercel/Express                    Supabase
    │                                      │                                │
    ├─ PATCH /api/theme                   │                                │
    │   (If-Match: "version") ───────────►│                                │
    │                                      ├─ save_website_theme() ───────►│
    │                                      │  (advisory lock, version++)   │
    │                                      │◄─ {data, version, updatedAt} ┤
    │◄─ 200 {theme, version} ────────────┤                                │
    │                                      │                                │
    │  Auto-refresh every 30s + on focus  │                                │
    ├─ GET /api/public/config ───────────►│                                │
    │                                      ├─ load_application_configuration►│
    │                                      │◄─ {theme, systemSettings} ────┤
    │◄─ 200 {theme, systemSettings} ──────┤                                │
```

### 5. AI Executive Report Generation

```
Admin Browser                          Vercel/Express                    Supabase          Gemini
    │                                      │                                │                  │
    ├─ POST /api/ai/executive-report      │                                │                  │
    │   {activityId, focusAreas} ────────►│                                │                  │
    │                                      ├─ SELECT evaluations ──────────►│                  │
    │                                      │◄─ evaluation data ────────────┤                  │
    │                                      ├─ Build prompt with data ──────►│                  │
    │                                      │◄─ JSON report ────────────────┤                  │
    │◄─ 200 {report} ─────────────────────┤                                │                  │
```

---

## Component Architecture (Frontend)

```
src/
├── App.tsx                          # Routes: / (admin) vs /evaluate/:id (public)
├── main.tsx                         # Entry: AppProvider → App
├── context/
│   └── AppContext.tsx               # ─────────────────────────────────┐
│       ├── State:                     │   Single source of truth       │
│       │   currentUser, role          │   for all domain data          │
│       │   activities, evaluations    │                                │
│       │   forms, surveys             │                                │
│       │   theme, systemSettings      │                                │
│       │   auditLogs, offlineQueue    │                                │
│       │   toasts, modals             │                                │
│       ├── API Methods:               │   All mutations go through     │
│       │   createActivity,            │   apiFetch → server.ts →       │
│       │   updateForm,                │   Supabase → auto-persist      │
│       │   submitEvaluation,          │                                │
│       │   syncOfflineQueue,          │                                │
│       │   updateTheme, etc.          │                                │
│       └── Effects:                   │                                │
│           auth hydration,            │                                │
│           config refresh (30s),      │                                │
│           data refresh (on auth)     │                                │
└──────────────────────────────────────┘
        │
        ▼
components/
├── AdminDashboardView.tsx           # Main shell: sidebar + 11 views
├── dashboards/
│   ├── AdminDashboardView.tsx       # Overview metrics + charts
│   ├── ParticipantDashboardView.tsx # Personal evaluations
│   └── TrainerDashboardView.tsx     # Speaker performance
├── admin/
│   ├── EvaluationActivityManager.tsx   # Activity CRUD + print
│   ├── EvaluationFormBuilder.tsx       # Form builder (18 types)
│   ├── AdminSurveyManager.tsx          # Survey CRUD
│   ├── WebsiteAppearanceManager.tsx    # Theme editor
│   └── AdminAccountView.tsx            # Profile + password
├── PublicEvaluationView.tsx         # Participant submission flow
├── EvaluationPrintDocument.tsx      # PDF/print output
├── EvaluationReceiptModal.tsx       # Submission confirmation
├── OfflineSyncModal.tsx             # Queue reconciliation UI
├── CapstoneAboutModal.tsx           # Project info
├── LoginModal.tsx                   # Auth UI
└── ui/                              # Primitives (Toast, etc.)
```

---

## Backend API Surface (server.ts)

```
Express App (server.ts)
├── Middleware
│   ├── JSON body parser (10MB)
│   ├── Trust proxy (for rate limiting)
│   ├── Mutation persistence queue (auto-save to Supabase)
│   ├── Snapshot hydration (refresh from Supabase every 1s)
│   ├── Auth guard (JWT → Supabase /auth/v1/user → users table)
│   └── RBAC (admin-only for /api/* except public routes)
│
├── Public Routes (no auth)
│   ├── GET  /api/public/forms              # List published forms
│   ├── GET  /api/public/forms/:id          # Get form + activity
│   ├── POST /api/public/forms/:id/submissions  # Submit evaluation
│   ├── GET  /api/public/config             # Theme + settings
│   ├── GET  /api/health                    # DB connectivity check
│   ├── GET  /api/database/status           # Detailed schema status
│   ├── POST /api/auth/login                # Email/password → JWT
│   ├── GET  /api/auth/me                   # Validate session
│   └── POST /api/auth/logout               # Sign out
│
├── Admin Routes (require admin JWT)
│   ├── Activities
│   │   ├── GET    /api/activities
│   │   ├── POST   /api/activities
│   │   ├── PUT    /api/activities/:id
│   │   ├── DELETE /api/activities/:id
│   │   └── POST   /api/activities/:id/duplicate
│   ├── Evaluations
│   │   ├── GET    /api/evaluations
│   │   ├── POST   /api/evaluations
│   │   ├── PATCH  /api/evaluations/:id/status
│   │   └── POST   /api/sync                # Offline batch sync
│   ├── Forms
│   │   ├── GET    /api/forms
│   │   ├── POST   /api/forms
│   │   ├── PUT    /api/forms/:id
│   │   ├── DELETE /api/forms/:id
│   │   ├── POST   /api/forms/:id/duplicate
│   │   ├── POST   /api/imports/form
│   │   └── POST   /api/imports/evaluation
│   ├── Users & RBAC
│   │   ├── GET    /api/users
│   │   ├── POST   /api/users               # Invite via Supabase Auth
│   │   ├── PATCH  /api/users/:id/role
│   │   ├── DELETE /api/users/:id           # Deactivate
│   │   └── POST   /api/users/:id/reset     # Password reset
│   ├── Audit Logs
│   │   ├── GET    /api/audit-logs
│   │   └── POST   /api/audit-logs
│   ├── AI Reports
│   │   ├── POST   /api/ai/executive-report
│   │   └── POST   /api/ai/quick-insights
│   ├── Surveys
│   │   ├── GET/POST /api/surveys
│   │   ├── PUT/DEL  /api/surveys/:id
│   │   └── POST     /api/surveys/:id/responses
│   ├── Configuration
│   │   ├── GET    /api/settings
│   │   ├── PATCH  /api/settings
│   │   ├── POST   /api/theme
│   │   ├── POST   /api/theme/reset
│   │   ├── GET    /api/trainer/metrics
│   │   └── GET    /api/participant/evaluations
│   └── Admin Metrics
│       └── GET    /api/admin/metrics
```

---

## Database Schema Relationships

```
┌─────────────┐       ┌──────────────────┐       ┌──────────────────┐
│   users     │       │   activities     │       │ evaluation_forms │
└──────┬──────┘       └────────┬─────────┘       └────────┬─────────┘
       │                       │                        │
       │              ┌────────┴────────┐               │
       │              ▼                 ▼               │
       │      ┌───────────────┐  ┌───────────────┐     │
       │      │  evaluations  │  │  (assigned)   │     │
       │      └───────┬───────┘  └───────────────┘     │
       │              │                                │
       │         ┌────┴────┐                           │
       │         ▼         ▼                           │
       │  ┌─────────┐ ┌─────────┐                       │
       │  │ core    │ │ specific│                       │
       │  │ Ratings │ │ Ratings │                       │
       │  └─────────┘ └─────────┘                       │
       │                                               │
┌──────┴──────┐                                       │
│ audit_logs  │                                       │
└─────────────┘                                       │
                                                     │
┌─────────────┐       ┌─────────────┐                │
│  surveys    │       │ survey_     │                │
└──────┬──────┘       │ responses   │                │
       │              └──────┬──────┘                │
       │                     │                       │
       ▼                     ▼                       ▼
┌──────────────────────────────────────────────────────────────┐
│              system_settings (singleton)                      │
│              website_themes (singleton)                       │
│              public_evaluation_submission_limits              │
└──────────────────────────────────────────────────────────────┘
```

---

## Security Architecture

### Authentication
- **Supabase Auth** — Email/password + Google OAuth (PKCE flow)
- **JWT Tokens** — Short-lived access tokens, refreshed via Supabase client
- **Server-Side Validation** — Every request validates token against Supabase `/auth/v1/user`

### Authorization (RBAC)
| Role | Dashboard Access | API Access | Data Scope |
|------|-----------------|------------|------------|
| `admin` | Full (11 views) | All `/api/*` | All activities, evaluations, users |
| `participant` | Personal only | `/api/participant/*`, `/api/auth/*` | Own evaluations only |

### Row Level Security (PostgreSQL)
- **All tables**: `ALTER TABLE ... ENABLE ROW LEVEL SECURITY`
- **Service Role**: `GRANT ALL ON ... TO service_role` (server-only)
- **Anon/Authenticated**: No direct table access (all via server API)
- **Audit Logs**: Append-only (no UPDATE/DELETE policies)

### Data Privacy (RA 10173 Compliance)
- **PII Masking**: Default ON — names/emails masked in UI
- **Justified Unmasking**: Admin must provide reason → logged in `audit_logs`
- **Consent Required**: `evaluations.consentAccepted` for public submissions
- **No PII in Logs**: Only control numbers in audit trail

### Rate Limiting
- **Public Submissions**: 8 per 15 min per IP per form (DB-backed)
- **Idempotency**: UUID v4 `Idempotency-Key` header prevents duplicate submissions

---

## Deployment Architecture

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  GitHub     │────►│   Vercel    │────►│  Supabase   │
│  (main)     │     │  (Build +   │     │  (PostgreSQL │
│             │     │   Deploy)   │     │   + Auth)   │
└─────────────┘     └─────────────┘     └─────────────┘
                           │
                    ┌──────┴──────┐
                    ▼             ▼
              ┌──────────┐  ┌──────────┐
              │  Edge    │  │ Serverless│
              │  Static  │  │ Functions │
              │  (dist/) │  │ (api/)    │
              └──────────┘  └──────────┘
```

### Vercel Build Process
```bash
# Build command: npm run build
# 1. vite build → dist/ (React SPA)
# 2. esbuild server.ts → .vercel/output/functions/api/[...path].func/
# 3. Deploy static + functions to Edge

# Runtime: Node.js 20.x
# Regions: Auto (closest to user)
```

### Environment Variables (Vercel)

| Variable | Scope | Description |
|----------|-------|-------------|
| `SUPABASE_URL` | All | Supabase REST endpoint |
| `SUPABASE_PUBLISHABLE_KEY` | All | Anon key (client-safe) |
| `SUPABASE_SECRET_KEY` | **Production only** | Service role (server-only) |
| `VITE_SUPABASE_URL` | All | Client-side Supabase URL |
| `VITE_SUPABASE_PUBLISHABLE_KEY` | All | Client-side anon key |
| `GEMINI_API_KEY` | Production | Google AI for reports |

> ⚠️ `SUPABASE_SECRET_KEY` **never** in Preview/Development environments.

---

## Performance Considerations

| Aspect | Implementation |
|--------|----------------|
| **Static Assets** | Vite builds to `dist/` → Vercel Edge CDN (immutable cache) |
| **API Latency** | Serverless functions cold start ~100ms; Supabase Data API over HTTPS |
| **Data Freshness** | Admin dashboard: auto-refresh 30s + on focus; Public: no-store headers |
| **Bundle Size** | ~200KB gzipped (React 19, no heavy charting libs) |
| **Database** | Indexes on all FKs + query columns; JSONB for flexible form data |
| **Rate Limiting** | DB-backed (survives restarts, distributed) |

---

## Scalability Notes

| Component | Current | Scaling Path |
|-----------|---------|--------------|
| **Frontend** | Static SPA | CDN — unlimited |
| **API** | Vercel Serverless | Auto-scales to 1000+ concurrent |
| **Database** | Supabase (shared) | Upgrade to Pro/Dedicated for CPU/RAM |
| **Auth** | Supabase Auth | Handles millions of users |
| **AI Reports** | Gemini Flash | Pay-per-token; cache reports if needed |

---

## Monitoring & Observability

| Layer | Tool |
|-------|------|
| **Frontend Errors** | Browser console + Vercel Analytics |
| **API Errors** | Vercel Function Logs (`vercel logs`) |
| **Database** | Supabase Dashboard → Logs → Postgres |
| **Auth** | Supabase Dashboard → Authentication → Logs |
| **Health Checks** | `GET /api/health` (Vercel + external uptime) |

---

## Disaster Recovery

| Scenario | RTO | RPO | Procedure |
|----------|-----|-----|-----------|
| **Vercel outage** | <5 min | 0 | DNS failover to backup; static assets on CDN |
| **Supabase outage** | Depends | <1 hr | Supabase PITR (Pro); manual schema re-apply |
| **Data corruption** | <30 min | <24 hr | `load_app_snapshot()` export + `save_app_snapshot()` import |
| **Schema migration failure** | <15 min | 0 | `schema_audit.sql` → identify → targeted fix |

---

**Document Version:** 1.0
**Generated From:** Codebase analysis (`server.ts`, `AppContext.tsx`, `supabase/schema.sql`, `vite.config.ts`)
**For:** SLSU-Hinunangan BSIT Capstone Defense