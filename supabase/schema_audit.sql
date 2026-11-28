-- Read-only production diagnostic, generated from supabase/schema.sql.
-- Run in the SQL Editor of the actual SLSU production project and export all results.
-- No data or schema is changed. Do not send credentials or respondent data.

SELECT 1 AS connection_test;

SELECT current_database(), current_schema(), current_user;

SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

-- Review every policy on an application table. The repository currently grants
-- application table access to service_role and enables RLS without anon policies.
SELECT schemaname, tablename, policyname, roles, cmd, qual, with_check
FROM pg_policies
WHERE schemaname = 'public'
  AND tablename IN ('users', 'activities', 'evaluation_forms', 'evaluations', 'audit_logs', 'surveys', 'survey_responses', 'system_settings', 'website_themes', 'public_evaluation_submission_limits')
ORDER BY tablename, policyname;

-- Inventory all existing relationships, checks, indexes, and grants for comparison.
SELECT c.conrelid::regclass::text AS table_name, c.conname AS constraint_name,
       c.contype AS constraint_type, pg_get_constraintdef(c.oid) AS definition
FROM pg_constraint c
WHERE c.connamespace = 'public'::regnamespace
ORDER BY table_name, constraint_name;

SELECT schemaname, tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

SELECT table_name, grantee, privilege_type
FROM information_schema.role_table_grants
WHERE table_schema = 'public' AND grantee IN ('service_role', 'anon', 'authenticated')
ORDER BY table_name, grantee, privilege_type;

-- A zero-row result means all repository-defined tables, columns, types,
-- NOT NULL requirements, functions, primary keys, FK, unique index, RLS,
-- and service-role table grants checked below are present.
WITH expected_tables(table_name) AS (
  VALUES
    ('users'),
    ('activities'),
    ('evaluation_forms'),
    ('evaluations'),
    ('audit_logs'),
    ('surveys'),
    ('survey_responses'),
    ('system_settings'),
    ('website_themes'),
    ('public_evaluation_submission_limits')
), expected_columns(table_name, column_name, udt_name, not_null) AS (
  VALUES
    ('users', 'id', 'text', true),
    ('users', 'name', 'text', true),
    ('users', 'email', 'text', true),
    ('users', 'role', 'text', true),
    ('users', 'department', 'text', true),
    ('users', 'title', 'text', true),
    ('users', 'status', 'text', true),
    ('users', 'lastLogin', 'timestamptz', false),
    ('users', 'createdAt', 'timestamptz', false),
    ('users', '__position', 'int4', true),
    ('activities', 'id', 'text', true),
    ('activities', 'title', 'text', true),
    ('activities', 'activityType', 'text', true),
    ('activities', 'description', 'text', true),
    ('activities', 'instructions', 'text', false),
    ('activities', 'date', 'date', true),
    ('activities', 'startDate', 'date', false),
    ('activities', 'deadline', 'date', false),
    ('activities', 'venue', 'text', true),
    ('activities', 'targetBeneficiaries', 'text', true),
    ('activities', 'organizingDepartment', 'text', true),
    ('activities', 'leadCoordinator', 'text', true),
    ('activities', 'trainerOrSpeaker', 'text', true),
    ('activities', 'status', 'text', true),
    ('activities', 'surveyMode', 'text', true),
    ('activities', 'totalTargetParticipants', 'int4', true),
    ('activities', 'assignedFormId', 'text', false),
    ('activities', 'createdAt', 'timestamptz', false),
    ('activities', '__position', 'int4', true),
    ('evaluation_forms', 'id', 'text', true),
    ('evaluation_forms', 'title', 'text', true),
    ('evaluation_forms', 'description', 'text', true),
    ('evaluation_forms', 'instructions', 'text', false),
    ('evaluation_forms', 'status', 'text', true),
    ('evaluation_forms', 'publicEnabled', 'bool', true),
    ('evaluation_forms', 'expiresAt', 'date', false),
    ('evaluation_forms', 'version', 'int4', true),
    ('evaluation_forms', 'targetActivityType', 'text', false),
    ('evaluation_forms', 'activityId', 'text', false),
    ('evaluation_forms', 'targetRespondent', 'text', false),
    ('evaluation_forms', 'purpose', 'text', false),
    ('evaluation_forms', 'originalFileName', 'text', false),
    ('evaluation_forms', 'sections', 'jsonb', true),
    ('evaluation_forms', 'createdAt', 'timestamptz', true),
    ('evaluation_forms', 'updatedAt', 'timestamptz', true),
    ('evaluation_forms', '__position', 'int4', true),
    ('evaluations', 'id', 'text', true),
    ('evaluations', 'activityId', 'text', true),
    ('evaluations', 'formId', 'text', false),
    ('evaluations', 'formSnapshot', 'jsonb', false),
    ('evaluations', 'customAnswers', 'jsonb', false),
    ('evaluations', 'participantName', 'text', true),
    ('evaluations', 'participantEmail', 'text', true),
    ('evaluations', 'participantPhone', 'text', false),
    ('evaluations', 'participantCategory', 'text', true),
    ('evaluations', 'controlNumber', 'text', true),
    ('evaluations', 'verificationMethod', 'text', true),
    ('evaluations', 'coreRatings', 'jsonb', true),
    ('evaluations', 'specificRatings', 'jsonb', true),
    ('evaluations', 'meanRating', 'numeric', true),
    ('evaluations', 'comments', 'jsonb', true),
    ('evaluations', 'sentiment', 'jsonb', true),
    ('evaluations', 'submissionSource', 'text', true),
    ('evaluations', 'submittedAt', 'timestamptz', true),
    ('evaluations', 'syncedAt', 'timestamptz', false),
    ('evaluations', 'deviceInfo', 'text', true),
    ('evaluations', 'verified', 'bool', true),
    ('evaluations', 'consentAccepted', 'bool', true),
    ('evaluations', 'adminFollowUpStatus', 'text', false),
    ('evaluations', 'adminNotes', 'text', false),
    ('evaluations', '__position', 'int4', true),
    ('audit_logs', 'id', 'text', true),
    ('audit_logs', 'timestamp', 'timestamptz', true),
    ('audit_logs', 'adminName', 'text', true),
    ('audit_logs', 'action', 'text', true),
    ('audit_logs', 'resourceId', 'text', true),
    ('audit_logs', 'participantControlNumber', 'text', false),
    ('audit_logs', 'reason', 'text', true),
    ('audit_logs', 'ipAddress', 'text', false),
    ('audit_logs', 'status', 'text', false),
    ('audit_logs', '__position', 'int4', true),
    ('surveys', 'id', 'text', true),
    ('surveys', 'title', 'text', true),
    ('surveys', 'description', 'text', true),
    ('surveys', 'instructions', 'text', false),
    ('surveys', 'status', 'text', true),
    ('surveys', 'isAnonymous', 'bool', true),
    ('surveys', 'targetAudience', 'text', true),
    ('surveys', 'startDate', 'date', true),
    ('surveys', 'endDate', 'date', true),
    ('surveys', 'questions', 'jsonb', true),
    ('surveys', 'createdAt', 'timestamptz', true),
    ('surveys', '__position', 'int4', true),
    ('survey_responses', 'id', 'text', true),
    ('survey_responses', 'surveyId', 'text', true),
    ('survey_responses', 'respondentName', 'text', false),
    ('survey_responses', 'respondentEmail', 'text', false),
    ('survey_responses', 'isAnonymous', 'bool', true),
    ('survey_responses', 'answers', 'jsonb', true),
    ('survey_responses', 'submittedAt', 'timestamptz', true),
    ('survey_responses', '__position', 'int4', true),
    ('system_settings', 'id', 'text', true),
    ('system_settings', 'data', 'jsonb', true),
    ('system_settings', 'updatedAt', 'timestamptz', true),
    ('system_settings', 'version', 'int8', true),
    ('website_themes', 'id', 'text', true),
    ('website_themes', 'data', 'jsonb', true),
    ('website_themes', 'updatedAt', 'timestamptz', true),
    ('website_themes', 'version', 'int8', true),
    ('public_evaluation_submission_limits', 'rate_limit_key', 'text', true),
    ('public_evaluation_submission_limits', 'window_started_at', 'timestamptz', true),
    ('public_evaluation_submission_limits', 'request_count', 'int4', true)
), expected_indexes(index_name) AS (
  VALUES
    ('public_evaluation_submission_limits_window_idx'),
    ('evaluations_activity_id_idx'),
    ('evaluations_participant_email_idx'),
    ('survey_responses_survey_id_idx'),
    ('audit_logs_timestamp_idx'),
    ('evaluations_control_number_uidx')
), expected_functions(signature) AS (
  VALUES
    ('public.reserve_public_evaluation_submission(text,integer,integer)'),
    ('public.save_website_theme(jsonb,jsonb,bigint)'),
    ('public.save_system_settings(jsonb,jsonb,bigint)'),
    ('public.load_application_configuration()'),
    ('public.create_application_profile()'),
    ('public.save_app_snapshot(jsonb)'),
    ('public.load_app_snapshot()')
)
SELECT 'missing_table' AS issue, 'public.' || t.table_name AS object_name
FROM expected_tables t
WHERE to_regclass('public.' || t.table_name) IS NULL
UNION ALL
SELECT 'missing_column', 'public.' || e.table_name || '.' || e.column_name
FROM expected_columns e
LEFT JOIN information_schema.columns c
  ON c.table_schema = 'public' AND c.table_name = e.table_name AND c.column_name = e.column_name
WHERE c.column_name IS NULL
UNION ALL
SELECT 'wrong_type', 'public.' || e.table_name || '.' || e.column_name || ' expected ' || e.udt_name || ', found ' || c.udt_name
FROM expected_columns e
JOIN information_schema.columns c
  ON c.table_schema = 'public' AND c.table_name = e.table_name AND c.column_name = e.column_name
WHERE c.udt_name <> e.udt_name
UNION ALL
SELECT 'wrong_nullability', 'public.' || e.table_name || '.' || e.column_name
FROM expected_columns e
JOIN information_schema.columns c
  ON c.table_schema = 'public' AND c.table_name = e.table_name AND c.column_name = e.column_name
WHERE e.not_null AND c.is_nullable <> 'NO'
UNION ALL
SELECT 'missing_function', f.signature
FROM expected_functions f
WHERE to_regprocedure(f.signature) IS NULL
UNION ALL
SELECT 'missing_index', 'public.' || i.index_name
FROM expected_indexes i
WHERE to_regclass('public.' || i.index_name) IS NULL
UNION ALL
SELECT 'missing_primary_key', 'public.' || t.table_name
FROM expected_tables t
WHERE to_regclass('public.' || t.table_name) IS NOT NULL
  AND NOT EXISTS (
    SELECT 1 FROM pg_constraint c
    WHERE c.conrelid = to_regclass('public.' || t.table_name) AND c.contype = 'p'
  )
UNION ALL
SELECT 'missing_activity_fk', 'public.evaluations.activityId -> public.activities.id'
WHERE NOT EXISTS (
  SELECT 1 FROM pg_constraint c
  JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = ANY(c.conkey)
  WHERE c.conrelid = to_regclass('public.evaluations')
    AND c.confrelid = to_regclass('public.activities')
    AND c.contype = 'f' AND a.attname = 'activityId'
)
UNION ALL
SELECT 'missing_submission_unique_index', 'public.evaluations_control_number_uidx'
WHERE NOT EXISTS (
  SELECT 1 FROM pg_index i
  WHERE i.indexrelid = to_regclass('public.evaluations_control_number_uidx') AND i.indisunique
)
UNION ALL
SELECT 'rls_disabled', 'public.' || t.table_name
FROM expected_tables t
JOIN pg_class c ON c.oid = to_regclass('public.' || t.table_name)
WHERE NOT c.relrowsecurity
UNION ALL
SELECT 'missing_auth_user_trigger', 'auth.users.on_auth_user_created'
WHERE NOT EXISTS (
  SELECT 1 FROM pg_trigger
  WHERE tgrelid = to_regclass('auth.users') AND tgname = 'on_auth_user_created'
)
UNION ALL
SELECT 'service_role_function_execute_missing', f.signature
FROM expected_functions f
WHERE to_regprocedure(f.signature) IS NOT NULL
  AND NOT has_function_privilege('service_role', f.signature, 'EXECUTE')
UNION ALL
SELECT 'service_role_schema_usage_missing', 'public'
WHERE NOT has_schema_privilege('service_role', 'public', 'USAGE')
UNION ALL
SELECT 'service_role_permission_missing', 'public.' || t.table_name
FROM expected_tables t
WHERE to_regclass('public.' || t.table_name) IS NOT NULL
  AND (NOT has_table_privilege('service_role', 'public.' || t.table_name, 'SELECT')
    OR NOT has_table_privilege('service_role', 'public.' || t.table_name, 'INSERT')
    OR NOT has_table_privilege('service_role', 'public.' || t.table_name, 'UPDATE'))
ORDER BY issue, object_name;
