class CatatanHighlightDestinasi {
  final String id;
  final String judul;
  final String lokasiSingkat;
  final String labelMood;
  final String estimasiBiayaHarian;
  final String ringkasanSingkat;

  const CatatanHighlightDestinasi({
    required this.id,
    required this.judul,
    required this.lokasiSingkat,
    required this.labelMood,
    required this.estimasiBiayaHarian,
    required this.ringkasanSingkat,
  });
}

const List<CatatanHighlightDestinasi> daftarHighlightDestinasi = [
  CatatanHighlightDestinasi(
    id: 'hl-01',
    judul: 'Panorama Danau & Perbukitan',
    lokasiSingkat: 'Sumatera Utara',
    labelMood: 'Tenang & Segar',
    estimasiBiayaHarian: 'Rp150.000 - Rp300.000',
    ringkasanSingkat: 'Cocok untuk jalan santai pagi, foto panorama, dan rehat sejenak.',
  ),
  CatatanHighlightDestinasi(
    id: 'hl-02',
    judul: 'Kuliner Malam & Sudut Kota',
    lokasiSingkat: 'Pusat Kota',
    labelMood: 'Ramai & Berwarna',
    estimasiBiayaHarian: 'Rp100.000 - Rp220.000',
    ringkasanSingkat: 'Banyak pilihan kuliner lokal, lampu kota, dan spot nongkrong sore-malam.',
  ),
  CatatanHighlightDestinasi(
    id: 'hl-03',
    judul: 'Jalur Hijau & Udara Sejuk',
    lokasiSingkat: 'Dataran Tinggi',
    labelMood: 'Aktif & Asri',
    estimasiBiayaHarian: 'Rp120.000 - Rp250.000',
    ringkasanSingkat: 'Ideal untuk eksplorasi ringan, udara dingin, dan kebun/taman terbuka.',
  ),
];