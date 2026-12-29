-- ============================================================================
-- E2E Auth Users — créés automatiquement après chaque `supabase db reset`
-- ============================================================================
-- Ce fichier est listé dans supabase/config.toml (sql_paths) et s'exécute
-- après les migrations, AVANT supabase/seed/e2e-test-data.sql.
--
-- Il crée directement les lignes dans auth.instances, auth.users et
-- auth.identities, donc plus besoin d'exécuter un script Node séparé pour
-- que les comptes E2E existent. Le mot de passe est hashé en bcrypt via
-- pgcrypto.
--
-- Comptes créés :
--   e2e-owner@test.invalid    / password123  (UUID 38d54b31-...)
--   e2e-employee@test.invalid / password123  (UUID 61636a96-...)
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
DECLARE
  v_instance_id uuid := '00000000-0000-0000-0000-000000000000'::uuid;
BEGIN
  ---------------------------------------------------------------------------
  -- Instance Supabase (requise par gotrue pour identifier le projet)
  ---------------------------------------------------------------------------
  INSERT INTO auth.instances (
    id, uuid, raw_base_config, created_at, updated_at
  ) VALUES (
    v_instance_id,
    v_instance_id,
    '{"site_url": "http://127.0.0.1:3000"}',
    now(), now()
  )
  ON CONFLICT (id) DO UPDATE SET
    raw_base_config = EXCLUDED.raw_base_config,
    updated_at = now();

  ---------------------------------------------------------------------------
  -- Owner: e2e-owner@test.invalid / password123
  ---------------------------------------------------------------------------
  IF NOT EXISTS (
    SELECT 1 FROM auth.users WHERE email = 'e2e-owner@test.invalid'
  ) THEN
    INSERT INTO auth.users (
      id, instance_id, aud, role, email, encrypted_password,
      email_confirmed_at, confirmation_token, recovery_token,
      email_change, email_change_token_new, email_change_token_current,
      reauthentication_token, raw_app_meta_data, raw_user_meta_data,
      created_at, updated_at
    ) VALUES (
      '38d54b31-2904-497f-bbac-17656e6ab6a3'::uuid,
      v_instance_id,
      'authenticated', 'authenticated',
      'e2e-owner@test.invalid',
      crypt('password123', gen_salt('bf')),
      now(),
      '', '', '', '', '', '',
      '{"provider": "email", "providers": ["email"]}',
      '{"full_name": "E2E Owner"}',
      now(), now()
    );
  ELSE
    UPDATE auth.users SET
      encrypted_password = crypt('password123', gen_salt('bf')),
      email_confirmed_at = now(),
      confirmation_token = '',
      recovery_token = '',
      email_change = '',
      email_change_token_new = '',
      email_change_token_current = '',
      reauthentication_token = '',
      raw_user_meta_data = '{"full_name": "E2E Owner"}',
      updated_at = now()
    WHERE email = 'e2e-owner@test.invalid';
  END IF;

  ---------------------------------------------------------------------------
  -- Employee: e2e-employee@test.invalid / password123
  ---------------------------------------------------------------------------
  IF NOT EXISTS (
    SELECT 1 FROM auth.users WHERE email = 'e2e-employee@test.invalid'
  ) THEN
    INSERT INTO auth.users (
      id, instance_id, aud, role, email, encrypted_password,
      email_confirmed_at, confirmation_token, recovery_token,
      email_change, email_change_token_new, email_change_token_current,
      reauthentication_token, raw_app_meta_data, raw_user_meta_data,
      created_at, updated_at
    ) VALUES (
      '61636a96-5716-4d72-8000-fa5eddd8ae31'::uuid,
      v_instance_id,
      'authenticated', 'authenticated',
      'e2e-employee@test.invalid',
      crypt('password123', gen_salt('bf')),
      now(),
      '', '', '', '', '', '',
      '{"provider": "email", "providers": ["email"]}',
      '{"full_name": "E2E Employee"}',
      now(), now()
    );
  ELSE
    UPDATE auth.users SET
      encrypted_password = crypt('password123', gen_salt('bf')),
      email_confirmed_at = now(),
      confirmation_token = '',
      recovery_token = '',
      email_change = '',
      email_change_token_new = '',
      email_change_token_current = '',
      reauthentication_token = '',
      raw_user_meta_data = '{"full_name": "E2E Employee"}',
      updated_at = now()
    WHERE email = 'e2e-employee@test.invalid';
  END IF;

  ---------------------------------------------------------------------------
  -- Identities (requises pour le login email/password via gotrue)
  ---------------------------------------------------------------------------
  INSERT INTO auth.identities (
    provider_id, user_id, identity_data, provider,
    last_sign_in_at, created_at, updated_at
  ) VALUES (
    '38d54b31-2904-497f-bbac-17656e6ab6a3',
    '38d54b31-2904-497f-bbac-17656e6ab6a3'::uuid,
    '{"sub": "38d54b31-2904-497f-bbac-17656e6ab6a3", "email": "e2e-owner@test.invalid"}',
    'email',
    now(), now(), now()
  )
  ON CONFLICT (provider_id, provider) DO UPDATE SET
    user_id = EXCLUDED.user_id,
    identity_data = EXCLUDED.identity_data,
    updated_at = now();

  INSERT INTO auth.identities (
    provider_id, user_id, identity_data, provider,
    last_sign_in_at, created_at, updated_at
  ) VALUES (
    '61636a96-5716-4d72-8000-fa5eddd8ae31',
    '61636a96-5716-4d72-8000-fa5eddd8ae31'::uuid,
    '{"sub": "61636a96-5716-4d72-8000-fa5eddd8ae31", "email": "e2e-employee@test.invalid"}',
    'email',
    now(), now(), now()
  )
  ON CONFLICT (provider_id, provider) DO UPDATE SET
    user_id = EXCLUDED.user_id,
    identity_data = EXCLUDED.identity_data,
    updated_at = now();

END $$;