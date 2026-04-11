# Final Submission Checklist

Use this checklist right before sending the assessment.

## What to send

- Repository URL with the full commit history visible
- Live application URL
- Demo video link or attached recording
- Any brief submission note the reviewer should read first

## Repository checklist

- `main` is up to date with your final changes
- Working tree is clean
- Incremental commits are present and readable
- README explains setup, run, test, and reviewer quick start
- Assessment artifacts are committed:
  - [docs/ai-usage-notes.md](docs/ai-usage-notes.md)
  - [docs/backend-notes.md](docs/backend-notes.md)
  - [docs/architecture-diagram.md](docs/architecture-diagram.md)
  - [docs/assessment-handoff.md](docs/assessment-handoff.md)
  - [docs/deployment-readiness.md](docs/deployment-readiness.md)

## Product checklist

- Employee create flow works from the UI
- Employee list and filtering work from the UI
- Employee update flow works from the UI
- Employee delete flow works from the UI
- Salary insight cards update correctly by country
- Job-title insight works within a selected country
- Seeded data contains 10,000 employees

## Validation checklist

- `bundle exec rspec`
- `yarn web:lint`
- `yarn web:test`
- `docker compose config`
- `docker compose up --build` works on a clean machine
- `docker compose run --rm api bundle exec rails db:seed` completes successfully

## Deployment checklist

- Frontend is reachable from the live URL
- Backend API is reachable from the deployed frontend
- Production environment variables are set correctly
- Database is provisioned and reachable
- CORS is configured for the deployed frontend origin
- Seed or demo data is available in the deployed environment

## Demo video checklist

- Show the dashboard loading successfully
- Show employee search and country switching
- Show add, edit, and delete employee actions
- Show salary insights changing with filters
- Mention the 10,000-employee seed strategy
- Mention the main architecture and testing choices briefly

## Submission note template

Use a short note like this with the handoff:

```text
Repository: <repo-url>
Live app: <live-url>
Demo video: <video-url>

Key artifacts:
- README reviewer quick start
- docs/assessment-handoff.md
- docs/deployment-readiness.md
- docs/architecture-diagram.md

Validation run:
- bundle exec rspec
- yarn web:lint
- yarn web:test
```

## Still external to the repo

- Recording and uploading the demo video
- Deploying the app to a public host
- Final live smoke check against the deployed URL