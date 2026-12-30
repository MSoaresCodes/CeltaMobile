ALTER TABLE public.enterprises
  ADD COLUMN pay_all_modules boolean NOT NULL DEFAULT false;

-- Count each scope separately. Never combine permissions across branches.
UPDATE public.enterprises
SET pay_all_modules = true
WHERE id IN (
  SELECT enterprise_id
  FROM public.module_permissions
  WHERE is_enabled
  GROUP BY enterprise_id, sub_enterprise_id_from_erp
  HAVING count(DISTINCT module_id) >= 10
);

CREATE OR REPLACE FUNCTION public.get_enabled_modules_for_enterprise(p_enterprise_name text)
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
AS $function$
SELECT
  -- Level 1: Aggregate all sub-enterprise objects into a single JSON array.
  jsonb_agg(
    jsonb_build_object(
      'id_from_erp', se.id_from_erp,
      'cnpj_number', se.cnpj_number,
      'name', se.name,

      -- Level 2: For each sub-enterprise, create an array of its enabled module keys.
      'enabled_modules', COALESCE(
        (
          SELECT
            jsonb_agg(m.module_key)
          FROM
            public.modules m
          -- This WHERE clause contains the critical permission logic
          WHERE e.pay_all_modules OR (
            -- This subquery finds the most specific permission (true or false)
            -- for this sub-enterprise and module, defaulting to false if none is found.
            COALESCE(
              (
                SELECT mp.is_enabled
                FROM public.module_permissions mp
                WHERE mp.enterprise_id = e.id AND mp.module_id = m.id
                  AND (mp.sub_enterprise_id_from_erp = se.id_from_erp OR mp.sub_enterprise_id_from_erp IS NULL)
                ORDER BY mp.sub_enterprise_id_from_erp DESC NULLS LAST
                LIMIT 1
              ),
              false
            )
          ) = true -- We only include the module in the list if the final result is TRUE.
        ),
        '[]'::jsonb
      )
    )
  )
FROM
  public.enterprises e
  -- Join to get all sub-enterprises for the given enterprise name
  JOIN public.sub_enterprises se ON e.id = se.enterprise_id
WHERE
  e.name = p_enterprise_name;
$function$;

CREATE OR REPLACE FUNCTION public.get_enterprise_by_name(p_enterprise_name text)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
  result_json JSONB;
BEGIN
  SELECT
    jsonb_build_object(
      'id', e.id,
      'name', e.name,
      -- Updated: renamed base_url and added optional URL fields
      'remote_http_url', e.remote_http_url,
      'remote_https_url', e.remote_https_url,
      'local_http_url', e.local_http_url,
      'local_https_url', e.local_https_url,
      'sub_enterprises', COALESCE(
        (
          SELECT
            jsonb_agg(
              jsonb_build_object(
                'id', NULL,
                'id_from_erp', se.id_from_erp,
                'name', se.name,
                'cnpj_number', se.cnpj_number,
                'personalized_code', se.personalized_code,

                -- Nested aggregation for enabled modules
                'enabled_modules', COALESCE(
                  (
                    SELECT jsonb_agg(m.module_key)
                    FROM public.modules m
                    WHERE e.pay_all_modules OR (
                      COALESCE(
                        (
                          SELECT mp.is_enabled
                          FROM public.module_permissions mp
                          WHERE mp.enterprise_id = e.id
                            AND mp.module_id = m.id
                            AND (mp.sub_enterprise_id_from_erp = se.id_from_erp OR mp.sub_enterprise_id_from_erp IS NULL)
                          ORDER BY mp.sub_enterprise_id_from_erp DESC NULLS LAST
                          LIMIT 1
                        ),
                        false
                      )
                    ) = true
                  ),
                  '[]'::jsonb
                )
              )
            )
          FROM public.sub_enterprises se
          WHERE se.enterprise_id = e.id
        ),
        '[]'::jsonb
      )
    )
  INTO result_json
  FROM public.enterprises e
  WHERE e.name = p_enterprise_name
  LIMIT 1;

  RETURN result_json;
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_enterprise_permissions(p_enterprise_id bigint DEFAULT NULL::bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
  result_json JSONB;
BEGIN
  SELECT
    jsonb_agg(
      jsonb_build_object(
        'id', e.id,
        'name', e.name,
            'pay_all_modules', e.pay_all_modules,
        -- New URL properties replacing base_url
        'remote_http_url', e.remote_http_url,
        'remote_https_url', e.remote_https_url,
        'local_http_url', e.local_http_url,
        'local_https_url', e.local_https_url,

        'global_enabled_modules', COALESCE(
          (
            SELECT
              jsonb_agg(
                jsonb_build_object(
                  'id', m.id,
                  'module_key', m.module_key,
                  'name', m.name,
                  'is_enabled', mp.is_enabled,
                  'is_defined_at_cnpj_level', false
                )
              )
            FROM
              public.modules m
              LEFT JOIN public.module_permissions mp ON mp.module_id = m.id
              AND mp.enterprise_id = e.id
              AND mp.sub_enterprise_id_from_erp IS NULL
          ),
          '[]'::jsonb
        ),
        'sub_enterprises', (
          SELECT
            jsonb_agg(
              jsonb_build_object(
                'id', se.id_from_erp,
                'name', se.name,
                'cnpj_number', se.cnpj_number,
                'personalized_code', se.personalized_code,
                'modules', (
                  SELECT
                    jsonb_agg(
                      jsonb_build_object(
                        'id', m.id,
                        'module_key', m.module_key,
                        'name', m.name,
                        'is_enabled', mp_specific.is_enabled,
                        'is_defined_at_cnpj_level', (mp_specific.id IS NOT NULL)
                      )
                    )
                  FROM
                    public.modules m
                    LEFT JOIN public.module_permissions mp_specific
                      ON mp_specific.module_id = m.id
                      AND mp_specific.sub_enterprise_enterprise_id = se.enterprise_id
                      AND mp_specific.sub_enterprise_id_from_erp = se.id_from_erp
                )
              )
            )
          FROM public.sub_enterprises se
          WHERE se.enterprise_id = e.id
        )
      )
    )
  INTO result_json
  FROM
    public.enterprises e
  WHERE
    p_enterprise_id IS NULL OR e.id = p_enterprise_id;

  RETURN result_json;
END;
$function$;

-- Replace the signature to avoid ambiguous calls from older clients.
DROP FUNCTION public.update_module_permission(bigint, text, jsonb, text, text, text);

CREATE OR REPLACE FUNCTION public.update_module_permission(p_enterprise_id bigint, p_remote_http_url text, p_permissions_payload jsonb, p_remote_https_url text DEFAULT NULL::text, p_local_http_url text DEFAULT NULL::text, p_local_https_url text DEFAULT NULL::text, p_pay_all_modules boolean DEFAULT NULL)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path = ''
AS $function$
DECLARE
  permission_change JSONB;
  v_module_id BIGINT;
  v_is_enabled BOOLEAN;
  v_sub_enterprise_id_from_erp BIGINT;
  v_pay_all_modules boolean;
BEGIN
  -- Legacy clients omit the flag. Only the enterprise manager admin can set it.
  IF p_pay_all_modules IS NOT NULL
     AND (auth.jwt()->>'role') IS DISTINCT FROM 'service_role'
     AND NOT EXISTS (
         SELECT 1 FROM auth.users
         WHERE id = auth.uid()
           AND lower(email) = 'admin@celtaware.com.br'
           AND email_confirmed_at IS NOT NULL
     ) THEN
      RAISE EXCEPTION 'Administrator required' USING ERRCODE = '42501';
  END IF;

  UPDATE public.enterprises
  SET
    remote_http_url = p_remote_http_url,
    remote_https_url = p_remote_https_url,
    local_http_url = p_local_http_url,
    local_https_url = p_local_https_url,
    pay_all_modules = COALESCE(p_pay_all_modules, pay_all_modules)
  WHERE id = p_enterprise_id
  RETURNING pay_all_modules INTO v_pay_all_modules;

  -- Protect saved overrides even when a legacy client submits a payload.
  IF v_pay_all_modules THEN
      RETURN;
  END IF;

  -- 2. Loop through the permissions payload to update individual module access
  FOR permission_change IN SELECT * FROM jsonb_array_elements(p_permissions_payload)
  LOOP
    v_module_id := (permission_change->>'module_id')::BIGINT;
    v_sub_enterprise_id_from_erp := (permission_change->>'sub_enterprise_id')::BIGINT;
    v_is_enabled := (permission_change->>'is_enabled')::BOOLEAN;

    -- Case 1: Specific permission for a single CNPJ (sub-enterprise)
    IF v_sub_enterprise_id_from_erp IS NOT NULL THEN

      -- Delete custom override if enabled is NULL (inherit behavior)
      IF v_is_enabled IS NULL THEN
        DELETE FROM public.module_permissions
        WHERE
          enterprise_id = p_enterprise_id AND
          module_id = v_module_id AND
          sub_enterprise_id_from_erp = v_sub_enterprise_id_from_erp;

      -- Upsert the specific value
      ELSE
        INSERT INTO public.module_permissions (
          enterprise_id,
          module_id,
          sub_enterprise_enterprise_id,
          sub_enterprise_id_from_erp,
          is_enabled
        )
        VALUES (
          p_enterprise_id,
          v_module_id,
          p_enterprise_id,
          v_sub_enterprise_id_from_erp,
          v_is_enabled
        )
        ON CONFLICT (enterprise_id, module_id, sub_enterprise_id_from_erp)
        DO UPDATE SET is_enabled = EXCLUDED.is_enabled;
      END IF;

    -- Case 2: Global permission for the whole enterprise
    ELSE
      INSERT INTO public.module_permissions (
        enterprise_id,
        module_id,
        sub_enterprise_enterprise_id,
        sub_enterprise_id_from_erp,
        is_enabled
      )
      VALUES (p_enterprise_id, v_module_id, NULL, NULL, v_is_enabled)
      ON CONFLICT (enterprise_id, module_id) WHERE (sub_enterprise_id_from_erp IS NULL)
      DO UPDATE SET is_enabled = EXCLUDED.is_enabled;
    END IF;
  END LOOP;
END;
$function$;
