# Extension Services Evaluation System with Data Analytics

**Institution:** Southern Leyte State University — Hinunangan Campus
**Course:** BS Information Technology (Capstone Project)
**Academic Year:** 2025-2026

---

## Overview

A production-ready web-based evaluation and reporting system for university extension services. Supports online/offline evaluation collection, dynamic form building, AI-assisted executive reporting, and institutional analytics.

**Live Demo:** [https://evaluation-alpha-pink.vercel.app](https://evaluation-alpha-pink.vercel.app)
**Repository:** [GitHub](https://github.com/capapasarnelyn002-afk/Evaluation)

---

## Features

### For Administrators
- **Activity Management** — Create, schedule, and manage extension activities (trainings, seminars, livelihood, outreach, community service)
- **Dynamic Form Builder** — 18 question types (Likert, rubric tables, grids, conditional logic) with drag-drop sections
- **Public Evaluation Links** — Anonymous participant submissions via `/evaluate/{formId}`
- **Offline-First Sync** — Collect on field laptops, reconcile with server via `/api/sync`
- **AI Executive Reports** — Gemini-powered synthesis of qualitative + quantitative feedback
- **Real-Time Analytics** — Dimensional scores, sentiment analysis, participation tracking
- **Theme & Branding** — Full SLSU color/typography customization persisted to Supabase
- **RBAC & Audit Trail** — RA 10173 compliant PII masking, justified unmasking logs

### For Participants
- **No Account Required** — Public links work instantly
- **Responsive Design** — Mobile-first, works on any device
- **Multi-Language Ready** — Structure supports localization

---

## Tech Stack

| Layer | Technology |
|-------|------------|
| Frontend | React 19, TypeScript, Vite, TailwindCSS v4 |
| Backend | Express.js, TypeScript, Node.js 20+ |
| Database | Supabase (PostgreSQL 15) with Row Level Security |
| Auth | Supabase Auth (Email + Google OAuth) |
| AI | Google Gemini 3.8 Flash (executive reports) |
| Hosting | Vercel (serverless functions + static) |
| Charts | CSS-only (no heavy charting libs) |

---

## Quick Start (Local)

### Prerequisites
- Node.js ≥ 20
- npm ≥ 11
- Supabase project (free tier)
- Git

### 1. Clone & Install
```bash
git clone https://github.com/capapasarnelyn002-afk/Evaluation.git
cd Evaluation
npm install
```

### 2. Configure Environment
```bash
cp .env.example .env.local
```

Edit `.env.local`:
```env
# Server-side (never in browser)
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SECRET_KEY=your-service-role-key
SUPABASE_PUBLISHABLE_KEY=your-anon-key

# Client-side (Vite embeds at build time)
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=your-anon-key

# Optional: AI reports
GEMINI_API_KEY=your-gemini-key
```

### 3. Database Setup
1. In Supabase Dashboard → **SQL Editor**
2. Run `supabase/schema.sql` (creates tables, RLS, functions, indexes)
3. Run `supabase/schema_audit.sql` — **must return 0 rows**

### 4. Create Admin User
```sql
-- After user signs in once via Supabase Auth:
UPDATE public.users SET role = 'admin' WHERE email = 'your-email@slsu.edu.ph';
```

### 5. Run Development Server
```bash
npm run dev
# Opens http://localhost:3000
```

---

## Available Scripts

| Command | Description |
|---------|-------------|
| `npm run dev` | Start dev server (Express + Vite HMR) |
| `npm run build` | Production build (`dist/`) |
| `npm run preview` | Preview production build |
| `npm run lint` | TypeScript type check (`tsc --noEmit`) |
| `npm test` | Run unit tests |
| `npm run clean` | Remove build artifacts |

---

## Project Structure

```
Evaluation/
├── api/[...path].ts       # Vercel serverless adapter
├── lib/                   # Shared utilities (databaseHealth)
├── public/                # Static assets
├── server.ts              # Express API (3000+ lines)
├── supabase/
│   ├── schema.sql         # Complete DDL + functions + RLS
│   └── schema_audit.sql   # Read-only production validator
├── src/
│   ├── components/
│   │   ├── admin/         # 5 admin modules
│   │   ├── dashboards/    # Role-based dashboards
│   │   └── ui/            # Reusable primitives
│   ├── context/
│   │   └── AppContext.tsx # Global state + API orchestration
│   ├── data/              # Seed data, constants
│   ├── types/index.ts     # TypeScript interfaces
│   ├── utils/             # API client, Supabase client, tests
│   ├── App.tsx            # Routes + layout
│   └── main.tsx           # Entry point
├── .env.example
├── package.json
├── tsconfig.json
├── vercel.json
└── vite.config.ts
```

---

## Deployment (Vercel + Supabase)

See **[DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md)** for step-by-step production deployment.

### Quick Vercel Setup
1. Import repo to Vercel
2. Add environment variables (see guide)
3. Deploy → auto-builds on push to `main`
4. Update Supabase Auth redirect URLs with Vercel domain

---

## Documentation

| Document | Purpose |
|----------|---------|
| [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) | Vercel + Supabase production deployment |
| [DATABASE_DOCUMENTATION.md](DATABASE_DOCUMENTATION.md) | Schema, ERD, RLS, functions, compliance |
| [SYSTEM_ARCHITECTURE.md](SYSTEM_ARCHITECTURE.md) | Architecture diagrams, data flows |
| [TESTING_REPORT.md](TESTING_REPORT.md) | Test results, coverage |
| [AGENT_WORK_REPORT.md](AGENT_WORK_REPORT.md) | Development log |

---

## Compliance

- **RA 10173** (Data Privacy Act) — PII masking, audit trail, consent
- **AACCUP Level III** — Accreditation-ready reporting
- **CHED Memo** — Extension service evaluation standards
- **SLSU Quality Assurance** — Institutional benchmarks

---

## License

Capstone Project — Southern Leyte State University, Hinunangan Campus
Faculty of Computer Studies and Information Technology (FCSIT)

---

## Support

For technical questions: [GitHub Issues](https://github.com/capapasarnelyn002-afk/Evaluation/issues)