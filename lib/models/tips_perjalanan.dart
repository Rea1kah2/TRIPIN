class TipsPerjalanan {
  final String id;
  final String kategori;
  final String musimTerbaik;
  final String catatanCuaca;
  final String suasanaHighlight;
  final List<String> perlengkapanWajib;

  const TipsPerjalanan({
    required this.id,
    required this.kategori,
    required this.musimTerbaik,
    required this.catatanCuaca,
    required this.suasanaHighlight,
    required this.perlengkapanWajib,
  });
}