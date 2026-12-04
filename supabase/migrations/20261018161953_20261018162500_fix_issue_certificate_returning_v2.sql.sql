/*
# Fix issue_certificate: replace RETURNING with insert-then-select

PostgreSQL PL/pgSQL RETURNING inside a function with matching RETURNS TABLE
columns causes ambiguity that can't be resolved even with table-qualified names.
Switch to: INSERT, then SELECT the just-inserted row by (user_id, track_id).
*/

CREATE OR REPLACE FUNCTION public.issue_certificate(p_track_id uuid)
RETURNS TABLE(certificate_id uuid, certificate_number text, verification_token uuid, issued_at timestamptz)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_track record;
  v_profile record;
  v_lesson_count integer;
  v_completed_lessons integer;
  v_quiz_count integer;
  v_passed_quizzes integer;
  v_missing_lessons text[];
  v_missing_quizzes text[];
  v_existing uuid;
  v_cert_number text;
  v_seq integer;
  v_cert_id uuid;
  v_token uuid;
  v_issued timestamptz;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT id, title, status INTO v_track FROM public.tracks WHERE id = p_track_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Track not found';
  END IF;
  IF v_track.status <> 'published' THEN
    RAISE EXCEPTION 'Track is not published';
  END IF;

  SELECT full_name INTO v_profile FROM public.profiles WHERE id = v_user_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Profile not found';
  END IF;

  -- Idempotent: return existing certificate if already issued
  SELECT c.id, c.certificate_number, c.verification_token, c.issued_at
  INTO v_existing, v_cert_number, v_token, v_issued
  FROM public.certificates c
  WHERE c.user_id = v_user_id AND c.track_id = p_track_id;
  IF v_existing IS NOT NULL THEN
    RETURN QUERY SELECT v_existing, v_cert_number, v_token, v_issued;
    RETURN;
  END IF;

  -- Count published lessons in the track
  SELECT count(*) INTO v_lesson_count
  FROM public.lessons l
  JOIN public.track_modules tm ON l.module_id = tm.id
  WHERE tm.track_id = p_track_id
    AND tm.status = 'published'
    AND l.status = 'published';

  -- Count completed lessons by this user
  SELECT count(DISTINCT lp.lesson_id) INTO v_completed_lessons
  FROM public.lesson_progress lp
  JOIN public.lessons l ON lp.lesson_id = l.id
  JOIN public.track_modules tm ON l.module_id = tm.id
  WHERE tm.track_id = p_track_id
    AND tm.status = 'published'
    AND l.status = 'published'
    AND lp.user_id = v_user_id
    AND lp.completed = true;

  -- Find missing lessons
  SELECT array_agg(l.title) INTO v_missing_lessons
  FROM public.lessons l
  JOIN public.track_modules tm ON l.module_id = tm.id
  WHERE tm.track_id = p_track_id
    AND tm.status = 'published'
    AND l.status = 'published'
    AND NOT EXISTS (
      SELECT 1 FROM public.lesson_progress lp
      WHERE lp.lesson_id = l.id AND lp.user_id = v_user_id AND lp.completed = true
    );

  -- Count published quizzes for lessons in this track
  SELECT count(*) INTO v_quiz_count
  FROM public.quizzes q
  JOIN public.lessons l ON q.lesson_id = l.id
  JOIN public.track_modules tm ON l.module_id = tm.id
  WHERE tm.track_id = p_track_id
    AND tm.status = 'published'
    AND l.status = 'published'
    AND q.status = 'published';

  -- Count quizzes with at least one passed attempt
  SELECT count(DISTINCT q.id) INTO v_passed_quizzes
  FROM public.quizzes q
  JOIN public.lessons l ON q.lesson_id = l.id
  JOIN public.track_modules tm ON l.module_id = tm.id
  JOIN public.quiz_attempts qa ON qa.quiz_id = q.id
  WHERE tm.track_id = p_track_id
    AND tm.status = 'published'
    AND l.status = 'published'
    AND q.status = 'published'
    AND qa.user_id = v_user_id
    AND qa.passed = true;

  -- Find missing quizzes
  SELECT array_agg(q.title) INTO v_missing_quizzes
  FROM public.quizzes q
  JOIN public.lessons l ON q.lesson_id = l.id
  JOIN public.track_modules tm ON l.module_id = tm.id
  WHERE tm.track_id = p_track_id
    AND tm.status = 'published'
    AND l.status = 'published'
    AND q.status = 'published'
    AND NOT EXISTS (
      SELECT 1 FROM public.quiz_attempts qa
      WHERE qa.quiz_id = q.id AND qa.user_id = v_user_id AND qa.passed = true
    );

  IF v_lesson_count = 0 THEN
    RAISE EXCEPTION 'Track has no published lessons';
  END IF;

  IF v_completed_lessons < v_lesson_count THEN
    RAISE EXCEPTION 'Incomplete lessons: %', array_to_string(v_missing_lessons, '، ');
  END IF;

  IF v_quiz_count > 0 AND v_passed_quizzes < v_quiz_count THEN
    RAISE EXCEPTION 'Unpassed quizzes: %', array_to_string(v_missing_quizzes, '، ');
  END IF;

  -- Generate unique certificate number
  v_seq := floor(random() * 1000000)::integer;
  v_cert_number := 'MOBTAKIR-' || extract(year from now())::text || '-' || lpad(v_seq::text, 6, '0');

  WHILE EXISTS (SELECT 1 FROM public.certificates WHERE certificate_number = v_cert_number) LOOP
    v_seq := floor(random() * 1000000)::integer;
    v_cert_number := 'MOBTAKIR-' || extract(year from now())::text || '-' || lpad(v_seq::text, 6, '0');
  END LOOP;

  -- Insert (no RETURNING — avoids PL/pgSQL column ambiguity)
  INSERT INTO public.certificates (
    user_id, track_id, certificate_number,
    recipient_name_snapshot, track_title_snapshot,
    completion_metadata
  )
  VALUES (
    v_user_id, p_track_id, v_cert_number,
    v_profile.full_name, v_track.title,
    jsonb_build_object(
      'lessons_total', v_lesson_count,
      'lessons_completed', v_completed_lessons,
      'quizzes_total', v_quiz_count,
      'quizzes_passed', v_passed_quizzes
    )
  );

  -- Select back the just-inserted row (safe — unique constraint on user_id+track_id)
  SELECT c.id, c.certificate_number, c.verification_token, c.issued_at
  INTO v_cert_id, v_cert_number, v_token, v_issued
  FROM public.certificates c
  WHERE c.user_id = v_user_id AND c.track_id = p_track_id;

  RETURN QUERY SELECT v_cert_id, v_cert_number, v_token, v_issued;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.issue_certificate(uuid) FROM anon, public;
GRANT EXECUTE ON FUNCTION public.issue_certificate(uuid) TO authenticated;
