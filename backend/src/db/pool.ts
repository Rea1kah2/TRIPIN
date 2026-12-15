import { Pool, type QueryResultRow } from 'pg';

export interface HasilQuery<T extends QueryResultRow = QueryResultRow> {
  rows: T[];
  rowCount: number | null;
}

export interface DbClient {
  query<T extends QueryResultRow = QueryResultRow>(text: string, params?: unknown[]): Promise<HasilQuery<T>>;
}

export interface Database extends DbClient {
  transaction<T>(fn: (tx: DbClient) => Promise<T>): Promise<T>;
  close(): Promise<void>;
}

/**
 * Membuat connection pool PostgreSQL yang ramah untuk Neon free tier (pooled endpoint).
 * SSL otomatis aktif untuk host non-lokal.
 */
export function buatDatabase(databaseUrl: string): Database {
  const lokal = /@(localhost|127\.0\.0\.1)(:|\/)/i.test(databaseUrl);
  const pool = new Pool({
    connectionString: databaseUrl,
    max: 5,
    idleTimeoutMillis: 30_000,
    connectionTimeoutMillis: 10_000,
    ssl: lokal ? false : { rejectUnauthorized: false },
  });

  return {
    async query<T extends QueryResultRow = QueryResultRow>(text: string, params?: unknown[]): Promise<HasilQuery<T>> {
      const res = await pool.query<T>(text, params);
      return { rows: res.rows, rowCount: res.rowCount };
    },
    async transaction<T>(fn: (tx: DbClient) => Promise<T>): Promise<T> {
      const client = await pool.connect();
      try {
        await client.query('BEGIN');
        const hasil = await fn({
          async query<R extends QueryResultRow = QueryResultRow>(text: string, params?: unknown[]) {
            const res = await client.query<R>(text, params);
            return { rows: res.rows, rowCount: res.rowCount };
          },
        });
        await client.query('COMMIT');
        return hasil;
      } catch (err) {
        await client.query('ROLLBACK').catch(() => {});
        throw err;
      } finally {
        client.release();
      }
    },
    async close(): Promise<void> {
      await pool.end();
    },
  };
}
