/*
# Add the admin dashboard data service

1. Purpose
- Add one protected database function for the administration dashboard.
- Return account summaries and platform statistics in one request so the dashboard stays consistent and fast.

2. Returned account information
- `id`: account identifier.
- `full_name`: display name.
- `contact`: the contact value stored for the account.
- `avatar_path`: stored avatar reference, when present.
- `interests`: selected interests.
- `points`: current learning points.
- `role`: member, editor, or admin.
- `created_at`: account creation date.
- Passwords and authentication secrets are never returned.

3. Returned statistics
- Total accounts and counts by role.
- Total points.
- Completed lessons, quiz attempts, projects, and certificates.

4. Security
- The function runs with database-owner privileges only to aggregate rows that normal users cannot read.
- It checks the caller's protected profile role inside the database and allows only `admin` accounts.
- Anonymous callers and non-admin authenticated callers cannot execute the function.
- The function uses a fixed `public` search path to prevent object-shadowing attacks.
*/

CREATE OR REPLACE FUNCTION public.get_admin_dashboard()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  dashboard jsonb;
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM public.profiles
    WHERE id = auth.uid()
      AND role = 'admin'
  ) THEN
    RAISE EXCEPTION 'Not authorized';
  END IF;

  SELECT jsonb_build_object(
    'users', COALESCE((
      SELECT jsonb_agg(
        jsonb_build_object(
          'id', p.id,
          'full_name', p.full_name,
          'contact', p.contact,
          'avatar_path', p.avatar_path,
          'interests', p.interests,
          'points', p.points,
          'role', p.role,
          'created_at', p.created_at
        )
        ORDER BY p.created_at DESC
      )
      FROM public.profiles AS p
    ), '[]'::jsonb),
    'stats', jsonb_build_object(
      'total_users', (SELECT COUNT(*)::int FROM public.profiles),
      'members', (SELECT COUNT(*)::int FROM public.profiles WHERE role = 'member'),
      'editors', (SELECT COUNT(*)::int FROM public.profiles WHERE role = 'editor'),
      'admins', (SELECT COUNT(*)::int FROM public.profiles WHERE role = 'admin'),
      'total_points', (SELECT COALESCE(SUM(points), 0) FROM public.profiles),
      'completed_lessons', (SELECT COUNT(*)::int FROM public.lesson_progress WHERE completed = true),
      'quiz_attempts', (SELECT COUNT(*)::int FROM public.quiz_attempts),
      'projects', (SELECT COUNT(*)::int FROM public.projects),
      'certificates', (SELECT COUNT(*)::int FROM public.certificates)
    )
  ) INTO dashboard;

  RETURN dashboard;
END;
$$;

REVOKE EXECUTE ON FUNCTION public.get_admin_dashboard() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_admin_dashboard() TO authenticated;