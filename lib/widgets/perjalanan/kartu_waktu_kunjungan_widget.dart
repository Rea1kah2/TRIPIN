import 'package:flutter/material.dart';
import '../../models/rekomendasi_waktu_kunjungan.dart';

class KartuWaktuKunjunganWidget extends StatefulWidget {
  const KartuWaktuKunjunganWidget({super.key});

  @override
  State<KartuWaktuKunjunganWidget> createState() =>
      _KartuWaktuKunjunganWidgetState();
}

class _KartuWaktuKunjunganWidgetState
    extends State<KartuWaktuKunjunganWidget> {
  int _selectedIdx = 0;
  final Set<String> _slotDipilihIds = <String>{'wk-pagi'};

  @override
  Widget build(BuildContext context) {
    const accentMint = Color(0xFF6EE7B7);
    const accentAmber = Color(0xFFFBBF24);

    final item = daftarWaktuKunjunganRekomendasi[_selectedIdx];
    final isSelectedPlan = _slotDipilihIds.contains(item.id);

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
                  color: accentAmber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.schedule_outlined,
                  color: accentAmber,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Panduan Waktu Kunjungan (${_slotDipilihIds.length} slot ditandai)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF1F5F9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
              List.generate(daftarWaktuKunjunganRekomendasi.length, (idx) {
                final slot = daftarWaktuKunjunganRekomendasi[idx];
                final aktif = idx == _selectedIdx;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(slot.labelPendek),
                    selected: aktif,
                    selectedColor: accentAmber.withValues(alpha: 0.22),
                    backgroundColor: Colors.white.withValues(alpha: 0.06),
                    side: BorderSide(
                      color: aktif
                          ? accentAmber
                          : Colors.white.withValues(alpha: 0.14),
                    ),
                    labelStyle: TextStyle(
                      color: aktif ? accentAmber : const Color(0xFFE2E8F0),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedIdx = idx);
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.slotWaktu,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFF8FAFC),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelectedPlan) {
                            _slotDipilihIds.remove(item.id);
                          } else {
                            _slotDipilihIds.add(item.id);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSelectedPlan
                              ? accentMint.withValues(alpha: 0.2)
                              : Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelectedPlan
                                ? accentMint
                                : Colors.white.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Text(
                          isSelectedPlan ? 'Ditandai' : 'Tandai Slot',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSelectedPlan
                                ? accentMint
                                : const Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Kondisi: ${item.kondisiUmum}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: accentMint,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Cocok untuk: ${item.aktivitasCocok}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFF8FAFC),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Catatan: ${item.catatanSingkat}',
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