# It's in Hà Nội

> City guide app cho Hà Nội — khám phá sự kiện, khuyến mãi, địa điểm hay nhất thủ đô.

![Flutter](https://img.shields.io/badge/Mobile-Flutter_3.41-02569B?logo=flutter)
![NestJS](https://img.shields.io/badge/API-NestJS_11-E0234E?logo=nestjs)
![Next.js](https://img.shields.io/badge/Admin-Next.js_16-000?logo=next.js)
![PostgreSQL](https://img.shields.io/badge/DB-PostgreSQL_16-4169E1?logo=postgresql)
![Redis](https://img.shields.io/badge/Cache-Redis_7-DC382D?logo=redis)

---

## Architecture

```
┌──────────────────────────────────────────────────────┐
│              Flutter Mobile App                      │
│   General  │  Events  │  Offers  │  Directory  │ More│
└──────────────────────┬───────────────────────────────┘
                       │ REST API (JWT)
┌──────────────────────▼───────────────────────────────┐
│              NestJS API Server (:3001)                │
│   /auth   /events   /offers   /directory   /admin    │
└───────┬────────┬─────────────────────────────────────┘
        │        │
  ┌─────▼──┐  ┌──▼───┐     ┌──────────────────────────┐
  │Postgres│  │Redis │     │    AI Data Collector      │
  │  :5432 │  │:6379 │     │  Python + LLM + Cron      │
  └────────┘  └──────┘     └────────────┬──────────────┘
                                        │ auto-submit
  ┌─────────────────────────────────────▼──────────────┐
  │          Next.js Admin Panel (:3000)               │
  │   Dashboard  │  Approve/Reject  │  User mgmt      │
  └────────────────────────────────────────────────────┘
```

## Tech Stack

| Layer | Technology | Port |
|---|---|---|
| **Mobile** | Flutter 3.41 / Dart 3.11 | — |
| **Backend API** | NestJS 11, Prisma ORM, Swagger | 3001 |
| **Admin Panel** | Next.js 16, Tailwind CSS 3.4, lucide-react | 3000 |
| **Database** | PostgreSQL 16 (Alpine) | 5432 |
| **Cache** | Redis 7 (Alpine, AOF) | 6379 |
| **AI Collector** | Python 3.12+, OpenAI GPT-4o-mini | — |
| **Auth** | JWT access + refresh tokens, RBAC | — |
| **Infra** | Docker Compose | — |

## Project Structure

```
HaNoiApp/
├── backend/                    # NestJS API
│   ├── prisma/
│   │   ├── schema.prisma       # User, Event, Offer, DirectoryItem, Category, Saved
│   │   └── seed.ts             # 5 categories + 22 seed records
│   └── src/
│       ├── auth/               # Register, login, JWT, refresh, RBAC guard
│       ├── events/             # CRUD + status approve/reject + filtering
│       ├── offers/             # CRUD + auto-exclude expired
│       ├── directory/          # CRUD + search + rating
│       ├── saved/              # Bookmark events/offers/places
│       ├── admin/              # Stats dashboard, user management
│       └── common/             # Decorators, guards, pipes
│
├── mobile/                     # Flutter app
│   └── lib/
│       ├── core/               # Theme (#C0392B), GoRouter, ApiClient (Dio)
│       ├── features/
│       │   ├── general/        # Weather, quick links, transport info
│       │   ├── events/         # Calendar view, category filter, detail
│       │   ├── offers/         # Discount badges, promo codes, expiry
│       │   ├── directory/      # Search, map, rating, call/directions
│       │   ├── auth/           # Login, register, JWT interceptor
│       │   └── profile/        # Settings, saved items, guest mode
│       └── shared/widgets/     # MainScaffold, BottomNav
│
├── admin/                      # Next.js Admin Panel
│   └── app/
│       ├── login/              # Split-screen login (rose gradient)
│       ├── dashboard/          # Stats cards, content overview
│       ├── events/             # Approve/reject/delete events
│       ├── offers/             # Approve/reject/delete offers
│       ├── directory/          # Approve/reject/delete places
│       ├── users/              # Role management, user list
│       └── admin-layout.tsx    # Sidebar + responsive header
│
├── ai-collector/               # Python AI scraper
│   ├── scrapers/               # Web scrapers (BeautifulSoup/Playwright)
│   ├── processors/             # LLM classification & translation
│   ├── scheduler/              # Cron scheduling
│   └── main.py                 # Entry point (--once | continuous)
│
└── README.md                   # Project documentation
```

---

## Quick Start

### Prerequisites

| Tool | Version | Required |
|---|---|---|
| Docker Desktop | latest | Yes |
| Node.js | >= 20 | Yes |
| Flutter SDK | >= 3.0 | For mobile |
| Python | >= 3.12 | For AI collector |

### 1. Clone & configure environment

```bash
git clone <repo-url> HaNoiApp && cd HaNoiApp

# Copy env files
cp .env.example .env
cp backend/.env.example backend/.env
cp admin/.env.example admin/.env
cp ai-collector/.env.example ai-collector/.env

# Edit .env files with your own secrets (JWT_SECRET, passwords, API keys)
```

### 2. Start infrastructure

```bash
docker compose up postgres redis -d
```

### 3. Start backend (NestJS)

```bash
cd backend
npm install
npx prisma migrate dev --name init   # create tables
npx prisma db seed                    # seed sample data
npm run start:dev                     # http://localhost:3001
```

API docs: http://localhost:3001/api/docs

### 4. Create admin account

```bash
# Register via API, then promote to ADMIN
curl -X POST http://localhost:3001/api/v1/auth/register \
  -H 'Content-Type: application/json' \
  -d '{"email":"admin@hanoi.app","password":"Admin@123","name":"Admin"}'

# Set role to ADMIN in database
docker exec -i hanoi_postgres psql -U hanoi_user -d hanoi_db \
  -c "UPDATE users SET role='ADMIN' WHERE email='admin@hanoi.app';"
```

### 5. Start admin panel (Next.js)

```bash
cd admin
npm install
npm run dev          # http://localhost:3000
```

Login with `admin@hanoi.app` / `Admin@123`

### 6. Start mobile app (Flutter)

```bash
cd mobile
flutter pub get
flutter run           # select iOS Simulator or Android emulator
```

> **iOS Simulator note**: `.env` uses `127.0.0.1` instead of `10.0.2.2` (Android).

### 7. Start AI Collector (optional)

```bash
cd ai-collector
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python main.py --once    # test single run
python main.py           # continuous with scheduler
```

---

## API Endpoints

### Auth

| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/v1/auth/register` | Register new user |
| `POST` | `/api/v1/auth/login` | Login, returns JWT tokens |
| `POST` | `/api/v1/auth/refresh` | Refresh access token |
| `GET` | `/api/v1/auth/me` | Current user profile + saved counts |

### Content (public)

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/v1/events` | List events (filter: category, status, search, pagination) |
| `GET` | `/api/v1/events/:id` | Event detail |
| `GET` | `/api/v1/offers` | List offers (auto-excludes expired) |
| `GET` | `/api/v1/offers/:id` | Offer detail |
| `GET` | `/api/v1/directory` | List places (filter: category, search, rating) |
| `GET` | `/api/v1/directory/:id` | Place detail |

### Saved items (authenticated)

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/v1/saved` | List saved items (by type) |
| `POST` | `/api/v1/saved` | Save an item |
| `DELETE` | `/api/v1/saved/:id` | Remove saved item |

### Admin (ADMIN role required)

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/v1/admin/stats` | Dashboard statistics |
| `GET` | `/api/v1/admin/users` | List users (search, role filter, pagination) |
| `PATCH` | `/api/v1/admin/users/:id/role` | Change user role |
| `DELETE` | `/api/v1/admin/users/:id` | Delete user |
| `PATCH` | `/api/v1/events/:id/status` | Approve/reject event |
| `PATCH` | `/api/v1/offers/:id/status` | Approve/reject offer |
| `PATCH` | `/api/v1/directory/:id/status` | Approve/reject place |

---

## Database Schema

```
users            ── auth, profile, role (USER/ADMIN)
  └── saved_items ── bookmarked events/offers/places

categories       ── tree structure (parent/child)

events           ── title, date, location, category, source, status, images
offers           ── title, discount, merchant, valid_from/to, promo_code, status
directory_items  ── name, category, address, lat/lng, hours, rating, phone, website
```

Content statuses: `PENDING` → `PUBLISHED` | `REJECTED`

---

## Environment Variables

### Root `.env`

```env
POSTGRES_DB=hanoi_db
POSTGRES_USER=hanoi_user
POSTGRES_PASSWORD=<strong-password>
REDIS_URL=redis://localhost:6379
JWT_SECRET=<random-64-chars>
JWT_REFRESH_SECRET=<random-64-chars>
OPENAI_API_KEY=sk-...
```

### `backend/.env`

```env
DATABASE_URL="postgresql://hanoi_user:<password>@localhost:5432/hanoi_db"
REDIS_URL="redis://localhost:6379"
JWT_SECRET="<same-as-root>"
JWT_EXPIRES_IN="1d"
JWT_REFRESH_SECRET="<same-as-root>"
JWT_REFRESH_EXPIRES_IN="7d"
PORT=3001
```

### `admin/.env`

```env
NEXT_PUBLIC_API_URL=http://localhost:3001/api/v1
```

### `ai-collector/.env`

```env
DATABASE_URL=postgresql://hanoi_user:<password>@localhost:5432/hanoi_db
OPENAI_API_KEY=sk-...
OPENAI_MODEL=gpt-4o-mini
BACKEND_URL=http://localhost:3001/api/v1
SCRAPE_INTERVAL_HOURS=24
```

---

## Sprint Progress

| Sprint | Scope | Status |
|---|---|---|
| 1 | Docker, NestJS, PostgreSQL schema, Auth API | Done |
| 2 | Flutter setup, navigation, Auth screens | Done |
| 3 | Events API + Events tab (calendar view) | Done |
| 4 | Offers API + Offers tab | Done |
| 5 | Directory API + Directory tab | Done |
| 6 | General tab (weather, transport, highlights) | Done |
| 7 | Settings, Saved items, Guest mode | Done |
| 8 | Admin Panel (dashboard, content mgmt, users) | Done |
| 9 | AI Collector (scrapers + OpenAI + scheduler) | Done |
| 10 | Testing, UI polish, dark mode, cached images | Done |

### Sprint highlights

**Mobile app** — 5-tab layout: General (weather + highlights), Events (calendar + filter), Offers (promo codes + expiry), Directory (search + call/directions), Settings (saved items, profile, dark mode). Full JWT auth with guest mode support.

**Admin panel** — Modern UI with Tailwind CSS + lucide-react icons. Slate/rose color scheme. Responsive sidebar layout. Dashboard with stats cards, content management with approve/reject workflows, user role management. Auto token refresh on 401.

**Backend** — RESTful API with Swagger docs. Prisma ORM with PostgreSQL. JWT auth with refresh tokens and RBAC guards. Seed data with real Hà Nội locations (Văn Miếu, Hồ Hoàn Kiếm, Phở Thìn, Cà phê Giảng, etc.). Status filtering (ALL/PENDING/PUBLISHED/REJECTED) + search across all content types.

**Sprint 10** — Shimmer loading skeletons (shimmer package), error views with retry, `CachedNetworkImage` for all images, full dark mode theme with `ThemeNotifier`, native splash screen + launcher icons, 47 Flutter widget/model tests, 17 NestJS unit tests (AuthService + EventsService).

---

## Development

```bash
# Backend — hot reload
cd backend && npm run start:dev

# Admin — hot reload
cd admin && npm run dev

# Mobile — hot reload
cd mobile && flutter run

# Database — reset & re-seed
cd backend && npx prisma migrate reset
```

### Useful commands

```bash
# Prisma Studio (visual DB browser)
cd backend && npx prisma studio

# Generate Prisma client after schema changes
npx prisma generate

# Run specific seed
npx prisma db seed
```

---

## License

Private project — not for redistribution.
