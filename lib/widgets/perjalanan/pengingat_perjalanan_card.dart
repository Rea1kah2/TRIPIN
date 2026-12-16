
import 'package:flutter/material.dart';

class PengingatPerjalananCard extends StatelessWidget {
  final String judul;
  final DateTime tanggalMulai;

  const PengingatPerjalananCard({
    super.key,
    required this.judul,
    required this.tanggalMulai,
  });

  @override
  Widget build(BuildContext context) {
    final sekarang = DateTime.now();
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);

    final tanggalBerangkat = DateTime(
      tanggalMulai.year,
      tanggalMulai.month,
      tanggalMulai.day,
    );

    final selisihHari = tanggalBerangkat.difference(hariIni).inDays;

    if (selisihHari < 0) {
      return const SizedBox.shrink();
    }

    final String pesan;
    final String judulPengingat;
    final IconData ikon;
    final Color warna;

    if (selisihHari == 0) {
      judulPengingat = 'Hari keberangkatan!';
      pesan = 'Selamat menikmati perjalanan "$judul".';
      ikon = Icons.flight_takeoff_rounded;
      warna = Colors.green;
    } else if (selisihHari == 1) {
      judulPengingat = 'Perjalananmu besok!';
      pesan = 'Jangan lupa persiapkan kebutuhan perjalanan "$judul".';
      ikon = Icons.luggage_rounded;
      warna = Colors.orange;
    } else {
      judulPengingat = 'Perjalanan semakin dekat!';
      pesan = 'Perjalanan "$judul" akan dimulai $selisihHari hari lagi.';
      ikon = Icons.event_available_rounded;
      warna = Colors.blue;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: warna.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: warna, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judulPengingat,
                  style: TextStyle(
                    color: warna,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  pesan,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
