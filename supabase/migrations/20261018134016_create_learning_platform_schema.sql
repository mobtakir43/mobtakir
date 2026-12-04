/*
# Create the learning platform data model

1. Existing table changes
- Extend `tracks` with a stable slug, learning level, prerequisites, goals, estimated duration, project brief, and cover reference.
- Keep the existing track status workflow and relationships intact.

2. New learning tables
- `track_modules`: ordered units inside a track.
- `lessons`: original Arabic lesson content, objectives, examples, activities, review questions, duration, and publication status.
- `lesson_progress`: one private progress record per authenticated user and lesson.
- `quizzes`: quizzes connected to lessons.
- `quiz_questions`: ordered multiple-choice or true/false questions.
- `quiz_options`: answer choices without exposing the answer key.
- `quiz_answers`: private answer key and explanation for server-side grading.
- `quiz_attempts`: private attempts with server-computed scores.

3. Project tables
- `projects`: user-owned project drafts and review states.
- `project_media`: private file references attached to user-owned projects.

4. Security
- Enable RLS on every new table.
- Published learning content is readable by authenticated users.
- Progress, attempts, projects, and project media are owner-scoped.
- Editorial writes require an `editor` or `admin` profile role.
- Quiz answer keys are never readable by normal users.
- A security-definer function calculates quiz scores from the stored answer key; clients cannot submit their own score.

5. Important notes
- All ownership defaults come from `auth.uid()`.
- No user data is deleted or renamed.
- The migration is idempotent for repeatable deployment.
*/

ALTER TABLE public.tracks ADD COLUMN IF NOT EXISTS slug text;
ALTER TABLE public.tracks ADD COLUMN IF NOT EXISTS level text NOT NULL DEFAULT 'مبتدئ';
ALTER TABLE public.tracks ADD COLUMN IF NOT EXISTS prerequisites text NOT NULL DEFAULT '';
ALTER TABLE public.tracks ADD COLUMN IF NOT EXISTS goals text[] NOT NULL DEFAULT '{}';
ALTER TABLE public.tracks ADD COLUMN IF NOT EXISTS estimated_minutes integer NOT NULL DEFAULT 0 CHECK (estimated_minutes >= 0);
ALTER TABLE public.tracks ADD COLUMN IF NOT EXISTS project_title text;
ALTER TABLE public.tracks ADD COLUMN IF NOT EXISTS cover_path text;
UPDATE public.tracks SET slug = id::text WHERE slug IS NULL;
ALTER TABLE public.tracks ALTER COLUMN slug SET NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS tracks_slug_key ON public.tracks(slug);

CREATE TABLE IF NOT EXISTS public.track_modules (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  track_id uuid NOT NULL REFERENCES public.tracks(id) ON DELETE CASCADE,
  title text NOT NULL,
  description text NOT NULL DEFAULT '',
  position integer NOT NULL DEFAULT 1 CHECK (position > 0),
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'archived')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (track_id, position)
);

CREATE TABLE IF NOT EXISTS public.lessons (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  module_id uuid NOT NULL REFERENCES public.track_modules(id) ON DELETE CASCADE,
  title text NOT NULL,
  slug text NOT NULL,
  objectives text[] NOT NULL DEFAULT '{}',
  content text NOT NULL DEFAULT '',
  examples text NOT NULL DEFAULT '',
  practical_activity text NOT NULL DEFAULT '',
  review_questions text[] NOT NULL DEFAULT '{}',
  resources text[] NOT NULL DEFAULT '{}',
  estimated_minutes integer NOT NULL DEFAULT 15 CHECK (estimated_minutes > 0),
  level text NOT NULL DEFAULT 'مبتدئ',
  position integer NOT NULL DEFAULT 1 CHECK (position > 0),
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'archived')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (module_id, position),
  UNIQUE (module_id, slug)
);

CREATE TABLE IF NOT EXISTS public.lesson_progress (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  lesson_id uuid NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
  completed boolean NOT NULL DEFAULT false,
  score integer CHECK (score IS NULL OR (score >= 0 AND score <= 100)),
  completed_at timestamptz,
  last_opened_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, lesson_id)
);

CREATE TABLE IF NOT EXISTS public.quizzes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  lesson_id uuid NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
  title text NOT NULL,
  description text NOT NULL DEFAULT '',
  passing_score integer NOT NULL DEFAULT 60 CHECK (passing_score BETWEEN 0 AND 100),
  allow_retry boolean NOT NULL DEFAULT true,
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'archived')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (lesson_id)
);

CREATE TABLE IF NOT EXISTS public.quiz_questions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  quiz_id uuid NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
  question text NOT NULL,
  question_type text NOT NULL DEFAULT 'multiple_choice' CHECK (question_type IN ('multiple_choice', 'true_false')),
  explanation text NOT NULL DEFAULT '',
  position integer NOT NULL DEFAULT 1 CHECK (position > 0),
  UNIQUE (quiz_id, position)
);

CREATE TABLE IF NOT EXISTS public.quiz_options (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  question_id uuid NOT NULL REFERENCES public.quiz_questions(id) ON DELETE CASCADE,
  option_text text NOT NULL,
  position integer NOT NULL DEFAULT 1 CHECK (position > 0),
  UNIQUE (question_id, position)
);

CREATE TABLE IF NOT EXISTS public.quiz_answers (
  question_id uuid PRIMARY KEY REFERENCES public.quiz_questions(id) ON DELETE CASCADE,
  correct_option_id uuid NOT NULL REFERENCES public.quiz_options(id) ON DELETE CASCADE,
  explanation text NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS public.quiz_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  quiz_id uuid NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
  score integer NOT NULL CHECK (score BETWEEN 0 AND 100),
  passed boolean NOT NULL,
  answers jsonb NOT NULL DEFAULT '{}'::jsonb,
  completed_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.projects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  track_id uuid REFERENCES public.tracks(id) ON DELETE SET NULL,
  title text NOT NULL CHECK (char_length(trim(title)) BETWEEN 2 AND 160),
  description text NOT NULL DEFAULT '',
  cover_path text,
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'review', 'needs_changes', 'accepted', 'published', 'archived')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.project_media (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL REFERENCES public.projects(id) ON DELETE CASCADE,
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  storage_path text NOT NULL,
  mime_type text NOT NULL,
  file_size integer NOT NULL CHECK (file_size > 0 AND file_size <= 52428800),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS track_modules_track_id_idx ON public.track_modules(track_id, position);
CREATE INDEX IF NOT EXISTS lessons_module_id_idx ON public.lessons(module_id, position);
CREATE INDEX IF NOT EXISTS lesson_progress_user_id_idx ON public.lesson_progress(user_id);
CREATE INDEX IF NOT EXISTS quiz_attempts_user_quiz_idx ON public.quiz_attempts(user_id, quiz_id, completed_at DESC);
CREATE INDEX IF NOT EXISTS projects_user_id_idx ON public.projects(user_id, updated_at DESC);
CREATE INDEX IF NOT EXISTS project_media_project_id_idx ON public.project_media(project_id);

ALTER TABLE public.track_modules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lesson_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quizzes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_answers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.project_media ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "track_modules_select_published" ON public.track_modules;
CREATE POLICY "track_modules_select_published" ON public.track_modules FOR SELECT TO authenticated USING (status = 'published' AND EXISTS (SELECT 1 FROM public.tracks WHERE tracks.id = track_modules.track_id AND tracks.status = 'published'));
DROP POLICY IF EXISTS "track_modules_insert_staff" ON public.track_modules;
CREATE POLICY "track_modules_insert_staff" ON public.track_modules FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "track_modules_update_staff" ON public.track_modules;
CREATE POLICY "track_modules_update_staff" ON public.track_modules FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin'))) WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "track_modules_delete_staff" ON public.track_modules;
CREATE POLICY "track_modules_delete_staff" ON public.track_modules FOR DELETE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));

DROP POLICY IF EXISTS "lessons_select_published" ON public.lessons;
CREATE POLICY "lessons_select_published" ON public.lessons FOR SELECT TO authenticated USING (status = 'published' AND EXISTS (SELECT 1 FROM public.track_modules WHERE track_modules.id = lessons.module_id AND track_modules.status = 'published' AND EXISTS (SELECT 1 FROM public.tracks WHERE tracks.id = track_modules.track_id AND tracks.status = 'published')));
DROP POLICY IF EXISTS "lessons_insert_staff" ON public.lessons;
CREATE POLICY "lessons_insert_staff" ON public.lessons FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "lessons_update_staff" ON public.lessons;
CREATE POLICY "lessons_update_staff" ON public.lessons FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin'))) WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "lessons_delete_staff" ON public.lessons;
CREATE POLICY "lessons_delete_staff" ON public.lessons FOR DELETE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));

DROP POLICY IF EXISTS "quizzes_select_published" ON public.quizzes;
CREATE POLICY "quizzes_select_published" ON public.quizzes FOR SELECT TO authenticated USING (status = 'published' AND EXISTS (SELECT 1 FROM public.lessons WHERE lessons.id = quizzes.lesson_id AND lessons.status = 'published'));
DROP POLICY IF EXISTS "quiz_questions_select_published" ON public.quiz_questions;
CREATE POLICY "quiz_questions_select_published" ON public.quiz_questions FOR SELECT TO authenticated USING (EXISTS (SELECT 1 FROM public.quizzes WHERE quizzes.id = quiz_questions.quiz_id AND quizzes.status = 'published'));
DROP POLICY IF EXISTS "quiz_options_select_published" ON public.quiz_options;
CREATE POLICY "quiz_options_select_published" ON public.quiz_options FOR SELECT TO authenticated USING (EXISTS (SELECT 1 FROM public.quiz_questions WHERE quiz_questions.id = quiz_options.question_id AND EXISTS (SELECT 1 FROM public.quizzes WHERE quizzes.id = quiz_questions.quiz_id AND quizzes.status = 'published')));
DROP POLICY IF EXISTS "quiz_answers_staff_only" ON public.quiz_answers;
CREATE POLICY "quiz_answers_staff_only" ON public.quiz_answers FOR SELECT TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_content_insert_staff" ON public.quizzes;
CREATE POLICY "quiz_content_insert_staff" ON public.quizzes FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_content_update_staff" ON public.quizzes;
CREATE POLICY "quiz_content_update_staff" ON public.quizzes FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin'))) WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_content_delete_staff" ON public.quizzes;
CREATE POLICY "quiz_content_delete_staff" ON public.quizzes FOR DELETE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_questions_insert_staff" ON public.quiz_questions;
CREATE POLICY "quiz_questions_insert_staff" ON public.quiz_questions FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_questions_update_staff" ON public.quiz_questions;
CREATE POLICY "quiz_questions_update_staff" ON public.quiz_questions FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin'))) WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_questions_delete_staff" ON public.quiz_questions;
CREATE POLICY "quiz_questions_delete_staff" ON public.quiz_questions FOR DELETE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_options_insert_staff" ON public.quiz_options;
CREATE POLICY "quiz_options_insert_staff" ON public.quiz_options FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_options_update_staff" ON public.quiz_options;
CREATE POLICY "quiz_options_update_staff" ON public.quiz_options FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin'))) WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_options_delete_staff" ON public.quiz_options;
CREATE POLICY "quiz_options_delete_staff" ON public.quiz_options FOR DELETE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_answers_insert_staff" ON public.quiz_answers;
CREATE POLICY "quiz_answers_insert_staff" ON public.quiz_answers FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_answers_update_staff" ON public.quiz_answers;
CREATE POLICY "quiz_answers_update_staff" ON public.quiz_answers FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin'))) WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "quiz_answers_delete_staff" ON public.quiz_answers;
CREATE POLICY "quiz_answers_delete_staff" ON public.quiz_answers FOR DELETE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));

DROP POLICY IF EXISTS "progress_select_own" ON public.lesson_progress;
CREATE POLICY "progress_select_own" ON public.lesson_progress FOR SELECT TO authenticated USING (auth.uid() = user_id);
DROP POLICY IF EXISTS "progress_insert_own" ON public.lesson_progress;
CREATE POLICY "progress_insert_own" ON public.lesson_progress FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
DROP POLICY IF EXISTS "progress_update_own" ON public.lesson_progress;
CREATE POLICY "progress_update_own" ON public.lesson_progress FOR UPDATE TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
DROP POLICY IF EXISTS "progress_delete_own" ON public.lesson_progress;
CREATE POLICY "progress_delete_own" ON public.lesson_progress FOR DELETE TO authenticated USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "attempts_select_own" ON public.quiz_attempts;
CREATE POLICY "attempts_select_own" ON public.quiz_attempts FOR SELECT TO authenticated USING (auth.uid() = user_id);
DROP POLICY IF EXISTS "projects_select_own_or_published" ON public.projects;
CREATE POLICY "projects_select_own_or_published" ON public.projects FOR SELECT TO authenticated USING (auth.uid() = user_id OR status = 'published');
DROP POLICY IF EXISTS "projects_insert_own" ON public.projects;
CREATE POLICY "projects_insert_own" ON public.projects FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id);
DROP POLICY IF EXISTS "projects_update_own" ON public.projects;
CREATE POLICY "projects_update_own" ON public.projects FOR UPDATE TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id AND status IN ('draft', 'review', 'needs_changes'));
DROP POLICY IF EXISTS "projects_delete_own" ON public.projects;
CREATE POLICY "projects_delete_own" ON public.projects FOR DELETE TO authenticated USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "project_media_select_own" ON public.project_media;
CREATE POLICY "project_media_select_own" ON public.project_media FOR SELECT TO authenticated USING (auth.uid() = user_id);
DROP POLICY IF EXISTS "project_media_insert_own" ON public.project_media;
CREATE POLICY "project_media_insert_own" ON public.project_media FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id AND EXISTS (SELECT 1 FROM public.projects WHERE projects.id = project_media.project_id AND projects.user_id = auth.uid()));
DROP POLICY IF EXISTS "project_media_update_own" ON public.project_media;
CREATE POLICY "project_media_update_own" ON public.project_media FOR UPDATE TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);
DROP POLICY IF EXISTS "project_media_delete_own" ON public.project_media;
CREATE POLICY "project_media_delete_own" ON public.project_media FOR DELETE TO authenticated USING (auth.uid() = user_id);

CREATE OR REPLACE FUNCTION public.submit_quiz_attempt(p_quiz_id uuid, p_answers jsonb)
RETURNS TABLE (attempt_id uuid, score integer, passed boolean)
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
  SELECT count(*) INTO v_correct
  FROM public.quiz_questions q
  JOIN public.quiz_answers a ON a.question_id = q.id
  JOIN jsonb_array_elements(p_answers) answer ON (answer->>'question_id')::uuid = q.id AND (answer->>'option_id')::uuid = a.correct_option_id
  WHERE q.quiz_id = p_quiz_id;
  SELECT passing_score INTO v_passing FROM public.quizzes WHERE id = p_quiz_id AND status = 'published';
  IF v_passing IS NULL THEN RAISE EXCEPTION 'Quiz unavailable'; END IF;
  v_score := floor((v_correct::numeric / v_total::numeric) * 100);
  INSERT INTO public.quiz_attempts (user_id, quiz_id, score, passed, answers)
  VALUES (auth.uid(), p_quiz_id, v_score, v_score >= v_passing, p_answers)
  RETURNING id INTO v_attempt_id;
  RETURN QUERY SELECT v_attempt_id, v_score, v_score >= v_passing;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.submit_quiz_attempt(uuid, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.submit_quiz_attempt(uuid, jsonb) TO authenticated;
