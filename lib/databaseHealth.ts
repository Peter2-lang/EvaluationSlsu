type HealthResult = {
  statusCode: number;
  body: {
    status: 'healthy' | 'unhealthy';
    database: 'connected' | 'unavailable';
    schema: 'ready' | 'unavailable';
    configuration: 'ready' | 'missing';
    api: 'available';
  };
};

const unhealthy = (
  database: 'connected' | 'unavailable' = 'unavailable',
  schema: 'ready' | 'unavailable' = 'unavailable',
  configuration: 'ready' | 'missing' = 'ready'
): HealthResult => ({
  statusCode: 503,
  body: { status: 'unhealthy', database, schema, configuration, api: 'available' }
});

export async function checkDatabaseHealth(): Promise<HealthResult> {
  const projectUrl = (process.env.SUPABASE_URL || process.env.VITE_SUPABASE_URL || '').replace(/\/+$/, '');
  const apiKey = process.env.SUPABASE_SECRET_KEY || process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.SUPABASE_SERVICE_ROLE_SECRET;
  const publishableKey = process.env.SUPABASE_PUBLISHABLE_KEY || process.env.SUPABASE_ANON_KEY || process.env.VITE_SUPABASE_PUBLISHABLE_KEY || process.env.VITE_SUPABASE_ANON_KEY;
  if (!projectUrl || !apiKey) {
    console.error('Database health check: Supabase URL or server key is missing.');
    return unhealthy('unavailable', 'unavailable', 'missing');
  }
  const configuration = publishableKey ? 'ready' : 'missing';
  if (!publishableKey) console.error('Database health check: Supabase publishable key is missing.');

  try {
    if (new URL(projectUrl).protocol !== 'https:') throw new Error('Supabase URL must use HTTPS.');
  } catch (error) {
    console.error('Database health check: invalid Supabase URL.', error);
    return unhealthy('unavailable', 'unavailable', 'missing');
  }

  const headers = new Headers({ apikey: apiKey });
  if (!apiKey.startsWith('sb_secret_')) headers.set('Authorization', `Bearer ${apiKey}`);
  const checks = [
    'users?select=id&limit=1',
    'activities?select=id,status,surveyMode,assignedFormId&limit=1',
    'evaluation_forms?select=id,status,publicEnabled,expiresAt,activityId,sections&limit=1',
    'evaluations?select=id,activityId,formId,customAnswers,controlNumber&limit=1',
    'public_evaluation_submission_limits?select=rate_limit_key&limit=1',
    'website_themes?select=id,data,version&limit=1',
    'system_settings?select=id,data,version&limit=1'
  ];

  try {
    const responses = await Promise.all(checks.map(async path => {
      try {
        return await fetch(`${projectUrl}/rest/v1/${path}`, {
          headers,
          signal: AbortSignal.timeout(8_000)
        });
      } catch (error) {
        throw new Error(`Supabase transport failed for ${path.split('?')[0]}.`, { cause: error });
      }
    }));
    const failedIndex = responses.findIndex(response => !response.ok);
    if (failedIndex !== -1) {
      const failed = responses[failedIndex];
      console.error(`Database health check: ${checks[failedIndex].split('?')[0]} failed (HTTP ${failed.status}): ${await failed.text()}`);
      return unhealthy(failed.status === 400 || failed.status === 404 ? 'connected' : 'unavailable', 'unavailable', configuration);
    }
    let rows: unknown[];
    try {
      rows = await Promise.all(responses.map(response => response.json()));
    } catch (error) {
      console.error('Database health check: a Supabase table probe returned invalid JSON.', error);
      return unhealthy('connected', 'unavailable', configuration);
    }
    if (rows.some(row => !Array.isArray(row))) {
      console.error('Database health check: a Supabase table probe returned a non-array result.');
      return unhealthy('connected', 'unavailable', configuration);
    }

    const snapshotHeaders = new Headers(headers);
    snapshotHeaders.set('Content-Type', 'application/json');
    const snapshotResponse = await fetch(`${projectUrl}/rest/v1/rpc/load_app_snapshot`, {
      method: 'POST',
      headers: snapshotHeaders,
      body: '{}',
      signal: AbortSignal.timeout(8_000)
    });
    if (!snapshotResponse.ok) {
      console.error(`Database health check: load_app_snapshot failed (HTTP ${snapshotResponse.status}): ${await snapshotResponse.text()}`);
      return unhealthy(snapshotResponse.status === 400 || snapshotResponse.status === 404 ? 'connected' : 'unavailable', 'unavailable', configuration);
    }
    let snapshot: Record<string, unknown>;
    try {
      snapshot = await snapshotResponse.json() as Record<string, unknown>;
    } catch (error) {
      console.error('Database health check: load_app_snapshot returned invalid JSON.', error);
      return unhealthy('connected', 'unavailable', configuration);
    }
    const requiredArrays = ['users', 'activities', 'evaluationForms', 'evaluations', 'auditLogs', 'surveys', 'surveyResponses'];
    if (!snapshot || requiredArrays.some(key => !Array.isArray(snapshot[key])) || snapshot.themePersistenceReady !== true) {
      console.error('Database health check: application snapshot or configuration functions are incomplete.');
      return unhealthy('connected', 'unavailable', configuration);
    }
    if (!publishableKey) return unhealthy('connected', 'ready', 'missing');
    return {
      statusCode: 200,
      body: { status: 'healthy', database: 'connected', schema: 'ready', configuration: 'ready', api: 'available' }
    };
  } catch (error) {
    console.error('Database health check: Supabase request failed.', error);
    return unhealthy('unavailable', 'unavailable', configuration);
  }
}
