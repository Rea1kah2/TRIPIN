import 'package:flutter/material.dart';
import '../../models/rekomendasi_kuliner_rute.dart';

class KartuKulinerSinggahWidget extends StatefulWidget {
  const KartuKulinerSinggahWidget({super.key});

  @override
  State<KartuKulinerSinggahWidget> createState() =>
      _KartuKulinerSinggahWidgetState();
}

class _KartuKulinerSinggahWidgetState extends State<KartuKulinerSinggahWidget> {
  String _filterTipe = 'Semua';
  final List<String> _opsiFilter = const [
    'Semua',
    'Makan Utama',
    'Minuman & Camilan',
  ];

  @override
  Widget build(BuildContext context) {
    final hasilFilter = _filterTipe == 'Semua'
        ? daftarKulinerSinggah
        : daftarKulinerSinggah
        .where((item) => item.tipe == _filterTipe)
        .toList();
    const accentAmber = Color(0xFFFBBF24);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A2724), Color(0xFF101C1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accentAmber.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.restaurant_menu_rounded, color: accentAmber, size: 20),
              SizedBox(width: 8),
              Text(
                'Ide Kuliner & Spot Singgah',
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
            runSpacing: 6,
            children: _opsiFilter.map((opsi) {
              final aktif = _filterTipe == opsi;
              return ChoiceChip(
                label: Text(opsi),
                selected: aktif,
                selectedColor: accentAmber.withValues(alpha: 0.22),
                backgroundColor: Colors.white.withValues(alpha: 0.06),
                side: BorderSide(
                  color: terpilihColor(aktif, accentAmber),
                ),
                labelStyle: TextStyle(
                  color: aktif ? accentAmber : const Color(0xFFE2E8F0),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                onSelected: (_) {
                  setState(() {
                    _filterTipe = opsi;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          ...hasilFilter.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.namaTempat,
                          style: const TextStyle(
                            color: Color(0xFFF8FAFC),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        item.perkiraanHarga,
                        style: const TextStyle(
                          color: Color(0xFF6EE7B7),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jam ramai: ${item.jamRamai}',
                    style: const TextStyle(
                      color: accentAmber,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.catatanSingkat,
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Color terpilihColor(bool aktif, Color accent) =>
      aktif ? accent : Colors.white.withValues(alpha: 0.14);
}