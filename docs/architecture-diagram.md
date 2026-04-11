# Architecture Diagram

## System overview

```mermaid
flowchart LR
  HR[HR Manager Browser]
  FE[Next.js Frontend\nfrontend]
  API[Rails API\napp controllers services models]
  DB[(PostgreSQL)]
  Seed[Seed Pipeline\ndb/seeds.rb + EmployeeSeedBuilder]
  Tests[Automated Tests\nRSpec + Vitest + Playwright]

  HR --> FE
  FE -->|REST JSON| API
  API --> DB
  Seed --> DB
  Tests --> FE
  Tests --> API
```

## Responsibility split

- `frontend`: dashboard UI, local filter state, API integration, HR workflow interactions
- `app/controllers`: API endpoints for employees, insights, and reference data
- `app/services`: salary aggregation and reporting logic
- `app/models`: validation, normalization, and filter scopes
- `db/seeds.rb` and `lib/employee_seed_builder.rb`: deterministic 10,000-row data generation

## Key runtime flow

1. The browser loads the Next.js dashboard.
2. The frontend fetches countries, employees, and salary insights from the Rails API.
3. Rails validates and filters employee queries against PostgreSQL.
4. Salary insights are computed in SQL-backed aggregation paths and returned as ready-to-render JSON.
5. The UI updates roster and summary cards from the same shared filter state.

## Deployment view

- Local reproducible stack: [docker-compose.yml](docker-compose.yml)
- Backend container: [docker/api.Dockerfile](docker/api.Dockerfile)
- Frontend container: [frontend/Dockerfile](frontend/Dockerfile)