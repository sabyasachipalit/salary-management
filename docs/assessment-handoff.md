# Assessment Handoff

## Goal recap

Build a minimal but usable salary management tool for an HR manager working with a 10,000-employee organization.

## Requirement mapping

### Managing employees

- Create employee from the dashboard modal
- View employees in a paginated roster with filters
- Update employee records from the same dashboard
- Delete employee records from the roster actions
- Employee data captured includes full name, email, employee code, job title, department, country, salary, employment status, and hire date

### Salary insights

- Minimum, maximum, average, and median salary by country
- Average salary for a selected job title within a country
- Additional HR-friendly metrics:
  - total payroll by country
  - headcount by employment status
  - department payroll breakdown
  - top job titles by headcount

### Seeding and scale

- Seed flow generates 10,000 deterministic employee rows
- Full names are built from [db/seeds/first_names.txt](db/seeds/first_names.txt) and [db/seeds/last_names.txt](db/seeds/last_names.txt)
- Seeding uses batched inserts for repeatable performance

## Testing coverage

### Backend

- Request specs for employees and salary insights
- Model coverage for employee validation and normalization
- Service coverage for salary insight aggregation
- Seed builder coverage for deterministic employee generation

Run with:

```bash
bundle exec rspec
```

### Frontend

- Unit tests for API query construction and request behavior
- Unit tests for formatter helpers
- Smoke E2E flow for the main HR journey in [frontend/tests/hr-smoke.spec.ts](frontend/tests/hr-smoke.spec.ts)

Run with:

```bash
yarn web:lint
yarn web:test
yarn web:e2e
```

## AI usage notes

- AI was used to accelerate endpoint scaffolding, test drafting, UI iteration, and seed-data generation patterns.
- Design and code decisions were still checked manually against runtime behavior, request logs, and test results.
- Several defects found during integration were corrected after validation, including asset loading, CORS handling, filter request stability, and event handling in the dashboard.

## Trade-offs

- The UI is intentionally a single dashboard rather than a deeper admin app to keep the HR workflow fast and focused.
- Salary insight aggregation is pushed into SQL to avoid loading large employee sets into Ruby.
- The frontend uses Next.js 14 because the environment available during implementation was Node 18.
- The assessment asked for deployment and a demo artifact; code and documentation are prepared for handoff, but a live hosted URL and recorded video still need to be produced outside this repository.

## Demo script

Use this sequence for a live walkthrough or recorded demo:

1. Open the dashboard and show country-level payroll insight cards.
2. Filter employees by country and search by employee name or code.
3. Add a new employee and show the record appearing in the roster.
4. Edit the same employee and explain the captured fields.
5. Delete the employee and confirm the roster updates.
6. Change country and optional job-title filter to show salary insight updates.
7. Mention the seeded 10,000-employee data set and deterministic seed pipeline.

## Remaining submission items

- Record and attach a short demo video.
- Deploy the stack to a reachable environment and add the live URL.
- Run the Playwright smoke test on a machine with the required browser OS dependencies installed.

## Reviewer-facing artifacts

- [docs/ai-usage-notes.md](docs/ai-usage-notes.md)
- [docs/backend-notes.md](docs/backend-notes.md)
- [docs/architecture-diagram.md](docs/architecture-diagram.md)
- [docs/deployment-readiness.md](docs/deployment-readiness.md)
- [docs/final-submission-checklist.md](docs/final-submission-checklist.md)
- [README.md](README.md)