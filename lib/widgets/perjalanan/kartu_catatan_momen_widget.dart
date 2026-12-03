import 'package:flutter/material.dart';

class KartuCatatanMomenWidget extends StatefulWidget {
  const KartuCatatanMomenWidget({super.key});

  @override
  State<KartuCatatanMomenWidget> createState() =>
      _KartuCatatanMomenWidgetState();
}

class _KartuCatatanMomenWidgetState extends State<KartuCatatanMomenWidget> {
  final TextEditingController _catatanController = TextEditingController();
  final List<String> _daftarCatatan = [
    'Cek jam buka lokasi sebelum berangkat',
    'Simpan kontak darurat & titik kumpul',
  ];

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  void _tambahCatatan() {
    final isi = _catatanController.text.trim();
    if (isi.isEmpty) return;
    setState(() {
      _daftarCatatan.insert(0, isi);
      _catatanController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    const accentAmber = Color(0xFFFBBF24);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF13332E), Color(0xFF0B1E1B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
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
                  Icons.sticky_note_2_outlined,
                  color: accentAmber,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Catatan Pengingat Perjalanan',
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
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _catatanController,
                  style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'Tulis pengingat singkat...',
                    hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.06),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                      BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                      BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                  ),
                  onSubmitted: (_) => _tambahCatatan(),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _tambahCatatan,
                style: OutlinedButton.styleFrom(
                  backgroundColor: accentAmber.withValues(alpha: 0.16),
                  foregroundColor: accentAmber,
                  side: BorderSide(color: accentAmber.withValues(alpha: 0.45)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                ),
                child: const Text(
                  'Simpan',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._daftarCatatan.asMap().entries.map((entry) {
            final idx = entry.key;
            final teks = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: Color(0xFF6EE7B7),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      teks,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFE2E8F0),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _daftarCatatan.removeAt(idx);
                      });
                    },
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Color(0xFF94A3B8),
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
}