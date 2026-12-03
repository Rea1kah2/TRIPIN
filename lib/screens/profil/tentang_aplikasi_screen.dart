import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/radii.dart';
import '../../widgets/glass_app_bar.dart';
import '../../widgets/glass_panel.dart';
import '../../widgets/glass_scaffold.dart';

/// Halaman informasi aplikasi: deskripsi, fitur utama, teknologi, dan tim pembuat.
class TentangAplikasiScreen extends StatelessWidget {
  const TentangAplikasiScreen({super.key});

  static const _fitur = <(IconData, String, String)>[
    (Icons.explore_outlined, 'Jelajah destinasi', '32 destinasi di Sumatera Utara dengan pencarian, kategori, filter, dan urutan.'),
    (Icons.map_outlined, 'Peta', 'Lihat semua tempat di peta dan posisimu saat ini.'),
    (Icons.event_note_outlined, 'Rencana perjalanan', 'Susun itinerary, atur urutan kunjungan, dan pantau statusnya.'),
    (Icons.account_balance_wallet_outlined, 'Anggaran', 'Catat pengeluaran dan pantau sisa anggaran tiap rencana.'),
    (Icons.checklist_rounded, 'Checklist persiapan', 'Daftar barang bawaan agar tidak ada yang tertinggal.'),
    (Icons.auto_awesome_outlined, 'Tripy', 'Asisten AI yang membantu merekomendasikan dan menyusun rencana.'),
    (Icons.star_outline_rounded, 'Ulasan & favorit', 'Beri bintang, tulis ulasan, dan simpan tempat favorit.'),
  ];

  static const _teknologi = ['Flutter', 'Dart', 'Provider', 'flutter_map', 'Express.js', 'Gemini'];

  static const _tim = ['Indah Mutia Trigana', 'M. Ariel Afriza', 'Nazwa Tri Mifthah'];

  Widget _judul(String teks) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Text(teks, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
  );

  @override
  Widget build(BuildContext context) {
    final tripin = context.tripin;
    final primary = context.colors.primary;

    return GlassScaffold(
      appBar: const GlassAppBar(judul: 'Tentang Aplikasi'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          GlassPanel(
            radius: Radii.xl,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(color: tripin.paleMint, shape: BoxShape.circle),
                  child: Icon(Icons.travel_explore_rounded, size: 38, color: primary),
                ),
                const SizedBox(height: 14),
                const Text('TRIPIN', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text('Versi 1.0.0', style: TextStyle(color: tripin.textSecondary)),
                const SizedBox(height: 12),
                Text(
                  'Aplikasi rekomendasi dan perencana wisata Sumatera Utara berbasis AI.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: tripin.textSecondary, height: 1.45),
                ),
              ],
            ),
          ),
          _judul('Fitur utama'),
          GlassPanel(
            radius: Radii.lg,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                for (final f in _fitur)
                  ListTile(
                    leading: Icon(f.$1, color: primary),
                    title: Text(f.$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    subtitle: Text(f.$3, style: TextStyle(color: tripin.textSecondary, fontSize: 12.5, height: 1.35)),
                  ),
              ],
            ),
          ),
          _judul('Teknologi'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _teknologi)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(t, style: TextStyle(color: primary, fontWeight: FontWeight.w600, fontSize: 13)),
                ),
            ],
          ),
          _judul('Tim pembuat'),
          GlassPanel(
            radius: Radii.lg,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                for (final nama in _tim)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: tripin.paleMint,
                      child: Text(nama[0], style: TextStyle(color: primary, fontWeight: FontWeight.w700)),
                    ),
                    title: Text(nama),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Tugas kelompok Pemrograman Mobile',
              style: TextStyle(color: tripin.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}