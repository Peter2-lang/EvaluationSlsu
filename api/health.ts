import type { Request, Response } from 'express';
import { checkDatabaseHealth } from '../lib/databaseHealth.js';

export default async function handler(_request: Request, response: Response) {
  const result = await checkDatabaseHealth();
  response.status(result.statusCode).json(result.body);
}
