-- Permite que admins vejam e aprovem perfis pendentes (para aprovação manual no painel)
-- Usa função SECURITY DEFINER para evitar recursão infinita nas políticas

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

CREATE POLICY "profiles_admin_select_pending"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (public.current_user_is_admin());

CREATE POLICY "profiles_admin_update_approval"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (public.current_user_is_admin())
  WITH CHECK (public.current_user_is_admin());
