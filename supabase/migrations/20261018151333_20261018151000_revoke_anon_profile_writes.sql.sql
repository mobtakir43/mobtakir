/*
# Defense-in-depth: revoke anon write privileges on profiles
The anon role retained UPDATE/DELETE on profiles from the initial migration.
RLS blocks anon from accessing any rows (no TO anon policy exists), but
revoking the table-level privileges eliminates any risk if a policy is
accidentally added later.
*/
REVOKE UPDATE, DELETE, INSERT ON public.profiles FROM anon;
