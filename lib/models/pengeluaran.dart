class Pengeluaran {
  final String id;
  final String judul;
  final String kategori;
  final double nominal;
  final DateTime tanggal;

  const Pengeluaran({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.nominal,
    required this.tanggal,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'judul': judul,
    'kategori': kategori,
    'nominal': nominal,
    'tanggal': tanggal.toIso8601String(),
  };

  factory Pengeluaran.fromJson(Map<String, dynamic> json) {
    return Pengeluaran(
      id: json['id'] as String,
      judul: json['judul'] as String,
      kategori: json['kategori'] as String,
      nominal: (json['nominal'] as num).toDouble(),
      tanggal: DateTime.parse(json['tanggal'] as String),
    );
  }
}