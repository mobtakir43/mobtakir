/*
# Complete the learning progress, rewards, and persistence flow

1. New durable data
- Adds `quiz_attempts.review` to preserve the server-generated answer review for later sessions.
- Adds `achievements.track_id` so a path achievement belongs to one user and one track.
- Creates `point_transactions` as an audit ledger for one-time educational rewards.

2. Server-side behavior
- `submit_quiz_attempt` stores every attempt, calculates score from answer keys, and awards quiz points once per quiz pass.
- Adds `complete_lesson(uuid)` as the only learner write path for lesson completion.
- `complete_lesson` requires the lesson quiz to be passed, stores progress, awards lesson points once, detects path completion, awards the path bonus once, and calls the existing certificate function.

3. Security
- Learners cannot directly insert, update, or delete lesson progress, point transactions, or achievements.
- Learners cannot update protected profile points.
- All sensitive mutations derive the user from `auth.uid()` and use `SECURITY DEFINER SET search_path = public`.
- Existing quiz attempt write protection remains in place.

4. Idempotency
- Unique reward keys prevent duplicate points after retries or repeated clicks.
- Unique `(user_id, track_id)` achievement index prevents duplicate path achievements.
- Existing rows are preserved; new review data is used for future attempts.

5. Reward values
- Passing a quiz: 25 points once per quiz.
- Completing a lesson after passing its quiz: 10 points once per lesson.
- Completing a published learning path: 100 points once per path.
*/

ALTER TABLE public.quiz_attempts
  ADD COLUMN IF NOT EXISTS review jsonb NOT NULL DEFAULT '[]'::jsonb;

ALTER TABLE public.achievements
  ADD COLUMN IF NOT EXISTS track_id uuid REFERENCES public.tracks(id) ON DELETE CASCADE;

CREATE TABLE IF NOT EXISTS public.point_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  source_type text NOT NULL CHECK (source_type IN ('quiz_pass', 'lesson_complete', 'track_complete')),
  source_id uuid NOT NULL,
  points integer NOT NULL CHECK (points > 0),
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, source_type, source_id)
);

CREATE INDEX IF NOT EXISTS point_transactions_user_id_idx
  ON public.point_transactions(user_id, created_at DESC);

CREATE UNIQUE INDEX IF NOT EXISTS achievements_user_track_unique_idx
  ON public.achievements(user_id, track_id)
  WHERE track_id IS NOT NULL;

ALTER TABLE public.point_transactions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "point_transactions_select_own" ON public.point_transactions;
CREATE POLICY "point_transactions_select_own"
  ON public.point_transactions FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

REVOKE INSERT, UPDATE, DELETE ON public.point_transactions FROM anon, authenticated;

REVOKE UPDATE ON public.profiles FROM authenticated;
GRANT UPDATE (full_name, avatar_path, updated_at) ON public.profiles TO authenticated;

DROP POLICY IF EXISTS "progress_insert_own" ON public.lesson_progress;
DROP POLICY IF EXISTS "progress_update_own" ON public.lesson_progress;
DROP POLICY IF EXISTS "progress_delete_own" ON public.lesson_progress;
REVOKE INSERT, UPDATE, DELETE ON public.lesson_progress FROM anon, authenticated;

REVOKE INSERT, UPDATE, DELETE ON public.achievements FROM anon, authenticated;

CREATE OR REPLACE FUNCTION public.submit_quiz_attempt(
  p_quiz_id uuid,
  p_answers jsonb
)
RETURNS TABLE(
  attempt_id uuid,
  score integer,
  passed boolean,
  passing_score integer,
  total_questions integer,
  correct_count integer,
  review jsonb
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id uuid := auth.uid();
  v_total integer;
  v_correct integer;
  v_score integer;
  v_passing integer;
  v_attempt_id uuid;
  v_passed boolean;
  v_review jsonb;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;
  IF jsonb_typeof(p_answers) <> 'array' THEN
    RAISE EXCEPTION 'Invalid answers';
  END IF;

  SELECT count(*) INTO v_total
  FROM public.quiz_questions AS question_record
  WHERE question_record.quiz_id = p_quiz_id;
  IF v_total = 0 THEN
    RAISE EXCEPTION 'Quiz has no questions';
  END IF;

  SELECT quiz_record.passing_score INTO v_passing
  FROM public.quizzes AS quiz_record
  WHERE quiz_record.id = p_quiz_id
    AND quiz_record.status = 'published';
  IF v_passing IS NULL THEN
    RAISE EXCEPTION 'Quiz unavailable';
  END IF;

  SELECT count(*) INTO v_correct
  FROM public.quiz_questions AS question_record
  JOIN public.quiz_answers AS answer_key
    ON answer_key.question_id = question_record.id
  JOIN jsonb_array_elements(p_answers) AS submitted_answer
    ON (submitted_answer->>'question_id')::uuid = question_record.id
   AND (submitted_answer->>'option_id')::uuid = answer_key.correct_option_id
  WHERE question_record.quiz_id = p_quiz_id;

  v_score := floor((v_correct::numeric / v_total::numeric) * 100);
  v_passed := v_score >= v_passing;

  SELECT jsonb_agg(
    jsonb_build_object(
      'question_id', question_record.id,
      'question', question_record.question,
      'explanation', COALESCE(answer_key.explanation, question_record.explanation),
      'correct_option_id', answer_key.correct_option_id,
      'correct_option_text', correct_option.option_text,
      'chosen_option_id', submitted.chosen,
      'is_correct', COALESCE(submitted.chosen = answer_key.correct_option_id, false)
    )
    ORDER BY question_record.position
  ) INTO v_review
  FROM public.quiz_questions AS question_record
  JOIN public.quiz_answers AS answer_key
    ON answer_key.question_id = question_record.id
  JOIN public.quiz_options AS correct_option
    ON correct_option.id = answer_key.correct_option_id
  LEFT JOIN LATERAL (
    SELECT (submitted_element->>'option_id')::uuid AS chosen
    FROM jsonb_array_elements(p_answers) AS submitted_element
    WHERE (submitted_element->>'question_id')::uuid = question_record.id
  ) AS submitted ON true
  WHERE question_record.quiz_id = p_quiz_id;

  INSERT INTO public.quiz_attempts (user_id, quiz_id, score, passed, answers, review)
  VALUES (v_user_id, p_quiz_id, v_score, v_passed, p_answers, COALESCE(v_review, '[]'::jsonb))
  RETURNING id INTO v_attempt_id;

  IF v_passed THEN
    INSERT INTO public.point_transactions (user_id, source_type, source_id, points, metadata)
    VALUES (v_user_id, 'quiz_pass', p_quiz_id, 25, jsonb_build_object('score', v_score))
    ON CONFLICT (user_id, source_type, source_id) DO NOTHING;
    IF FOUND THEN
      UPDATE public.profiles
      SET points = points + 25, updated_at = now()
      WHERE id = v_user_id;
    END IF;
  END IF;

  RETURN QUERY SELECT v_attempt_id, v_score, v_passed, v_passing, v_total, v_correct, COALESCE(v_review, '[]'::jsonb);
END;
$$;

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
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT lesson_record.id, module_record.track_id
  INTO lesson_id, v_track_id
  FROM public.lessons AS lesson_record
  JOIN public.track_modules AS module_record ON module_record.id = lesson_record.module_id
  WHERE lesson_record.id = p_lesson_id
    AND lesson_record.status = 'published'
    AND module_record.status = 'published';
  IF lesson_id IS NULL THEN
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

REVOKE ALL ON FUNCTION public.submit_quiz_attempt(uuid, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.submit_quiz_attempt(uuid, jsonb) TO authenticated;
REVOKE ALL ON FUNCTION public.complete_lesson(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.complete_lesson(uuid) TO authenticated;
