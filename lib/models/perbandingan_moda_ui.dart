class ProfilModePerjalananUi {
  final String id;
  final String mode; // 'Solo Trip', 'Teman / Rombongan', 'Keluarga'
  final String ritmeIdeal;
  final String kisaranBiayaHarian;
  final String keunggulanUtama;
  final String saranPenyesuaian;

  const ProfilModePerjalananUi({
    required this.id,
    required this.mode,
    required this.ritmeIdeal,
    required this.kisaranBiayaHarian,
    required this.keunggulanUtama,
    required this.saranPenyesuaian,
  });
}

const List<ProfilModePerjalananUi> daftarProfilModePerjalanan = [
  ProfilModePerjalananUi(
    id: 'mode-solo',
    mode: 'Solo Trip',
    ritmeIdeal: 'Fleksibel & cepat menyesuaikan suasana hati',
    kisaranBiayaHarian: 'Rp120.000 - Rp260.000 / hari',
    keunggulanUtama: 'Bebas pindah spot kapan saja tanpa menunggu jadwal orang lain.',
    saranPenyesuaian: 'Utamakan jalur yang aman, bawa power bank penuh, dan kabari titik lokasi berkala.',
  ),
  ProfilModePerjalananUi(
    id: 'mode-teman',
    mode: 'Teman / Rombongan',
    ritmeIdeal: 'Dinamis dengan waktu kumpul & makan bersama',
    kisaranBiayaHarian: 'Rp150.000 - Rp320.000 / hari',
    keunggulanUtama: 'Biaya transportasi & kuliner bisa patungan, cocok untuk foto ramai-ramai.',
    saranPenyesuaian: 'Sepakati titik kumpul dan batas waktu rehat agar jadwal tidak molor.',
  ),
  ProfilModePerjalananUi(
    id: 'mode-keluarga',
    mode: 'Keluarga',
    ritmeIdeal: 'Santai dengan jeda istirahat cukup panjang',
    kisaranBiayaHarian: 'Rp200.000 - Rp450.000 / hari',
    keunggulanUtama: 'Nyaman untuk semua usia dengan fokus akses mudah dan tempat rehat memadai.',
    saranPenyesuaian: 'Hindari perpindahan terlalu jauh dalam satu waktu dan siapkan bekal/obat ringan.',
  ),
];