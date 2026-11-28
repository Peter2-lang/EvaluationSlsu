# Deployment Guide: Extension Services Evaluation System

**Project:** SLSU-Hinunangan Extension Services Evaluation System with Data Analytics
**Stack:** React 19 + Express + Supabase PostgreSQL + Vercel
**Target:** Production deployment for BSIT Capstone Defense

---

## Prerequisites

| Requirement | Version / Details |
|-------------|-------------------|
| Node.js | ≥ 20.x (tested on 24.21.0) |
| npm | ≥ 11.x |
| Git | ≥ 2.40 |
| Supabase Account | Free tier or Pro |
| Vercel Account | Free tier or Pro |
| GitHub Repository | Connected to Vercel |

---

## Phase 1: Supabase Project Setup

### 1.1 Create Supabase Project

1. Go to [supabase.com](https://supabase.com) → **New Project**
2. Organization: *Your organization*
3. Project Name: `slsu-extension-evaluation`
4. Database Password: *Generate strong password* (save it!)
5. Region: *Choose closest to Philippines (Singapore/Asia-Pacific)*
6. Click **Create new project** → Wait ~2 minutes

### 1.2 Run Database Schema

1. In Supabase Dashboard → **SQL Editor** → **New Query**
2. Copy **entire contents** of `supabase/schema.sql` (525 lines)
3. Paste and click **Run** (or `Ctrl+Enter`)
4. Verify success: All tables, functions, indexes, RLS policies created

**Expected tables created:**
```sql
users, activities, evaluation_forms, evaluations, audit_logs,
surveys, survey_responses, system_settings, website_themes,
public_evaluation_submission_limits
```

### 1.3 Run Schema Audit (Validation)

1. In **SQL Editor** → **New Query**
2. Copy **entire contents** of `supabase/schema_audit.sql`
3. Paste and click **Run**
4. **Expected result:** Empty result set (no rows = all checks passed)

**If audit returns rows:**
| Issue Type | Action |
|------------|--------|
| `missing_table` | Re-run `schema.sql` |
| `missing_column` | Check for partial schema run |
| `wrong_type` / `wrong_nullability` | Column mismatch - re-run schema |
| `missing_function` | Functions not created - re-run schema |
| `missing_index` | Indexes missing - re-run schema |
| `missing_primary_key` | PK constraint failed |
| `missing_activity_fk` | FK constraint missing |
| `missing_submission_unique_index` | Unique index on `controlNumber` missing |
| `rls_disabled` | RLS not enabled on table |
| `missing_auth_user_trigger` | Auth trigger missing |
| `service_role_*` | Grant permissions to service_role |

### 1.4 Configure Authentication

1. **Authentication → Providers** → Enable **Email** (default)
2. **Authentication → URL Configuration**:
   - Site URL: `https://your-project.vercel.app` (add after Vercel deploy)
   - Redirect URLs: `https://your-project.vercel.app/**`, `http://localhost:3000/**`
3. **Authentication → Settings** → Disable "Enable email confirmations" for testing (re-enable for production)

### 1.5 Create First Admin User

1. **Authentication → Users** → **Invite User**
2. Email: `your-admin@slsu.edu.ph`
3. After invitation, user signs in once to create profile
4. In **SQL Editor**, promote to admin:
```sql
UPDATE public.users
SET role = 'admin'
WHERE email = 'your-admin@slsu.edu.ph';
```

### 1.6 Get API Credentials

**Project Settings → API** (copy these):
| Variable | Value |
|----------|-------|
| `SUPABASE_URL` | `https://xxxxx.supabase.co` |
| `SUPABASE_PUBLISHABLE_KEY` / `SUPABASE_ANON_KEY` | `eyJhbGciOiJIUzI1NiIs...` (long JWT) |
| `SUPABASE_SECRET_KEY` / `SUPABASE_SERVICE_ROLE_KEY` | `eyJhbGciOiJIUzI1NiIs...` (different long JWT) |

> ⚠️ **Never** commit `SUPABASE_SECRET_KEY` to GitHub. Only `SUPABASE_PUBLISHABLE_KEY` (anon key) is safe for client-side.

---

## Phase 2: Local Development Setup

### 2.1 Clone & Install

```powershell
cd C:\Users\Admin\Downloads\evaluation
npm install
```

### 2.2 Configure Environment

```powershell
copy .env.example .env.local
```

Edit `.env.local` with your Supabase credentials:

```env
# Server-side (never exposed to browser)
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SECRET_KEY=your-service-role-key
SUPABASE_PUBLISHABLE_KEY=your-anon-key

# Client-side (Vite embeds these in build)
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=your-anon-key

# Optional: AI Executive Reports
GEMINI_API_KEY=your-gemini-api-key
```

### 2.3 Run Development Server

```powershell
npm run dev
```

Opens at `http://localhost:3000`

### 2.4 Verify Local Functionality

| Test | Expected |
|------|----------|
| Login with admin email | Dashboard loads |
| Create activity | Appears in roster |
| Build form | Questions save |
| Publish form | Public link works |
| Submit evaluation (`/evaluate/{formId}`) | Recorded in DB |
| View reports | Analytics populate |
| Theme customization | Persists to Supabase |

### 2.5 Run Tests & Lint

```powershell
npm run lint      # TypeScript type check
npm run build     # Production build
npm test          # Unit tests
```

All must pass before deployment.

---

## Phase 3: GitHub Repository Setup

### 3.1 Push to GitHub

```powershell
cd C:\Users\Admin\Downloads\evaluation
git add .
git commit -m "Initial capstone deployment build"
git branch -M main
git remote add origin https://github.com/capapasarnelyn002-afk/Evaluation.git
git push -u origin main
```

### 3.2 Verify Repository Structure

```
Evaluation/
├── .env.example
├── .gitignore
├── AGENTS.md
├── README.md
├── api/[...path].ts
├── lib/
├── package.json
├── public/
├── server.ts
├── src/
├── supabase/
│   ├── schema.sql
│   └── schema_audit.sql
├── tsconfig.json
├── vercel.json
└── vite.config.ts
```

---

## Phase 4: Vercel Deployment

### 4.1 Import Project

1. Go to [vercel.com](https://vercel.com) → **Add New...** → **Project**
2. Import from GitHub: `capapasarnelyn002-afk/Evaluation`
3. Framework Preset: **Vite** (auto-detected)
4. **Build Command**: `npm run build` (default)
5. **Output Directory**: `dist` (default)
6. **Install Command**: `npm install` (default)

### 4.2 Configure Environment Variables

In **Project Settings → Environment Variables**, add:

| Name | Value | Environment |
|------|-------|-------------|
| `SUPABASE_URL` | `https://your-project.supabase.co` | Production, Preview, Development |
| `SUPABASE_PUBLISHABLE_KEY` | `your-anon-key` | Production, Preview, Development |
| `SUPABASE_SECRET_KEY` | `your-service-role-key` | **Production only** (server-side) |
| `VITE_SUPABASE_URL` | `https://your-project.supabase.co` | Production, Preview, Development |
| `VITE_SUPABASE_PUBLISHABLE_KEY` | `your-anon-key` | Production, Preview, Development |
| `GEMINI_API_KEY` | `your-gemini-key` | Production (optional) |

> ⚠️ **Critical:** `SUPABASE_SECRET_KEY` only in **Production** environment. Never in Preview/Development.

### 4.3 Deploy

1. Click **Deploy**
2. Wait for build (~2-3 minutes)
3. Vercel assigns URL: `https://evaluation-xxx.vercel.app`

### 4.4 Update Supabase Auth URLs

After first deploy, copy the Vercel URL and update Supabase:

1. **Supabase → Authentication → URL Configuration**
2. Site URL: `https://your-vercel-app.vercel.app`
3. Redirect URLs: Add `https://your-vercel-app.vercel.app/**`

### 4.5 Re-deploy (to embed new VITE_* values)

```powershell
# Trigger re-deploy from Vercel dashboard or:
git commit --allow-empty -m "Deploy with production Supabase URLs"
git push origin main
```

---

## Phase 5: Production Verification

### 5.1 Health Checks

| Endpoint | Expected |
|----------|----------|
| `GET /api/health` | `200 OK` with `{ database: "connected", schema: "ready", configuration: "ready" }` |
| `GET /api/database/status` | `200 OK` with all checks `true` |
| `GET /evaluate` | Lists published forms |

### 5.2 Functional Tests

1. **Admin Login** → Dashboard loads with real metrics
2. **Create Activity** → Saves to Supabase, appears in list
3. **Build & Publish Form** → Public link accessible
4. **Submit Evaluation** (`/evaluate/{formId}`) → Recorded in `evaluations` table
5. **View Reports** → Analytics show real data
6. **Theme Settings** → Changes persist across devices
7. **Audit Logs** → Admin actions logged

### 5.3 Run Schema Audit in Production

In Supabase **SQL Editor**, run `supabase/schema_audit.sql` again on production project.
**Must return empty result set.**

---

## Phase 6: Custom Domain (Optional)

### 6.1 Add Domain in Vercel

1. **Project Settings → Domains** → **Add**
2. Enter: `evaluation.slsu.edu.ph` (or your domain)
3. Follow DNS verification steps

### 6.2 Update Supabase Auth

Add custom domain to **Redirect URLs**: `https://evaluation.slsu.edu.ph/**`

### 6.3 Re-deploy

Trigger new deployment to embed domain in Vite build.

---

## Troubleshooting

### Build Fails: `SUPABASE_URL` not defined
- Ensure `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` are set in Vercel **all environments**
- Re-deploy after adding

### Health Check Returns 503
- Verify `SUPABASE_URL` and `SUPABASE_SECRET_KEY` in Vercel Production
- Run `schema.sql` in Supabase SQL Editor
- Run `schema_audit.sql` to diagnose

### "Invalid API Key" on Login
- `SUPABASE_PUBLISHABLE_KEY` must match the Supabase project
- Check for trailing slashes in URL

### Public Form Returns 404/410
- Form status must be `published`
- `publicEnabled` must be `true`
- Activity status must be `active` or `upcoming`
- Activity `surveyMode` must be `online`
- Form `expiresAt` and activity `deadline` must not be in past

### Theme/Settings Not Persisting
- Check `SUPABASE_SECRET_KEY` is set (server-side only)
- Verify service_role has grants on `website_themes` and `system_settings`
- Run `schema_audit.sql` → check `service_role_permission_missing`

### AI Reports Fail
- Add `GEMINI_API_KEY` to Vercel Production environment
- Verify key works at [ai.google.dev](https://ai.google.dev)

---

## Security Checklist

- [ ] `SUPABASE_SECRET_KEY` only in Vercel **Production** environment
- [ ] No `.env.local` or credentials committed to GitHub
- [ ] Supabase RLS enabled on all tables (audit confirms)
- [ ] Service role has only necessary grants (audit confirms)
- [ ] Auth email confirmation enabled for production
- [ ] Custom domain uses HTTPS (Vercel auto-provisions)
- [ ] Audit logs immutable (no DELETE policy on `audit_logs`)

---

## Rollback Procedure

If production deployment has issues:

```powershell
# In Vercel Dashboard → Deployments → click "..." on previous working deployment → "Promote to Production"
# Or via CLI:
vercel rollback <deployment-url>
```

Database changes are backward-compatible (additive schema only).

---

## Support Contacts

| Role | Contact |
|------|---------|
| Capstone Adviser | [Adviser Name] |
| Technical Lead | Ray Paul Madaje |
| Supabase Support | [supabase.com/support](https://supabase.com/support) |
| Vercel Support | [vercel.com/support](https://vercel.com/support) |

---

## Appendix: Environment Variable Reference

| Variable | Required | Side | Description |
|----------|----------|------|-------------|
| `SUPABASE_URL` | Yes | Server | Supabase project REST endpoint |
| `SUPABASE_SECRET_KEY` | Yes | Server | Service role key (admin access) |
| `SUPABASE_PUBLISHABLE_KEY` | Yes | Both | Anon/publishable key (client access) |
| `VITE_SUPABASE_URL` | Yes | Client | Same as `SUPABASE_URL` for browser |
| `VITE_SUPABASE_PUBLISHABLE_KEY` | Yes | Client | Same as `SUPABASE_PUBLISHABLE_KEY` for browser |
| `GEMINI_API_KEY` | No | Server | Google AI for executive reports |
| `PORT` | No | Server | Port (default 3000, Vercel ignores) |

---

**Document Version:** 1.0
**Last Updated:** 2026-11-28
**Prepared For:** SLSU-Hinunangan BSIT Capstone Defense