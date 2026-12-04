/*
# Fix complete_lesson column ambiguity

1. Purpose
- Fix the `complete_lesson` function: the `SELECT ... INTO lesson_id, v_track_id` conflicted with the RETURNS TABLE output column `lesson_id`.

2. Modified database object
- Replaces `public.complete_lesson(uuid)` with the same signature and return shape.
- Uses explicit variable names instead of output column names in INTO targets.
- All logic, rewards, idempotency, and security checks remain unchanged.
*/

CREATE OR REPLACE FUNCTION public.complete_lesson(p_lesson_id uuid)
RETURNS TABLE(
  lesson_id uuid,
  completed boolean,
  score integer,
  lesson_points_awarded integer,
  track_id uuid,
  track_completed boolean,
  track_points_awarded integer,
  certificate_id uuid
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_found_lesson_id uuid;
  v_quiz_id uuid;
  v_track_id uuid;
  v_best_score integer;
  v_existing_score integer;
  v_lesson_points integer := 0;
  v_track_points integer := 0;
  v_track_completed boolean := false;
  v_certificate_id uuid;
  v_lesson_count integer;
  v_completed_lesson_count integer;
  v_quiz_count integer;
  v_passed_quiz_count integer;
  v_track_record record;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT lesson_record.id, module_record.track_id
  INTO v_found_lesson_id, v_track_id
  FROM public.lessons AS lesson_record
  JOIN public.track_modules AS module_record ON module_record.id = lesson_record.module_id
  WHERE lesson_record.id = p_lesson_id
    AND lesson_record.status = 'published'
    AND module_record.status = 'published';
  IF v_found_lesson_id IS NULL THEN
    RAISE EXCEPTION 'Lesson unavailable';
  END IF;

  SELECT quiz_record.id INTO v_quiz_id
  FROM public.quizzes AS quiz_record
  WHERE quiz_record.lesson_id = p_lesson_id
    AND quiz_record.status = 'published'
  ORDER BY quiz_record.created_at
  LIMIT 1;

  IF v_quiz_id IS NOT NULL AND NOT EXISTS (
    SELECT 1
    FROM public.quiz_attempts AS attempt_record
    WHERE attempt_record.user_id = v_user_id
      AND attempt_record.quiz_id = v_quiz_id
      AND attempt_record.passed = true
  ) THEN
    RAISE EXCEPTION 'Quiz must be passed before completing lesson';
  END IF;

  SELECT max(attempt_record.score) INTO v_best_score
  FROM public.quiz_attempts AS attempt_record
  WHERE attempt_record.user_id = v_user_id
    AND attempt_record.quiz_id = v_quiz_id
    AND attempt_record.passed = true;

  SELECT progress_record.score INTO v_existing_score
  FROM public.lesson_progress AS progress_record
  WHERE progress_record.user_id = v_user_id
    AND progress_record.lesson_id = p_lesson_id;

  INSERT INTO public.lesson_progress (user_id, lesson_id, completed, score, completed_at, last_opened_at)
  VALUES (v_user_id, p_lesson_id, true, COALESCE(v_best_score, v_existing_score), now(), now())
  ON CONFLICT (user_id, lesson_id) DO UPDATE
  SET completed = true,
      score = COALESCE(EXCLUDED.score, public.lesson_progress.score),
      completed_at = COALESCE(public.lesson_progress.completed_at, EXCLUDED.completed_at),
      last_opened_at = EXCLUDED.last_opened_at;

  INSERT INTO public.point_transactions (user_id, source_type, source_id, points, metadata)
  VALUES (v_user_id, 'lesson_complete', p_lesson_id, 10, jsonb_build_object('track_id', v_track_id))
  ON CONFLICT (user_id, source_type, source_id) DO NOTHING;
  IF FOUND THEN
    v_lesson_points := 10;
    UPDATE public.profiles
    SET points = points + 10, updated_at = now()
    WHERE id = v_user_id;
  END IF;

  SELECT count(*) INTO v_lesson_count
  FROM public.lessons AS lesson_record
  JOIN public.track_modules AS module_record ON module_record.id = lesson_record.module_id
  WHERE module_record.track_id = v_track_id
    AND module_record.status = 'published'
    AND lesson_record.status = 'published';

  SELECT count(DISTINCT progress_record.lesson_id) INTO v_completed_lesson_count
  FROM public.lesson_progress AS progress_record
  JOIN public.lessons AS lesson_record ON lesson_record.id = progress_record.lesson_id
  JOIN public.track_modules AS module_record ON module_record.id = lesson_record.module_id
  WHERE progress_record.user_id = v_user_id
    AND progress_record.completed = true
    AND module_record.track_id = v_track_id
    AND module_record.status = 'published'
    AND lesson_record.status = 'published';

  SELECT count(*) INTO v_quiz_count
  FROM public.quizzes AS quiz_record
  JOIN public.lessons AS lesson_record ON lesson_record.id = quiz_record.lesson_id
  JOIN public.track_modules AS module_record ON module_record.id = lesson_record.module_id
  WHERE module_record.track_id = v_track_id
    AND module_record.status = 'published'
    AND lesson_record.status = 'published'
    AND quiz_record.status = 'published';

  SELECT count(DISTINCT quiz_record.id) INTO v_passed_quiz_count
  FROM public.quizzes AS quiz_record
  JOIN public.lessons AS lesson_record ON lesson_record.id = quiz_record.lesson_id
  JOIN public.track_modules AS module_record ON module_record.id = lesson_record.module_id
  JOIN public.quiz_attempts AS attempt_record ON attempt_record.quiz_id = quiz_record.id
  WHERE module_record.track_id = v_track_id
    AND module_record.status = 'published'
    AND lesson_record.status = 'published'
    AND quiz_record.status = 'published'
    AND attempt_record.user_id = v_user_id
    AND attempt_record.passed = true;

  v_track_completed := v_lesson_count > 0
    AND v_completed_lesson_count = v_lesson_count
    AND v_quiz_count = v_passed_quiz_count;

  IF v_track_completed THEN
    INSERT INTO public.point_transactions (user_id, source_type, source_id, points, metadata)
    VALUES (v_user_id, 'track_complete', v_track_id, 100, jsonb_build_object('lessons', v_lesson_count, 'quizzes', v_quiz_count))
    ON CONFLICT (user_id, source_type, source_id) DO NOTHING;
    IF FOUND THEN
      v_track_points := 100;
      UPDATE public.profiles
      SET points = points + 100, updated_at = now()
      WHERE id = v_user_id;
    END IF;

    INSERT INTO public.achievements (user_id, track_id, title, description)
    SELECT v_user_id, v_track_id, 'إتمام مسار: ' || track_record.title, 'أكملت جميع دروس واختبارات المسار بنجاح.'
    FROM public.tracks AS track_record
    WHERE track_record.id = v_track_id
    ON CONFLICT (user_id, track_id) DO NOTHING;

    SELECT issued.certificate_id INTO v_certificate_id
    FROM public.issue_certificate(v_track_id) AS issued
    LIMIT 1;
  END IF;

  RETURN QUERY SELECT p_lesson_id, true, COALESCE(v_best_score, v_existing_score), v_lesson_points, v_track_id, v_track_completed, v_track_points, v_certificate_id;
END;
$$;

REVOKE ALL ON FUNCTION public.complete_lesson(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.complete_lesson(uuid) TO authenticated;
