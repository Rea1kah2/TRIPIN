class RekomendasiOlehOleh {
  final String id;
  final String namaItem;
  final String kategori; // 'Kuliner Kering', 'Minuman & Biji', 'Kerajinan'
  final int estimasiHarga;
  final String tipsBawa;

  const RekomendasiOlehOleh({
    required this.id,
    required this.namaItem,
    required this.kategori,
    required this.estimasiHarga,
    required this.tipsBawa,
  });
}

const List<RekomendasiOlehOleh> daftarOlehOlehRekomendasi = [
  RekomendasiOlehOleh(
    id: 'ol-01',
    namaItem: 'Kopi Sidikalang / Bubuk Khas Daerah',
    kategori: 'Minuman & Biji',
    estimasiHarga: 45000,
    tipsBawa: 'Pilih kemasan tertutup rapat agar aroma tetap terjaga selama perjalanan.',
  ),
  RekomendasiOlehOleh(
    id: 'ol-02',
    namaItem: 'Camilan Kering & Kacang/Kue Tradisional',
    kategori: 'Kuliner Kering',
    estimasiHarga: 30000,
    tipsBawa: 'Simpan di bagian atas tas agar tidak mudah hancur tertindih.',
  ),
  RekomendasiOlehOleh(
    id: 'ol-03',
    namaItem: 'Kain Tenun / Kerajinan Tangan Lokal',
    kategori: 'Kerajinan',
    estimasiHarga: 120000,
    tipsBawa: 'Lipat rapi di dalam plastik pelindung agar bebas lembap.',
  ),
  RekomendasiOlehOleh(
    id: 'ol-04',
    namaItem: 'Sirup / Selai Buah Lokal',
    kategori: 'Kuliner Kering',
    estimasiHarga: 35000,
    tipsBawa: 'Bungkus botol/kemasan dengan kain atau bubble wrap saat di perjalanan.',
  ),
];