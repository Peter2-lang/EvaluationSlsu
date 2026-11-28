import type { Request, Response } from 'express';
import { checkDatabaseHealth } from '../../lib/databaseHealth.js';

export default async function handler(_request: Request, response: Response) {
  const result = await checkDatabaseHealth();
  response.status(result.body.database === 'connected' ? 200 : 503).json({
    connected: result.body.database === 'connected',
    schemaReady: result.body.schema === 'ready',
    configurationReady: result.body.configuration === 'ready',
    hint: result.statusCode === 200 ? undefined : result.body.configuration === 'missing'
      ? 'Supabase environment configuration is incomplete.'
      : result.body.database === 'connected'
      ? 'The application database schema is incomplete. Ask an administrator to run the schema audit.'
      : 'The application cannot reach Supabase. Check the project status and Vercel environment configuration.'
  });
}
