class TipsKeamananPerjalanan {
  final String id;
  final String kategori; // 'Rute & Kendaraan', 'Barang & Dokumen', 'Cuaca & Kesehatan'
  final String judulPoin;
  final String prioritas; // 'Utama', 'Tambahan'
  final String panduanSingkat;

  const TipsKeamananPerjalanan({
    required this.id,
    required this.kategori,
    required this.judulPoin,
    required this.prioritas,
    required this.panduanSingkat,
  });
}

const List<TipsKeamananPerjalanan> daftarTipsKeamanan = [
  TipsKeamananPerjalanan(
    id: 'sec-01',
    kategori: 'Rute & Kendaraan',
    judulPoin: 'Cek bahan bakar, rem, & tekanan ban sebelum berangkat',
    prioritas: 'Utama',
    panduanSingkat: 'Pastikan kondisi kendaraan prima terutama untuk rute tanjakan atau luar kota.',
  ),
  TipsKeamananPerjalanan(
    id: 'sec-02',
    kategori: 'Rute & Kendaraan',
    judulPoin: 'Unduh peta offline / simpan titik lokasi utama',
    prioritas: 'Tambahan',
    panduanSingkat: 'Membantu navigasi ketika sinyal di beberapa titik wisata melemah.',
  ),
  TipsKeamananPerjalanan(
    id: 'sec-03',
    kategori: 'Barang & Dokumen',
    judulPoin: 'Pisahkan uang tunai, kartu identitas, & power bank',
    prioritas: 'Utama',
    panduanSingkat: 'Simpan di kompartemen yang mudah dipantau dan tidak tercampur barang berat.',
  ),
  TipsKeamananPerjalanan(
    id: 'sec-04',
    kategori: 'Cuaca & Kesehatan',
    judulPoin: 'Siapkan air minum, obat pribadi, & pelindung cuaca',
    prioritas: 'Utama',
    panduanSingkat: 'Sesuaikan dengan perkiraan cuaca setempat agar tubuh tetap fit sepanjang hari.',
  ),
];