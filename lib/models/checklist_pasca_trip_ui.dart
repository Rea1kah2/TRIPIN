class ItemEvaluasiPascaTripUi {
  final String id;
  final String kategori; // 'Dokumentasi', 'Keuangan', 'Rencana Lanjut'
  final String tugas;
  final String keterangan;

  const ItemEvaluasiPascaTripUi({
    required this.id,
    required this.kategori,
    required this.tugas,
    required this.keterangan,
  });
}

const List<ItemEvaluasiPascaTripUi> daftarEvaluasiPascaTrip = [
  ItemEvaluasiPascaTripUi(
    id: 'post-01',
    kategori: 'Dokumentasi',
    tugas: 'Sortir & cadangkan foto/video terbaik ke folder',
    keterangan: 'Memudahkan memilih momen favorit tanpa menumpuk file mentah.',
  ),
  ItemEvaluasiPascaTripUi(
    id: 'post-02',
    kategori: 'Keuangan',
    tugas: 'Rekap pengeluaran aktual vs estimasi awal',
    keterangan: 'Membantu memperkirakan biaya perjalanan berikutnya agar lebih akurat.',
  ),
  ItemEvaluasiPascaTripUi(
    id: 'post-03',
    kategori: 'Rencana Lanjut',
    tugas: 'Catat spot yang ingin dikunjungi ulang atau dilewati',
    keterangan: 'Menjadi bahan referensi untuk menyusun rute liburan selanjutnya.',
  ),
];