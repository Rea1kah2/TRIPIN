import 'package:flutter/material.dart';
import '../../models/checklist_pasca_trip_ui.dart';

class KartuEvaluasiPascaTripWidget extends StatefulWidget {
  const KartuEvaluasiPascaTripWidget({super.key});

  @override
  State<KartuEvaluasiPascaTripWidget> createState() =>
      _KartuEvaluasiPascaTripWidgetState();
}

class _KartuEvaluasiPascaTripWidgetState
    extends State<KartuEvaluasiPascaTripWidget> {
  String _filterKategori = 'Semua';
  final List<String> _opsiFilter = const [
    'Semua',
    'Dokumentasi',
    'Keuangan',
    'Rencana Lanjut',
  ];

  final Set<String> _selesaiIds = <String>{};
  final TextEditingController _refleksiController = TextEditingController();
  String _ringkasanRefleksi = '';

  @override
  void dispose() {
    _refleksiController.dispose();
    super.dispose();
  }

  void _simpanRefleksi() {
    final teks = _refleksiController.text.trim();
    if (teks.isEmpty) return;
    setState(() {
      _ringkasanRefleksi = teks;
      _refleksiController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    const accentMint = Color(0xFF6EE7B7);
    const accentAmber = Color(0xFFFBBF24);

    final hasil = _filterKategori == 'Semua'
        ? daftarEvaluasiPascaTrip
        : daftarEvaluasiPascaTrip
        .where((item) => item.kategori == _filterKategori)
        .toList();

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
                  Icons.fact_check_outlined,
                  color: accentMint,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Catatan & Evaluasi Setelah Jalan (${_selesaiIds.length}/${daftarEvaluasiPascaTrip.length})',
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
              children: _opsiFilter.map((kat) {
                final aktif = _filterKategori == kat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(kat),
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
                      setState(() => _filterKategori = kat);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          ...hasil.map((item) {
            final selesai = _selesaiIds.contains(item.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: selesai
                    ? accentMint.withValues(alpha: 0.1)
                    : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selesai
                      ? accentMint.withValues(alpha: 0.35)
                      : Colors.white.withValues(alpha: 0.09),
                ),
              ),
              child: CheckboxListTile(
                value: selesai,
                activeColor: accentMint,
                checkColor: const Color(0xFF06201C),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Text(
                  item.tugas,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: selesai
                        ? const Color(0xFFA7F3D0).withValues(alpha: 0.72)
                        : const Color(0xFFF8FAFC),
                    decoration: selesai
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: accentMint,
                  ),
                ),
                subtitle: Text(
                  '${item.kategori} · ${item.keterangan}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _selesaiIds.add(item.id);
                    } else {
                      _selesaiIds.remove(item.id);
                    }
                  });
                },
              ),
            );
          }),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _refleksiController,
                  style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Tulis kesan singkat atau highlight perjalanan...',
                    hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.06),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                  onSubmitted: (_) => _simpanRefleksi(),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _simpanRefleksi,
                style: OutlinedButton.styleFrom(
                  backgroundColor: accentAmber.withValues(alpha: 0.16),
                  foregroundColor: accentAmber,
                  side: BorderSide(color: accentAmber.withValues(alpha: 0.45)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                child: const Text(
                  'Catat',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (_ringkasanRefleksi.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: accentAmber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accentAmber.withValues(alpha: 0.35)),
              ),
              child: Text(
                'Kesan tersimpan: $_ringkasanRefleksi',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFEF3C7),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}