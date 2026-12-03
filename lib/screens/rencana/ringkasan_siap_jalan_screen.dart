import 'package:flutter/material.dart';
import '../../data/dummy_tips_perjalanan.dart';
import '../../widgets/perjalanan/checklist_persiapan_cepat_sheet.dart';
import '../../widgets/perjalanan/galeri_highlight_suasana_widget.dart';
import '../../widgets/perjalanan/kartu_catatan_momen_widget.dart';
import '../../widgets/perjalanan/kartu_info_musim_widget.dart';
import '../../widgets/perjalanan/panel_aktivitas_gaya_widget.dart';

class RingkasanSiapJalanScreen extends StatefulWidget {
  final String namaRencana;
  final String kategoriUtama;
  final List<String> daftarDestinasi;

  const RingkasanSiapJalanScreen({
    super.key,
    this.namaRencana = 'Rencana Liburan Seru',
    this.kategoriUtama = 'Wisata Alam & Danau',
    this.daftarDestinasi = const [
      'Danau Toba & Sekitarnya',
      'Bukit Lawang',
      'Berastagi Highland',
    ],
  });

  @override
  State<RingkasanSiapJalanScreen> createState() =>
      _RingkasanSiapJalanScreenState();
}

class _RingkasanSiapJalanScreenState extends State<RingkasanSiapJalanScreen> {
  late String _kategoriTerpilih;
  late List<String> _destinasiLokal;
  final TextEditingController _destinasiController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _kategoriTerpilih = widget.kategoriUtama;
    _destinasiLokal = List<String>.from(widget.daftarDestinasi);
  }

  @override
  void dispose() {
    _destinasiController.dispose();
    super.dispose();
  }

  void _tambahDestinasiCepat() {
    final teks = _destinasiController.text.trim();
    if (teks.isEmpty) return;
    setState(() {
      _destinasiLokal.add(teks);
      _destinasiController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tips = cariTipsBerdasarkanKategori(_kategoriTerpilih);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Ringkasan Siap Jalan'),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.namaRencana,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_destinasiLokal.length} destinasi masuk daftar rencana',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: dummyTipsPerjalanan.map((item) {
                    final aktif = item.kategori == _kategoriTerpilih;
                    return ChoiceChip(
                      label: Text(item.kategori),
                      selected: aktif,
                      selectedColor: const Color(0xFF0EA5E9),
                      labelStyle: TextStyle(
                        color: aktif ? Colors.white : const Color(0xFF1E293B),
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _kategoriTerpilih = item.kategori;
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          KartuInfoMusimWidget(
            tips: tips,
            onBukaPersiapan: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => ChecklistPersiapanCepatSheet(
                  judulRencana: widget.namaRencana,
                  daftarItem: tips.perlengkapanWajib,
                ),
              );
            },
          ),
          const PanelAktivitasGayaWidget(),
          const GaleriHighlightSuasanaWidget(),
          const KartuCatatanMomenWidget(),
          const SizedBox(height: 12),
          const Text(
            'Daftar Destinasi Terangkum',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _destinasiController,
                  decoration: InputDecoration(
                    hintText: 'Tambah spot/destinasi cepat di UI...',
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                  ),
                  onSubmitted: (_) => _tambahDestinasiCepat(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _tambahDestinasiCepat,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0EA5E9),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                ),
                child: const Text(
                  'Tambah',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ..._destinasiLokal.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final nama = entry.value;
            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE0F2FE),
                  foregroundColor: const Color(0xFF0369A1),
                  child: Text('$idx'),
                ),
                title: Text(
                  nama,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () {
                    setState(() {
                      _destinasiLokal.removeAt(entry.key);
                    });
                  },
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}