# TaskVault Docker Challenge

TaskVault is a small Express API that stores tasks in PostgreSQL through Prisma. The application code works. The Docker setup does not.

A rushed `Dockerfile` and an incomplete `.dockerignore` are already committed. Your job is to repair them so the image is small, safe, and starts without a Prisma error.

## What the app does

- `GET /health` returns a status object.
- `GET /api/tasks` lists tasks from the database.
- `POST /api/tasks` creates a task from `{ "title": "..." }`.

The file field, routes, and responses are already correct. Do not change the application contract. Focus on the container.

## Setup

```bash
cp .env.example .env
npm install
npx prisma generate
npm run dev
```

Set a real `DATABASE_URL` in `.env`, then create the Task table before testing:

```bash
npx prisma db push
```

Use a PostgreSQL database that you own and can safely modify.

## Reproduce the failure first

Build and run the current image before fixing anything:

```bash
docker build -t taskvault-api .
docker run --env-file .env -p 3000:3000 taskvault-api
```

Then open `http://localhost:3000/api/tasks`. Observe the failed response and read the container log. Understanding why it fails is part of the assignment.

## Known problems to investigate

The starter Docker setup has several connected defects:

1. The base uses floating `node:latest`, so its Node version can change unexpectedly.
2. All files are copied before install, so `npm ci` cannot stay cached.
3. `npm install --ignore-scripts` is used instead of `npm ci`.
4. The Prisma client is never generated inside the container, so the first database call fails when host-generated files do not match Linux.
5. `CMD` is in shell form, so shutdown signals may not reach Node.
6. `.dockerignore` does not exclude `node_modules` or `.env`, so the image is large and unsafe.

Not every fix is in the Dockerfile. Trace the build from base image to startup command, and check the `.dockerignore` too.

## Required result

Produce a Dockerfile that:

- starts from a small, versioned base image such as `node:20-alpine`;
- copies `package*.json` and runs `npm ci` before the source;
- copies the `prisma` folder and runs `npx prisma generate` after `npm ci`;
- copies the rest of the source with `COPY . .`;
- documents the port with `EXPOSE`;
- starts the app with a `CMD` in exec form.

And a `.dockerignore` that excludes at least `node_modules`, `.env`, `.git`, and `dist`.

## Small hints

<details>
<summary>Why does the first query fail?</summary>

Prisma generates a client with a platform-specific binary. If `npx prisma generate` never runs inside the container, the client is missing or wrong for Linux, and the first database call fails. Run generate after `npm ci`, and make sure `schema.prisma` is copied before it.
</details>

<details>
<summary>Why is the image so large?</summary>

Without a proper `.dockerignore`, Docker copies your host `node_modules` and everything else into the image. Exclude `node_modules`, `.env`, `.git`, and `dist`, then rebuild and compare with `docker images`.
</details>

<details>
<summary>Why keep the source copy last?</summary>

Installing dependencies and generating the client before `COPY . .` lets Docker reuse those layers when you change only a `.js` file. Copying everything first ties the slow steps to every source edit.
</details>

## Test matrix

| Case | Expected |
|---|---|
| `docker build` | Succeeds with a small, versioned base image |
| `docker run --env-file .env -p 3000:3000` | Container starts |
| `GET /api/tasks` | Returns tasks, not a Prisma error |
| `POST /api/tasks` with a title | Creates a task |
| `docker images` | Final image is far smaller than the starter image |
| Inspect image contents | No `.env` and no host `node_modules` inside |

## Security

- Never commit `.env`.
- Never bake `DATABASE_URL` into the image. Supply it at run time with `--env-file`.
- If a secret reaches an image or Git, rotate it immediately.

## Submission

Open a Pull Request and include the `docker images` output showing your final image name and size.
