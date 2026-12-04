-- Security fix: Remove direct INSERT/UPDATE/DELETE policies from quiz_attempts.
-- Only the SECURITY DEFINER function submit_quiz_attempt should write attempts.
-- This prevents learners from forging scores or passing status.
-- SELECT remains so users can view their own attempt history.

DROP POLICY IF EXISTS "attempts_insert_own" ON public.quiz_attempts;
DROP POLICY IF EXISTS "attempts_update_own" ON public.quiz_attempts;
DROP POLICY IF EXISTS "attempts_delete_own" ON public.quiz_attempts;

-- Keep SELECT only — users can see their own attempts but not modify them
-- (attempts_select_own already exists and remains unchanged)
