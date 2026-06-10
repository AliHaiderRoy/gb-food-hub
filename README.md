# GB FoodHub

Production-ready starter monorepo for the GB FoodHub food ordering ecosystem for Gilgit Baltistan, Pakistan.

## Apps

- `mobile_app` - Flutter customer app using clean architecture, Riverpod, GoRouter, Supabase, Dio-ready services, notifications, and secure storage.
- `web` - Next.js 15 TypeScript app for Restaurant Dashboard, Super Admin Panel, and POS Billing System.
- `supabase` - PostgreSQL schema, RLS policies, seed data, storage policies, and Edge Functions.

## Quick Start

### Supabase

```bash
supabase start
supabase db reset
supabase functions deploy dispatch-notification
supabase functions deploy payment-hook
supabase functions deploy scheduled-analytics
supabase functions deploy email-workflows
```

### Flutter

```bash
cd mobile_app
cp .env.example .env
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### Web

```bash
cd web
cp .env.example .env.local
npm install
npm run dev
```

Open:

- Restaurant dashboard: `http://localhost:3000/dashboard`
- Menu management: `http://localhost:3000/dashboard/menu`
- Super admin: `http://localhost:3000/admin`
- POS: `http://localhost:3000/pos`

## Environment

Use the `.env.example` files in each app. Required values:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY` for server-side Edge Function jobs only
- `FCM_SERVER_KEY` or provider credentials for production notification dispatch

## Design System

The implementation follows the provided UI references: warm orange accents, soft white cards, GB-local food imagery, rounded mobile surfaces, compact dashboard cards, and restrained shadows. The theme tokens are centralized in:

- `mobile_app/lib/core/theme/app_theme.dart`
- `web/app/globals.css`

## Deployment

flutter run -d chrome

See [docs/deployment.md](docs/deployment.md).

