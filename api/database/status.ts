import type { Request, Response } from 'express';
import { checkDatabaseHealth } from '../../lib/databaseHealth.js';

export default async function handler(_request: Request, response: Response) {
  const result = await checkDatabaseHealth();
  response.status(result.statusCode).json({
    connected: result.body.database === 'connected' && result.body.schema === 'ready',
    schemaReady: result.body.schema === 'ready',
    hint: result.statusCode === 200 ? undefined : result.body.database === 'connected'
      ? 'The application database schema is incomplete. Ask an administrator to run the schema audit.'
      : 'The application cannot reach Supabase. Check the project status and Vercel environment configuration.'
  });
}
