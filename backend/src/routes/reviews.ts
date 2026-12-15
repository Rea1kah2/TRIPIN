import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import type { Config } from '../config.js';
import type { Database } from '../db/pool.js';
import { cekAppKey, pastikanDbSiap, wajibUser } from './helpers.js';

const reviewBodySchema = z.object({
  rating: z.number().int().min(1).max(5),
  komentar: z.string().trim().max(500).default(''),
  namaPenulis: z.string().trim().min(1).max(100).optional(),
});

const destinasiParamSchema = z.object({
  destinasiId: z.string().trim().min(1).max(40),
});

interface ReviewRow {
  destinasi_id: string;
  user_id: string;
  nama_penulis: string;
  rating: number;
  komentar: string;
  created_at: Date | string;
  updated_at: Date | string;
}

function formatIso(v: Date | string): string {
  return v instanceof Date ? v.toISOString() : new Date(v).toISOString();
}

function keJsonReview(r: ReviewRow) {
  return {
    destinasiId: r.destinasi_id,
    userId: r.user_id,
    namaPenulis: r.nama_penulis,
    rating: Number(r.rating),
    komentar: r.komentar,
    dibuat: formatIso(r.created_at),
    diubah: formatIso(r.updated_at),
  };
}

export function registerReviewRoutes(app: FastifyInstance, cfg: Config, db: Database | undefined): void {
  app.get('/api/reviews', async (req, reply) => {
    if (!cekAppKey(req, reply, cfg)) return;
    const siap = await pastikanDbSiap(db, reply);
    if (!siap) return;

    const res = await siap.query<ReviewRow>(
      `SELECT destinasi_id, user_id, nama_penulis, rating, komentar, created_at, updated_at
       FROM reviews
       ORDER BY updated_at DESC`,
    );
    return reply.code(200).send({ reviews: res.rows.map(keJsonReview) });
  });

  app.put('/api/reviews/:destinasiId', async (req, reply) => {
    if (!cekAppKey(req, reply, cfg)) return;
    const user = wajibUser(req, reply, cfg);
    if (!user) return;
    const siap = await pastikanDbSiap(db, reply);
    if (!siap) return;

    const params = destinasiParamSchema.safeParse(req.params);
    const body = reviewBodySchema.safeParse(req.body);
    if (!params.success || !body.success) {
      return reply.code(400).send({ error: 'Data ulasan tidak valid.' });
    }

    // Pastikan akun masih ada di tabel users agar foreign key tidak memicu 500.
    const cekUser = await siap.query<{ nama: string }>('SELECT nama FROM users WHERE id = $1', [user.id]);
    if (cekUser.rows.length === 0) {
      return reply.code(401).send({ error: 'Akun tidak ditemukan. Silakan masuk kembali.' });
    }

    const namaPenulis = body.data.namaPenulis || cekUser.rows[0]!.nama || user.nama;
    const res = await siap.query<ReviewRow>(
      `INSERT INTO reviews (destinasi_id, user_id, nama_penulis, rating, komentar)
       VALUES ($1, $2, $3, $4, $5)
       ON CONFLICT (destinasi_id, user_id) DO UPDATE SET
         nama_penulis = EXCLUDED.nama_penulis,
         rating = EXCLUDED.rating,
         komentar = EXCLUDED.komentar,
         updated_at = NOW()
       RETURNING destinasi_id, user_id, nama_penulis, rating, komentar, created_at, updated_at`,
      [params.data.destinasiId, user.id, namaPenulis, body.data.rating, body.data.komentar],
    );

    return reply.code(200).send({ review: keJsonReview(res.rows[0]!) });
  });

  app.delete('/api/reviews/:destinasiId', async (req, reply) => {
    if (!cekAppKey(req, reply, cfg)) return;
    const user = wajibUser(req, reply, cfg);
    if (!user) return;
    const siap = await pastikanDbSiap(db, reply);
    if (!siap) return;

    const params = destinasiParamSchema.safeParse(req.params);
    if (!params.success) {
      return reply.code(400).send({ error: 'ID destinasi tidak valid.' });
    }

    await siap.query('DELETE FROM reviews WHERE destinasi_id = $1 AND user_id = $2', [
      params.data.destinasiId,
      user.id,
    ]);
    return reply.code(200).send({ ok: true });
  });
}
