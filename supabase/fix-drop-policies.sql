-- Execute este script PRIMEIRO se o script principal falhar com "policy already exists"
-- Depois execute o schema-completo-retiro-mulheres.sql

DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
