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
    const accentTeal = Color(0xFF5EEAD4);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF102A2E), Color(0xFF0C1D24)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accentTeal.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.directions_walk_rounded, color: accentTeal, size: 20),
              SizedBox(width: 8),
              Text(
                'Saran Gaya Jalan & Durasi',
                style: TextStyle(
                  color: Color(0xFFF1F5F9),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(daftarRekomendasiAktivitas.length, (index) {
              final item = daftarRekomendasiAktivitas[index];
              final terpilih = index == _selectedIndex;
              return ChoiceChip(
                label: Text(item.gayaJalan),
                selected: terpilih,
                selectedColor: accentTeal.withValues(alpha: 0.22),
                backgroundColor: Colors.white.withValues(alpha: 0.06),
                side: BorderSide(
                  color: terpilih
                      ? accentTeal
                      : Colors.white.withValues(alpha: 0.14),
                ),
                labelStyle: TextStyle(
                  color: terpilih ? accentTeal : const Color(0xFFE2E8F0),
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
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  aktif.judulAktivitas,
                  style: const TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Estimasi waktu: ${aktif.estimasiDurasi}',
                  style: const TextStyle(
                    color: Color(0xFFFCD34D),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  aktif.tipsSingkat,
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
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