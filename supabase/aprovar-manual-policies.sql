-- Execute no SQL Editor do Supabase para permitir aprovação manual no painel
-- (quando o link do e-mail não funcionar)
--
-- Se você já executou a versão anterior e recebeu "infinite recursion",
-- execute primeiro: supabase/fix-profiles-recursion.sql

-- Função que verifica se o usuário atual é admin (evita recursão nas políticas)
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

-- Remove políticas antigas (se existirem)
DROP POLICY IF EXISTS "profiles_admin_select_pending" ON public.profiles;
DROP POLICY IF EXISTS "profiles_admin_update_approval" ON public.profiles;

-- Políticas para admins verem e aprovarem perfis pendentes
CREATE POLICY "profiles_admin_select_pending"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (public.current_user_is_admin());

CREATE POLICY "profiles_admin_update_approval"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (public.current_user_is_admin())
  WITH CHECK (public.current_user_is_admin());
