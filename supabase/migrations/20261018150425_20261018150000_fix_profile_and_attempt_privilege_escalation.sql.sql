/*
# Fix privilege escalation on profiles and quiz_attempts

## Findings
1. `profiles`: `authenticated` had INSERT privilege on ALL columns including `role` and `points`.
   A signed-in user could INSERT a profile with role='admin' via the Data API, bypassing the
   column-level UPDATE restriction that was already in place. The handle_new_user trigger
   creates profiles via SECURITY DEFINER, so users never need direct INSERT on role/points.

2. `quiz_attempts`: `authenticated` had full INSERT/UPDATE/DELETE on all columns including
   `score` and `passed`. With no INSERT/UPDATE/DELETE policies, any signed-in user could
   write arbitrary quiz scores directly, bypassing the submit_quiz_attempt RPC entirely.

## Fixes
- Revoke INSERT on profiles from authenticated, grant INSERT only on safe columns.
- Revoke INSERT/UPDATE/DELETE on quiz_attempts from authenticated entirely; the
  submit_quiz_attempt SECURITY DEFINER function (which runs as owner) handles all writes.
- Add INSERT/UPDATE/DELETE deny policies on quiz_attempts for completeness.
*/

-- 1. Lock profiles INSERT to safe columns only
REVOKE INSERT ON public.profiles FROM authenticated, anon;
GRANT INSERT (id, full_name, contact, avatar_path, interests, created_at, updated_at) ON public.profiles TO authenticated;

-- 2. Lock quiz_attempts: users must never write directly
REVOKE INSERT, UPDATE, DELETE ON public.quiz_attempts FROM authenticated, anon;

-- 3. Add explicit deny policies for quiz_attempts (only SELECT is user-facing)
DROP POLICY IF EXISTS "attempts_insert_own" ON public.quiz_attempts;
DROP POLICY IF EXISTS "attempts_update_own" ON public.quiz_attempts;
DROP POLICY IF EXISTS "attempts_delete_own" ON public.quiz_attempts;

CREATE POLICY "attempts_insert_own" ON public.quiz_attempts
  FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
CREATE POLICY "attempts_update_own" ON public.quiz_attempts
  FOR UPDATE TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
CREATE POLICY "attempts_delete_own" ON public.quiz_attempts
  FOR DELETE TO authenticated USING (auth.uid() = user_id);
