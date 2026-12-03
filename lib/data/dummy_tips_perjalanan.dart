import '../models/tips_perjalanan.dart';

const List<TipsPerjalanan> dummyTipsPerjalanan = [
  TipsPerjalanan(
    id: 'tip-alam',
    kategori: 'Wisata Alam & Danau',
    musimTerbaik: 'Pagi hari (06.30 - 09.30 WIB) saat cuaca cerah',
    catatanCuaca: 'Angin sepoi-sepoi, suhu bisa turun saat sore hari',
    suasanaHighlight: 'Pemandangan terbuka, cocok untuk foto lanskap & santai',
    perlengkapanWajib: [
      'Kacamata hitam & sunblock',
      'Jaket tipis atau outer',
      'Botol air minum',
      'Alas kaki nyaman',
    ],
  ),
  TipsPerjalanan(
    id: 'tip-kuliner',
    kategori: 'Kuliner & Kota',
    musimTerbaik: 'Sore hingga malam hari',
    catatanCuaca: 'Ramai saat akhir pekan, siapkan payung lipat',
    suasanaHighlight: 'Banyak pilihan jajanan lokal dan spot nongkrong',
    perlengkapanWajib: [
      'Payung lipat atau jas hujan kecil',
      'Power bank',
      'Dompet / metode pembayaran cashless',
      'Tisu basah & hand sanitizer',
    ],
  ),
  TipsPerjalanan(
    id: 'tip-budaya',
    kategori: 'Budaya & Sejarah',
    musimTerbaik: 'Pagi atau menjelang sore',
    catatanCuaca: 'Sebagian area outdoor, gunakan pakaian sopan & nyaman',
    suasanaHighlight: 'Edukasi visual, arsitektur khas, dan spot cerita',
    perlengkapanWajib: [
      'Topi atau kipas tangan',
      'Kamera atau HP penuh memori',
      'Catatan itinerary singkat',
    ],
  ),
];

TipsPerjalanan cariTipsBerdasarkanKategori(String? kategori) {
  if (kategori == null || kategori.trim().isEmpty) {
    return dummyTipsPerjalanan.first;
  }
  final lower = kategori.toLowerCase();
  if (lower.contains('kuliner') || lower.contains('kota')) {
    return dummyTipsPerjalanan[1];
  }
  if (lower.contains('budaya') || lower.contains('sejarah')) {
    return dummyTipsPerjalanan[2];
  }
  return dummyTipsPerjalanan.first;
}