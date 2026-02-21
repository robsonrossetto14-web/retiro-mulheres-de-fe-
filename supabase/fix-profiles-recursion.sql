-- Corrige recursão infinita nas políticas de profiles
-- Execute no SQL Editor do Supabase

-- 1. Remove as políticas que causam recursão
DROP POLICY IF EXISTS "profiles_admin_select_pending" ON public.profiles;
DROP POLICY IF EXISTS "profiles_admin_update_approval" ON public.profiles;

-- 2. Cria função que verifica se o usuário atual é admin (bypassa RLS)
CREATE OR REPLACE FUNCTION public.current_user_is_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid()
      AND role = 'admin'
      AND approval_status = 'approved'
  );
$$;

-- 3. Recria as políticas usando a função (evita recursão)
CREATE POLICY "profiles_admin_select_pending"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (public.current_user_is_admin());

CREATE POLICY "profiles_admin_update_approval"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (public.current_user_is_admin())
  WITH CHECK (public.current_user_is_admin());
