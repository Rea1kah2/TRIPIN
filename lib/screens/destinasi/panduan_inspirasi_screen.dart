import 'package:flutter/material.dart';
import '../../data/dummy_inspirasi_perjalanan.dart';
import '../../widgets/perjalanan/galeri_spot_foto_widget.dart';
import '../../widgets/perjalanan/kartu_kuliner_singgah_widget.dart';
import '../../widgets/perjalanan/kartu_transportasi_rute_widget.dart';

class PanduanInspirasiScreen extends StatefulWidget {
  const PanduanInspirasiScreen({super.key});

  @override
  State<PanduanInspirasiScreen> createState() => _PanduanInspirasiScreenState();
}

class _PanduanInspirasiScreenState extends State<PanduanInspirasiScreen> {
  String _kataKunci = '';

  @override
  Widget build(BuildContext context) {
    final hasil = daftarInspirasiPerjalanan.where((item) {
      if (_kataKunci.trim().isEmpty) return true;
      final q = _kataKunci.toLowerCase();
      return item.judul.toLowerCase().contains(q) ||
          item.durasi.toLowerCase().contains(q) ||
          item.tingkatSantai.toLowerCase().contains(q);
    }).toList();

    const bgGelap = Color(0xFF071614);
    const cardGelap = Color(0xFF102824);
    const accentMint = Color(0xFF6EE7B7);

    return Scaffold(
      backgroundColor: bgGelap,
      appBar: AppBar(
        title: const Text('Inspirasi & Panduan Rute'),
        backgroundColor: const Color(0xFF0A1E1B),
        foregroundColor: const Color(0xFFF1F5F9),
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (val) => setState(() => _kataKunci = val),
            style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 13.5),
            decoration: InputDecoration(
              hintText: 'Cari inspirasi rute (mis. danau, kuliner, santai)...',
              hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
              prefixIcon: const Icon(Icons.search_rounded, color: accentMint),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.06),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                BorderSide(color: Colors.white.withValues(alpha: 0.14)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                BorderSide(color: Colors.white.withValues(alpha: 0.14)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Template Ide Perjalanan Populer',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF1F5F9),
            ),
          ),
          const SizedBox(height: 8),
          ...hasil.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardGelap,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.judul,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF8FAFC),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accentMint.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                          border:
                          Border.all(color: accentMint.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          item.durasi,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: accentMint,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tempo: ${item.tingkatSantai} · Estimasi: ${item.estimasiTotal}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFBBF24),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...item.rangkaianAgenda.map(
                        (agenda) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '• ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: accentMint,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              agenda,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const KartuTransportasiRuteWidget(),
          const KartuKulinerSinggahWidget(),
          const GaleriSpotFotoWidget(),
        ],
      ),
    );
  }
}