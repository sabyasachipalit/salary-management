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
yarn web:dev
```

## Test

```bash
bundle exec rspec
yarn web:lint
yarn web:test
yarn web:e2e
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

## Seed data

- Generates 10,000 employees deterministically from [db/seeds/first_names.txt](db/seeds/first_names.txt) and [db/seeds/last_names.txt](db/seeds/last_names.txt)
- Uses batched `insert_all!` for speed
- Clears and rebuilds employee data on each seed run so engineers can rerun it safely

## Frontend

- Built with Next.js 14 and Mantine in [frontend](frontend)
- Uses `NEXT_PUBLIC_API_BASE_URL` to connect to the Rails API
- Supports employee create, list, update, delete, filtering, and salary insights from the same dashboard

## Notes

- Architecture and trade-off notes are documented in [docs/backend-notes.md](docs/backend-notes.md)
