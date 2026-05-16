# Generative AI Tools

To start this task, I first asked GPT-5.5 about the task itself and to optimize a prompt that could later be used in Claude to generate the code.

---

## My Input — GPT-5.5

> Act as a Senior Software Architect.
> I need an optimized prompt to input into Claude to generate a RESTful API for a simple task management system.
> It can be made in JS or TS for better code organization.
>
> The following features should be implemented:
>
> * CRUD for tasks
>
> The `Task` entity must contain:
>
> * `title`
> * `description`
> * `status`
> * `due_date`
>
> Tasks are associated with a user.
> You can assume that a basic `User` model already exists.
>
> Avoid overengineering or over-architecting.

---

## GPT-5.5 Output

> Act as a Senior Backend Engineer.
>
> Generate a simple RESTful API for a Task Management System using:
>
> * Node.js
> * Express
> * TypeScript
>
> Keep the project simple and easy to understand.
> Avoid overengineering and unnecessary abstractions.
>
> ---
>
> ## Requirements
>
> Implement CRUD for Tasks.
>
> Task fields:
>
> * title
> * description
> * status
> * due_date
>
> Tasks belong to a User.
> Assume the User model and authentication already exist.
>
> ---
>
> ## Endpoints
>
> * `POST /tasks`
> * `GET /tasks`
> * `GET /tasks/:id`
> * `PUT /tasks/:id`
> * `DELETE /tasks/:id`
>
> ---
>
> ## Rules
>
> * `title` is required
> * status values:
>
>   * `pending`
>   * `in_progress`
>   * `completed`
> * validate request body
> * return proper HTTP status codes
> * use JSON responses
> * add basic error handling
>
> ---
>
> ## Structure
>
> Use a simple structure like:
>
> ```txt
> src/
>   controllers/
>   routes/
>   middleware/
>   models/
>   app.ts
>   server.ts
> ```
>
> Use in-memory storage or a simple array instead of a database.
>
> ---
>
> ## Expectations
>
> * Clean and readable code
> * Descriptive variable names
> * No unnecessary classes or patterns
> * No repository pattern
> * No DDD
> * No microservices
> * No Docker
> * No frontend
>
> Generate:
>
> * full project structure
> * complete code
> * `package.json`
> * `README` with setup instructions
> * example requests
> * generate the project in a folder named `generative_ai_test`
> * all code should reside there
> * provide a simple `docker-compose` setup so the project can be easily set up

---

GPT gave me structured details about the implementation.
I only needed to reinforce some constraints about the test format and request a `docker-compose` setup to simplify execution.

In the next step, I simply input this prompt into Sonnet.

---

# Input — Sonnet 4.6

## Output from Sonnet

Sonnet created the folder structure and started placing all the generated code inside it.

It also created a simple `docker-compose` setup and a clean Docker image using Alpine Linux.

I liked this approach because it keeps my host machine clean by avoiding the installation of multiple local dependencies.
Additionally, it already prepares part of the deployment and production environment setup.

---

## Generated Project Structure

```txt
generative_ai_test/
├── src/
│   ├── models/
│   │   └── task.model.ts
│   ├── middleware/
│   │   ├── auth.middleware.ts
│   │   └── error.middleware.ts
│   ├── controllers/
│   │   └── tasks.controller.ts
│   ├── routes/
│   │   └── tasks.routes.ts
│   ├── app.ts
│   └── server.ts
├── package.json
├── tsconfig.json
├── Dockerfile
├── docker-compose.yml
├── .env.example
├── .gitignore
└── README.md
```

---

## First Issue Faced

The first issue I faced was a port conflict.

The Node.js application was using port `3000`, which was already being used by my Rails environment.
Even after changing the local environment variable, the container was still not reflecting the new value correctly after rebuilding.

To fix this behavior, I manually changed the port forwarding configuration and instructed Docker Compose to read values from an `.env` file instead of setting the environment directly.

---

## Original Configuration

```yml
ports:
  - "3000:3000"

environment:
  - PORT=3000
```

---

## Updated Configuration

```yml
ports:
  - "${PORT:-3002}:${PORT:-3002}"

env_file:
  - .env
```

---

I also documented this behavior in the project's `README` to instruct users that the `.env` file is important for the system to run correctly.

After this adjustment, the project ran successfully.
