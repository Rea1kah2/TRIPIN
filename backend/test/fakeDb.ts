import type { QueryResultRow } from 'pg';
import type { Database, DbClient, HasilQuery } from '../src/db/pool.js';

interface FakeUser {
  id: string;
  nama: string;
  email: string;
  password_hash: string;
  rencana_initialized: boolean;
  checklist_initialized: boolean;
}

interface FakeReview {
  destinasi_id: string;
  user_id: string;
  nama_penulis: string;
  rating: number;
  komentar: string;
  created_at: Date;
  updated_at: Date;
}

interface FakeRencana {
  id: string;
  user_id: string;
  judul: string;
  tanggal_mulai: Date;
  tanggal_selesai: Date;
  daftar_destinasi_id: string[];
  catatan: string;
  anggaran: number;
  daftar_pengeluaran: unknown[];
  updated_at: Date;
}

interface FakeChecklist {
  id: string;
  user_id: string;
  nama: string;
  selesai: boolean;
  urutan: number;
}

/** In-memory Database mock untuk menguji seluruh route REST auth, reviews, & userData secara deterministik. */
export function buatFakeDb(): Database & {
  users: FakeUser[];
  reviews: FakeReview[];
} {
  const users: FakeUser[] = [];
  const reviews: FakeReview[] = [];
  const favorit: Array<{ user_id: string; destinasi_id: string }> = [];
  const riwayat: Array<{ user_id: string; destinasi_id: string; visited_at: Date }> = [];
  const rencana: FakeRencana[] = [];
  const checklist: FakeChecklist[] = [];

  async function exec<T extends QueryResultRow>(text: string, params: unknown[] = []): Promise<HasilQuery<T>> {
    const sql = text.replace(/\s+/g, ' ').trim();

    if (/^(CREATE TABLE|CREATE INDEX|ALTER TABLE)/i.test(sql)) {
      return { rows: [], rowCount: 0 };
    }

    // USERS
    if (sql === 'SELECT id FROM users WHERE email = $1') {
      const found = users.filter((u) => u.email === params[0]).map((u) => ({ id: u.id }));
      return { rows: found as unknown as T[], rowCount: found.length };
    }
    if (sql === 'SELECT id FROM users WHERE id = $1') {
      const found = users.filter((u) => u.id === params[0]).map((u) => ({ id: u.id }));
      return { rows: found as unknown as T[], rowCount: found.length };
    }
    if (sql === 'SELECT nama FROM users WHERE id = $1') {
      const found = users.filter((u) => u.id === params[0]).map((u) => ({ nama: u.nama }));
      return { rows: found as unknown as T[], rowCount: found.length };
    }
    if (sql === 'SELECT id, nama, email, password_hash FROM users WHERE email = $1') {
      const found = users.filter((u) => u.email === params[0]);
      return { rows: found as unknown as T[], rowCount: found.length };
    }
    if (sql === 'SELECT id, nama, email FROM users WHERE id = $1') {
      const found = users.filter((u) => u.id === params[0]).map(({ id, nama, email }) => ({ id, nama, email }));
      return { rows: found as unknown as T[], rowCount: found.length };
    }
    if (sql === 'SELECT rencana_initialized, checklist_initialized FROM users WHERE id = $1') {
      const found = users
        .filter((u) => u.id === params[0])
        .map(({ rencana_initialized, checklist_initialized }) => ({ rencana_initialized, checklist_initialized }));
      return { rows: found as unknown as T[], rowCount: found.length };
    }
    if (sql.startsWith('INSERT INTO users')) {
      const [id, nama, email, password_hash] = params as [string, string, string, string];
      if (users.some((u) => u.email === email)) {
        throw Object.assign(new Error('duplicate email'), { code: '23505' });
      }
      users.push({ id, nama, email, password_hash, rencana_initialized: false, checklist_initialized: false });
      return { rows: [], rowCount: 1 };
    }
    if (sql.startsWith('UPDATE users SET rencana_initialized = TRUE')) {
      const u = users.find((x) => x.id === params[0]);
      if (u) u.rencana_initialized = true;
      return { rows: [], rowCount: u ? 1 : 0 };
    }
    if (sql.startsWith('UPDATE users SET checklist_initialized = TRUE')) {
      const u = users.find((x) => x.id === params[0]);
      if (u) u.checklist_initialized = true;
      return { rows: [], rowCount: u ? 1 : 0 };
    }

    // REVIEWS
    if (sql.startsWith('SELECT destinasi_id, user_id, nama_penulis, rating, komentar')) {
      const sorted = [...reviews].sort((a, b) => b.updated_at.getTime() - a.updated_at.getTime());
      return { rows: sorted as unknown as T[], rowCount: sorted.length };
    }
    if (sql.startsWith('INSERT INTO reviews')) {
      const [destinasi_id, user_id, nama_penulis, rating, komentar] = params as [string, string, string, number, string];
      const now = new Date();
      const idx = reviews.findIndex((r) => r.destinasi_id === destinasi_id && r.user_id === user_id);
      if (idx >= 0) {
        reviews[idx] = { ...reviews[idx]!, nama_penulis, rating, komentar, updated_at: now };
        return { rows: [reviews[idx]!] as unknown as T[], rowCount: 1 };
      }
      const baru: FakeReview = { destinasi_id, user_id, nama_penulis, rating, komentar, created_at: now, updated_at: now };
      reviews.push(baru);
      return { rows: [baru] as unknown as T[], rowCount: 1 };
    }
    if (sql === 'DELETE FROM reviews WHERE destinasi_id = $1 AND user_id = $2') {
      const before = reviews.length;
      for (let i = reviews.length - 1; i >= 0; i--) {
        if (reviews[i]!.destinasi_id === params[0] && reviews[i]!.user_id === params[1]) reviews.splice(i, 1);
      }
      return { rows: [], rowCount: before - reviews.length };
    }

    // FAVORIT
    if (sql.startsWith('SELECT destinasi_id FROM user_favorit')) {
      const rows = favorit.filter((f) => f.user_id === params[0]).map(({ destinasi_id }) => ({ destinasi_id }));
      return { rows: rows as unknown as T[], rowCount: rows.length };
    }
    if (sql === 'DELETE FROM user_favorit WHERE user_id = $1') {
      for (let i = favorit.length - 1; i >= 0; i--) if (favorit[i]!.user_id === params[0]) favorit.splice(i, 1);
      return { rows: [], rowCount: 0 };
    }
    if (sql.startsWith('INSERT INTO user_favorit')) {
      const [user_id, destinasi_id] = params as [string, string];
      if (!favorit.some((f) => f.user_id === user_id && f.destinasi_id === destinasi_id)) {
        favorit.push({ user_id, destinasi_id });
      }
      return { rows: [], rowCount: 1 };
    }

    // RIWAYAT KUNJUNGAN
    if (sql.startsWith('SELECT destinasi_id, visited_at FROM riwayat_kunjungan')) {
      const rows = riwayat.filter((r) => r.user_id === params[0]);
      return { rows: rows as unknown as T[], rowCount: rows.length };
    }
    if (sql === 'DELETE FROM riwayat_kunjungan WHERE user_id = $1') {
      for (let i = riwayat.length - 1; i >= 0; i--) if (riwayat[i]!.user_id === params[0]) riwayat.splice(i, 1);
      return { rows: [], rowCount: 0 };
    }
    if (sql.startsWith('INSERT INTO riwayat_kunjungan')) {
      const [user_id, destinasi_id, iso] = params as [string, string, string];
      const visited_at = new Date(iso);
      const idx = riwayat.findIndex((r) => r.user_id === user_id && r.destinasi_id === destinasi_id);
      if (idx >= 0) riwayat[idx]!.visited_at = visited_at;
      else riwayat.push({ user_id, destinasi_id, visited_at });
      return { rows: [], rowCount: 1 };
    }

    // RENCANA PERJALANAN
    if (sql.startsWith('SELECT id, judul, tanggal_mulai')) {
      const rows = rencana.filter((r) => r.user_id === params[0]);
      return { rows: rows as unknown as T[], rowCount: rows.length };
    }
    if (sql === 'DELETE FROM rencana_perjalanan WHERE user_id = $1') {
      for (let i = rencana.length - 1; i >= 0; i--) if (rencana[i]!.user_id === params[0]) rencana.splice(i, 1);
      return { rows: [], rowCount: 0 };
    }
    if (sql.startsWith('INSERT INTO rencana_perjalanan')) {
      const [id, user_id, judul, mulai, selesai, destJson, catatan, anggaran, pengJson] = params as [
        string,
        string,
        string,
        string,
        string,
        string,
        string,
        number,
        string,
      ];
      rencana.push({
        id,
        user_id,
        judul,
        tanggal_mulai: new Date(mulai),
        tanggal_selesai: new Date(selesai),
        daftar_destinasi_id: JSON.parse(destJson) as string[],
        catatan,
        anggaran,
        daftar_pengeluaran: JSON.parse(pengJson) as unknown[],
        updated_at: new Date(),
      });
      return { rows: [], rowCount: 1 };
    }

    // CHECKLIST
    if (sql.startsWith('SELECT id, nama, selesai FROM user_checklist')) {
      const rows = checklist.filter((c) => c.user_id === params[0]).sort((a, b) => a.urutan - b.urutan);
      return { rows: rows as unknown as T[], rowCount: rows.length };
    }
    if (sql === 'DELETE FROM user_checklist WHERE user_id = $1') {
      for (let i = checklist.length - 1; i >= 0; i--) if (checklist[i]!.user_id === params[0]) checklist.splice(i, 1);
      return { rows: [], rowCount: 0 };
    }
    if (sql.startsWith('INSERT INTO user_checklist')) {
      const [id, user_id, nama, selesai, urutan] = params as [string, string, string, boolean, number];
      checklist.push({ id, user_id, nama, selesai, urutan });
      return { rows: [], rowCount: 1 };
    }

    throw new Error(`FakeDb tidak mengenal query: ${sql}`);
  }

  const client: DbClient = { query: exec };
  return {
    users,
    reviews,
    query: exec,
    async transaction<T>(fn: (tx: DbClient) => Promise<T>): Promise<T> {
      return fn(client);
    },
    async close() {},
  };
}
