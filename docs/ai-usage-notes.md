# AI Usage Notes

## Purpose

This project was built in an AI-assisted workflow. AI was used to accelerate implementation, but correctness was established through manual review, runtime checks, and automated tests.

## Where AI helped

- Initial scaffolding for Rails API endpoints and request/response structure
- Drafting RSpec and frontend unit test coverage
- Iterating on the dashboard UI structure and data flow
- Designing the deterministic 10,000-employee seed pipeline
- Speeding up repo documentation and handoff artifacts

## Typical AI task patterns

- Generate a first pass for CRUD endpoints, serializers, and validation wiring
- Suggest test cases for request specs, model behavior, and frontend API helpers
- Propose frontend state-management changes for filtering and dashboard refreshes
- Draft documentation for architecture, trade-offs, and submission handoff

## Validation approach

AI output was not accepted blindly. Each meaningful change was validated through one or more of these checks:

- Reading the generated code before keeping it
- Running backend tests with `bundle exec rspec`
- Running frontend checks with `yarn web:lint` and `yarn web:test`
- Exercising the UI manually in the browser
- Checking Rails development logs and HTTP responses during integration debugging
- Verifying compose and runtime setup with `docker compose config`

## Cases where AI output needed correction

- Frontend asset loading broke after the frontend directory rename and required runtime diagnosis rather than a purely generated fix
- CORS handling needed explicit preflight support after browser validation exposed the issue
- Search and country filtering needed refinement after real UI behavior showed request timing and state issues
- Event handler state updates in the dashboard required a manual fix to avoid accessing released event objects

## Engineering guardrails used

- Keep changes incremental and commit in small slices
- Prefer deterministic tests and repeatable seed behavior
- Treat AI-generated code as a draft until tests and runtime behavior confirm it
- Preserve readability and avoid unnecessary abstractions when a simpler solution works

## Why this matters for the assessment

The goal was not only to move faster with AI, but to show disciplined engineering judgment:

- using AI intentionally
- validating outputs rigorously
- correcting weak or incomplete generated solutions
- leaving a reviewable trail through tests, docs, and incremental commits