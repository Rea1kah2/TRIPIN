import { describe, expect, it } from 'vitest';
import { buatApp } from '../src/app.js';
import type { Config } from '../src/config.js';
import { buatFakeDb } from './fakeDb.js';
import { fakeLlm, teks } from './fakeLlm.js';

const cfg: Config = {
  port: 0,
  host: '127.0.0.1',
  geminiApiKey: '',
  geminiModel: 'test',
  geminiFallbackModels: [],
  authSecret: 'rahasia-super-panjang-minimal-32-karakter-untuk-uji',
  appKey: '',
  rateLimitPerMinute: 100,
};

async function daftarDanMasuk(app: Awaited<ReturnType<typeof buatApp>>, nama: string, email: string) {
  await app.inject({ method: 'POST', url: '/api/auth/register', payload: { nama, email, password: 'password123' } });
  const res = await app.inject({ method: 'POST', url: '/api/auth/login', payload: { email, password: 'password123' } });
  return res.json() as { token: string; user: { id: string; nama: string; email: string } };
}

describe('REST /api/reviews & /api/user/*', () => {
  it('sinkronisasi favorit, riwayat, rencana + pengeluaran, dan checklist terisolasi per user termasuk d46', async () => {
    const db = buatFakeDb();
    const app = await buatApp(cfg, fakeLlm([teks('ok')]), db);

    const ariel = await daftarDanMasuk(app, 'Ariel', 'ariel@example.com');
    const indah = await daftarDanMasuk(app, 'Indah', 'indah@example.com');

    // Awal: rencanaInitialized & checklistInitialized false (agar HP kedua tahu belum diinisialisasi)
    const awal = await app.inject({
      method: 'GET',
      url: '/api/user/data',
      headers: { authorization: `Bearer ${ariel.token}` },
    });
    expect(awal.statusCode).toBe(200);
    expect(awal.json().rencanaInitialized).toBe(false);
    expect(awal.json().checklistInitialized).toBe(false);

    // Simpan favorit (termasuk d46 di luar katalog backend d01..d32)
    const fav = await app.inject({
      method: 'PUT',
      url: '/api/user/favorit',
      headers: { authorization: `Bearer ${ariel.token}` },
      payload: { favoritIds: ['d01', 'd46', 'd01'] },
    });
    expect(fav.statusCode).toBe(200);
    expect(fav.json().jumlah).toBe(2);

    // Simpan riwayat kunjungan
    const riw = await app.inject({
      method: 'PUT',
      url: '/api/user/riwayat',
      headers: { authorization: `Bearer ${ariel.token}` },
      payload: { riwayatKunjungan: { d46: '2026-12-10T08:00:00.000Z' } },
    });
    expect(riw.statusCode).toBe(200);

    // Simpan rencana dengan anggaran & daftar pengeluaran
    const ren = await app.inject({
      method: 'PUT',
      url: '/api/user/rencana',
      headers: { authorization: `Bearer ${ariel.token}` },
      payload: {
        rencana: [
          {
            id: 'r1',
            judul: 'Trip Toba',
            tanggalMulai: '2026-12-20T00:00:00.000Z',
            tanggalSelesai: '2026-12-22T00:00:00.000Z',
            daftarDestinasiId: ['d01', 'd46'],
            catatan: 'Bawa jaket',
            anggaran: 1500000,
            daftarPengeluaran: [
              {
                id: 'p1',
                judul: 'Kapal Samosir',
                kategori: 'Transportasi',
                nominal: 200000,
                tanggal: '2026-12-20T09:00:00.000Z',
              },
            ],
          },
        ],
      },
    });
    expect(ren.statusCode).toBe(200);

    // Simpan checklist
    const chk = await app.inject({
      method: 'PUT',
      url: '/api/user/checklist',
      headers: { authorization: `Bearer ${ariel.token}` },
      payload: { checklist: [{ id: 'c1', nama: 'Powerbank', selesai: true }] },
    });
    expect(chk.statusCode).toBe(200);

    // Verifikasi data Ariel saat login di perangkat kedua
    const dataAriel = (
      await app.inject({ method: 'GET', url: '/api/user/data', headers: { authorization: `Bearer ${ariel.token}` } })
    ).json();
    expect(dataAriel.favoritIds).toEqual(['d01', 'd46']);
    expect(dataAriel.riwayatKunjungan.d46).toBe('2026-12-10T08:00:00.000Z');
    expect(dataAriel.rencanaInitialized).toBe(true);
    expect(dataAriel.rencana[0].anggaran).toBe(1500000);
    expect(dataAriel.rencana[0].daftarPengeluaran[0].judul).toBe('Kapal Samosir');
    expect(dataAriel.checklistInitialized).toBe(true);
    expect(dataAriel.checklist).toEqual([{ id: 'c1', nama: 'Powerbank', selesai: true }]);

    // Verifikasi isolasi: data Indah tetap kosong dan tidak tercampur (ID 'r1' Indah juga tidak bentrok!)
    const dataIndah = (
      await app.inject({ method: 'GET', url: '/api/user/data', headers: { authorization: `Bearer ${indah.token}` } })
    ).json();
    expect(dataIndah.favoritIds).toEqual([]);
    expect(dataIndah.rencana).toEqual([]);
    expect(dataIndah.rencanaInitialized).toBe(false);
  });

  it('ulasan dibagi lintas user tetapi hanya pemilik yang bisa menghapus ulasannya sendiri', async () => {
    const db = buatFakeDb();
    const app = await buatApp(cfg, fakeLlm([teks('ok')]), db);

    const ariel = await daftarDanMasuk(app, 'Ariel', 'ariel@example.com');
    const nazwa = await daftarDanMasuk(app, 'Nazwa', 'nazwa@example.com');

    // Ariel tulis ulasan untuk d46
    const put1 = await app.inject({
      method: 'PUT',
      url: '/api/reviews/d46',
      headers: { authorization: `Bearer ${ariel.token}` },
      payload: { rating: 5, komentar: 'Keren banget!' },
    });
    expect(put1.statusCode).toBe(200);
    expect(put1.json().review.namaPenulis).toBe('Ariel');

    // Nazwa melihat semua ulasan (publik)
    const list = await app.inject({ method: 'GET', url: '/api/reviews' });
    expect(list.statusCode).toBe(200);
    expect(list.json().reviews).toHaveLength(1);

    // Nazwa mencoba DELETE /api/reviews/d46 -> hanya menghapus milik Nazwa (tidak menghapus milik Ariel)
    await app.inject({
      method: 'DELETE',
      url: '/api/reviews/d46',
      headers: { authorization: `Bearer ${nazwa.token}` },
    });
    const listAfter = await app.inject({ method: 'GET', url: '/api/reviews' });
    expect(listAfter.json().reviews).toHaveLength(1);

    // Ariel menghapus miliknya sendiri -> terhapus
    await app.inject({
      method: 'DELETE',
      url: '/api/reviews/d46',
      headers: { authorization: `Bearer ${ariel.token}` },
    });
    const listEmpty = await app.inject({ method: 'GET', url: '/api/reviews' });
    expect(listEmpty.json().reviews).toHaveLength(0);
  });

  it('endpoint terproteksi menolak permintaan tanpa token (401)', async () => {
    const app = await buatApp(cfg, fakeLlm([teks('ok')]), buatFakeDb());
    expect((await app.inject({ method: 'GET', url: '/api/user/data' })).statusCode).toBe(401);
    expect((await app.inject({ method: 'PUT', url: '/api/user/favorit', payload: { favoritIds: [] } })).statusCode).toBe(401);
    expect((await app.inject({ method: 'PUT', url: '/api/reviews/d01', payload: { rating: 5 } })).statusCode).toBe(401);
  });
});
