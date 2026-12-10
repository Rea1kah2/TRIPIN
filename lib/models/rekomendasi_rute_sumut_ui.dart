class RekomendasiJalurSumutUi {
  final String id;
  final String namaJalur;
  final String durasiPerkiraan;
  final String karakterJalur;
  final List<String> titikSinggah;
  final String tipsJalur;

  const RekomendasiJalurSumutUi({
    required this.id,
    required this.namaJalur,
    required this.durasiPerkiraan,
    required this.karakterJalur,
    required this.titikSinggah,
    required this.tipsJalur,
  });
}

const List<RekomendasiJalurSumutUi> daftarJalurSumutRekomendasi = [
  RekomendasiJalurSumutUi(
    id: 'jalur-toba',
    namaJalur: 'Koridor Danau Toba, Samosir & Simalungun',
    durasiPerkiraan: '2 - 3 Hari',
    karakterJalur: 'Panorama danau, perbukitan & budaya Batak',
    titikSinggah: [
      'Bukit Indah Simarjarunjung',
      'Tomok, Pulau Samosir',
      'Bukit Holbung & Menara Pandang Tele',
    ],
    tipsJalur: 'Berangkat lebih awal agar waktu tempuh dan jadwal penyeberangan/istirahat lebih leluasa.',
  ),
  RekomendasiJalurSumutUi(
    id: 'jalur-karo',
    namaJalur: 'Koridor Berastagi, Sibolangit & Karo',
    durasiPerkiraan: '1 - 2 Hari',
    karakterJalur: 'Udara sejuk dataran tinggi, air terjun & wisata alam',
    titikSinggah: [
      'Air Terjun Sikulikap',
      'Berastagi & Bukit Gundaling',
      'Danau Lau Kawar & Gunung Sibayak',
    ],
    tipsJalur: 'Siapkan jaket hangat dan alas kaki yang tidak licin terutama saat menuju air terjun atau kawah.',
  ),
  RekomendasiJalurSumutUi(
    id: 'jalur-medan-pesisir',
    namaJalur: 'Koridor Kota Medan & Pesisir Sekitarnya',
    durasiPerkiraan: '1 Hari',
    karakterJalur: 'Wisata sejarah, kuliner khas & pantai pesisir',
    titikSinggah: [
      'Istana Maimun & Masjid Raya Al-Mashun',
      'Tjong A Fie Mansion & Merdeka Walk',
      'Soto Sinar Pagi / Pantai Cermin',
    ],
    tipsJalur: 'Susun urutan kunjungan berdasarkan jam buka museum/situs dan kepadatan lalu lintas kota.',
  ),
];