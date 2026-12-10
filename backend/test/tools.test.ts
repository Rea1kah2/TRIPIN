import { describe, expect, it } from 'vitest';
import { deklarasiTool, jalankanTool } from '../src/ai/tools.js';

const ctx = { hariIni: '2026-10-02' };

describe('tools', () => {
  it('semua deklarasi punya nama unik dan handler', async () => {
    const nama = deklarasiTool.map((d) => d.name);
    expect(new Set(nama).size).toBe(nama.length);
    for (const n of nama) {
      const h = await jalankanTool(n!, {}, ctx);
      expect(h.output.error ?? '').not.toMatch(/tidak dikenal/);
    }
  });

  it('cari_destinasi mengembalikan bentuk ringkas tanpa gambar', async () => {
    const h = await jalankanTool('cari_destinasi', { kategori: 'Pantai', lokasi: 'Serdang Bedagai' }, ctx);
    expect(h.output.jumlah).toBe(2);
    expect(h.events).toEqual([{ type: 'destinasi', ids: ['d12', 'd17'] }]);
    const item = (h.output.hasil as Record<string, unknown>[])[0]!;
    expect(item).toHaveProperty('nama');
    expect(item).not.toHaveProperty('imageUrl');
  });

  it('cari_destinasi menolak tipe argumen yang salah tanpa melempar', async () => {
    const h = await jalankanTool('cari_destinasi', { hargaMaks: 'murah' }, ctx);
    expect(h.output.error).toBeDefined();
  });

  it('detail_destinasi: ada dan tidak ada', async () => {
    expect(((await jalankanTool('detail_destinasi', { id: 'd01' }, ctx)).output.destinasi as { nama: string }).nama).toBe('Danau Toba');
    expect((await jalankanTool('detail_destinasi', { id: 'zzz' }, ctx)).output.error).toMatch(/tidak ada/);
  });

  it('cari_destinasi otomatis menampilkan kartu (maks 6) kecuali tampilkan=false', async () => {
    const h = await jalankanTool('cari_destinasi', { limit: 10 }, ctx);
    expect(h.events).toHaveLength(1);
    expect((h.events[0] as { ids: string[] }).ids).toHaveLength(6);

    const diam = await jalankanTool('cari_destinasi', { limit: 3, tampilkan: false }, ctx);
    expect(diam.events).toEqual([]);
    expect(diam.output.jumlah).toBe(3);
  });

  it('cari_destinasi tanpa hasil tidak memunculkan kartu kosong', async () => {
    const h = await jalankanTool('cari_destinasi', { kategori: 'Pantai', lokasi: 'Karo' }, ctx);
    expect(h.output.jumlah).toBe(0);
    expect(h.events).toEqual([]);
  });

  it('tool tampilan lama sudah dihapus', async () => {
    expect(deklarasiTool.map((d) => d.name)).not.toContain('tampilkan_destinasi');
    expect((await jalankanTool('tampilkan_destinasi', { ids: ['d01'] }, ctx)).output.error).toMatch(/tidak dikenal/);
  });

  it('usulkan_rencana: menormalkan draf', async () => {
    const h = await jalankanTool(
      'usulkan_rencana',
      { judul: '  Liburan Toba  ', destinasiIds: ['d01', 'd01', 'nope', 'd08'], jumlahHari: 99, tanggalMulai: '2026-10-10' },
      ctx,
    );
    expect(h.events).toEqual([
      {
        type: 'rencana',
        draft: { judul: 'Liburan Toba', tanggalMulai: '2026-10-10', jumlahHari: 14, destinasiIds: ['d01', 'd08'], catatan: '' },
      },
    ]);
    expect(h.output.catatan).toMatch(/Jangan klaim sudah disimpan/);
  });

  it('usulkan_rencana: tanggal tidak valid ditolak', async () => {
    for (const t of ['besok', '2026-02-30', '10/10/2026']) {
      const h = await jalankanTool('usulkan_rencana', { judul: 'x', destinasiIds: ['d01'], tanggalMulai: t }, ctx);
      expect(h.output.error, t).toBeDefined();
      expect(h.events).toEqual([]);
    }
  });

  it('tool tidak dikenal -> error, tidak melempar', async () => {
    expect((await jalankanTool('hapus_semua', {}, ctx)).output.error).toMatch(/tidak dikenal/);
  });

  it('jarak nyata hanya muncul bila posisi pengguna diketahui; terdekat memakai posisi', async () => {
    const tanpa = await jalankanTool('cari_destinasi', { urut: 'terdekat', limit: 3 }, ctx);
    expect(JSON.stringify(tanpa.output.hasil)).not.toContain('jarakDariPenggunaKm');
    expect(String(tanpa.output.catatan)).toMatch(/Lokasi pengguna belum diketahui/);

    const dengan = await jalankanTool('cari_destinasi', { urut: 'terdekat', limit: 3 }, { ...ctx, posisi: { lat: 3.5306, lng: 98.6596 } });
    const hasil = dengan.output.hasil as { id: string; jarakDariPenggunaKm: number }[];
    expect(hasil[0]?.id).toBe('d04'); // Taman Cadika, tempat pengguna berdiri
    expect(hasil[0]?.jarakDariPenggunaKm).toBeLessThan(0.5);
    expect(hasil.map((h) => h.jarakDariPenggunaKm)).toEqual([...hasil.map((h) => h.jarakDariPenggunaKm)].sort((a, b) => a - b));
    expect(dengan.output.catatan).toBeUndefined();
  });
});
