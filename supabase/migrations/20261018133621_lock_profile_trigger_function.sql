/*
# Lock the profile trigger function

1. Security fix
- Revoke direct execution of `public.handle_new_user()` from the `public`, `anon`, and `authenticated` roles.
- Keep the function available to the database trigger that creates profiles automatically.

2. Important notes
- This changes only function execution privileges.
- The signup flow and automatic profile creation remain unchanged.
*/

REVOKE EXECUTE ON FUNCTION public.handle_new_user() FROM PUBLIC, anon, authenticated;
