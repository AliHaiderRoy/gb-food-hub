# GB FoodHub

Production-ready monorepo for the **GB FoodHub** food ordering ecosystem in Gilgit Baltistan, Pakistan. Three apps share one Supabase backend:

| App | Path | Purpose |
|-----|------|---------|
| **Mobile** | `mobile_app/` | Flutter customer app — browse, cart, checkout, orders, profile |
| **Web** | `web/` | Next.js dashboard — restaurant management, super admin, POS |
| **Backend** | `supabase/` | PostgreSQL schema, RLS, seed data, storage, Edge Functions |

---

## Table of Contents

1. [Architecture](#architecture)
2. [Repository Structure](#repository-structure)
3. [Prerequisites](#prerequisites)
4. [Quick Start (All Apps)](#quick-start-all-apps)
5. [Supabase Backend](#supabase-backend)
6. [Mobile App (Flutter)](#mobile-app-flutter)
7. [Web App (Next.js)](#web-app-nextjs)
8. [Scripts](#scripts)
9. [Environment Variables](#environment-variables)
10. [Authentication & User Roles](#authentication--user-roles)
11. [How the Apps Work Together](#how-the-apps-work-together)
12. [Common Development Tasks](#common-development-tasks)
13. [Design System](#design-system)
14. [Deployment](#deployment)
15. [Troubleshooting](#troubleshooting)

---

## Architecture

```mermaid
flowchart TB
  subgraph clients [Client Apps]
    Mobile["mobile_app\nFlutter + Riverpod"]
    Web["web\nNext.js 15 + React 19"]
  end

  subgraph supabase [Supabase]
    Auth[Auth]
    DB[(PostgreSQL + RLS)]
    Storage[Storage Buckets]
    Realtime[Realtime]
    Edge[Edge Functions]
  end

  Mobile --> Auth
  Mobile --> DB
  Mobile --> Storage
  Web --> Auth
  Web --> DB
  Web --> Storage
  Web --> Realtime
  Edge --> DB
```

**Data flow summary**

- Both clients authenticate via **Supabase Auth** and read/write data through the **anon key** with **Row Level Security (RLS)** enforcing access.
- The mobile app is the **customer-facing** ordering experience.
- The web app is the **operations** layer: restaurant owners manage menus/orders; admins approve restaurants; cashiers run the POS.
- **Edge Functions** run server-side jobs (notifications, payments, analytics, email workflows) using the **service role key** — never expose this key in client apps.

---

## Repository Structure

```
gb-food-hub/
├── mobile_app/          # Flutter customer app
│   ├── lib/
│   │   ├── config/      # Supabase bootstrap
│   │   ├── core/        # Theme, routing, shared widgets
│   │   ├── features/    # Feature modules (auth, home, cart, orders, profile)
│   │   ├── services/    # Supabase client, notifications
│   │   └── shared/      # Shared models
│   ├── android/         # Android platform config
│   ├── web/             # Flutter web build assets
│   └── .env.example     # Mobile environment template
│
├── web/                 # Next.js dashboard + POS + admin
│   ├── app/             # App Router pages
│   ├── components/      # UI components and dashboard shell
│   ├── lib/             # Supabase client, API helpers, hooks, types
│   └── .env.example     # Web environment template
│
├── supabase/
│   ├── migrations/      # SQL schema + seed data (applied in order)
│   ├── functions/       # Deno Edge Functions
│   └── config.toml      # Local Supabase project config
│
├── scripts/
│   └── seed-notes.md    # Notes on demo seed data
│
└── docs/
    └── deployment.md    # Production deployment checklist
```

---

## Prerequisites

Install these before running any app:

| Tool | Version | Used by |
|------|---------|---------|
| [Flutter SDK](https://docs.flutter.dev/get-started/install) | ≥ 3.4 (Dart ≥ 3.4) | `mobile_app` |
| [Node.js](https://nodejs.org/) | ≥ 18 (LTS recommended) | `web` |
| [Supabase CLI](https://supabase.com/docs/guides/cli) | Latest | `supabase` |
| [Docker Desktop](https://www.docker.com/products/docker-desktop/) | Latest | Local Supabase (`supabase start`) |

**Optional (production mobile)**

- Firebase project + `google-services.json` (Android) / `GoogleService-Info.plist` (iOS) for push notifications
- Android Studio or Xcode for device builds

---

## Quick Start (All Apps)

Run these steps once to get the full stack running locally.

### 1. Start Supabase

From the **repository root**:

```bash
supabase start
supabase db reset
```

- `supabase start` launches local Postgres, Auth, Storage, Studio, and Edge Functions runtime via Docker.
- `supabase db reset` applies all migrations in `supabase/migrations/` in order and runs seed data.

After start, note the local URLs and keys:

```bash
supabase status
```

Typical local endpoints:

| Service | URL |
|---------|-----|
| API | `http://127.0.0.1:54321` |
| Studio (DB UI) | `http://127.0.0.1:54323` |
| Postgres | `127.0.0.1:54322` |

### 2. Configure environment files

**Mobile** (`mobile_app/.env`):

```bash
cd mobile_app
cp .env.example .env
```

Edit `.env`:

```env
SUPABASE_URL=http://127.0.0.1:54321
SUPABASE_ANON_KEY=<anon key from supabase status>
API_BASE_URL=http://127.0.0.1:54321/functions/v1
```

**Web** (`web/.env.local`):

```bash
cd web
cp .env.example .env.local
```

Edit `.env.local`:

```env
NEXT_PUBLIC_SUPABASE_URL=http://127.0.0.1:54321
NEXT_PUBLIC_SUPABASE_ANON_KEY=<anon key from supabase status>
SUPABASE_SERVICE_ROLE_KEY=<service role key — server only, optional for local dev>
```

> **Never commit** `.env`, `.env.local`, or real API keys to git.

### 3. Run the mobile app

```bash
cd mobile_app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter devices
flutter run -d <device-id>
```

**Run on Chrome (web preview):**

```bash
flutter run -d chrome
```

### 4. Run the web app

```bash
cd web
npm install
npm run dev
```

Open in browser:

| Route | Purpose |
|-------|---------|
| `http://localhost:3000/login` | Staff / admin login |
| `http://localhost:3000/dashboard` | Restaurant dashboard |
| `http://localhost:3000/dashboard/menu` | Menu management |
| `http://localhost:3000/dashboard/orders` | Live order queue |
| `http://localhost:3000/dashboard/analytics` | Revenue charts |
| `http://localhost:3000/dashboard/categories` | Category management |
| `http://localhost:3000/dashboard/restaurants` | Restaurant settings |
| `http://localhost:3000/admin` | Super admin (approve restaurants) |
| `http://localhost:3000/pos` | POS billing terminal |

### 5. Deploy Edge Functions (local or remote)

```bash
supabase functions deploy dispatch-notification
supabase functions deploy payment-hook
supabase functions deploy scheduled-analytics
supabase functions deploy email-workflows
```

For **local** function testing, functions are available at `http://127.0.0.1:54321/functions/v1/<function-name>`.

---

## Supabase Backend

### Migrations

Migrations run in numeric order. Do not rename applied migration files in production.

| File | What it does |
|------|--------------|
| `0001_initial_schema.sql` | Full schema: tables, enums, indexes, RLS policies, storage buckets, realtime publication |
| `0002_seed_demo_data.sql` | Demo restaurant "Gilgit Branch", GB dishes, sample orders, analytics |
| `0003_restaurant_featured.sql` | Adds `is_featured` column; marks Gilgit Branch as featured |
| `0004_auth_profile_trigger.sql` | Auto-creates `profiles` row when a user signs up via Auth |

**Create a new migration:**

```bash
supabase migration new <descriptive_name>
# Edit the new file in supabase/migrations/
supabase db reset   # local: re-apply all migrations
```

**Push to remote Supabase project:**

```bash
supabase link --project-ref <your-project-ref>
supabase db push
```

You can also run migration helpers from `web/`:

```bash
cd web
npm run supabase:start
npm run supabase:reset
npm run supabase:new -- <name>
npm run supabase:push
```

### Database Schema (tables)

| Table | Purpose |
|-------|---------|
| `profiles` | User profile linked to `auth.users`; stores role, points, contact info |
| `restaurants` | Restaurant listings (owner, location, fees, approval status) |
| `restaurant_staff` | Staff/cashier assignments per restaurant |
| `categories` | Food categories (Traditional, Fast Food, etc.) |
| `food_items` | Menu items per restaurant |
| `carts` / `cart_items` | Per-user shopping cart |
| `addresses` | Delivery addresses |
| `orders` / `order_items` | Placed orders with status tracking |
| `payments` | Payment records (COD, card, JazzCash, EasyPaisa, Stripe) |
| `favorites` | Saved restaurants or dishes |
| `reviews` | Customer reviews with optional photos |
| `notifications` | In-app notification inbox |
| `pos_invoices` | Walk-in POS sales |
| `analytics` | Daily per-restaurant metrics |

### Enums

- **user_role:** `customer`, `restaurant_owner`, `restaurant_staff`, `cashier`, `admin`, `super_admin`
- **order_status:** `pending` → `confirmed` → `preparing` → `out_for_delivery` → `delivered` (or `cancelled` / `refunded`)
- **payment_method:** `cod`, `card`, `stripe`, `jazzcash`, `easypaisa`
- **payment_status:** `pending`, `paid`, `failed`, `refunded`

### Row Level Security (RLS)

RLS is enabled on all public tables. Key rules:

- **Customers** can only read/write their own carts, addresses, orders, and favorites.
- **Restaurant staff** (owner, staff, cashier) access data for restaurants they own or are assigned to via `staff_restaurant_ids()`.
- **Admins / super_admins** bypass restrictions via `is_admin()`.
- **Public read** is allowed for approved restaurants, active categories, and available menu items.

Helper functions (security definer):

- `is_admin()` — true if current user has `admin` or `super_admin` role
- `staff_restaurant_ids()` — restaurant IDs the current user can manage

### Storage Buckets

Created in `0001_initial_schema.sql`:

| Bucket | Public | Purpose |
|--------|--------|---------|
| `food-images` | Yes | Dish photos |
| `restaurant-images` | Yes | Restaurant logo/cover |
| `user-avatars` | Yes | Profile pictures |
| `review-photos` | No | Review attachments (owner/admin read) |

### Realtime

These tables broadcast changes via Supabase Realtime (used by web order dashboard):

- `orders`
- `notifications`
- `analytics`
- `pos_invoices`

### Auth profile trigger

When a user signs up (email or OAuth), migration `0004` runs `handle_new_user()` to insert a `profiles` row with role `customer`. The mobile app also upserts profile data on sign-up for redundancy.

### Edge Functions

| Function | Method | Purpose |
|----------|--------|---------|
| `dispatch-notification` | POST | Insert in-app notification (`user_id`, `title`, `body`, `type`, `data`) |
| `payment-hook` | POST | Upsert payment record from external payment provider webhook |
| `scheduled-analytics` | GET/POST | Aggregate today's orders per restaurant into `analytics` table |
| `email-workflows` | POST | Queue email workflow and log a notification (`email`, `workflow`, `payload`) |

All Edge Functions require `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` as Deno environment secrets (set in Supabase dashboard → Edge Functions → Secrets).

**Example — dispatch a notification:**

```bash
curl -X POST http://127.0.0.1:54321/functions/v1/dispatch-notification \
  -H "Authorization: Bearer <service-role-key>" \
  -H "Content-Type: application/json" \
  -d '{"user_id":"<uuid>","title":"Order update","body":"Your order is preparing"}'
```

### Local Supabase config

`supabase/config.toml` sets:

- `site_url = "http://localhost:3000"` (web app)
- `additional_redirect_urls = ["gbfoodhub://auth"]` (mobile OAuth deep link)

---

## Mobile App (Flutter)

### Tech stack

| Package | Purpose |
|---------|---------|
| `flutter_riverpod` / `riverpod_annotation` | State management |
| `go_router` | Declarative routing |
| `supabase_flutter` | Auth + database |
| `flutter_dotenv` | Environment config |
| `dio` | HTTP client (Edge Functions / future APIs) |
| `firebase_messaging` + `flutter_local_notifications` | Push notifications |
| `flutter_secure_storage` | Secure token storage |
| `cached_network_image`, `shimmer` | Image loading + skeleton UI |
| `freezed` / `json_serializable` | Code generation for models |

### Architecture (clean architecture per feature)

```
lib/features/<feature>/
├── data/           # Supabase repositories (API calls)
├── domain/         # Repository interfaces, entities
└── presentation/   # Pages, Riverpod providers
```

**Features:**

| Feature | Key files | Supabase tables |
|---------|-----------|-----------------|
| **auth** | `supabase_auth_repository.dart`, `auth_pages.dart` | `auth.users`, `profiles` |
| **home** | `catalog_repository.dart`, `home_page.dart` | `categories`, `restaurants`, `food_items` |
| **cart** | `cart_notifier.dart`, `cart_providers.dart` | In-memory + optional `carts` |
| **orders** | `supabase_order_repository.dart`, `order_pages.dart` | `orders`, `order_items`, `payments` |
| **profile** | `address_repository.dart`, `profile_pages.dart` | `profiles`, `addresses` |

### App routes

Defined in `mobile_app/lib/core/routing/app_router.dart`:

| Route | Screen |
|-------|--------|
| `/splash`, `/onboarding` | App intro |
| `/login`, `/register`, `/forgot-password`, `/otp` | Authentication |
| `/` | Home (featured restaurants, categories) |
| `/search`, `/restaurants` | Discovery |
| `/restaurant/:id`, `/food/:id` | Detail pages |
| `/cart`, `/checkout`, `/success` | Ordering flow |
| `/orders`, `/tracking/:id` | Order history & live tracking |
| `/favorites`, `/notifications` | Saved items & alerts |
| `/profile`, `/edit-profile`, `/change-password` | Account |
| `/addresses`, `/settings`, `/reviews`, `/write-review` | Profile extras |

### Bootstrap flow

1. `main.dart` loads `.env` via `flutter_dotenv`
2. `bootstrap.dart` calls `Supabase.initialize()` with URL + anon key
3. `ProviderScope` wraps the app; `GoRouter` handles navigation
4. Theme from `core/theme/app_theme.dart` (light + dark)

### Code generation

After changing Riverpod/Freezed/JSON models:

```bash
cd mobile_app
dart run build_runner build --delete-conflicting-outputs
```

### Running on different targets

```bash
# List devices
flutter devices

# Android emulator / physical device
flutter run -d <android-device-id>

# iOS simulator (macOS only)
flutter run -d <ios-device-id>

# Chrome (Flutter web)
flutter run -d chrome

# Release builds
flutter build apk --release
flutter build appbundle --release   # Play Store
flutter build ipa --release         # App Store (macOS + Xcode)
```

### Push notifications (production)

`NotificationService` uses Firebase Cloud Messaging + local notifications for foreground messages. For production:

1. Create a Firebase project
2. Add `google-services.json` to `mobile_app/android/app/`
3. Add iOS Firebase config and enable push capabilities in Xcode
4. Set `FCM_SERVER_KEY` or provider credentials for the `dispatch-notification` Edge Function

---

## Web App (Next.js)

### Tech stack

| Package | Purpose |
|---------|---------|
| Next.js 15 (App Router) | Framework |
| React 19 | UI |
| `@supabase/ssr` | Server + browser Supabase clients with cookie auth |
| Tailwind CSS | Styling |
| Recharts | Analytics charts |
| Lucide React | Icons |

### App structure

```
web/app/
├── page.tsx                    # Redirects to /dashboard
├── (auth)/login/               # Login page + form
├── dashboard/                  # Restaurant owner/staff area
│   ├── page.tsx                # Overview stats
│   ├── orders/                 # Live order management
│   ├── menu/                   # CRUD menu items
│   ├── categories/             # Category management
│   ├── restaurants/            # Restaurant profile
│   ├── analytics/              # Charts
│   ├── revenue/                # Revenue breakdown
│   └── settings/               # Account settings
├── admin/                      # Super admin panel
└── pos/                        # Point-of-sale terminal
```

### Key libraries

| Path | Purpose |
|------|---------|
| `lib/supabase.ts` | Browser Supabase client |
| `middleware.ts` | Auth guard for `/dashboard`, `/admin`, `/pos` |
| `lib/hooks/use-workspace.ts` | Loads current user profile + assigned restaurant |
| `lib/api/menu.ts` | Menu CRUD |
| `lib/api/orders.ts` | Order queries and status updates |
| `lib/api/restaurants.ts` | Restaurant management + admin approval |
| `lib/api/analytics.ts` | Analytics data |
| `lib/api/pos.ts` | POS invoice creation |
| `lib/realtime.ts` | Subscribe to order changes per restaurant |
| `lib/types.ts` | Shared TypeScript types matching DB schema |

### Authentication flow

1. User logs in at `/login` with email + password (`login-form.tsx`)
2. Supabase session stored in cookies via `@supabase/ssr`
3. `middleware.ts` checks session on protected routes (enforced in **production** only)
4. Admin routes (`/admin`) require `profiles.role` of `admin` or `super_admin`
5. `useWorkspace` resolves the restaurant context: owned → staff assignment → admin fallback

### Workspace resolution

`useWorkspace` determines which restaurant the dashboard operates on:

1. Restaurant where `owner_id = current user`
2. Else, restaurant from `restaurant_staff` assignment
3. Else (admin only), first approved restaurant as fallback

### Realtime orders

The orders dashboard uses `subscribeToRestaurantOrders()` to listen for `orders` table changes filtered by `restaurant_id`. The UI refreshes automatically when order status changes from the mobile app or POS.

### NPM scripts

```bash
npm run dev          # Start dev server (port 3000)
npm run build        # Production build
npm run start        # Run production server
npm run lint         # ESLint
npm run typecheck    # TypeScript check

# Supabase helpers (run from web/)
npm run supabase:start
npm run supabase:stop
npm run supabase:status
npm run supabase:reset
npm run supabase:push
npm run supabase:pull
npm run supabase:new
```

---

## Scripts

The `scripts/` folder contains operational notes — not executable scripts.

### `scripts/seed-notes.md`

Documents how demo seed data works:

- Migration `0002_seed_demo_data.sql` inserts a **Gilgit Branch** restaurant with traditional GB dishes (Chapshuro, Yak Skewers, Dowdo Soup, etc.), sample orders, and 7 days of analytics.
- Seed data depends on an existing `super_admin` profile. In production, create users through Supabase Auth first, then update seeded `owner_id` / `user_id` references to match real auth user UUIDs.
- Categories, food items, orders, and analytics are only inserted if they do not already exist (idempotent).

---

## Environment Variables

### Mobile (`mobile_app/.env`)

| Variable | Required | Description |
|----------|----------|-------------|
| `SUPABASE_URL` | Yes | Supabase project URL (local: `http://127.0.0.1:54321`) |
| `SUPABASE_ANON_KEY` | Yes | Public anon key (safe in client) |
| `API_BASE_URL` | Yes | Edge Functions base URL (`<SUPABASE_URL>/functions/v1`) |

### Web (`web/.env.local`)

| Variable | Required | Description |
|----------|----------|-------------|
| `NEXT_PUBLIC_SUPABASE_URL` | Yes | Supabase project URL (exposed to browser) |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Yes | Public anon key |
| `SUPABASE_SERVICE_ROLE_KEY` | Server only | Bypasses RLS — **never** prefix with `NEXT_PUBLIC_` |

### Edge Functions (Supabase dashboard secrets)

| Secret | Required | Description |
|--------|----------|-------------|
| `SUPABASE_URL` | Yes | Auto-injected in hosted Supabase |
| `SUPABASE_SERVICE_ROLE_KEY` | Yes | For server-side DB writes |
| `FCM_SERVER_KEY` | Production | Firebase push dispatch (optional locally) |

---

## Authentication & User Roles

### Sign-up flows

| Client | Method | Profile creation |
|--------|--------|------------------|
| Mobile | Email/password, Google OAuth | Auth trigger + app upsert to `profiles` |
| Web | Email/password | Auth trigger creates `profiles` with role `customer` |

### Roles and access

| Role | Mobile app | Web dashboard | Admin panel | POS |
|------|------------|---------------|-------------|-----|
| `customer` | Full ordering | No access* | No | No |
| `restaurant_owner` | Ordering | Full dashboard for owned restaurant | No | Yes |
| `restaurant_staff` | Ordering | Dashboard for assigned restaurant | No | Yes |
| `cashier` | Ordering | Limited dashboard | No | Yes |
| `admin` | Ordering | Dashboard (fallback restaurant) | Yes | Yes |
| `super_admin` | Ordering | Dashboard (fallback restaurant) | Yes | Yes |

\*Web middleware redirects unauthenticated users to `/login` in production. In local dev, protected routes may be accessible without login.

### Google OAuth setup

1. Open Supabase dashboard → **Authentication** → **Providers** → enable **Google**
2. Add OAuth redirect URLs:
   - `http://localhost:3000` (local web)
   - Your production web URL
   - `gbfoodhub://auth` (mobile deep link — configure in Android/iOS)
3. For mobile OAuth, set `redirectTo: 'gbfoodhub://auth'` in `signInWithGoogle()`

### Creating admin / restaurant owner users

**Local dev (Supabase Studio):**

1. Open `http://127.0.0.1:54323`
2. Create user in **Authentication** → **Users**
3. In **Table Editor** → `profiles`, set `role` to `super_admin` or `restaurant_owner`
4. For owners, insert a row in `restaurants` with `owner_id = user UUID` and `is_approved = true`

**Production:**

1. Sign up normally, then update `profiles.role` via SQL or Studio
2. Link restaurant: `insert into restaurants (owner_id, name, slug, ...) values (...)`

---

## How the Apps Work Together

### Customer orders food (mobile → dashboard)

```mermaid
sequenceDiagram
  participant C as Mobile App
  participant S as Supabase
  participant W as Web Dashboard

  C->>S: Sign in (Auth)
  C->>S: Browse restaurants / food_items (RLS: public approved)
  C->>S: Add to cart (local state)
  C->>S: Place order → insert orders + order_items
  S-->>W: Realtime broadcast on orders table
  W->>S: Staff updates order status
  S-->>C: Customer sees updated status in /tracking/:id
```

### Restaurant manages menu (web)

1. Owner logs in at `/login`
2. `useWorkspace` loads their restaurant
3. Menu page reads/writes `food_items` filtered by `restaurant_id`
4. RLS ensures staff can only edit their assigned restaurant's items

### POS walk-in sale (web)

1. Cashier opens `/pos`
2. Adds items to cart from `food_items`
3. `createPosInvoice()` inserts into `pos_invoices`
4. Invoice appears in analytics/revenue reports

### Admin approves new restaurant

1. Super admin opens `/admin`
2. `fetchPendingRestaurants()` loads restaurants where `is_approved = false`
3. Approve sets `is_approved = true` — restaurant becomes visible in mobile app

---

## Common Development Tasks

### Reset local database to clean state

```bash
supabase db reset
```

### Add a new menu category

1. Insert into `categories` via web **Categories** page or SQL
2. Mobile app reads active categories automatically via `CatalogRepository.fetchCategories()`

### Test order flow end-to-end

1. Create a customer account in the mobile app
2. Log into web dashboard as restaurant owner/staff
3. Place order on mobile → watch it appear on `/dashboard/orders`
4. Update status on web → verify tracking page on mobile

### Add a new Edge Function

```bash
supabase functions new my-function
# Edit supabase/functions/my-function/index.ts
supabase functions serve my-function   # local test
supabase functions deploy my-function  # remote
```

### Update TypeScript types after schema change

1. Apply migration
2. Update `web/lib/types.ts` to match new columns/enums
3. Update Flutter models in `mobile_app/lib/shared/models/`

### Lint and type-check web

```bash
cd web
npm run lint
npm run typecheck
```

### Analyze Flutter code

```bash
cd mobile_app
flutter analyze
```

---

## Design System

UI follows warm orange accents, soft white cards, GB-local food imagery, rounded mobile surfaces, and compact dashboard cards.

| App | Theme location |
|-----|----------------|
| Mobile | `mobile_app/lib/core/theme/app_theme.dart` |
| Web | `web/app/globals.css`, `web/tailwind.config.ts` |

Brand tokens in web CSS use names like `brand-burnt`, `brand-cocoa`, `brand-sand`.

---

## Deployment

See [docs/deployment.md](docs/deployment.md) for the production checklist. Summary:

### Supabase (production)

1. Create project at [supabase.com](https://supabase.com)
2. Link CLI: `supabase link --project-ref <ref>`
3. Push migrations: `supabase db push`
4. Verify storage buckets exist (created by migration, or create manually in dashboard)
5. Deploy all Edge Functions and set secrets
6. Configure Auth redirect URLs for production domains

### Mobile (production)

1. Set production `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `mobile_app/.env`
2. Configure Firebase for push notifications
3. Build release artifacts:

```bash
flutter build appbundle --release   # Google Play
flutter build ipa --release         # App Store
```

### Web (production)

Deploy to Vercel, Netlify, or any Node host:

```bash
cd web
npm ci
npm run build
npm start
```

Set environment variables in the hosting dashboard. Add your production URL to Supabase Auth redirect allowlist.

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `supabase start` fails | Ensure Docker Desktop is running |
| Mobile can't connect to Supabase | Check `SUPABASE_URL` in `.env`; use `http://127.0.0.1:54321` for local (not `localhost` on some Android emulators — use `10.0.2.2:54321` for Android emulator) |
| `429 Too Many Requests` on signup | Supabase rate-limits repeated sign-ups; wait 1 minute or use a new email |
| Web dashboard shows no restaurant | Ensure user has `restaurant_owner` role + `restaurants` row, or `restaurant_staff` assignment |
| Orders not updating live on web | Confirm Realtime is enabled; check `subscribeToRestaurantOrders` subscription |
| RLS permission denied | Verify user role and restaurant assignment; test query in Studio with user's JWT |
| `build_runner` conflicts | Run `dart run build_runner build --delete-conflicting-outputs` |
| Android emulator Supabase URL | Use `http://10.0.2.2:54321` instead of `127.0.0.1` |

### Useful commands

```bash
# Supabase logs
supabase functions logs dispatch-notification

# Flutter verbose run
flutter run -v

# Web production build test
cd web && npm run build && npm start
```



Updated README.md with full documentation for the whole monorepo. Here’s what it now covers:

What’s in the README
Architecture — Diagram and how mobile, web, and Supabase connect
Repository structure — Folder layout for all four areas
Prerequisites — Flutter, Node, Supabase CLI, Docker
Quick start — Step-by-step to run Supabase, mobile, and web together
Supabase — Migrations, schema tables, RLS, storage, realtime, Edge Functions, local config
Mobile app — Tech stack, clean architecture, routes, bootstrap, code generation, build targets, push notifications
Web app — Pages, auth middleware, workspace resolution, realtime orders, npm scripts
Scripts — What scripts/seed-notes.md documents about demo data
Environment variables — Mobile, web, and Edge Function secrets
Auth & roles — Who can access what; how to create admin/owner users
How apps work together — Order flow, menu management, POS, admin approval (with sequence diagram)
Common dev tasks — Reset DB, test orders, add functions, lint/analyze
Design system — Theme file locations
Deployment — Links to docs/deployment.md plus a summary
Troubleshooting — Common issues (Android emulator URL, RLS, rate limits, etc.)
If you want, I can also expand docs/deployment.md or add a shorter “5-minute start” section at the top of the README.



---

## License

Private project — GB FoodHub, Gilgit Baltistan.
