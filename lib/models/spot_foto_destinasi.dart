class SpotFotoDestinasi {
  final String id;
  final String namaSpot;
  final String waktuTerbaik;
  final String sudutKamera;
  final String tipsPose;

  const SpotFotoDestinasi({
    required this.id,
    required this.namaSpot,
    required this.waktuTerbaik,
    required this.sudutKamera,
    required this.tipsPose,
  });
}

const List<SpotFotoDestinasi> daftarSpotFotoDestinasi = [
  SpotFotoDestinasi(
    id: 'sf-01',
    namaSpot: 'Gardu Pandang Puncak & Danau',
    waktuTerbaik: '06.45 - 08.15 WIB',
    sudutKamera: 'Wide angle 0.5x menghadap garis air',
    tipsPose: 'Berdiri menghadap lanskap dengan latar kabut tipis pagi.',
  ),
  SpotFotoDestinasi(
    id: 'sf-02',
    namaSpot: 'Koridor Arsitektur & Taman Kota',
    waktuTerbaik: '16.30 - 17.45 WIB',
    sudutKamera: 'Eye-level dengan simetri bangunan',
    tipsPose: 'Manfaatkan cahaya sore keemasan dari arah samping.',
  ),
  SpotFotoDestinasi(
    id: 'sf-03',
    namaSpot: 'Jalur Pohon & Bukit Hijau',
    waktuTerbaik: '08.00 - 10.00 WIB',
    sudutKamera: 'Low angle agar pepohonan terlihat megah',
    tipsPose: 'Candid berjalan santai mengikuti jalur setapak.',
  ),
];