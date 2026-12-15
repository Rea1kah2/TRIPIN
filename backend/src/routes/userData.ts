import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import type { Config } from '../config.js';
import type { Database } from '../db/pool.js';
import { cekAppKey, pastikanDbSiap, wajibUser } from './helpers.js';

const idDestinasiSchema = z.string().trim().min(1).max(40);

const favoritBodySchema = z.object({
  favoritIds: z.array(idDestinasiSchema).max(100),
});

const riwayatBodySchema = z.object({
  riwayatKunjungan: z.record(idDestinasiSchema, z.string().datetime({ offset: true }).or(z.string().min(10).max(40))),
});

const pengeluaranSchema = z.object({
  id: z.string().trim().min(1).max(80),
  judul: z.string().trim().min(1).max(200),
  kategori: z.string().trim().min(1).max(80),
  nominal: z.number().finite().min(0),
  tanggal: z.string().min(10).max(40),
});

const rencanaItemSchema = z.object({
  id: z.string().trim().min(1).max(80),
  judul: z.string().trim().min(1).max(200),
  tanggalMulai: z.string().min(10).max(40),
  tanggalSelesai: z.string().min(10).max(40),
  daftarDestinasiId: z.array(idDestinasiSchema).max(60),
  catatan: z.string().max(2000).default(''),
  anggaran: z.number().finite().min(0).default(0),
  daftarPengeluaran: z.array(pengeluaranSchema).max(200).default([]),
});

const rencanaBodySchema = z.object({
  rencana: z.array(rencanaItemSchema).max(100),
});

const checklistItemSchema = z.object({
  id: z.string().trim().min(1).max(80),
  nama: z.string().trim().min(1).max(200),
  selesai: z.boolean().default(false),
});

const checklistBodySchema = z.object({
  checklist: z.array(checklistItemSchema).max(200),
});

interface RencanaRow {
  id: string;
  judul: string;
  tanggal_mulai: Date | string;
  tanggal_selesai: Date | string;
  daftar_destinasi_id: string[];
  catatan: string;
  anggaran: number;
  daftar_pengeluaran: unknown[];
}

function formatIso(v: Date | string): string {
  return v instanceof Date ? v.toISOString() : new Date(v).toISOString();
}

export function registerUserDataRoutes(app: FastifyInstance, cfg: Config, db: Database | undefined): void {
  app.get('/api/user/data', async (req, reply) => {
    if (!cekAppKey(req, reply, cfg)) return;
    const user = wajibUser(req, reply, cfg);
    if (!user) return;
    const siap = await pastikanDbSiap(db, reply);
    if (!siap) return;

    const uRes = await siap.query<{ rencana_initialized: boolean; checklist_initialized: boolean }>(
      'SELECT rencana_initialized, checklist_initialized FROM users WHERE id = $1',
      [user.id],
    );
    const uRow = uRes.rows[0];
    if (!uRow) {
      return reply.code(401).send({ error: 'Akun tidak ditemukan. Silakan masuk kembali.' });
    }

    const [favRes, riwRes, renRes, chkRes] = await Promise.all([
      siap.query<{ destinasi_id: string }>(
        'SELECT destinasi_id FROM user_favorit WHERE user_id = $1 ORDER BY created_at ASC',
        [user.id],
      ),
      siap.query<{ destinasi_id: string; visited_at: Date | string }>(
        'SELECT destinasi_id, visited_at FROM riwayat_kunjungan WHERE user_id = $1',
        [user.id],
      ),
      siap.query<RencanaRow>(
        `SELECT id, judul, tanggal_mulai, tanggal_selesai, daftar_destinasi_id, catatan, anggaran, daftar_pengeluaran
         FROM rencana_perjalanan
         WHERE user_id = $1
         ORDER BY tanggal_mulai ASC, updated_at ASC`,
        [user.id],
      ),
      siap.query<{ id: string; nama: string; selesai: boolean }>(
        'SELECT id, nama, selesai FROM user_checklist WHERE user_id = $1 ORDER BY urutan ASC, id ASC',
        [user.id],
      ),
    ]);

    const riwayatKunjungan: Record<string, string> = {};
    for (const r of riwRes.rows) {
      riwayatKunjungan[r.destinasi_id] = formatIso(r.visited_at);
    }

    const rencana = renRes.rows.map((r) => ({
      id: r.id,
      judul: r.judul,
      tanggalMulai: formatIso(r.tanggal_mulai),
      tanggalSelesai: formatIso(r.tanggal_selesai),
      daftarDestinasiId: Array.isArray(r.daftar_destinasi_id) ? r.daftar_destinasi_id : [],
      catatan: r.catatan,
      anggaran: Number(r.anggaran ?? 0),
      daftarPengeluaran: Array.isArray(r.daftar_pengeluaran) ? r.daftar_pengeluaran : [],
    }));

    return reply.code(200).send({
      favoritIds: favRes.rows.map((r) => r.destinasi_id),
      riwayatKunjungan,
      rencanaInitialized: Boolean(uRow.rencana_initialized),
      rencana,
      checklistInitialized: Boolean(uRow.checklist_initialized),
      checklist: chkRes.rows.map((r) => ({ id: r.id, nama: r.nama, selesai: Boolean(r.selesai) })),
    });
  });

  app.put('/api/user/favorit', async (req, reply) => {
    if (!cekAppKey(req, reply, cfg)) return;
    const user = wajibUser(req, reply, cfg);
    if (!user) return;
    const siap = await pastikanDbSiap(db, reply);
    if (!siap) return;

    const parsed = favoritBodySchema.safeParse(req.body);
    if (!parsed.success) return reply.code(400).send({ error: 'Daftar favorit tidak valid.' });

    const unik = [...new Set(parsed.data.favoritIds)];
    const ada = await siap.query('SELECT id FROM users WHERE id = $1', [user.id]);
    if (ada.rows.length === 0) return reply.code(401).send({ error: 'Akun tidak ditemukan.' });

    await siap.transaction(async (tx) => {
      await tx.query('DELETE FROM user_favorit WHERE user_id = $1', [user.id]);
      for (const destId of unik) {
        await tx.query(
          'INSERT INTO user_favorit (user_id, destinasi_id) VALUES ($1, $2) ON CONFLICT DO NOTHING',
          [user.id, destId],
        );
      }
    });
    return reply.code(200).send({ ok: true, jumlah: unik.length });
  });

  app.put('/api/user/riwayat', async (req, reply) => {
    if (!cekAppKey(req, reply, cfg)) return;
    const user = wajibUser(req, reply, cfg);
    if (!user) return;
    const siap = await pastikanDbSiap(db, reply);
    if (!siap) return;

    const parsed = riwayatBodySchema.safeParse(req.body);
    if (!parsed.success) return reply.code(400).send({ error: 'Data riwayat kunjungan tidak valid.' });

    const entri = Object.entries(parsed.data.riwayatKunjungan);
    if (entri.length > 100) return reply.code(400).send({ error: 'Terlalu banyak entri riwayat.' });
    const ada = await siap.query('SELECT id FROM users WHERE id = $1', [user.id]);
    if (ada.rows.length === 0) return reply.code(401).send({ error: 'Akun tidak ditemukan.' });

    await siap.transaction(async (tx) => {
      await tx.query('DELETE FROM riwayat_kunjungan WHERE user_id = $1', [user.id]);
      for (const [destId, iso] of entri) {
        const dt = new Date(iso);
        if (Number.isNaN(dt.getTime())) continue;
        await tx.query(
          `INSERT INTO riwayat_kunjungan (user_id, destinasi_id, visited_at)
           VALUES ($1, $2, $3)
           ON CONFLICT (user_id, destinasi_id) DO UPDATE SET visited_at = EXCLUDED.visited_at`,
          [user.id, destId, dt.toISOString()],
        );
      }
    });
    return reply.code(200).send({ ok: true, jumlah: entri.length });
  });

  app.put('/api/user/rencana', async (req, reply) => {
    if (!cekAppKey(req, reply, cfg)) return;
    const user = wajibUser(req, reply, cfg);
    if (!user) return;
    const siap = await pastikanDbSiap(db, reply);
    if (!siap) return;

    const parsed = rencanaBodySchema.safeParse(req.body);
    if (!parsed.success) return reply.code(400).send({ error: 'Data rencana perjalanan tidak valid.' });

    const ada = await siap.query('SELECT id FROM users WHERE id = $1', [user.id]);
    if (ada.rows.length === 0) return reply.code(401).send({ error: 'Akun tidak ditemukan.' });

    await siap.transaction(async (tx) => {
      await tx.query('DELETE FROM rencana_perjalanan WHERE user_id = $1', [user.id]);
      for (const r of parsed.data.rencana) {
        await tx.query(
          `INSERT INTO rencana_perjalanan (
             id, user_id, judul, tanggal_mulai, tanggal_selesai,
             daftar_destinasi_id, catatan, anggaran, daftar_pengeluaran, updated_at
           ) VALUES ($1, $2, $3, $4, $5, $6::jsonb, $7, $8, $9::jsonb, NOW())
           ON CONFLICT (user_id, id) DO UPDATE SET
             judul = EXCLUDED.judul,
             tanggal_mulai = EXCLUDED.tanggal_mulai,
             tanggal_selesai = EXCLUDED.tanggal_selesai,
             daftar_destinasi_id = EXCLUDED.daftar_destinasi_id,
             catatan = EXCLUDED.catatan,
             anggaran = EXCLUDED.anggaran,
             daftar_pengeluaran = EXCLUDED.daftar_pengeluaran,
             updated_at = NOW()`,
          [
            r.id,
            user.id,
            r.judul,
            new Date(r.tanggalMulai).toISOString(),
            new Date(r.tanggalSelesai).toISOString(),
            JSON.stringify(r.daftarDestinasiId),
            r.catatan,
            r.anggaran,
            JSON.stringify(r.daftarPengeluaran),
          ],
        );
      }
      await tx.query('UPDATE users SET rencana_initialized = TRUE, updated_at = NOW() WHERE id = $1', [user.id]);
    });

    return reply.code(200).send({ ok: true, jumlah: parsed.data.rencana.length });
  });

  app.put('/api/user/checklist', async (req, reply) => {
    if (!cekAppKey(req, reply, cfg)) return;
    const user = wajibUser(req, reply, cfg);
    if (!user) return;
    const siap = await pastikanDbSiap(db, reply);
    if (!siap) return;

    const parsed = checklistBodySchema.safeParse(req.body);
    if (!parsed.success) return reply.code(400).send({ error: 'Data checklist tidak valid.' });

    const ada = await siap.query('SELECT id FROM users WHERE id = $1', [user.id]);
    if (ada.rows.length === 0) return reply.code(401).send({ error: 'Akun tidak ditemukan.' });

    await siap.transaction(async (tx) => {
      await tx.query('DELETE FROM user_checklist WHERE user_id = $1', [user.id]);
      for (let i = 0; i < parsed.data.checklist.length; i++) {
        const item = parsed.data.checklist[i]!;
        await tx.query(
          `INSERT INTO user_checklist (id, user_id, nama, selesai, urutan, updated_at)
           VALUES ($1, $2, $3, $4, $5, NOW())
           ON CONFLICT (user_id, id) DO UPDATE SET
             nama = EXCLUDED.nama,
             selesai = EXCLUDED.selesai,
             urutan = EXCLUDED.urutan,
             updated_at = NOW()`,
          [item.id, user.id, item.nama, item.selesai, i],
        );
      }
      await tx.query('UPDATE users SET checklist_initialized = TRUE, updated_at = NOW() WHERE id = $1', [user.id]);
    });

    return reply.code(200).send({ ok: true, jumlah: parsed.data.checklist.length });
  });
}
