import '../models/rencana_perjalanan.dart';

/// Status sebuah rencana perjalanan dibandingkan dengan tanggal hari ini.
enum StatusRencana { akanDatang, berjalan, selesai }

extension StatusRencanaLabel on StatusRencana {
  String get label {
    switch (this) {
      case StatusRencana.akanDatang:
        return 'Akan datang';
      case StatusRencana.berjalan:
        return 'Berjalan';
      case StatusRencana.selesai:
        return 'Selesai';
    }
  }
}

// Dipakai UTC agar selisih hari tidak terpengaruh pergantian jam musim panas.
DateTime _tanggalSaja(DateTime t) => DateTime.utc(t.year, t.month, t.day);

/// Menentukan status rencana. [sekarang] bisa diisi untuk keperluan tes.
StatusRencana statusRencana(RencanaPerjalanan rencana, {DateTime? sekarang}) {
  final hariIni = _tanggalSaja(sekarang ?? DateTime.now());
  if (hariIni.isBefore(_tanggalSaja(rencana.tanggalMulai))) {
    return StatusRencana.akanDatang;
  }
  if (hariIni.isAfter(_tanggalSaja(rencana.tanggalSelesai))) {
    return StatusRencana.selesai;
  }
  return StatusRencana.berjalan;
}

/// Lama perjalanan dalam hari (hari mulai dan hari selesai ikut dihitung).
int durasiHariRencana(RencanaPerjalanan rencana) {
  final mulai = _tanggalSaja(rencana.tanggalMulai);
  final selesai = _tanggalSaja(rencana.tanggalSelesai);
  final selisih = selesai.difference(mulai).inDays + 1;
  return selisih < 1 ? 1 : selisih;
}

/// Keterangan singkat: hitung mundur, hari ke-berapa, atau sudah berapa lama selesai.
String keteranganWaktuRencana(RencanaPerjalanan rencana, {DateTime? sekarang}) {
  final hariIni = _tanggalSaja(sekarang ?? DateTime.now());
  final mulai = _tanggalSaja(rencana.tanggalMulai);
  final selesai = _tanggalSaja(rencana.tanggalSelesai);

  switch (statusRencana(rencana, sekarang: sekarang)) {
    case StatusRencana.akanDatang:
      final sisa = mulai.difference(hariIni).inDays;
      return sisa == 1 ? 'Berangkat besok' : '$sisa hari lagi';
    case StatusRencana.berjalan:
      final ke = hariIni.difference(mulai).inDays + 1;
      return 'Hari ke-$ke dari ${durasiHariRencana(rencana)}';
    case StatusRencana.selesai:
      final lalu = hariIni.difference(selesai).inDays;
      return lalu == 1 ? 'Selesai kemarin' : 'Selesai $lalu hari lalu';
  }
}