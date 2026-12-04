import 'package:flutter/material.dart';
import '../../models/rekomendasi_oleh_oleh.dart';

class KartuOlehOlehWidget extends StatefulWidget {
  const KartuOlehOlehWidget({super.key});

  @override
  State<KartuOlehOlehWidget> createState() => _KartuOlehOlehWidgetState();
}

class _KartuOlehOlehWidgetState extends State<KartuOlehOlehWidget> {
  String _kategoriFilter = 'Semua';
  final List<String> _daftarKategori = const [
    'Semua',
    'Kuliner Kering',
    'Minuman & Biji',
    'Kerajinan',
  ];

  final Set<String> _dipilihIds = <String>{};

  String _formatRp(int angka) {
    final str = angka.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final posisiDariKanan = str.length - i;
      buffer.write(str[i]);
      if (posisiDariKanan > 1 && posisiDariKanan % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    const accentMint = Color(0xFF6EE7B7);
    const accentAmber = Color(0xFFFBBF24);

    final hasil = _kategoriFilter == 'Semua'
        ? daftarOlehOlehRekomendasi
        : daftarOlehOlehRekomendasi
        .where((item) => item.kategori == _kategoriFilter)
        .toList();

    int totalEstimasi = 0;
    for (final item in daftarOlehOlehRekomendasi) {
      if (_dipilihIds.contains(item.id)) {
        totalEstimasi += item.estimasiHarga;
      }
    }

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
                  Icons.card_giftcard_rounded,
                  color: accentAmber,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Ide Buah Tangan & Oleh-Oleh',
                  style: TextStyle(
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
            'Dipilih: ${_dipilihIds.length} item · Perkiraan: ${_formatRp(totalEstimasi)}',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: accentMint,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _daftarKategori.map((kat) {
                final aktif = _kategoriFilter == kat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(kat),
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
                      setState(() => _kategoriFilter = kat);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          ...hasil.map((item) {
            final dipilih = _dipilihIds.contains(item.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: dipilih
                    ? accentMint.withValues(alpha: 0.1)
                    : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: dipilih
                      ? accentMint.withValues(alpha: 0.35)
                      : Colors.white.withValues(alpha: 0.09),
                ),
              ),
              child: CheckboxListTile(
                value: dipilih,
                activeColor: accentMint,
                checkColor: const Color(0xFF06201C),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.namaItem,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF8FAFC),
                        ),
                      ),
                    ),
                    Text(
                      _formatRp(item.estimasiHarga),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accentAmber,
                      ),
                    ),
                  ],
                ),
                subtitle: Text(
                  '${item.kategori} · ${item.tipsBawa}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _dipilihIds.add(item.id);
                    } else {
                      _dipilihIds.remove(item.id);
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