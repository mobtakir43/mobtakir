-- Upgrade submit_quiz_attempt to return per-question review data.
-- The client never reads the answer key directly; it receives graded review
-- only after the attempt is persisted. Grading remains keyed on option_id,
-- so client-side option shuffling cannot change the correct answer.

DROP FUNCTION IF EXISTS public.submit_quiz_attempt(uuid, jsonb);

CREATE FUNCTION public.submit_quiz_attempt(p_quiz_id uuid, p_answers jsonb)
RETURNS TABLE (
  attempt_id uuid,
  score integer,
  passed boolean,
  passing_score integer,
  total_questions integer,
  correct_count integer,
  review jsonb
)
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public
AS $$
DECLARE
  v_total integer;
  v_correct integer;
  v_score integer;
  v_passing integer;
  v_attempt_id uuid;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Authentication required'; END IF;
  IF jsonb_typeof(p_answers) <> 'array' THEN RAISE EXCEPTION 'Invalid answers'; END IF;

  SELECT count(*) INTO v_total FROM public.quiz_questions WHERE quiz_id = p_quiz_id;
  IF v_total = 0 THEN RAISE EXCEPTION 'Quiz has no questions'; END IF;

  SELECT passing_score INTO v_passing FROM public.quizzes WHERE id = p_quiz_id AND status = 'published';
  IF v_passing IS NULL THEN RAISE EXCEPTION 'Quiz unavailable'; END IF;

  -- Count correct answers by matching option_id (position-independent).
  SELECT count(*) INTO v_correct
  FROM public.quiz_questions q
  JOIN public.quiz_answers a ON a.question_id = q.id
  JOIN jsonb_array_elements(p_answers) AS answer
    ON (answer->>'question_id')::uuid = q.id
   AND (answer->>'option_id')::uuid = a.correct_option_id
  WHERE q.quiz_id = p_quiz_id;

  v_score := floor((v_correct::numeric / v_total::numeric) * 100);

  INSERT INTO public.quiz_attempts (user_id, quiz_id, score, passed, answers)
  VALUES (auth.uid(), p_quiz_id, v_score, v_score >= v_passing, p_answers)
  RETURNING id INTO v_attempt_id;

  RETURN QUERY SELECT
    v_attempt_id,
    v_score,
    v_score >= v_passing,
    v_passing,
    v_total,
    v_correct,
    (
      SELECT jsonb_agg(jsonb_build_object(
        'question_id', q.id,
        'question', q.question,
        'explanation', COALESCE(a.explanation, q.explanation),
        'correct_option_id', a.correct_option_id,
        'correct_option_text', co.text,
        'chosen_option_id', ans.chosen,
        'is_correct', ans.chosen = a.correct_option_id
      ) ORDER BY q.position)
      FROM public.quiz_questions q
      JOIN public.quiz_answers a ON a.question_id = q.id
      JOIN public.quiz_options co ON co.id = a.correct_option_id
      LEFT JOIN LATERAL (
        SELECT (el->>'option_id')::uuid AS chosen
        FROM jsonb_array_elements(p_answers) el
        WHERE (el->>'question_id')::uuid = q.id
      ) ans ON true
      WHERE q.quiz_id = p_quiz_id
    );
END;
$$;

REVOKE EXECUTE ON FUNCTION public.submit_quiz_attempt(uuid, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.submit_quiz_attempt(uuid, jsonb) TO authenticated;
