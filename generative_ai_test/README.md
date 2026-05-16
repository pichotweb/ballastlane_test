# Task Management API

A simple RESTful API for managing tasks, built with Node.js, Express, and TypeScript.

## Project Structure

```
src/
  controllers/
    tasks.controller.ts   # Request handlers for all task endpoints
  routes/
    tasks.routes.ts       # Route definitions
  middleware/
    auth.middleware.ts    # User identity extraction (simulated auth)
    error.middleware.ts   # Global error handler
  models/
    task.model.ts         # Task interface, types, and in-memory store
  app.ts                  # Express app setup
  server.ts               # HTTP server entry point
```

## Prerequisites

- Node.js 18+
- npm

## Setup (Local)

```bash
#Env setup
cp .env.example .env

# Install dependencies
npm install

# Start development server (with auto-reload)
npm run dev

# Build for production
npm run build
npm start
```

The server starts on `http://localhost:3002` by default. Set a `PORT` environment variable to override.

## Setup (Docker)

```bash
docker compose up
```

The API will be available at `http://localhost:3002`.

## Authentication

All `/tasks` endpoints require an `x-user-id` header to identify the requesting user. This simulates an existing auth layer — only tasks belonging to that user are accessible.

```
x-user-id: user-123
```

---

## Endpoints

| Method | Path         | Description          |
|--------|--------------|----------------------|
| GET    | /health      | Health check         |
| POST   | /tasks       | Create a task        |
| GET    | /tasks       | List user's tasks    |
| GET    | /tasks/:id   | Get a task by ID     |
| PUT    | /tasks/:id   | Update a task        |
| DELETE | /tasks/:id   | Delete a task        |

### Task fields

| Field       | Type                                     | Required |
|-------------|------------------------------------------|----------|
| title       | string                                   | yes      |
| description | string                                   | no       |
| status      | `pending` \| `in_progress` \| `completed` | no (default: `pending`) |
| due_date    | string (ISO 8601)                        | no       |

---

## Example Requests

### Health check

```bash
curl http://localhost:3002/health
```

```json
{ "status": "ok" }
```

---

### Create a task

```bash
curl -X POST http://localhost:3002/tasks \
  -H "Content-Type: application/json" \
  -H "x-user-id: user-123" \
  -d '{
    "title": "Write unit tests",
    "description": "Cover the task controller",
    "status": "pending",
    "due_date": "2026-05-30T00:00:00.000Z"
  }'
```

```json
{
  "id": "a3f1c2d4-...",
  "title": "Write unit tests",
  "description": "Cover the task controller",
  "status": "pending",
  "due_date": "2026-05-30T00:00:00.000Z",
  "user_id": "user-123",
  "created_at": "2026-05-16T10:00:00.000Z",
  "updated_at": "2026-05-16T10:00:00.000Z"
}
```

---

### List tasks

```bash
curl http://localhost:3002/tasks \
  -H "x-user-id: user-123"
```

---

### Get a task by ID

```bash
curl http://localhost:3002/tasks/a3f1c2d4-... \
  -H "x-user-id: user-123"
```

---

### Update a task

```bash
curl -X PUT http://localhost:3002/tasks/a3f1c2d4-... \
  -H "Content-Type: application/json" \
  -H "x-user-id: user-123" \
  -d '{ "status": "in_progress" }'
```

---

### Delete a task

```bash
curl -X DELETE http://localhost:3002/tasks/a3f1c2d4-... \
  -H "x-user-id: user-123"
```

Returns `204 No Content` on success.

---

## HTTP Status Codes

| Code | Meaning                        |
|------|--------------------------------|
| 200  | OK                             |
| 201  | Created                        |
| 204  | No Content (delete success)    |
| 400  | Bad Request (validation error) |
| 401  | Unauthorized (missing user ID) |
| 404  | Task not found                 |
| 500  | Internal server error          |
