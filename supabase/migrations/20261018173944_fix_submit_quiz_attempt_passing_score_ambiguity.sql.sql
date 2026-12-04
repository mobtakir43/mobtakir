/*
# Fix authenticated quiz submission ambiguity

1. Purpose
- Fix the remaining server-side error discovered by an authenticated submission test.
- The function output column `passing_score` conflicted with the quiz table column of the same name.

2. Modified database object
- Replaces `public.submit_quiz_attempt(uuid, jsonb)` with the same signature and return shape.
- Qualifies the source quiz column as `quiz_record.passing_score`.
- Keeps the corrected `quiz_options.option_text` review field.

3. Security
- Keeps `SECURITY DEFINER` with `search_path = public`.
- Requires `auth.uid()` and writes the authenticated user's ID from the session.
- Recomputes score and pass status from server-side answer keys.
- Does not grant direct write access to `quiz_attempts`.
*/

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
  v_total integer;
  v_correct integer;
  v_score integer;
  v_passing integer;
  v_attempt_id uuid;
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF jsonb_typeof(p_answers) <> 'array' THEN
    RAISE EXCEPTION 'Invalid answers';
  END IF;

  SELECT count(*) INTO v_total
  FROM public.quiz_questions
  WHERE quiz_id = p_quiz_id;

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

  INSERT INTO public.quiz_attempts (user_id, quiz_id, score, passed, answers)
  VALUES (auth.uid(), p_quiz_id, v_score, v_score >= v_passing, p_answers)
  RETURNING id INTO v_attempt_id;

  RETURN QUERY
  SELECT
    v_attempt_id,
    v_score,
    v_score >= v_passing,
    v_passing,
    v_total,
    v_correct,
    (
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
      )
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
      WHERE question_record.quiz_id = p_quiz_id
    );
END;
$$;

REVOKE ALL ON FUNCTION public.submit_quiz_attempt(uuid, jsonb) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.submit_quiz_attempt(uuid, jsonb) FROM anon;
GRANT EXECUTE ON FUNCTION public.submit_quiz_attempt(uuid, jsonb) TO authenticated;
