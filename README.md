# Auth
Authentication in Rubi
# B2B Auth System (Rails API) — F5 Web Solutions Trial

## Overview
This repository implements an API-only Rails backend that integrates with Stytch B2B for magic-link based authentication. It implements:
- Internal signup flow (create organization + user + membership) with Stytch user creation and transactional rollback on failure.
- Public endpoint to request a magic link for existing users only (guarded).
- A `StytchService` module that encapsulates Stytch API interactions.
- A dry-transaction based business flow for the signup logic.

## Key features
- Magic-link auth only (no passwords / public signups).
- Users can belong to multiple organizations (many-to-many via `Membership`).
- If Stytch has a user that does not exist locally, we delete the Stytch user to maintain consistency.
- Uses `dry-transaction` for clear business flow and error handling.

## Requirements
- Ruby 3.x
- Rails (7.x or latest stable)
- PostgreSQL
- Bundler

## Gems of interest
- `httparty` for HTTP calls to Stytch
- `dry-transaction` & `dry-monads` for business flows
- `dotenv-rails` for local env management
- `rspec-rails` for tests

## Environment variables
Create a `.env` (or set in your environment):
STYTCH_PROJECT_ID=proj_xxx
STYTCH_SECRET=secret_xxx
STYTCH_BASE_URL=https://api.stytch.com/v1

DATABASE_URL=postgres://...


## Setup
1. `bundle install`
2. `rails db:create db:migrate`
3. Fill `.env` with Stytch credentials.
4. Start server: `rails s -p 3000`

## Endpoints
- `POST /api/v1/signup` — internal signup flow  
  Body: `{"payload": {"org": {"name": "Org"}, "user": {"email":"bob@example.com","name":"Bob"}}}`

- `POST /api/v1/magic_link/request` — public: request magic link  
  Body: `{"email": "bob@example.com"}`

## Behavior notes and guards
- Public magic-link endpoint will **only** send a magic link if the user exists in the local DB. If the user is present in Stytch but not locally, the service will attempt to remove the user from Stytch to avoid orphaned accounts.
- Signup flow uses DB transactions and dry-transaction. If Stytch user creation fails, DB records are rolled back to prevent inconsistency.

## Tests
- I recommend RSpec + request specs to assert the guards (magic link only for existing users, signup rollbacks on Stytch fail, etc).

## Assumptions & TODOs
- The Stytch B2B API endpoints used in `StytchService` are placeholders — please replace with exact B2B endpoints per your Stytch B2B contract (e.g., `b2b/users`, `sessions` or the passwordless endpoints).
- Email templates and complete Stytch session handling (redirect URIs, organization links, etc.) depend on your Stytch B2B configuration — the app expects valid Stytch keys and configured project.
- Production-grade error handling, background jobs for email sending, rate limiting, logging, and full spec coverage are recommended next steps.

## How I would submit
- I will push a GitHub repo with the project, include this README, add `spec/` tests, and a short commit history reflecting iterative development. The important deliverables are:
  - `app/services/stytch_service.rb`
  - `app/operations/signup/create_user_and_org.rb`
  - `app/controllers/api/v1/*` controllers
  - Model + migrations
  - README and `docker-compose` (optional) for local DB.

