# Salary Management Backend Notes

## Product framing

- Primary user: HR manager managing headcount and comparing compensation by country and role.
- Backend shape: JSON API optimized for a React or Next.js frontend.
- Scale target: 10,000 seeded employees with predictable query performance on PostgreSQL.

## API surface

- `GET /api/v1/reference_data/countries`: supported country and currency metadata for forms and filters.
- `GET /api/v1/employees`: paginated employee listing with filters for search, country, department, job title, and status.
- `POST /api/v1/employees`: create an employee.
- `GET /api/v1/employees/:id`: fetch an employee.
- `PATCH /api/v1/employees/:id`: update an employee.
- `DELETE /api/v1/employees/:id`: delete an employee.
- `GET /api/v1/salary_insights?country_code=US&job_title=HR%20Manager`: country-level salary summary with optional role-specific breakdown.

## Design choices

- `annual_salary` is stored as decimal to preserve currency precision without floating-point drift.
- `country_code` is normalized to a constrained supported set so filters and reporting stay consistent.
- Pagination is included on the employee listing because the target data set is too large for unbounded responses.
- Salary insights are computed in SQL so the UI receives ready-to-render metrics and the API avoids pulling large record sets into Ruby.
- Seeding uses `insert_all!` in batches of 1,000 for speed and deterministic testability.

## AI usage notes

- Used AI to accelerate endpoint scaffolding, test drafting, and seed-data generation patterns.
- Verified every slice with Rails tests before moving to the next milestone.
- Kept commits incremental so CRUD, reporting, and seeding are reviewable separately.