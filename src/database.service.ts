import { Injectable, OnModuleDestroy } from '@nestjs/common';
import { Pool } from 'pg';

@Injectable()
export class DatabaseService implements OnModuleDestroy {
  private readonly pool: Pool;

  constructor() {
    const connectionString = process.env.DATABASE_URL;
    if (!connectionString) {
      throw new Error('DATABASE_URL is not configured');
    }

    this.pool = new Pool({
      connectionString,
      max: 5,
      connectionTimeoutMillis: 5000,
      idleTimeoutMillis: 30000,
    });

    this.pool.on('error', (error) => {
      console.error('Unexpected PostgreSQL pool error:', error.message);
    });
  }

  async checkConnection(): Promise<{ connected: boolean; database: string | null }> {
    const result = await this.pool.query<{ database: string }>(
      'SELECT current_database() AS database',
    );
    return { connected: true, database: result.rows[0]?.database ?? null };
  }

  async onModuleDestroy(): Promise<void> {
    await this.pool.end();
  }
}
