# Belay

The professional backbone for Singapore's outdoor adventure educators — where
facilitators build verifiable careers and providers hire with confidence.

This repository is the **MVP scaffold**: project tooling, the database schema,
and a landing page. Feature modules ship in phases per the product roadmap.

## Tech stack

| Layer | Technology |
|-------|------------|
| Frontend | Next.js 14 (App Router), TypeScript, Tailwind CSS, shadcn/ui |
| Backend / DB / Auth / Storage | Supabase (Postgres, Auth, Storage, Realtime) |
| Hosting | Vercel (frontend), Supabase Singapore region (`ap-southeast-1`) |

## Getting started

### 1. Install dependencies

```bash
npm install
```

### 2. Configure environment

```bash
cp .env.example .env.local
```

Fill in your Supabase project values (Project Settings → API). Use a
**Singapore (`ap-southeast-1`)** project to satisfy the data residency
requirement.

### 3. Apply the database schema

Using the [Supabase CLI](https://supabase.com/docs/guides/cli):

```bash
supabase db push          # applies supabase/migrations/*.sql
psql "$DATABASE_URL" -f supabase/seed.sql   # optional reference data
```

Or paste `supabase/migrations/0001_init.sql` into the Supabase SQL editor.

### 4. Run the dev server

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000).

## Scripts

| Command | Description |
|---------|-------------|
| `npm run dev` | Start the dev server |
| `npm run build` | Production build |
| `npm run start` | Serve the production build |
| `npm run lint` | Lint with ESLint |

## Project structure

```
src/
  app/                 # Next.js App Router (routes, layout, landing page)
  components/ui/        # shadcn/ui components
  lib/
    constants.ts        # shared enums (mirror DB types)
    supabase/           # browser + server Supabase clients
supabase/
  migrations/           # SQL schema (source of truth)
  seed.sql              # reference data (pathways)
```

## Database

The schema in `supabase/migrations/0001_init.sql` implements the core entities
from the product requirements: `users`, `certs`, `hours`, `pathways`,
`eligibility`, `jobs`, `applications`, `reviews`, `camps`, `camp_schedules`,
`participants`, and an immutable `audit_logs` table. Row Level Security is
enabled on every table with baseline owner-scoped policies — tighten these per
module before production launch.
