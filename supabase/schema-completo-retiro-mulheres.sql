-- =============================================================================
-- SCRIPT SQL COMPLETO - RETIRO DAS MULHERES
-- =============================================================================
-- Este script cria todas as tabelas, colunas, índices, políticas RLS e triggers
-- necessários para clonar o banco de dados em um novo projeto Supabase.
--
-- INSTRUÇÕES:
-- 1. Crie um novo projeto no Supabase
-- 2. No SQL Editor, execute este script completo
-- 3. Atualize a URL no trigger notify_registration_confirmation (busque por
--    'YOUR_SUPABASE_URL' e substitua pelo URL do seu projeto)
-- 4. Configure as variáveis de ambiente das Edge Functions (send-email, etc.)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. TABELA profiles (perfis de usuário - estende auth.users)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email text UNIQUE NOT NULL,
  full_name text,
  role text NOT NULL DEFAULT 'participant' CHECK (role IN ('admin', 'participant')),
  approval_status text NOT NULL DEFAULT 'pending' CHECK (approval_status IN ('pending', 'approved', 'rejected')),
  approved_at timestamptz,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Políticas RLS para profiles (evitam recursão)
DROP POLICY IF EXISTS "Users can create own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can view own profile" ON public.profiles;
DROP POLICY IF EXISTS "Admin users can view all profiles" ON public.profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
DROP POLICY IF EXISTS "Admin users can update any profile" ON public.profiles;
DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;

CREATE POLICY "profiles_select_own"
  ON public.profiles FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

CREATE POLICY "profiles_insert_own"
  ON public.profiles FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

CREATE POLICY "profiles_update_own"
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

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

-- -----------------------------------------------------------------------------
-- 2. TABELA retreats (retiros)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.retreats (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  date date NOT NULL,
  end_date date,
  location text NOT NULL,
  address text NOT NULL,
  what_to_bring text,
  payment_instructions text,
  shirt_sizes jsonb DEFAULT '["P", "M", "G", "GG", "XG"]'::jsonb,
  instagram_handle text,
  whatsapp_group_link text,
  share_link text UNIQUE NOT NULL,
  price numeric(10,2),
  max_slots integer,
  created_by uuid REFERENCES public.profiles(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  is_active boolean DEFAULT true,
  CONSTRAINT retreats_max_slots_positive_chk CHECK (max_slots IS NULL OR max_slots > 0)
);

ALTER TABLE public.retreats ENABLE ROW LEVEL SECURITY;

-- Políticas RLS para retreats
DROP POLICY IF EXISTS "Admin users can view all retreats" ON public.retreats;
DROP POLICY IF EXISTS "Public can view active retreats" ON public.retreats;
DROP POLICY IF EXISTS "Admin users can create retreats" ON public.retreats;
DROP POLICY IF EXISTS "Admin users can update retreats" ON public.retreats;
DROP POLICY IF EXISTS "Admin users can delete retreats" ON public.retreats;
DROP POLICY IF EXISTS "public_can_view_retreats" ON public.retreats;
DROP POLICY IF EXISTS "authenticated_can_view_retreats" ON public.retreats;
DROP POLICY IF EXISTS "retreat_creator_can_update" ON public.retreats;
DROP POLICY IF EXISTS "authenticated_can_create_retreat" ON public.retreats;

CREATE POLICY "public_can_view_retreats"
  ON public.retreats FOR SELECT
  TO anon
  USING (is_active = true);

CREATE POLICY "authenticated_can_view_retreats"
  ON public.retreats FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "authenticated_can_create_retreat"
  ON public.retreats FOR INSERT
  TO authenticated
  WITH CHECK (created_by = auth.uid());

CREATE POLICY "retreat_creator_can_update"
  ON public.retreats FOR UPDATE
  TO authenticated
  USING (created_by = auth.uid())
  WITH CHECK (created_by = auth.uid());

CREATE POLICY "Admin users can delete retreats"
  ON public.retreats FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid()
        AND profiles.role = 'admin'
    )
  );

-- Índices para retreats
CREATE INDEX IF NOT EXISTS idx_retreats_share_link ON public.retreats(share_link);
CREATE INDEX IF NOT EXISTS idx_retreats_active ON public.retreats(is_active);

-- -----------------------------------------------------------------------------
-- 3. TABELA registrations (inscrições)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.registrations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  retreat_id uuid NOT NULL REFERENCES public.retreats(id) ON DELETE CASCADE,
  full_name text NOT NULL,
  phone text NOT NULL,
  email text NOT NULL,
  date_of_birth date,
  parish text NOT NULL,
  has_health_issue boolean DEFAULT false,
  health_issue_details text,
  shirt_size text NOT NULL,
  emergency_contact_name text NOT NULL,
  emergency_contact_phone text NOT NULL,
  payment_status text DEFAULT 'pending' CHECK (payment_status IN ('pending', 'link_sent', 'paid')),
  payment_link text,
  whatsapp_group_link text,
  terms_accepted boolean NOT NULL DEFAULT false,
  terms_accepted_at timestamptz,
  registered_at timestamptz DEFAULT now(),
  payment_confirmed_at timestamptz
);

ALTER TABLE public.registrations ENABLE ROW LEVEL SECURITY;

-- Políticas RLS para registrations
DROP POLICY IF EXISTS "Admin users can view all registrations" ON public.registrations;
DROP POLICY IF EXISTS "Public can create registrations for active retreats" ON public.registrations;
DROP POLICY IF EXISTS "Admin users can update registrations" ON public.registrations;
DROP POLICY IF EXISTS "Admin users can delete registrations" ON public.registrations;
DROP POLICY IF EXISTS "public_can_create_registration" ON public.registrations;
DROP POLICY IF EXISTS "authenticated_can_create_registration" ON public.registrations;
DROP POLICY IF EXISTS "authenticated_can_insert_registration_active_retreat" ON public.registrations;
DROP POLICY IF EXISTS "public_can_insert_registration_active_retreat" ON public.registrations;
DROP POLICY IF EXISTS "public_can_create_registration" ON public.registrations;
DROP POLICY IF EXISTS "authenticated_can_view_registrations" ON public.registrations;
DROP POLICY IF EXISTS "authenticated_can_update_registration" ON public.registrations;

CREATE POLICY "public_can_insert_registration_active_retreat"
  ON public.registrations FOR INSERT
  TO anon
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.retreats
      WHERE retreats.id = registrations.retreat_id
        AND retreats.is_active = true
    )
  );

CREATE POLICY "authenticated_can_insert_registration_active_retreat"
  ON public.registrations FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.retreats
      WHERE retreats.id = registrations.retreat_id
        AND retreats.is_active = true
    )
  );

CREATE POLICY "authenticated_can_view_registrations"
  ON public.registrations FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "authenticated_can_update_registration"
  ON public.registrations FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Admin users can delete registrations"
  ON public.registrations FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid()
        AND profiles.role = 'admin'
    )
  );

-- Índices para registrations
CREATE INDEX IF NOT EXISTS idx_registrations_retreat ON public.registrations(retreat_id);
CREATE INDEX IF NOT EXISTS idx_registrations_payment_status ON public.registrations(payment_status);

-- -----------------------------------------------------------------------------
-- 4. TABELA account_approval_tokens (tokens de aprovação de conta)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.account_approval_tokens (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  email text NOT NULL,
  full_name text,
  token_hash text NOT NULL UNIQUE,
  expires_at timestamptz NOT NULL,
  consumed_at timestamptz
);

CREATE INDEX IF NOT EXISTS account_approval_tokens_user_id_idx
  ON public.account_approval_tokens(user_id);

CREATE INDEX IF NOT EXISTS account_approval_tokens_expires_at_idx
  ON public.account_approval_tokens(expires_at);

ALTER TABLE public.account_approval_tokens ENABLE ROW LEVEL SECURITY;
-- Sem políticas: apenas service_role (Edge Functions) acessa esta tabela

-- -----------------------------------------------------------------------------
-- 5. TABELA email_delivery_attempts (auditoria de envio de e-mails)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.email_delivery_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  action text NOT NULL,
  to_email text NOT NULL,
  origin text,
  http_status integer,
  provider_status integer,
  provider_ack_received boolean,
  provider_details text,
  error text,
  details text
);

CREATE INDEX IF NOT EXISTS email_delivery_attempts_created_at_idx
  ON public.email_delivery_attempts (created_at DESC);

ALTER TABLE public.email_delivery_attempts ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Admin users can view email delivery attempts" ON public.email_delivery_attempts;
CREATE POLICY "Admin users can view email delivery attempts"
  ON public.email_delivery_attempts FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE profiles.id = auth.uid()
        AND profiles.role = 'admin'
    )
  );

-- -----------------------------------------------------------------------------
-- 6. CONFIG: URL do projeto (para o trigger de e-mail)
-- -----------------------------------------------------------------------------
-- Após executar o script, rode:
--   INSERT INTO public.app_config (key, value) VALUES ('supabase_url', 'https://SEU-PROJECT-REF.supabase.co')
--   ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.app_config (
  key text PRIMARY KEY,
  value text NOT NULL
);

-- -----------------------------------------------------------------------------
-- 7. TRIGGER: Envio automático de e-mail de confirmação ao inserir inscrição
-- -----------------------------------------------------------------------------

CREATE EXTENSION IF NOT EXISTS pg_net WITH SCHEMA extensions;

CREATE OR REPLACE FUNCTION public.notify_registration_confirmation()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_retreat_name text;
  v_retreat_date text;
  v_retreat_end_date text;
  v_location text;
  v_instagram_handle text;
  v_supabase_url text;
BEGIN
  IF NEW.email IS NULL OR btrim(NEW.email) = '' THEN
    RETURN NEW;
  END IF;

  SELECT
    r.name,
    to_char(r.date, 'DD/MM/YYYY'),
    CASE
      WHEN r.end_date IS NULL THEN NULL
      ELSE to_char(r.end_date, 'DD/MM/YYYY')
    END,
    r.location,
    r.instagram_handle
  INTO
    v_retreat_name,
    v_retreat_date,
    v_retreat_end_date,
    v_location,
    v_instagram_handle
  FROM public.retreats r
  WHERE r.id = NEW.retreat_id;

  IF v_retreat_name IS NULL THEN
    RETURN NEW;
  END IF;

  SELECT value INTO v_supabase_url FROM public.app_config WHERE key = 'supabase_url';
  IF v_supabase_url IS NULL OR btrim(v_supabase_url) = '' THEN
    RETURN NEW;
  END IF;

  PERFORM net.http_post(
    url := rtrim(v_supabase_url, '/') || '/functions/v1/send-email',
    headers := jsonb_build_object(
      'Content-Type', 'application/json'
    ),
    body := jsonb_build_object(
      'action', 'registration_confirmation',
      'to', lower(btrim(NEW.email)),
      'participantName', NEW.full_name,
      'retreatName', v_retreat_name,
      'retreatDate', v_retreat_date,
      'retreatEndDate', v_retreat_end_date,
      'location', v_location,
      'instagramHandle', v_instagram_handle
    )
  );

  RETURN NEW;
EXCEPTION
  WHEN OTHERS THEN
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_notify_registration_confirmation ON public.registrations;

CREATE TRIGGER trg_notify_registration_confirmation
AFTER INSERT ON public.registrations
FOR EACH ROW
EXECUTE FUNCTION public.notify_registration_confirmation();

-- -----------------------------------------------------------------------------
-- 8. TRIGGER: Criar perfil automaticamente ao cadastrar usuário (auth)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role, approval_status)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email),
    'participant',
    'pending'
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- =============================================================================
-- FIM DO SCRIPT
-- =============================================================================
-- Próximos passos após executar:
--
-- 1. Configurar URL do projeto (para envio de e-mails):
--    INSERT INTO public.app_config (key, value) VALUES ('supabase_url', 'https://SEU-PROJECT-REF.supabase.co')
--    ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;
--
-- 2. Aprovar o primeiro administrador:
--    UPDATE public.profiles SET role = 'admin', approval_status = 'approved', approved_at = now()
--    WHERE email = 'seu-email@exemplo.com';
--
-- 3. Implantar Edge Functions: send-email, request-account-approval, approve-account
--
-- 4. Configurar secrets do Supabase (SMTP, ADMIN_APPROVAL_EMAIL, etc.)
-- =============================================================================
