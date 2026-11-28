-- Read-only readiness audit. Run in the SQL Editor for the intended SLSU project.
-- Zero rows means the listed schema objects are present; it does not verify data or credentials.
with required_tables(table_name) as (
  values ('users'), ('activities'), ('evaluation_forms'), ('evaluations'),
         ('audit_logs'), ('surveys'), ('survey_responses'),
         ('system_settings'), ('website_themes'),
         ('public_evaluation_submission_limits')
), required_columns(table_name, column_name) as (
  values
    ('users', 'id'), ('users', 'email'), ('users', 'role'), ('users', 'status'),
    ('activities', 'id'), ('activities', 'title'), ('activities', 'status'),
    ('activities', 'surveyMode'), ('activities', 'assignedFormId'), ('activities', 'deadline'),
    ('evaluation_forms', 'id'), ('evaluation_forms', 'title'), ('evaluation_forms', 'status'),
    ('evaluation_forms', 'publicEnabled'), ('evaluation_forms', 'expiresAt'),
    ('evaluation_forms', 'activityId'), ('evaluation_forms', 'sections'),
    ('evaluations', 'id'), ('evaluations', 'activityId'), ('evaluations', 'formId'),
    ('evaluations', 'formSnapshot'), ('evaluations', 'customAnswers'),
    ('evaluations', 'controlNumber'), ('evaluations', 'submittedAt'),
    ('audit_logs', 'id'), ('surveys', 'id'), ('survey_responses', 'id'),
    ('system_settings', 'id'), ('system_settings', 'data'), ('system_settings', 'version'),
    ('website_themes', 'id'), ('website_themes', 'data'), ('website_themes', 'version'),
    ('public_evaluation_submission_limits', 'rate_limit_key')
), required_types(table_name, column_name, udt_name) as (
  values ('evaluation_forms', 'sections', 'jsonb'),
         ('evaluation_forms', 'publicEnabled', 'bool'),
         ('evaluations', 'customAnswers', 'jsonb'),
         ('evaluations', 'formSnapshot', 'jsonb'),
         ('evaluations', 'submittedAt', 'timestamptz'),
         ('system_settings', 'version', 'int8'),
         ('website_themes', 'version', 'int8')
), required_functions(signature) as (
  values
    ('public.load_app_snapshot()'),
    ('public.save_app_snapshot(jsonb)'),
    ('public.reserve_public_evaluation_submission(text,integer,integer)'),
    ('public.save_website_theme(jsonb,jsonb,bigint)'),
    ('public.save_system_settings(jsonb,jsonb,bigint)')
)
select 'missing table' as problem, 'public.' || table_name as object_name
from required_tables
where to_regclass('public.' || table_name) is null
union all
select 'missing column', 'public.' || r.table_name || '.' || r.column_name
from required_columns r
where not exists (
  select 1 from information_schema.columns c
  where c.table_schema = 'public' and c.table_name = r.table_name and c.column_name = r.column_name
)
union all
select 'wrong column type', 'public.' || r.table_name || '.' || r.column_name
from required_types r
join information_schema.columns c
  on c.table_schema = 'public' and c.table_name = r.table_name and c.column_name = r.column_name
where c.udt_name <> r.udt_name
union all
select 'missing function', signature
from required_functions
where to_regprocedure(signature) is null
union all
select 'missing unique submission index', 'public.evaluations_control_number_uidx'
where not exists (
  select 1 from pg_index i
  where i.indexrelid = to_regclass('public.evaluations_control_number_uidx')
    and i.indisunique
)
union all
select 'missing activity foreign key', 'public.evaluations.activityId'
where not exists (
  select 1 from pg_constraint c
  where c.conrelid = to_regclass('public.evaluations')
    and c.contype = 'f'
    and c.confrelid = to_regclass('public.activities')
)
union all
select 'RLS disabled', 'public.' || t.table_name
from required_tables t
join pg_class c on c.oid = to_regclass('public.' || t.table_name)
where not c.relrowsecurity
union all
select 'service role lacks table access', 'public.' || t.table_name
from required_tables t
where to_regclass('public.' || t.table_name) is not null
  and (not has_table_privilege('service_role', 'public.' || t.table_name, 'SELECT')
    or not has_table_privilege('service_role', 'public.' || t.table_name, 'INSERT')
    or not has_table_privilege('service_role', 'public.' || t.table_name, 'UPDATE'))
order by problem, object_name;
