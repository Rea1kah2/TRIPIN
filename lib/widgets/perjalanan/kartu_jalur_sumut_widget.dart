import 'package:flutter/material.dart';
import '../../models/rekomendasi_rute_sumut_ui.dart';

class KartuJalurSumutWidget extends StatefulWidget {
  const KartuJalurSumutWidget({super.key});

  @override
  State<KartuJalurSumutWidget> createState() => _KartuJalurSumutWidgetState();
}

class _KartuJalurSumutWidgetState extends State<KartuJalurSumutWidget> {
  int _indexJalur = 0;
  final Set<String> _jalurAndalanIds = <String>{};

  @override
  Widget build(BuildContext context) {
    const accentMint = Color(0xFF6EE7B7);
    const accentAmber = Color(0xFFFBBF24);

    final jalur = daftarJalurSumutRekomendasi[_indexJalur];
    final isAndalan = _jalurAndalanIds.contains(jalur.id);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF13332E), Color(0xFF0A1E1B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accentMint.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentMint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.alt_route_rounded,
                  color: accentMint,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Inspirasi Koridor Rute Sumatera Utara',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF1F5F9),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (isAndalan) {
                      _jalurAndalanIds.remove(jalur.id);
                    } else {
                      _jalurAndalanIds.add(jalur.id);
                    }
                  });
                },
                child: Icon(
                  isAndalan
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: isAndalan ? accentAmber : const Color(0xFF94A3B8),
                  size: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(daftarJalurSumutRekomendasi.length, (idx) {
                final labelPendek = idx == 0
                    ? 'Danau Toba & Samosir'
                    : idx == 1
                    ? 'Berastagi & Karo'
                    : 'Medan & Pesisir';
                final aktif = idx == _indexJalur;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(labelPendek),
                    selected: aktif,
                    selectedColor: accentMint.withValues(alpha: 0.22),
                    backgroundColor: Colors.white.withValues(alpha: 0.06),
                    side: BorderSide(
                      color: aktif
                          ? accentMint
                          : Colors.white.withValues(alpha: 0.14),
                    ),
                    labelStyle: TextStyle(
                      color: aktif ? accentMint : const Color(0xFFE2E8F0),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) {
                      setState(() => _indexJalur = idx);
                    },
                  ),
                );
              }),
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
                  jalur.namaJalur,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF8FAFC),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Durasi: ${jalur.durasiPerkiraan} · ${jalur.karakterJalur}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: accentAmber,
                  ),
                ),
                const SizedBox(height: 10),
                ...jalur.titikSinggah.map(
                      (spot) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.place_outlined,
                          size: 15,
                          color: accentMint,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            spot,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tips: ${jalur.tipsJalur}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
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