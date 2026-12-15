import { randomUUID } from 'node:crypto';
import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { hashPassword, verifikasiPassword } from '../auth/crypto.js';
import { buatToken } from '../auth/token.js';
import type { Config } from '../config.js';
import type { Database } from '../db/pool.js';
import { cekAppKey, pastikanDbSiap, wajibUser } from './helpers.js';

const registerSchema = z.object({
  nama: z.string().trim().min(3, 'Nama minimal 3 karakter').max(100, 'Nama maksimal 100 karakter'),
  email: z.string().trim().toLowerCase().email('Format email tidak valid').max(160),
  password: z.string().min(6, 'Password minimal 6 karakter').max(128),
});

const loginSchema = z.object({
  email: z.string().trim().toLowerCase().email('Format email tidak valid').max(160),
  password: z.string().min(1, 'Password harus diisi').max(128),
});

interface UserRow {
  id: string;
  nama: string;
  email: string;
  password_hash: string;
}

export function registerAuthRoutes(app: FastifyInstance, cfg: Config, db: Database | undefined): void {
  const rateLimitAuth = { config: { rateLimit: { max: 15, timeWindow: '1 minute' } } };

  app.post('/api/auth/register', rateLimitAuth, async (req, reply) => {
    if (!cekAppKey(req, reply, cfg)) return;
    const siap = await pastikanDbSiap(db, reply);
    if (!siap) return;

    const parsed = registerSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({ error: parsed.error.issues[0]?.message ?? 'Data pendaftaran tidak valid.' });
    }

    const { nama, email, password } = parsed.data;
    const ada = await siap.query<{ id: string }>('SELECT id FROM users WHERE email = $1', [email]);
    if (ada.rows.length > 0) {
      return reply.code(409).send({ error: 'Email sudah terdaftar' });
    }

    const id = randomUUID();
    const passwordHash = await hashPassword(password);
    try {
      await siap.query(
        'INSERT INTO users (id, nama, email, password_hash) VALUES ($1, $2, $3, $4)',
        [id, nama, email, passwordHash],
      );
    } catch (err: unknown) {
      const code = typeof err === 'object' && err !== null && 'code' in err ? String((err as { code: unknown }).code) : '';
      if (code === '23505') return reply.code(409).send({ error: 'Email sudah terdaftar' });
      throw err;
    }

    return reply.code(201).send({ user: { id, nama, email } });
  });

  app.post('/api/auth/login', rateLimitAuth, async (req, reply) => {
    if (!cekAppKey(req, reply, cfg)) return;
    if (!cfg.authSecret) {
      return reply.code(503).send({ error: 'Autentikasi belum dikonfigurasi di server (AUTH_SECRET kosong).' });
    }
    const siap = await pastikanDbSiap(db, reply);
    if (!siap) return;

    const parsed = loginSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({ error: parsed.error.issues[0]?.message ?? 'Email atau password tidak valid.' });
    }

    const { email, password } = parsed.data;
    const res = await siap.query<UserRow>(
      'SELECT id, nama, email, password_hash FROM users WHERE email = $1',
      [email],
    );
    const row = res.rows[0];
    const cocok = row ? await verifikasiPassword(password, row.password_hash) : false;
    if (!row || !cocok) {
      return reply.code(401).send({ error: 'Email atau password salah' });
    }

    const user = { id: row.id, nama: row.nama, email: row.email };
    const token = buatToken(user, cfg.authSecret);
    return reply.code(200).send({ token, user });
  });

  app.get('/api/auth/me', async (req, reply) => {
    if (!cekAppKey(req, reply, cfg)) return;
    const authUser = wajibUser(req, reply, cfg);
    if (!authUser) return;
    const siap = await pastikanDbSiap(db, reply);
    if (!siap) return;

    const res = await siap.query<{ id: string; nama: string; email: string }>(
      'SELECT id, nama, email FROM users WHERE id = $1',
      [authUser.id],
    );
    const row = res.rows[0];
    if (!row) {
      return reply.code(401).send({ error: 'Akun tidak ditemukan. Silakan masuk kembali.' });
    }
    return reply.code(200).send({ user: row });
  });
}
