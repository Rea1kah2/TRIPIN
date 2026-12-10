import { timingSafeEqual } from 'node:crypto';
import type { FastifyReply, FastifyRequest } from 'fastify';
import { ambilBearerToken, verifikasiToken, type AuthUser } from '../auth/token.js';
import type { Config } from '../config.js';
import { pastikanMigrasi } from '../db/migrate.js';
import type { Database } from '../db/pool.js';

function sama(a: string, b: string): boolean {
  const ba = Buffer.from(a);
  const bb = Buffer.from(b);
  return ba.length === bb.length && timingSafeEqual(ba, bb);
}

export function cekAppKey(req: FastifyRequest, reply: FastifyReply, cfg: Config): boolean {
  if (!cfg.appKey) return true;
  const kunci = req.headers['x-app-key'];
  if (typeof kunci !== 'string' || !sama(kunci, cfg.appKey)) {
    reply.code(401).send({ error: 'Tidak diizinkan.' });
    return false;
  }
  return true;
}

export async function pastikanDbSiap(db: Database | undefined, reply: FastifyReply): Promise<Database | null> {
  if (!db) {
    reply.code(503).send({ error: 'Database belum dikonfigurasi di server (DATABASE_URL kosong).' });
    return null;
  }
  try {
    await pastikanMigrasi(db);
    return db;
  } catch (err) {
    reply.log.error({ err }, 'Gagal migrasi/terhubung ke database Neon');
    reply.code(503).send({ error: 'Database sedang bermasalah. Coba lagi sebentar ya.' });
    return null;
  }
}

export function wajibUser(req: FastifyRequest, reply: FastifyReply, cfg: Config): AuthUser | null {
  if (!cfg.authSecret) {
    reply.code(503).send({ error: 'Autentikasi belum dikonfigurasi di server (AUTH_SECRET kosong).' });
    return null;
  }
  const token = ambilBearerToken(req.headers.authorization);
  if (!token) {
    reply.code(401).send({ error: 'Sesi tidak ditemukan. Silakan masuk kembali.' });
    return null;
  }
  const user = verifikasiToken(token, cfg.authSecret);
  if (!user) {
    reply.code(401).send({ error: 'Sesi sudah berakhir. Silakan masuk kembali.' });
    return null;
  }
  return user;
}
