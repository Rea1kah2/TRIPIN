import 'package:flutter/material.dart';
import '../../models/rekomendasi_aktivitas.dart';

class PanelAktivitasGayaWidget extends StatefulWidget {
  const PanelAktivitasGayaWidget({super.key});

  @override
  State<PanelAktivitasGayaWidget> createState() =>
      _PanelAktivitasGayaWidgetState();
}

class _PanelAktivitasGayaWidgetState extends State<PanelAktivitasGayaWidget> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final aktif = daftarRekomendasiAktivitas[_selectedIndex];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF10B981), Color(0xFF06B6D4), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF06B6D4).withValues(alpha: 0.24),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.directions_walk_rounded, color: Colors.white, size: 22),
              SizedBox(width: 8),
              Text(
                'Saran Gaya Jalan & Durasi',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(daftarRekomendasiAktivitas.length, (index) {
              final item = daftarRekomendasiAktivitas[index];
              final terpilih = index == _selectedIndex;
              return ChoiceChip(
                label: Text(item.gayaJalan),
                selected: terpilih,
                selectedColor: const Color(0xFF0F172A),
                backgroundColor: Colors.white.withValues(alpha: 0.88),
                labelStyle: TextStyle(
                  color: terpilih ? Colors.white : const Color(0xFF0F172A),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
              );
            }),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  aktif.judulAktivitas,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Estimasi waktu: ${aktif.estimasiDurasi}',
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  aktif.tipsSingkat,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.95),
                    fontSize: 12.5,
                    height: 1.35,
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