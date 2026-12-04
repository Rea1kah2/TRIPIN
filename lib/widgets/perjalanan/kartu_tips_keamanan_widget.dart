import 'package:flutter/material.dart';
import '../../models/tips_keamanan_perjalanan.dart';

class KartuTipsKeamananWidget extends StatefulWidget {
  const KartuTipsKeamananWidget({super.key});

  @override
  State<KartuTipsKeamananWidget> createState() =>
      _KartuTipsKeamananWidgetState();
}

class _KartuTipsKeamananWidgetState extends State<KartuTipsKeamananWidget> {
  String _filterKategori = 'Semua';
  final List<String> _daftarFilter = const [
    'Semua',
    'Rute & Kendaraan',
    'Barang & Dokumen',
    'Cuaca & Kesehatan',
  ];

  final Set<String> _sudahDicekIds = <String>{};

  @override
  Widget build(BuildContext context) {
    const accentMint = Color(0xFF6EE7B7);
    const accentAmber = Color(0xFFFBBF24);

    final hasil = _filterKategori == 'Semua'
        ? daftarTipsKeamanan
        : daftarTipsKeamanan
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
                  Icons.verified_user_outlined,
                  color: accentMint,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Cek Kesiapan & Keamanan (${_sudahDicekIds.length}/${daftarTipsKeamanan.length})',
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
              children: _daftarFilter.map((kat) {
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
            final dicek = _sudahDicekIds.contains(item.id);
            final isUtama = item.prioritas == 'Utama';

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: dicek
                    ? accentMint.withValues(alpha: 0.1)
                    : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: dicek
                      ? accentMint.withValues(alpha: 0.35)
                      : Colors.white.withValues(alpha: 0.09),
                ),
              ),
              child: CheckboxListTile(
                value: dicek,
                activeColor: accentMint,
                checkColor: const Color(0xFF06201C),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.judulPoin,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: dicek
                              ? const Color(0xFFA7F3D0).withValues(alpha: 0.72)
                              : const Color(0xFFF8FAFC),
                          decoration: dicek
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationColor: accentMint,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: (isUtama ? accentAmber : accentMint)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.prioritas,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isUtama ? accentAmber : accentMint,
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  '${item.kategori} · ${item.panduanSingkat}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _sudahDicekIds.add(item.id);
                    } else {
                      _sudahDicekIds.remove(item.id);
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