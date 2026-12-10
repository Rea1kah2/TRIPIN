class RekomendasiPenginapanUi {
  final String id;
  final String namaOpsi;
  final String tipeAkomodasi; // 'Homestay', 'Hotel', 'Rest & Alam'
  final String waktuCheckIn;
  final int perkiraanTarifMalam;
  final String catatanKenyamanan;

  const RekomendasiPenginapanUi({
    required this.id,
    required this.namaOpsi,
    required this.tipeAkomodasi,
    required this.waktuCheckIn,
    required this.perkiraanTarifMalam,
    required this.catatanKenyamanan,
  });
}

const List<RekomendasiPenginapanUi> daftarPenginapanRekomendasi = [
  RekomendasiPenginapanUi(
    id: 'pg-01',
    namaOpsi: 'Homestay Keluarga Sekitar Destinasi',
    tipeAkomodasi: 'Homestay',
    waktuCheckIn: 'Mulai 14.00 WIB',
    perkiraanTarifMalam: 180000,
    catatanKenyamanan: 'Suasana rumahan, dekat area kuliner, dan ramah untuk rombongan kecil.',
  ),
  RekomendasiPenginapanUi(
    id: 'pg-02',
    namaOpsi: 'Hotel Kota / Jalur Utama',
    tipeAkomodasi: 'Hotel',
    waktuCheckIn: 'Mulai 14.00 WIB · Check-out 12.00 WIB',
    perkiraanTarifMalam: 320000,
    catatanKenyamanan: 'Akses jalan mudah, parkiran terjaga, dan fasilitas istirahat lengkap.',
  ),
  RekomendasiPenginapanUi(
    id: 'pg-03',
    namaOpsi: 'Area Perbukitan / Glamping & Rehat Alam',
    tipeAkomodasi: 'Rest & Alam',
    waktuCheckIn: 'Mulai 15.00 WIB',
    perkiraanTarifMalam: 260000,
    catatanKenyamanan: 'Udara sejuk malam hari, siapkan jaket tebal dan senter kecil.',
  ),
];