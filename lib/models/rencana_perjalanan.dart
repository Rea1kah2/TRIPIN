
import 'pengeluaran.dart';

class RencanaPerjalanan {
  // ==========================================
  // KODE ASLI - TIDAK DIHAPUS
  // ==========================================

  final String id;
  final String judul;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final List<String> daftarDestinasiId;
  final String catatan;

  // ==========================================
  // TAMBAHAN FITUR ANGGARAN PERJALANAN
  // ==========================================

  final double anggaran;
  final List<Pengeluaran> daftarPengeluaran;

  const RencanaPerjalanan({
    required this.id,
    required this.judul,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.daftarDestinasiId,
    this.catatan = '',

    // Parameter tambahan
    this.anggaran = 0,
    this.daftarPengeluaran = const [],
  });

  // ==========================================
  // TAMBAHAN PERHITUNGAN ANGGARAN
  // ==========================================

  double get totalPengeluaran {
    return daftarPengeluaran.fold(
      0.0,
          (total, item) => total + item.nominal,
    );
  }

  double get sisaAnggaran {
    return anggaran - totalPengeluaran;
  }

  // ==========================================
  // KODE ASLI copyWith + TAMBAHAN
  // ==========================================

  RencanaPerjalanan copyWith({
    String? judul,
    DateTime? tanggalMulai,
    DateTime? tanggalSelesai,
    List<String>? daftarDestinasiId,
    String? catatan,

    // Parameter tambahan
    double? anggaran,
    List<Pengeluaran>? daftarPengeluaran,
  }) {
    return RencanaPerjalanan(
      id: id,
      judul: judul ?? this.judul,
      tanggalMulai: tanggalMulai ?? this.tanggalMulai,
      tanggalSelesai: tanggalSelesai ?? this.tanggalSelesai,
      daftarDestinasiId:
      daftarDestinasiId ?? this.daftarDestinasiId,
      catatan: catatan ?? this.catatan,

      // Data tambahan
      anggaran: anggaran ?? this.anggaran,
      daftarPengeluaran:
      daftarPengeluaran ?? this.daftarPengeluaran,
    );
  }

  // ==========================================
  // KODE ASLI toJson + TAMBAHAN
  // ==========================================

  Map<String, dynamic> toJson() => {
    'id': id,
    'judul': judul,
    'tanggalMulai': tanggalMulai.toIso8601String(),
    'tanggalSelesai': tanggalSelesai.toIso8601String(),
    'daftarDestinasiId': daftarDestinasiId,
    'catatan': catatan,

    // Data tambahan
    'anggaran': anggaran,
    'daftarPengeluaran':
    daftarPengeluaran.map((e) => e.toJson()).toList(),
  };

  // ==========================================
  // KODE ASLI fromJson + TAMBAHAN
  // ==========================================

  factory RencanaPerjalanan.fromJson(
      Map<String, dynamic> json) =>
      RencanaPerjalanan(
        id: json['id'] as String,
        judul: json['judul'] as String,
        tanggalMulai:
        DateTime.parse(json['tanggalMulai'] as String),
        tanggalSelesai:
        DateTime.parse(json['tanggalSelesai'] as String),
        daftarDestinasiId:
        List<String>.from(json['daftarDestinasiId'] as List),
        catatan: json['catatan'] as String? ?? '',

        // Membaca data tambahan
        anggaran: (json['anggaran'] as num?)?.toDouble() ?? 0,
        daftarPengeluaran:
        (json['daftarPengeluaran'] as List? ?? [])
            .map((e) => Pengeluaran.fromJson(
          Map<String, dynamic>.from(e as Map),
        ))
            .toList(),
      );
}
