# Supabase staging setup

Project URL: https://lkneamsbojmyddrlsdam.supabase.co

The publishable key was supplied by the project owner. It is intentionally not stored in Git;
put it in a local environment file or deployment environment variable named
`SUPABASE_PUBLISHABLE_KEY`. It is designed for client-side use, but grants only the
permissions allowed by Row Level Security (RLS).

## Safe setup sequence

1. Confirm this is the dedicated staging project `sports-portal-staging`.
2. In Supabase SQL Editor, run `supabase/staging_schema.sql`.
3. Enable the intended sign-in method in Authentication settings.
4. Create a test user, then provision its profile as admin from SQL Editor.
5. Test with separate admin, teacher, student, and anonymous sessions.
6. Only after RLS tests pass, build the staging adapter and run a read-only data audit.
7. Import a validated backup into staging only. Never point staging at production npoint writes.

## Current limits

- This is a security/schema foundation, not a completed migration.
- No existing tournament data has been copied.
- The existing main branch, live website, and npoint endpoint are untouched.
- The JSONB tournament payload is a temporary compatibility layer. Validate its
  shape and migrate sensitive chat/objection data separately.
- Teacher/student account-to-halaqa assignments must be provisioned by an admin.
- Public visibility is controlled by `tournaments.is_published`.

Never commit database passwords, access tokens, or Supabase `service_role` secrets.
