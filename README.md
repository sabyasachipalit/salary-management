# Salary Management Monorepo

Monorepo with a Rails 8 API backend and a Next.js frontend for HR managers handling employee records and salary analysis across a 10,000-person organization.

## Setup

```bash
bundle install
yarn install
bin/rails db:create db:migrate
bin/rails db:seed
```

## Run

Backend API on port 3001:

```bash
bin/rails server -p 3001
```

Frontend app on port 3000:

```bash
cp frontend/.env.example frontend/.env.local
# from the repo root
yarn web:dev

# or from ./frontend
yarn dev
```

Containerized full stack:

```bash
docker compose up --build
docker compose run --rm api bundle exec rails db:seed
```

## Reviewer Quick Start

Use this flow if you want to evaluate the project quickly from a fresh checkout:

```bash
bundle install
yarn install
docker compose up --build
docker compose run --rm api bundle exec rails db:seed
```

Then open `http://localhost:3000` and walk through:

1. Search the employee roster by name, email, or employee code.
2. Change country and inspect the salary insight cards.
3. Add a new employee.
4. Edit the same employee.
5. Delete the employee.

Validation commands:

```bash
# from the repo root
bundle exec rspec
yarn web:lint
yarn web:test

# or from ./frontend
yarn lint
yarn test
```

## Test

```bash
# from the repo root
bundle exec rspec
yarn web:lint
yarn web:test
yarn web:e2e

# or from ./frontend
yarn lint
yarn test
yarn e2e
```

Playwright one-time setup:

```bash
cd frontend
./node_modules/.bin/playwright install chromium
sudo apt-get install libasound2t64
```

## Monorepo layout

- `app`, `config`, `db`, `lib`, `spec`: Rails API backend
- `frontend`: Next.js frontend app
- `docs`: design and architecture notes

## API endpoints

### Employees

- `GET /api/v1/employees`
- `POST /api/v1/employees`
- `GET /api/v1/employees/:id`
- `PATCH /api/v1/employees/:id`
- `DELETE /api/v1/employees/:id`

Supported list filters:

- `query`
- `country_code`
- `job_title`
- `department`
- `employment_status`
- `page`
- `per_page`

### Insights

- `GET /api/v1/salary_insights?country_code=IN`
- `GET /api/v1/salary_insights?country_code=IN&job_title=Software%20Engineer`

The response includes:

- country salary minimum, maximum, average, median, and total payroll
- average salary for the selected job title in the selected country
- headcount by employment status
- department payroll breakdown
- top job titles by headcount

### Reference data

- `GET /api/v1/reference_data/countries`

## API documentation

- Swagger UI is available at `http://localhost:3001/api-docs`
- Generated OpenAPI spec lives at `swagger/v1/openapi.json`
- Regenerate the spec with `bundle exec rake rswag:specs:swaggerize`

## Seed data

- Generates 10,000 employees deterministically from [db/seeds/first_names.txt](db/seeds/first_names.txt) and [db/seeds/last_names.txt](db/seeds/last_names.txt)
- Uses batched `insert_all!` for speed
- Clears and rebuilds employee data on each seed run so engineers can rerun it safely
- Keeps common country, status, department, and recency access paths indexed so the roster and salary insights remain responsive on the seeded dataset

## Frontend

- Built with Next.js 14 and Mantine in [frontend](frontend)
- Uses `NEXT_PUBLIC_API_BASE_URL` to connect to the Rails API
- Supports employee create, list, update, delete, filtering, and salary insights from the same dashboard

## Notes

- Architecture and trade-off notes are documented in [docs/backend-notes.md](docs/backend-notes.md)
- Assessment handoff notes are documented in [docs/assessment-handoff.md](docs/assessment-handoff.md)
- Deployment and readiness notes are documented in [docs/deployment-readiness.md](docs/deployment-readiness.md)

## Assessment artifacts

- [docs/ai-usage-notes.md](docs/ai-usage-notes.md): how AI tools were used, validated, and corrected during implementation
- [docs/backend-notes.md](docs/backend-notes.md): product framing, architecture, and design decisions
- [docs/architecture-diagram.md](docs/architecture-diagram.md): system overview and component interaction diagram
- [docs/assessment-handoff.md](docs/assessment-handoff.md): requirement mapping, testing coverage, AI usage notes, and demo script
- [docs/deployment-readiness.md](docs/deployment-readiness.md): local production-style run path, deployment gaps, and readiness checklist
- [docs/final-submission-checklist.md](docs/final-submission-checklist.md): final send-off checklist for the assessment package
