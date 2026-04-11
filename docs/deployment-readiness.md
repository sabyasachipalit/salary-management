# Deployment And Readiness Notes

## Current state

- Rails API is runnable locally and has a production-oriented [Dockerfile](Dockerfile).
- The frontend runs separately as a Next.js app from [frontend](frontend).
- Local development expects Rails on port `3001` and Next.js on port `3000`.

## Local run checklist

```bash
bundle install
yarn install
bin/rails db:create db:migrate db:seed
bin/rails server -p 3001
yarn web:dev
```

## Containerized demo stack

The repository now includes a root [docker-compose.yml](docker-compose.yml) that boots:

- PostgreSQL
- Rails API on port `3001`
- Next.js frontend on port `3000`

Run with:

```bash
docker compose up --build
docker compose run --rm api bundle exec rails db:seed
```

This gives reviewers a reproducible full-stack environment even before a hosted deployment is configured.

## Environment variables

### Frontend

- `NEXT_PUBLIC_API_BASE_URL`: defaults to `http://localhost:3001`

### Backend

- Standard Rails environment configuration
- `RAILS_MASTER_KEY` required for production-style container runs

## Production deployment gap

The repository now has a reproducible full-stack container path, but it still does not contain a completed hosted deployment for the Rails API plus Next.js frontend as a publicly reachable product.

Specifically still needed:

- a hosting target for the frontend
- a production deployment path for the backend database and API
- production environment variable wiring for both apps
- one documented live URL for reviewers

## Practical deployment options

### Option 1: split deployment

- Deploy Rails API to Render, Fly.io, Railway, or a VM/container host
- Deploy Next.js frontend to Vercel
- Set `NEXT_PUBLIC_API_BASE_URL` to the deployed Rails API URL

### Option 2: single-host containerized deployment

- Package Rails and frontend behind a reverse proxy on one host
- Add database provisioning and secret management
- Update [config/deploy.yml](config/deploy.yml) from placeholder values to real infrastructure settings

## E2E readiness note

The Playwright smoke flow is implemented, but execution depends on browser runtime libraries being available on the host. On the current WSL machine, the missing package observed earlier was `libasound2t64`.

Install path used during setup:

```bash
cd frontend
./node_modules/.bin/playwright install chromium
sudo apt-get install libasound2t64
```

## Submission checklist

- Backend tests passing
- Frontend lint and unit tests passing
- Smoke E2E test runnable on a host with Playwright dependencies
- Seed flow verified on 10,000 employees
- Deployment target selected and documented
- Demo video recorded
- Live URL added to [README.md](README.md)