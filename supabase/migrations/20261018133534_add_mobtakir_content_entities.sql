/*
# Add مُبْتَكِر content entities

1. New tables
- `institutions`: youth institutions with official name, municipality, description, contact, and publication status.
- `clubs`: clubs belonging to an institution, with official profile data and publication status.
- `posts`: news, announcements, and approved youth content with publication workflow fields.
- `media`: metadata for files attached to approved content, including a private storage path.

2. Relationships
- Clubs optionally belong to institutions.
- Posts can belong to institutions or clubs and may be authored by an authenticated account.
- Media belongs to a post or activity and stores only a private object reference.

3. Security
- Every table has Row Level Security enabled.
- Signed-in users can read published content only.
- Only accounts whose server-side profile role is `editor` or `admin` can create, update, or delete content.
- Client users cannot grant themselves a role because profile role is not updateable through the client.
- Media paths are not exposed to anonymous users.

4. Important notes
- No fictional institutions, clubs, posts, or media are inserted.
- Existing tables and data are not deleted or renamed.
*/

CREATE TABLE IF NOT EXISTS public.institutions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  municipality text NOT NULL DEFAULT '',
  description text NOT NULL DEFAULT '',
  contact text NOT NULL DEFAULT '',
  logo_path text,
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'archived')),
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.clubs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  institution_id uuid REFERENCES public.institutions(id) ON DELETE SET NULL,
  name text NOT NULL,
  description text NOT NULL DEFAULT '',
  municipality text NOT NULL DEFAULT '',
  contact text NOT NULL DEFAULT '',
  logo_path text,
  cover_path text,
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'archived')),
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.posts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  institution_id uuid REFERENCES public.institutions(id) ON DELETE SET NULL,
  club_id uuid REFERENCES public.clubs(id) ON DELETE SET NULL,
  activity_id uuid REFERENCES public.activities(id) ON DELETE SET NULL,
  title text NOT NULL,
  body text NOT NULL DEFAULT '',
  post_type text NOT NULL DEFAULT 'news' CHECK (post_type IN ('news', 'announcement', 'achievement', 'story')),
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'review', 'published', 'archived')),
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  published_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.media (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  activity_id uuid REFERENCES public.activities(id) ON DELETE CASCADE,
  post_id uuid REFERENCES public.posts(id) ON DELETE CASCADE,
  storage_path text NOT NULL,
  media_type text NOT NULL CHECK (media_type IN ('image', 'video', 'file')),
  mime_type text NOT NULL,
  file_size integer NOT NULL CHECK (file_size > 0 AND file_size <= 52428800),
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT media_parent_check CHECK ((activity_id IS NOT NULL) OR (post_id IS NOT NULL))
);

CREATE INDEX IF NOT EXISTS clubs_institution_id_idx ON public.clubs(institution_id);
CREATE INDEX IF NOT EXISTS posts_published_at_idx ON public.posts(status, published_at DESC);
CREATE INDEX IF NOT EXISTS media_post_id_idx ON public.media(post_id);
CREATE INDEX IF NOT EXISTS media_activity_id_idx ON public.media(activity_id);

ALTER TABLE public.institutions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clubs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.media ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "institutions_select_published" ON public.institutions;
CREATE POLICY "institutions_select_published" ON public.institutions FOR SELECT TO authenticated USING (status = 'published');
DROP POLICY IF EXISTS "institutions_insert_staff" ON public.institutions;
CREATE POLICY "institutions_insert_staff" ON public.institutions FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "institutions_update_staff" ON public.institutions;
CREATE POLICY "institutions_update_staff" ON public.institutions FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin'))) WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "institutions_delete_staff" ON public.institutions;
CREATE POLICY "institutions_delete_staff" ON public.institutions FOR DELETE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));

DROP POLICY IF EXISTS "clubs_select_published" ON public.clubs;
CREATE POLICY "clubs_select_published" ON public.clubs FOR SELECT TO authenticated USING (status = 'published');
DROP POLICY IF EXISTS "clubs_insert_staff" ON public.clubs;
CREATE POLICY "clubs_insert_staff" ON public.clubs FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "clubs_update_staff" ON public.clubs;
CREATE POLICY "clubs_update_staff" ON public.clubs FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin'))) WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "clubs_delete_staff" ON public.clubs;
CREATE POLICY "clubs_delete_staff" ON public.clubs FOR DELETE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));

DROP POLICY IF EXISTS "posts_select_published" ON public.posts;
CREATE POLICY "posts_select_published" ON public.posts FOR SELECT TO authenticated USING (status = 'published');
DROP POLICY IF EXISTS "posts_insert_staff" ON public.posts;
CREATE POLICY "posts_insert_staff" ON public.posts FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "posts_update_staff" ON public.posts;
CREATE POLICY "posts_update_staff" ON public.posts FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin'))) WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "posts_delete_staff" ON public.posts;
CREATE POLICY "posts_delete_staff" ON public.posts FOR DELETE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));

DROP POLICY IF EXISTS "media_select_published" ON public.media;
CREATE POLICY "media_select_published" ON public.media FOR SELECT TO authenticated USING (
  (post_id IS NOT NULL AND EXISTS (SELECT 1 FROM public.posts WHERE posts.id = media.post_id AND posts.status = 'published'))
  OR (activity_id IS NOT NULL AND EXISTS (SELECT 1 FROM public.activities WHERE activities.id = media.activity_id AND activities.status = 'published'))
);
DROP POLICY IF EXISTS "media_insert_staff" ON public.media;
CREATE POLICY "media_insert_staff" ON public.media FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "media_update_staff" ON public.media;
CREATE POLICY "media_update_staff" ON public.media FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin'))) WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "media_delete_staff" ON public.media;
CREATE POLICY "media_delete_staff" ON public.media FOR DELETE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
