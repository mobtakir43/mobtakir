/*
# Fix handle_new_user NULL role for non-allowlisted users

1. Purpose
- The previous version of `handle_new_user` declared `v_role text := 'member'` but `SELECT allowlist.role INTO v_role` overwrote it with NULL when the email was not in the allowlist, causing the INSERT to fail with a NOT NULL violation on `profiles.role`.
- This fix defaults `v_role` back to 'member' after the allowlist lookup when no match is found.

2. Modified database object
- `public.handle_new_user()` — same trigger function, same SECURITY DEFINER, same allowlist logic. Only the NULL-handling around `v_role` changes.
*/

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO public
AS $$
DECLARE
  v_role text;
BEGIN
  SELECT allowlist.role INTO v_role
  FROM public.admin_allowlist AS allowlist
  WHERE allowlist.email = lower(NEW.email)
  LIMIT 1;

  IF v_role IS NULL THEN
    v_role := 'member';
  END IF;

  INSERT INTO public.profiles (id, full_name, contact, role)
  VALUES (
    NEW.id,
    COALESCE(NULLIF(trim(NEW.raw_user_meta_data ->> 'full_name'), ''), 'مستخدم مُبْتَكِر'),
    COALESCE(NEW.email, NEW.phone, ''),
    v_role
  )
  ON CONFLICT (id) DO UPDATE
  SET role = public.profiles.role,
      full_name = COALESCE(NULLIF(trim(public.profiles.full_name), ''), EXCLUDED.full_name),
      contact = COALESCE(NULLIF(trim(public.profiles.contact), ''), EXCLUDED.contact);
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.handle_new_user() FROM PUBLIC, anon;
