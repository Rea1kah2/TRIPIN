import 'package:flutter/material.dart';
import '../../models/info_transportasi_rute.dart';

class KartuTransportasiRuteWidget extends StatefulWidget {
  const KartuTransportasiRuteWidget({super.key});

  @override
  State<KartuTransportasiRuteWidget> createState() =>
      _KartuTransportasiRuteWidgetState();
}

class _KartuTransportasiRuteWidgetState
    extends State<KartuTransportasiRuteWidget> {
  int _indexModa = 0;

  @override
  Widget build(BuildContext context) {
    final moda = daftarInfoTransportasiRute[_indexModa];
    const accentSky = Color(0xFF7DD3FC);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF10252E), Color(0xFF0B1920)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accentSky.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.directions_car_filled_outlined,
                  color: accentSky, size: 20),
              SizedBox(width: 8),
              Text(
                'Opsi Transportasi & Estimasi Rute',
                style: TextStyle(
                  color: Color(0xFFF1F5F9),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: daftarInfoTransportasiRute.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final item = daftarInfoTransportasiRute[idx];
                final aktif = idx == _indexModa;
                return ChoiceChip(
                  label: Text(item.modaTransportasi.split(' / ').first),
                  selected: aktif,
                  selectedColor: accentSky.withValues(alpha: 0.22),
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  side: BorderSide(
                    color: aktif
                        ? accentSky
                        : Colors.white.withValues(alpha: 0.14),
                  ),
                  labelStyle: TextStyle(
                    color: aktif ? accentSky : const Color(0xFFE2E8F0),
                    fontWeight: aktif ? FontWeight.w700 : FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _indexModa = idx;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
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
                  moda.modaTransportasi,
                  style: const TextStyle(
                    color: Color(0xFFF8FAFC),
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Kisaran biaya: ${moda.kisaranOngkos}',
                  style: const TextStyle(
                    color: Color(0xFF6EE7B7),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Karakter rute: ${moda.estimasiJarak} · ${moda.kenyamanan}',
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  moda.saranKeberangkatan,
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