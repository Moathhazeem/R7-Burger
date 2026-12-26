# R7 Burger Ecosystem — Setup & Run Guide

## Structure
- `prisma/`: standalone PostgreSQL migration used by Prisma on Render.
- `supabase/`: retained historical Supabase migration and seed files; the old RLS migration depends on Supabase Auth and is not used for standalone PostgreSQL.
- `apps/api/`: NestJS modular API blueprint (`auth`, `menu`, `cart`, `coupons`, `orders`, `payments`, `tracking`, `reviews`, `ai-recommendations`, `ai-chatbot`).
- `apps/mobile/`: Flutter Clean Architecture RTL app blueprint with Riverpod, `go_router`, Material 3 Light/Dark theme tokens (`#D62828`, `#FAF3E0`, `#0D0D0D`, `#43A047`, `#FFC700`).
- Root (`src/`, `server.ts`): Live interactive Arabic-first (RTL) web/mobile app preview + Express API proxy for Gemini AI Concierge & Hybrid Recommendations.

## Environment Variables
1. Copy `.env.example` to `.env` and set `DATABASE_URL` and `GEMINI_API_KEY` (never expose LLM keys in Flutter).
2. Copy `apps/mobile/.env.example` to `apps/mobile/.env` and supply `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `API_BASE_URL`.
3. In this live preview, `GEMINI_API_KEY` is configured server-side via AI Studio Secrets.

## Local PostgreSQL

Create an empty database, then run the Prisma migration and menu/coupon seed:

```bash
createdb r7_burger
export DATABASE_URL="postgresql://postgres:postgres@localhost:5432/r7_burger?schema=public"
npm run db:migrate
npm run db:seed
```

For Render, set `DATABASE_URL` to the Render PostgreSQL **internal** connection URL and `NODE_ENV=production`; set `GEMINI_API_KEY` if the AI endpoint is enabled. Build with `npm install && npm run build`, then start with `npm run db:migrate && npm run start:prod`.

The Flutter app still uses Supabase Auth (`SUPABASE_URL` and `SUPABASE_ANON_KEY`); this migration only removes Supabase from database schema/migration operations. The API currently stores orders in memory and has no Prisma/NestJS persistence integration, so database schema deployment does not make those API operations persistent. The former RLS policies rely on `auth.uid()` and need replacement with application authorization before using a standalone database directly from clients.

## Historical Supabase Setup
```bash
supabase db push
psql "$DATABASE_URL" -f supabase/seed.sql
```
