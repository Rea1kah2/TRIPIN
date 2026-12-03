import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_kelompok/models/rencana_perjalanan.dart';
import 'package:tugas_kelompok/utils/status_rencana.dart';

RencanaPerjalanan _rencana(DateTime mulai, DateTime selesai) => RencanaPerjalanan(
  id: 'x',
  judul: 'Uji',
  tanggalMulai: mulai,
  tanggalSelesai: selesai,
  daftarDestinasiId: const [],
);

void main() {
  final rencana = _rencana(DateTime(2026, 12, 10), DateTime(2026, 12, 12));

  group('statusRencana', () {
    test('sebelum tanggal mulai = akan datang', () {
      expect(statusRencana(rencana, sekarang: DateTime(2026, 12, 3)), StatusRencana.akanDatang);
    });

    test('pada hari mulai dan hari selesai = berjalan', () {
      expect(statusRencana(rencana, sekarang: DateTime(2026, 12, 10, 8)), StatusRencana.berjalan);
      expect(statusRencana(rencana, sekarang: DateTime(2026, 12, 12, 23, 59)), StatusRencana.berjalan);
    });

    test('setelah tanggal selesai = selesai', () {
      expect(statusRencana(rencana, sekarang: DateTime(2026, 12, 13)), StatusRencana.selesai);
    });
  });

  group('keteranganWaktuRencana', () {
    test('hitung mundur', () {
      expect(keteranganWaktuRencana(rencana, sekarang: DateTime(2026, 12, 3)), '7 hari lagi');
      expect(keteranganWaktuRencana(rencana, sekarang: DateTime(2026, 12, 9)), 'Berangkat besok');
    });

    test('hari ke-berapa saat berjalan', () {
      expect(keteranganWaktuRencana(rencana, sekarang: DateTime(2026, 12, 11)), 'Hari ke-2 dari 3');
    });

    test('sudah selesai', () {
      expect(keteranganWaktuRencana(rencana, sekarang: DateTime(2026, 12, 13)), 'Selesai kemarin');
      expect(keteranganWaktuRencana(rencana, sekarang: DateTime(2026, 12, 20)), 'Selesai 8 hari lalu');
    });
  });

  group('durasiHariRencana', () {
    test('menghitung hari mulai dan selesai', () {
      expect(durasiHariRencana(rencana), 3);
    });

    test('perjalanan satu hari = 1', () {
      expect(durasiHariRencana(_rencana(DateTime(2026, 12, 1), DateTime(2026, 12, 1))), 1);
    });
  });

  test('label status', () {
    expect(StatusRencana.akanDatang.label, 'Akan datang');
    expect(StatusRencana.berjalan.label, 'Berjalan');
    expect(StatusRencana.selesai.label, 'Selesai');
  });
}