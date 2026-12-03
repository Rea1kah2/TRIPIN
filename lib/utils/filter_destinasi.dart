import '../models/destinasi.dart';

enum UrutanDestinasi { bawaan, ratingTertinggi, hargaTerendah, hargaTertinggi, namaAZ }

extension UrutanDestinasiLabel on UrutanDestinasi {
  String get label {
    switch (this) {
      case UrutanDestinasi.bawaan:
        return 'Bawaan';
      case UrutanDestinasi.ratingTertinggi:
        return 'Rating tertinggi';
      case UrutanDestinasi.hargaTerendah:
        return 'Harga terendah';
      case UrutanDestinasi.hargaTertinggi:
        return 'Harga tertinggi';
      case UrutanDestinasi.namaAZ:
        return 'Nama A-Z';
    }
  }
}

/// Pilihan filter pada layar Jelajah. Murni data, tanpa ketergantungan ke UI.
class FilterDestinasi {
  final UrutanDestinasi urutan;

  /// Batas harga tiket maksimum. null = tanpa batas, 0 = hanya yang gratis.
  final int? hargaMaks;

  /// Rating minimum. 0 = semua rating.
  final double ratingMin;
  final bool hanyaFavorit;

  const FilterDestinasi({
    this.urutan = UrutanDestinasi.bawaan,
    this.hargaMaks,
    this.ratingMin = 0,
    this.hanyaFavorit = false,
  });

  /// Jumlah pilihan yang sedang aktif (untuk lencana pada tombol filter).
  int get jumlahAktif =>
      (urutan != UrutanDestinasi.bawaan ? 1 : 0) +
          (hargaMaks != null ? 1 : 0) +
          (ratingMin > 0 ? 1 : 0) +
          (hanyaFavorit ? 1 : 0);

  bool get aktif => jumlahAktif > 0;

  FilterDestinasi copyWith({
    UrutanDestinasi? urutan,
    int? hargaMaks,
    bool hapusHargaMaks = false,
    double? ratingMin,
    bool? hanyaFavorit,
  }) {
    return FilterDestinasi(
      urutan: urutan ?? this.urutan,
      hargaMaks: hapusHargaMaks ? null : (hargaMaks ?? this.hargaMaks),
      ratingMin: ratingMin ?? this.ratingMin,
      hanyaFavorit: hanyaFavorit ?? this.hanyaFavorit,
    );
  }
}

/// Menyaring lalu mengurutkan [daftar] sesuai [filter]. Daftar asli tidak diubah.
List<Destinasi> terapkanFilterDestinasi(
    List<Destinasi> daftar,
    FilterDestinasi filter,
    ) {
  final hasil = daftar.where((d) {
    if (filter.hargaMaks != null && d.price > filter.hargaMaks!) return false;
    if (d.rating < filter.ratingMin) return false;
    if (filter.hanyaFavorit && !d.isFavorit) return false;
    return true;
  }).toList();

  switch (filter.urutan) {
    case UrutanDestinasi.bawaan:
      break;
    case UrutanDestinasi.ratingTertinggi:
      hasil.sort((a, b) => b.rating.compareTo(a.rating));
      break;
    case UrutanDestinasi.hargaTerendah:
      hasil.sort((a, b) => a.price.compareTo(b.price));
      break;
    case UrutanDestinasi.hargaTertinggi:
      hasil.sort((a, b) => b.price.compareTo(a.price));
      break;
    case UrutanDestinasi.namaAZ:
      hasil.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      break;
  }
  return hasil;
}