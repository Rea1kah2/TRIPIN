import 'package:flutter/material.dart';
import '../../data/dummy_tips_perjalanan.dart';
import '../../widgets/perjalanan/checklist_persiapan_cepat_sheet.dart';
import '../../widgets/perjalanan/galeri_highlight_suasana_widget.dart';
import '../../widgets/perjalanan/galeri_spot_foto_widget.dart';
import '../../widgets/perjalanan/jadwal_sesi_harian_widget.dart';
import '../../widgets/perjalanan/kartu_catatan_momen_widget.dart';
import '../../widgets/perjalanan/kartu_dokumen_esensial_widget.dart';
import '../../widgets/perjalanan/kartu_evaluasi_pasca_trip_widget.dart';
import '../../widgets/perjalanan/kartu_info_musim_widget.dart';
import '../../widgets/perjalanan/kartu_jalur_sumut_widget.dart';
import '../../widgets/perjalanan/kartu_kuliner_singgah_widget.dart';
import '../../widgets/perjalanan/kartu_mode_perjalanan_widget.dart';
import '../../widgets/perjalanan/kartu_oleh_oleh_widget.dart';
import '../../widgets/perjalanan/kartu_penginapan_singgah_widget.dart';
import '../../widgets/perjalanan/kartu_tips_keamanan_widget.dart';
import '../../widgets/perjalanan/kartu_transportasi_rute_widget.dart';
import '../../widgets/perjalanan/kartu_waktu_kunjungan_widget.dart';
import '../../widgets/perjalanan/panel_aktivitas_gaya_widget.dart';
import '../destinasi/panduan_inspirasi_screen.dart';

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
    const bgGelap = Color(0xFF071614);
    const cardGelap = Color(0xFF102824);
    const accentMint = Color(0xFF6EE7B7);

    return Scaffold(
      backgroundColor: bgGelap,
      appBar: AppBar(
        title: const Text('Ringkasan Siap Jalan'),
        backgroundColor: const Color(0xFF0A1E1B),
        foregroundColor: const Color(0xFFF1F5F9),
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Buka Inspirasi & Panduan Rute',
            icon: const Icon(Icons.auto_awesome_rounded, color: accentMint),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PanduanInspirasiScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [cardGelap, Color(0xFF0B1E1B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: accentMint.withValues(alpha: 0.22)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.namaRencana,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF8FAFC),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_destinasiLokal.length} destinasi masuk daftar rencana',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF94A3B8),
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
                        setState(() {
                          _kategoriTerpilih = item.kategori;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PanduanInspirasiScreen(),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: accentMint.withValues(alpha: 0.12),
                      foregroundColor: const Color(0xFFECFDF5),
                      side: BorderSide(color: accentMint.withValues(alpha: 0.4)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.map_outlined, color: accentMint),
                    label: const Text(
                      'Jelajahi Template Inspirasi & Panduan Rute',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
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
          const KartuWaktuKunjunganWidget(),
          const KartuJalurSumutWidget(),
          const KartuDokumenEsensialWidget(),
          const KartuModePerjalananWidget(),
          const JadwalSesiHarianWidget(),
          const PanelAktivitasGayaWidget(),
          const KartuTransportasiRuteWidget(),
          const KartuPenginapanSinggahWidget(),
          const GaleriHighlightSuasanaWidget(),
          const KartuKulinerSinggahWidget(),
          const KartuOlehOlehWidget(),
          const GaleriSpotFotoWidget(),
          const KartuTipsKeamananWidget(),
          const KartuCatatanMomenWidget(),
          const KartuEvaluasiPascaTripWidget(),
          const SizedBox(height: 14),
          const Text(
            'Daftar Destinasi Terangkum',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF1F5F9),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _destinasiController,
                  style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'Tambah spot/destinasi cepat di UI...',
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
                  onSubmitted: (_) => _tambahDestinasiCepat(),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _tambahDestinasiCepat,
                style: OutlinedButton.styleFrom(
                  backgroundColor: accentMint.withValues(alpha: 0.16),
                  foregroundColor: accentMint,
                  side: BorderSide(color: accentMint.withValues(alpha: 0.45)),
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
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ..._destinasiLokal.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final nama = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: cardGelap,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: accentMint.withValues(alpha: 0.16),
                  foregroundColor: accentMint,
                  child: Text('$idx'),
                ),
                title: Text(
                  nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFF1F5F9),
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: Color(0xFF94A3B8),
                  ),
                  onPressed: () {
                    setState(() {
                      _destinasiLokal.removeAt(entry.key);
                    });
                  },
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}