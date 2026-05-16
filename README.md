# Library Management System

The first part of this test was built in Rails 8 and resided in the root of the project.
The frontend code was splited to a frontend folder

The GenAI test lives in the generative_ai_test. 
I wrote a generative_ai_test/GenerativeAITest.md with all the requirements of the test, describing how i though the inputs and steps interacting with AI.

---

## User Story

> "A local library needs a simple system to manage books and borrowings digitally instead of using spreadsheets and manual controls.
>
> Librarians should be able to manage books, track borrowed items, and monitor overdue returns.
>
> Members should be able to search for books, borrow available copies, and view their borrowed books and due dates.
>
> The goal is to provide a simple, secure, and user-friendly library management system with separate access levels for librarians and members."

---

## Tech Stack

**Backend**

| Technology | Purpose |
|---|---|
| Ruby on Rails 8 (API mode) | REST API |
| PostgreSQL | Database |
| JWT | Authentication |
| Pundit | Authorization |
| RSpec + FactoryBot | Testing |
| acts_as_paranoid | Soft delete |

**Frontend**

| Technology | Purpose |
|---|---|
| React + Vite | UI framework |
| TailwindCSS | Styling |
| React Router | Navigation |
| Fetch API | HTTP requests |

---

## Architecture Decisions

**Rails API** I've start a full Rails app, should have done with the --api flag to not generate view files as long I'll have a separated front.for lack of time I didn't regenerated it.

**React with Vite** React is a very popular library, I do prefer Vue, but choose this one for popularity so it's easier to maintain and find people to work with.

**Simple architecture over patterns** — Avoided complex Class structure that just split phissically files whithout any logical meaning.

The project has separation of concerns very clear. Classes know only the thing they were created for. It creates isolation and make testing easier.

**Query objects** (`BookSearchQuery`, `LibrarianDashboardQuery`, `MemberDashboardQuery`) isolate complex query logic from controllers without adding unnecessary layers.

**Pundit policies** make authorization rules explicit, co-located with the resource they protect, and trivially testable in isolation.

**Plain serializers** (POROs) are used instead of a DSL gem, keeping JSON shaping explicit and readable without extra dependencies.

---

## Features

**Authentication**
- User registration with role selection (librarian or member)
- JWT-based login and logout
- Protected routes on both frontend and backend

**Authorization**
- Librarians can create, update, and delete books
- Librarians can mark borrowed books as returned
- Members can view books and borrow available copies
- Members can only see their own borrowings

**Books**
- Full CRUD for librarians
- Search by title, author, or genre
- Availability tracking based on active borrowings
- Soft delete via `acts_as_paranoid`

**Borrowings**
- Members borrow books with automatic 14-day due date
- Duplicate borrow prevention per member per book
- Copy availability enforced before borrowing
- Librarians mark books as returned

**Dashboards**
- Librarian: total books, copies, active borrowings, books due today, overdue members
- Member: active borrowings, due dates, overdue status

**Other**
- RESTful API with proper HTTP status codes
- Responsive layout across screen sizes
- RSpec test suite covering models, requests, services, and policies

---

## API Overview

**Authentication** — `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `DELETE /api/v1/auth/logout`

**Books** — `GET /api/v1/books`, `GET /api/v1/books/:id`, `POST /api/v1/books`, `PATCH /api/v1/books/:id`, `DELETE /api/v1/books/:id`

Search is performed via query parameters: `GET /api/v1/books?search_by=title&query=gatsby`

**Borrowings** — `GET /api/v1/borrowings`, `GET /api/v1/borrowings/:id`, `POST /api/v1/borrowings`, `PATCH /api/v1/borrowings/:id/return`

**Dashboard** — `GET /api/v1/dashboard` (response shape varies by role)

All authenticated endpoints require the header: `Authorization: Bearer <token>`

---

## Setup Instructions

### Prerequisites

- Ruby 3.4.5
- PostgreSQL
- Node.js 22+
- Docker and Docker Compose (optional)

---

### Option A — Docker (recommended)

```bash
git clone <repository-url>
cd ballastlane_test

# Create .env from example and set your host UID/GID
cp .env.example .env
printf "UID=$(id -u)\nGID=$(id -g)\n" >> .env
# This UID GID step is optional, is just a convenience to give correct permissions when some generate command is used inside container and inherist container's user permissions.

# Build and start all services
docker compose up --build

# In a separate terminal, seed the database
docker compose exec backend bundle exec rails db:seed
```

Services will be available at:
- Frontend: http://localhost:5173
- Backend API: http://localhost:3000

---

### Option B — Local

**Backend**

```bash
git clone <repository-url>
cd ballastlane_test

bundle install

cp .env.example .env
# Edit .env with your database credentials and generate a secret key:
# rails secret

rails db:create
rails db:migrate
rails db:seed

rails server -p 3000
```

**Frontend**

```bash
cd frontend
npm install
npm run dev
```

The frontend runs on http://localhost:5173 and proxies `/api` requests to the backend at http://localhost:3000.

---

## Environment Variables

Copy `.env.example` to `.env` and fill in the values:

```env
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=postgres
DB_PASSWORD=your_password
FRONTEND_URL=http://localhost:5173
SECRET_KEY_BASE=     # generate with: rails secret

# Docker only
UID=1000             # run: id -u
GID=1000             # run: id -g
```

---

## Demo Credentials

After running `rails db:seed`:

| Role | Email | Password |
|---|---|---|
| Librarian | librarian@library.com | password123 |
| Member | alice@library.com | password123 |
| Member | bob@library.com | password123 |

---

## Running Tests

**Backend**

```bash
# Run the full suite
bundle exec rspec

#If running in the container
docker exec ballastlane_test-backend-1 bundle exec rspec

# Run by layer
bundle exec rspec spec/models
bundle exec rspec spec/requests
bundle exec rspec spec/services
bundle exec rspec spec/policies
```

**Frontend**

No automated frontend tests are included in this assessment. The UI was manually tested across the primary flows: authentication, book management, borrowing, returning, and both dashboards.

---

## Final Notes

This project was built with a focus on clean architecture, maintainable code, and readable user experience. The codebase is intentionally straightforward: it solves the stated problem without introducing accidental complexity.

The layered structure (controllers, policies, services, queries, serializers) makes each concern easy to locate, test, and change independently. The frontend mirrors this philosophy — small components, explicit data flow, no hidden magic.
