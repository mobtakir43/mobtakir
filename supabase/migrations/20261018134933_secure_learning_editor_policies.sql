/*
# Secure the learning editor area

1. Access changes
- Allow only `editor` and `admin` profiles to view draft learning content.
- Allow only those roles to create, update, and archive tracks.
- Keep ordinary learners limited to published tracks, modules, lessons, and quizzes.

2. Ownership and safety
- New track rows default `created_by` to the authenticated account.
- Existing learner progress and content are preserved.
- No client-side role value can grant editorial access because policies check the protected profile role.
*/

ALTER TABLE public.tracks ALTER COLUMN created_by SET DEFAULT auth.uid();

DROP POLICY IF EXISTS "tracks_select_published" ON public.tracks;
CREATE POLICY "tracks_select_published" ON public.tracks FOR SELECT TO authenticated USING (status = 'published' OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "tracks_insert_staff" ON public.tracks;
CREATE POLICY "tracks_insert_staff" ON public.tracks FOR INSERT TO authenticated WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "tracks_update_staff" ON public.tracks;
CREATE POLICY "tracks_update_staff" ON public.tracks FOR UPDATE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin'))) WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "tracks_delete_staff" ON public.tracks;
CREATE POLICY "tracks_delete_staff" ON public.tracks FOR DELETE TO authenticated USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));

DROP POLICY IF EXISTS "track_modules_select_published" ON public.track_modules;
CREATE POLICY "track_modules_select_published" ON public.track_modules FOR SELECT TO authenticated USING ((status = 'published' AND EXISTS (SELECT 1 FROM public.tracks WHERE tracks.id = track_modules.track_id AND tracks.status = 'published')) OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
DROP POLICY IF EXISTS "lessons_select_published" ON public.lessons;
CREATE POLICY "lessons_select_published" ON public.lessons FOR SELECT TO authenticated USING ((status = 'published' AND EXISTS (SELECT 1 FROM public.track_modules WHERE track_modules.id = lessons.module_id AND track_modules.status = 'published' AND EXISTS (SELECT 1 FROM public.tracks WHERE tracks.id = track_modules.track_id AND tracks.status = 'published'))) OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('editor', 'admin')));
