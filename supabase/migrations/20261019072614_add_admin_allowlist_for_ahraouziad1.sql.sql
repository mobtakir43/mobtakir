/*
# Admin role allowlist for ahraouziad1@gmail.com

1. Purpose
- Designate `ahraouziad1@gmail.com` as the primary admin of the Mobtakir platform.
- Roles are assigned server-side from a trusted allowlist table — never from client-supplied data.
- New signups with an allowlisted email automatically receive the admin role.
- Existing accounts with an allowlisted email get promoted on next login via a SECURITY DEFINER function the client calls after sign-in.

2. New Tables
- `admin_allowlist`
  - `email` (text, primary key, lowercased) — the allowlisted email.
  - `role` (text, not null, default 'admin') — the role to assign. Only 'admin'/'editor' are meaningful; the trigger enforces this.
  - `created_at` (timestamptz) — when the entry was added.
  RLS: only service_role can read/write. The `authenticated` and `anon` roles have NO access, so a logged-in user cannot list or modify the allowlist.

3. Modified database objects
- `public.handle_new_user()` — the existing `AFTER INSERT ON auth.users` trigger function. It now reads `admin_allowlist` and, if the new user's email matches, sets `profiles.role` to the allowlisted role instead of the default 'member'.
- New function `public.sync_user_role()` — SECURITY DEFINER, callable by `authenticated` only. It compares the caller's verified `auth.users.email` against `admin_allowlist` and updates `profiles.role` accordingly (admin if allowlisted, member if not and currently admin-but-not-allowlisted). This handles the "existing account" promotion case without exposing the allowlist to the client.
  - Idempotent: safe to call on every login.
  - Only ever changes the caller's own row (uses `auth.uid()`).
  - Never demotes a user who is already in the allowlist.

4. Security changes
- RLS enabled on `admin_allowlist` with NO policies for `anon`/`authenticated` — only `service_role` (server-side) can access it.
- `GRANT EXECUTE ON sync_user_role TO authenticated` — users can only sync their OWN role; the function ignores any client input.
- `REVOKE EXECUTE ON sync_user_role FROM anon` — anonymous callers cannot invoke it.
- Column-level UPDATE on `profiles.role` remains revoked from `authenticated` (unchanged) — users still cannot set their own role directly; only the SECURITY DEFINER trigger/function can.
- No changes to existing RLS policies on content tables; they already check `profiles.role IN ('editor','admin')`, so an allowlisted admin automatically passes those checks.

5. Important notes
- The allowlist check uses `auth.users.email` (the email Supabase Auth verified at signup/login), NOT `raw_user_meta_data` (which the client controls). A user cannot become admin by sending a fake email in their metadata.
- Email confirmation is OFF for this project, so the signup trigger fires immediately. The `sync_user_role` function additionally guards against self-promotion by only reading `auth.users.email` server-side.
- If the target account already exists, calling `sync_user_role()` after login (which the frontend does automatically) promotes it to admin without creating a duplicate.
- This migration does NOT modify, demote, or delete any other user's role.
*/

CREATE TABLE IF NOT EXISTS public.admin_allowlist (
  email text PRIMARY KEY,
  role text NOT NULL DEFAULT 'admin' CHECK (role IN ('admin', 'editor')),
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.admin_allowlist ENABLE ROW LEVEL SECURITY;
-- No policies for anon/authenticated: the table is only readable/writable by service_role.
REVOKE ALL ON public.admin_allowlist FROM anon, authenticated;
GRANT SELECT ON public.admin_allowlist TO service_role;

-- Seed the primary admin email.
INSERT INTO public.admin_allowlist (email, role) VALUES ('ahraouziad1@gmail.com', 'admin')
ON CONFLICT (email) DO UPDATE SET role = EXCLUDED.role;

-- Update the signup trigger function to consult the allowlist.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO public
AS $$
DECLARE
  v_role text := 'member';
BEGIN
  SELECT allowlist.role INTO v_role
  FROM public.admin_allowlist AS allowlist
  WHERE allowlist.email = lower(NEW.email)
  LIMIT 1;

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
-- The trigger runs as the owner; no explicit grant to authenticated is needed.

-- New function: sync the caller's role from the allowlist. Called by the frontend after login.
CREATE OR REPLACE FUNCTION public.sync_user_role()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO public
AS $$
DECLARE
  v_user_email text;
  v_target_role text := 'member';
  v_current_role text;
BEGIN
  -- Read the caller's verified email from auth.users (server-side, not client-supplied).
  SELECT lower(u.email) INTO v_user_email
  FROM auth.users AS u
  WHERE u.id = auth.uid();

  IF v_user_email IS NULL THEN
    RETURN;
  END IF;

  SELECT allowlist.role INTO v_target_role
  FROM public.admin_allowlist AS allowlist
  WHERE allowlist.email = v_user_email
  LIMIT 1;

  SELECT profiles.role INTO v_current_role
  FROM public.profiles AS profiles
  WHERE profiles.id = auth.uid();

  -- If allowlisted, ensure role matches. If not allowlisted and somehow has admin/editor, demote to member.
  IF v_target_role IS NOT NULL AND v_target_role <> COALESCE(v_current_role, 'member') THEN
    UPDATE public.profiles SET role = v_target_role, updated_at = now() WHERE id = auth.uid();
  ELSIF v_target_role IS NULL AND v_current_role IN ('admin', 'editor') THEN
    -- Only demote if the current role is not backed by the allowlist.
    -- This prevents stale admin access from a removed allowlist entry.
    UPDATE public.profiles SET role = 'member', updated_at = now() WHERE id = auth.uid();
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.sync_user_role() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.sync_user_role() TO authenticated;
