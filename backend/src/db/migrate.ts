import type { Database } from './pool.js';

const PERNYATAAN_MIGRASI: string[] = [
  `CREATE TABLE IF NOT EXISTS users (
    id                    TEXT PRIMARY KEY,
    nama                  TEXT NOT NULL,
    email                 TEXT NOT NULL UNIQUE,
    password_hash         TEXT NOT NULL,
    rencana_initialized   BOOLEAN NOT NULL DEFAULT FALSE,
    checklist_initialized BOOLEAN NOT NULL DEFAULT FALSE,
    created_at            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at            TIMESTAMPTZ NOT NULL DEFAULT NOW()
  )`,
  `ALTER TABLE users ADD COLUMN IF NOT EXISTS rencana_initialized BOOLEAN NOT NULL DEFAULT FALSE`,
  `ALTER TABLE users ADD COLUMN IF NOT EXISTS checklist_initialized BOOLEAN NOT NULL DEFAULT FALSE`,
  `CREATE TABLE IF NOT EXISTS reviews (
    destinasi_id  TEXT NOT NULL,
    user_id       TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    nama_penulis  TEXT NOT NULL,
    rating        SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    komentar      TEXT NOT NULL DEFAULT '',
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (destinasi_id, user_id)
  )`,
  `CREATE INDEX IF NOT EXISTS idx_reviews_destinasi ON reviews(destinasi_id)`,
  `CREATE TABLE IF NOT EXISTS rencana_perjalanan (
    id                  TEXT NOT NULL,
    user_id             TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    judul               TEXT NOT NULL,
    tanggal_mulai       TIMESTAMPTZ NOT NULL,
    tanggal_selesai     TIMESTAMPTZ NOT NULL,
    daftar_destinasi_id JSONB NOT NULL DEFAULT '[]'::jsonb,
    catatan             TEXT NOT NULL DEFAULT '',
    anggaran            DOUBLE PRECISION NOT NULL DEFAULT 0,
    daftar_pengeluaran  JSONB NOT NULL DEFAULT '[]'::jsonb,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, id)
  )`,
  `CREATE INDEX IF NOT EXISTS idx_rencana_user ON rencana_perjalanan(user_id)`,
  `CREATE TABLE IF NOT EXISTS user_favorit (
    user_id      TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    destinasi_id TEXT NOT NULL,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, destinasi_id)
  )`,
  `CREATE TABLE IF NOT EXISTS riwayat_kunjungan (
    user_id      TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    destinasi_id TEXT NOT NULL,
    visited_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, destinasi_id)
  )`,
  `CREATE TABLE IF NOT EXISTS user_checklist (
    id         TEXT NOT NULL,
    user_id    TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    nama       TEXT NOT NULL,
    selesai    BOOLEAN NOT NULL DEFAULT FALSE,
    urutan     INTEGER NOT NULL DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, id)
  )`,
];

const statusMigrasi = new WeakMap<Database, Promise<void>>();

/**
 * Menjalankan migrasi tabel secara idempoten (aman dipanggil berkali-kali).
 * Jika gagal karena gangguan sementara saat cold start Neon, pemanggilan berikutnya akan mencoba lagi.
 */
export function pastikanMigrasi(db: Database): Promise<void> {
  const ada = statusMigrasi.get(db);
  if (ada) return ada;

  const janji = (async () => {
    for (const sql of PERNYATAAN_MIGRASI) {
      await db.query(sql);
    }
  })().catch((err) => {
    statusMigrasi.delete(db);
    throw err;
  });

  statusMigrasi.set(db, janji);
  return janji;
}
