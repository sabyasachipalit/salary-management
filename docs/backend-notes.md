# Salary Management Architecture Notes

## Product framing

- Primary user: HR manager managing headcount and comparing compensation by country and role.
- Backend shape: JSON API optimized for a React or Next.js frontend.
- Frontend shape: single Next.js dashboard for employee operations and compensation review.
- Scale target: 10,000 seeded employees with predictable query performance on PostgreSQL.

## Monorepo shape

- Rails API remains at the repository root to preserve the existing app structure.
- Next.js frontend lives under `frontend` and is managed through a root Yarn workspace.
- The frontend talks to Rails over HTTP using `NEXT_PUBLIC_API_BASE_URL`.

## API surface

- `GET /api/v1/reference_data/countries`: supported country and currency metadata for forms and filters.
- `GET /api/v1/employees`: paginated employee listing with filters for search, country, department, job title, and status.
- `POST /api/v1/employees`: create an employee.
- `GET /api/v1/employees/:id`: fetch an employee.
- `PATCH /api/v1/employees/:id`: update an employee.
- `DELETE /api/v1/employees/:id`: delete an employee.
- `GET /api/v1/salary_insights?country_code=US&job_title=HR%20Manager`: country-level salary summary with optional role-specific breakdown.

## Frontend UX scope

- Single dashboard surface instead of multi-page admin routing to keep the HR workflow fast.
- Employee roster includes search, pagination, country filtering, and in-place edit/delete actions.
- Insights card surfaces country-level pay metrics, status mix, department averages, and top job titles.
- Mantine was chosen as the component library to keep forms, tables, and feedback states consistent without slowing implementation.

## Design choices

- `annual_salary` is stored as decimal to preserve currency precision without floating-point drift.
- `country_code` is normalized to a constrained supported set so filters and reporting stay consistent.
- Pagination is included on the employee listing because the target data set is too large for unbounded responses.
- Salary insights are computed in SQL so the UI receives ready-to-render metrics and the API avoids pulling large record sets into Ruby.
- Seeding uses `insert_all!` in batches of 1,000 for speed and deterministic testability.
- Employee management queries are backed by focused indexes on country plus job title, status, department, and recency to keep common HR dashboard filters efficient at the 10,000-row target size.
- CORS is enabled for `http://localhost:3000` by default so the Next.js app can call the Rails API in local development.

## AI usage notes

- Used AI to accelerate endpoint scaffolding, test drafting, and seed-data generation patterns.
- Verified every slice with Rails tests before moving to the next milestone.
- Verified the frontend with TypeScript checks and a production Next.js build.
- Kept commits incremental so CRUD, reporting, testing, seeding, and frontend work are reviewable separately.