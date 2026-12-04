import 'package:flutter/material.dart';
import '../../models/checklist_dokumen_ui.dart';

class KartuDokumenEsensialWidget extends StatefulWidget {
  const KartuDokumenEsensialWidget({super.key});

  @override
  State<KartuDokumenEsensialWidget> createState() =>
      _KartuDokumenEsensialWidgetState();
}

class _KartuDokumenEsensialWidgetState
    extends State<KartuDokumenEsensialWidget> {
  String _filterKategori = 'Semua';
  final List<String> _opsiFilter = const [
    'Semua',
    'Identitas & Tiket',
    'Keuangan',
    'Digital',
  ];

  final Set<String> _siapIds = <String>{};

  @override
  Widget build(BuildContext context) {
    const accentMint = Color(0xFF6EE7B7);
    const accentAmber = Color(0xFFFBBF24);

    final hasil = _filterKategori == 'Semua'
        ? daftarDokumenEsensial
        : daftarDokumenEsensial
        .where((item) => item.kategori == _filterKategori)
        .toList();

    final persen = daftarDokumenEsensial.isEmpty
        ? 0
        : ((_siapIds.length / daftarDokumenEsensial.length) * 100).round();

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
                  Icons.badge_outlined,
                  color: accentMint,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Dokumen & Perlengkapan Utama ($persen%)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF1F5F9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Siap ${_siapIds.length} dari ${daftarDokumenEsensial.length} item penting',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: accentAmber,
            ),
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
            final siap = _siapIds.contains(item.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: siap
                    ? accentMint.withValues(alpha: 0.1)
                    : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: siap
                      ? accentMint.withValues(alpha: 0.35)
                      : Colors.white.withValues(alpha: 0.09),
                ),
              ),
              child: CheckboxListTile(
                value: siap,
                activeColor: accentMint,
                checkColor: const Color(0xFF06201C),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Text(
                  item.namaItem,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: siap
                        ? const Color(0xFFA7F3D0).withValues(alpha: 0.72)
                        : const Color(0xFFF8FAFC),
                    decoration:
                    siap ? TextDecoration.lineThrough : TextDecoration.none,
                    decorationColor: accentMint,
                  ),
                ),
                subtitle: Text(
                  '${item.kategori} · ${item.catatanSingkat}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _siapIds.add(item.id);
                    } else {
                      _siapIds.remove(item.id);
                    }
                  });
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}