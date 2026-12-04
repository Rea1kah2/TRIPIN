import 'package:flutter/material.dart';
import '../../models/perbandingan_moda_ui.dart';

class KartuModePerjalananWidget extends StatefulWidget {
  const KartuModePerjalananWidget({super.key});

  @override
  State<KartuModePerjalananWidget> createState() =>
      _KartuModePerjalananWidgetState();
}

class _KartuModePerjalananWidgetState
    extends State<KartuModePerjalananWidget> {
  int _selectedIndex = 0;
  final Map<String, String> _catatanPerMode = <String, String>{};
  final TextEditingController _fokusController = TextEditingController();

  @override
  void dispose() {
    _fokusController.dispose();
    super.dispose();
  }

  void _simpanFokus(String mode) {
    final teks = _fokusController.text.trim();
    if (teks.isEmpty) return;
    setState(() {
      _catatanPerMode[mode] = teks;
      _fokusController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    const accentMint = Color(0xFF6EE7B7);
    const accentAmber = Color(0xFFFBBF24);

    final profil = daftarProfilModePerjalanan[_selectedIndex];
    final catatanTersimpan = _catatanPerMode[profil.mode];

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
                  Icons.groups_2_outlined,
                  color: accentMint,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Mode & Ritme Perjalanan',
                  style: TextStyle(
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
              children: List.generate(daftarProfilModePerjalanan.length, (idx) {
                final item = daftarProfilModePerjalanan[idx];
                final aktif = idx == _selectedIndex;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(item.mode),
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
                      setState(() => _selectedIndex = idx);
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
                  '${profil.mode} · ${profil.kisaranBiayaHarian}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: accentAmber,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ritme: ${profil.ritmeIdeal}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: accentMint,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  profil.keunggulanUtama,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFF8FAFC),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Saran: ${profil.saranPenyesuaian}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                    height: 1.35,
                  ),
                ),
                if (catatanTersimpan != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accentMint.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: accentMint.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      'Fokus mode ini: $catatanTersimpan',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFECFDF5),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _fokusController,
                  style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Catatan fokus untuk ${profil.mode}...',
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
                  onSubmitted: (_) => _simpanFokus(profil.mode),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _simpanFokus(profil.mode),
                style: OutlinedButton.styleFrom(
                  backgroundColor: accentMint.withValues(alpha: 0.16),
                  foregroundColor: accentMint,
                  side: BorderSide(color: accentMint.withValues(alpha: 0.45)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                child: const Text(
                  'Set',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}