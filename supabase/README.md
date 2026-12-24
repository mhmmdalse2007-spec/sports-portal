# Staging environment — Supabase migration

This branch is an isolated preparation area. The production `main` branch and the currently published portal are not changed.

## Current state

- Production source remains in `main`.
- This branch was created from the current production commit.
- No Supabase project has been created or connected yet.
- No production data has been imported, modified, or deleted.
- The existing npoint connection remains untouched.

## Target architecture

- Front end: keep the existing portal UI and deploy a separate staging copy.
- Authentication and database: Supabase (PostgreSQL + Auth).
- Authorization: PostgreSQL Row Level Security (RLS), enforced by the database.
- Secrets: Supabase service-role key and any server secrets must only exist in server-side environment variables. Never put them in `index.html`, browser JavaScript, or Git.

## Migration safeguards

1. Export and verify a fresh backup of the current portal data before migration.
2. Keep a read-only copy of the backup outside this repository.
3. Inventory the current roles and access rules before creating accounts.
4. Map each teacher/student account to one halaqa and enforce that boundary with RLS.
5. Keep supervisor-only actions server/database enforced; hiding buttons in the UI is not authorization.
6. Import into staging first and compare tournament, team, student, match, score, chat, ticket, and notification counts.
7. Test supervisor, teacher, and student accounts, including attempts to access another halaqa and to change protected scores.
8. Do not switch production traffic or disable the old cloud endpoint until all checks pass and a rollback backup is verified.

## Required setup by the project owner

Create a free Supabase project in the owner's account, then provide only the project URL and the **publishable/anon key** if browser-side configuration is needed. Never share the database password, service-role key, access token, or other secret in chat or commit them to Git. Secrets should be entered directly into the hosting provider's environment-variable settings.

Official setup: https://supabase.com/dashboard  
Pricing: https://supabase.com/pricing

## Next implementation steps

- Design the normalized database schema from the actual portal data model.
- Add SQL migrations and RLS policies in this branch.
- Add a server-side API boundary for privileged operations.
- Implement a staging-only data importer with validation and dry-run reporting.
- Add staging environment configuration without changing production defaults.
