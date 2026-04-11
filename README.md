# Salary Management Backend

Rails 8 API for employee management and salary insights, designed for an HR manager workflow and sized for a seeded organization of 10,000 employees.

## Setup

```bash
bundle install
bin/rails db:create db:migrate
bin/rails db:seed
bin/rails server
```

## Test

```bash
bin/rails test
```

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

## Notes

- Architecture and trade-off notes are documented in [docs/backend-notes.md](docs/backend-notes.md)
