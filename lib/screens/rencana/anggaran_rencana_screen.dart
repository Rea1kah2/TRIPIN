import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/pengeluaran.dart';
import '../../models/rencana_perjalanan.dart';
import '../../providers/rencana_provider.dart';

const Color _mint = Color(0xFF7FD6BC);
const Color _oranye = Color(0xFFFFB066);
const Color _merah = Color(0xFFFF7A7A);

const List<String> _daftarKategori = [
  'Transportasi',
  'Makanan',
  'Penginapan',
  'Tiket Wisata',
  'Belanja',
  'Lainnya',
];

class _Warna {
  final bool gelap;
  final Color latarAtas;
  final Color latarBawah;
  final Color permukaan;
  final Color kaca;
  final Color garis;
  final Color teks;
  final Color teksRedup;
  final Color teksTombol;
  final Color kacaTebal;

  const _Warna({
    required this.gelap,
    required this.latarAtas,
    required this.latarBawah,
    required this.permukaan,
    required this.kaca,
    required this.garis,
    required this.teks,
    required this.teksRedup,
    required this.teksTombol,
    required this.kacaTebal,
  });

  static const gelapTema = _Warna(
    gelap: true,
    latarAtas: Color(0xFF1B3A33),
    latarBawah: Color(0xFF101514),
    permukaan: Color(0xFF16221F),
    kaca: Color(0x0FFFFFFF),
    garis: Color(0x1AFFFFFF),
    teks: Colors.white,
    teksRedup: Color(0xB3FFFFFF),
    teksTombol: Color(0xFF0B2A23),
    kacaTebal: Color(0x1FFFFFFF),
  );

  static const terangTema = _Warna(
    gelap: false,
    latarAtas: Color(0xFFD9F1E8),
    latarBawah: Color(0xFFF5FAF7),
    permukaan: Colors.white,
    kaca: Color(0xCCFFFFFF),
    garis: Color(0xFFDCEAE3),
    teks: Color(0xFF173B32),
    teksRedup: Color(0xFF71877E),
    teksTombol: Color(0xFF0B2A23),
    kacaTebal: Color(0xFFE4F1EB),
  );
}

class _KategoriMeta {
  final IconData ikon;
  final Color warna;

  const _KategoriMeta(this.ikon, this.warna);
}

const Map<String, _KategoriMeta> _metaKategori = {
  'Transportasi': _KategoriMeta(
    Icons.directions_car_rounded,
    Color(0xFF6FA8FF),
  ),
  'Makanan': _KategoriMeta(
    Icons.restaurant_rounded,
    Color(0xFFFFB066),
  ),
  'Penginapan': _KategoriMeta(
    Icons.hotel_rounded,
    Color(0xFFB68CFF),
  ),
  'Tiket Wisata': _KategoriMeta(
    Icons.confirmation_number_rounded,
    Color(0xFF7BE0A0),
  ),
  'Belanja': _KategoriMeta(
    Icons.shopping_bag_rounded,
    Color(0xFFFF8FB8),
  ),
  'Lainnya': _KategoriMeta(
    Icons.receipt_long_rounded,
    Color(0xFF9FB3BD),
  ),
};

_KategoriMeta _meta(String kategori) =>
    _metaKategori[kategori] ?? _metaKategori['Lainnya']!;

String _formatRupiah(double nominal) {
  final negatif = nominal < 0;
  final angka = nominal.abs().toStringAsFixed(0);
  final hasil = angka.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => '.',
  );
  return '${negatif ? '-' : ''}Rp $hasil';
}

const List<String> _namaBulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String _formatTanggal(DateTime tanggal) =>
    '${tanggal.day} ${_namaBulan[tanggal.month - 1]} ${tanggal.year}';

double? _parseNominal(String teks) {
  final bersih = teks.replaceAll(RegExp(r'[^0-9]'), '');
  return double.tryParse(bersih);
}

String _nominalKeField(double nominal) {
  if (nominal <= 0) return '';
  return nominal.toStringAsFixed(0).replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => '.',
  );
}

void _snack(BuildContext context, String pesan) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(pesan),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

class _RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final digit = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digit.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final teks = digit.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
    );

    return TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: teks.length),
    );
  }
}

ThemeData _buatTema(_Warna w, BuildContext context) {
  return ThemeData(
    useMaterial3: true,
    brightness: w.gelap ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: Colors.transparent,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _mint,
      brightness: w.gelap ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: _mint,
      onPrimary: const Color(0xFF0B2A23),
      surface: w.permukaan,
      onSurface: w.teks,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: w.teks,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: TextStyle(color: w.teksRedup),
      hintStyle: TextStyle(color: w.teksRedup),
    ),
  );
}

class _Kaca extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Clip clip;

  const _Kaca({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 22,
    this.clip = Clip.none,
  });

  @override
  Widget build(BuildContext context) {
    final w = _Warna.gelapTema.gelap == Theme.of(context).brightness.index
        ? _Warna.gelapTema
        : (Theme.of(context).brightness == Brightness.dark
        ? _Warna.gelapTema
        : _Warna.terangTema);

    return Container(
      width: double.infinity,
      padding: padding,
      clipBehavior: clip,
      decoration: BoxDecoration(
        color: w.kaca,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: w.garis),
      ),
      child: child,
    );
  }
}

class AnggaranRencanaScreen extends StatefulWidget {
  final String rencanaId;

  const AnggaranRencanaScreen({
    super.key,
    required this.rencanaId,
  });

  @override
  State<AnggaranRencanaScreen> createState() =>
      _AnggaranRencanaScreenState();
}

class _AnggaranRencanaScreenState extends State<AnggaranRencanaScreen> {
  bool _gelap = true;

  _Warna get _w => _gelap ? _Warna.gelapTema : _Warna.terangTema;

  Future<void> _aturAnggaran(
      BuildContext context,
      RencanaPerjalanan rencana,
      ) async {
    final nominal = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: _w.permukaan,
      builder: (_) => Theme(
        data: _buatTema(_w, context),
        child: _SheetAnggaran(anggaranAwal: rencana.anggaran),
      ),
    );

    if (nominal == null || !context.mounted) return;

    context.read<RencanaProvider>().aturAnggaran(rencana.id, nominal);
    _snack(context, 'Anggaran berhasil diperbarui.');
  }

  Future<void> _tambahPengeluaran(
      BuildContext context, {
        required RencanaPerjalanan rencana,
        Pengeluaran? pengeluaran,
      }) async {
    final hasil = await showModalBottomSheet<Pengeluaran>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: _w.permukaan,
      builder: (_) => Theme(
        data: _buatTema(_w, context),
        child: _SheetPengeluaran(pengeluaran: pengeluaran),
      ),
    );

    if (hasil == null || !context.mounted) return;

    final provider = context.read<RencanaProvider>();

    if (pengeluaran == null) {
      provider.tambahPengeluaran(rencana.id, hasil);
    } else {
      provider.editPengeluaran(rencana.id, hasil);
    }

    _snack(
      context,
      pengeluaran == null
          ? 'Pengeluaran berhasil ditambahkan.'
          : 'Pengeluaran berhasil diperbarui.',
    );
  }

  Future<void> _hapusPengeluaran(
      BuildContext context,
      RencanaPerjalanan rencana,
      Pengeluaran pengeluaran,
      ) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Theme(
        data: _buatTema(_w, context),
        child: AlertDialog(
          icon: const Icon(
            Icons.delete_outline_rounded,
            size: 32,
            color: _merah,
          ),
          title: const Text('Hapus pengeluaran?'),
          content: Text(
            '"${pengeluaran.judul}" akan dihapus dari riwayat.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _merah,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        ),
      ),
    );

    if (konfirmasi != true || !context.mounted) return;

    context
        .read<RencanaProvider>()
        .hapusPengeluaran(rencana.id, pengeluaran.id);

    _snack(context, 'Pengeluaran berhasil dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RencanaProvider>();
    final rencana = provider.getById(widget.rencanaId);
    final w = _w;

    return Theme(
      data: _buatTema(w, context),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [w.latarAtas, w.latarBawah],
            stops: const [0, 0.65],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            centerTitle: true,
            title: Text(
              'Anggaran Perjalanan',
              style: TextStyle(
                color: w.teks,
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              PopupMenuButton<bool>(
                tooltip: 'Pilih tema',
                icon: Icon(
                  _gelap
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  color: w.teks,
                ),
                onSelected: (value) {
                  setState(() => _gelap = value);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: false,
                    child: Row(
                      children: [
                        Icon(Icons.light_mode_rounded),
                        SizedBox(width: 10),
                        Text('Tema Terang'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: true,
                    child: Row(
                      children: [
                        Icon(Icons.dark_mode_rounded),
                        SizedBox(width: 10),
                        Text('Tema Gelap'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          floatingActionButton: rencana == null
              ? null
              : FloatingActionButton.extended(
            onPressed: () =>
                _tambahPengeluaran(context, rencana: rencana),
            backgroundColor: _mint,
            foregroundColor: const Color(0xFF0B2A23),
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'Tambah Pengeluaran',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: rencana == null
              ? Center(
            child: Text(
              'Rencana perjalanan tidak ditemukan.',
              style: TextStyle(color: w.teksRedup),
            ),
          )
              : ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
            children: [
              _RingkasanCard(
                rencana: rencana,
                w: w,
                onAtur: () => _aturAnggaran(context, rencana),
              ),
              const SizedBox(height: 22),
              if (rencana.daftarPengeluaran.isNotEmpty) ...[
                _RincianKategoriCard(rencana: rencana, w: w),
                const SizedBox(height: 22),
              ],
              _RiwayatSection(
                rencana: rencana,
                w: w,
                onEdit: (p) => _tambahPengeluaran(
                  context,
                  rencana: rencana,
                  pengeluaran: p,
                ),
                onHapus: (p) =>
                    _hapusPengeluaran(context, rencana, p),
                onTambah: () =>
                    _tambahPengeluaran(context, rencana: rencana),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingkasanCard extends StatelessWidget {
  final RencanaPerjalanan rencana;
  final _Warna w;
  final VoidCallback onAtur;

  const _RingkasanCard({
    required this.rencana,
    required this.w,
    required this.onAtur,
  });

  @override
  Widget build(BuildContext context) {
    final total = rencana.anggaran;
    final terpakai = rencana.totalPengeluaran;
    final sisa = rencana.sisaAnggaran;

    final adaAnggaran = total > 0;
    final rasio = adaAnggaran ? terpakai / total : 0.0;
    final melebihi = adaAnggaran && terpakai > total;
    final hampirHabis = adaAnggaran && !melebihi && rasio >= 0.8;

    final aksen = melebihi
        ? _merah
        : hampirHabis
        ? _oranye
        : _mint;

    final statusLabel = melebihi
        ? 'Melebihi anggaran'
        : hampirHabis
        ? 'Hampir habis'
        : 'Masih aman';

    final statusIkon = melebihi
        ? Icons.error_outline_rounded
        : hampirHabis
        ? Icons.warning_amber_rounded
        : Icons.check_circle_outline_rounded;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: w.gelap
              ? [
            Color.lerp(const Color(0xFF1F4A40), aksen,
                melebihi || hampirHabis ? 0.30 : 0)!,
            const Color(0xFF16302A),
          ]
              : [
            const Color(0xFFFFFFFF),
            const Color(0xFFE3F5ED),
          ],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: aksen.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: aksen.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total Anggaran',
                  style: TextStyle(
                    color: w.teksRedup,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (adaAnggaran)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: aksen.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIkon, color: aksen, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          color: aksen,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    adaAnggaran ? _formatRupiah(total) : 'Belum diatur',
                    style: TextStyle(
                      color: w.teks,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Ubah anggaran',
                onPressed: onAtur,
                style: IconButton.styleFrom(
                  backgroundColor: w.kacaTebal,
                  foregroundColor: w.teks,
                ),
                icon: const Icon(Icons.edit_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  ikon: Icons.south_west_rounded,
                  label: 'Terpakai',
                  nilai: _formatRupiah(terpakai),
                  warnaIkon: _oranye,
                  w: w,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatBox(
                  ikon: Icons.savings_outlined,
                  label: melebihi ? 'Kelebihan' : 'Sisa',
                  nilai: _formatRupiah(melebihi ? -sisa : sisa),
                  warnaIkon: melebihi ? _merah : _mint,
                  w: w,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (adaAnggaran) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Penggunaan anggaran',
                  style: TextStyle(color: w.teksRedup, fontSize: 13),
                ),
                Text(
                  '${(rasio * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: aksen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: rasio.clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: w.kacaTebal,
                valueColor: AlwaysStoppedAnimation<Color>(aksen),
              ),
            ),
          ] else
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: onAtur,
                icon: const Icon(Icons.account_balance_wallet_outlined),
                label: const Text('Atur Anggaran Sekarang'),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData ikon;
  final String label;
  final String nilai;
  final Color warnaIkon;
  final _Warna w;

  const _StatBox({
    required this.ikon,
    required this.label,
    required this.nilai,
    required this.warnaIkon,
    required this.w,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: w.gelap
            ? Colors.black.withValues(alpha: 0.18)
            : const Color(0xFFEAF5F0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: w.garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, color: warnaIkon, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(color: w.teksRedup, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              nilai,
              style: TextStyle(
                color: w.teks,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RincianKategoriCard extends StatelessWidget {
  final RencanaPerjalanan rencana;
  final _Warna w;

  const _RincianKategoriCard({
    required this.rencana,
    required this.w,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, double> perKategori = {};

    for (final item in rencana.daftarPengeluaran) {
      final key = _daftarKategori.contains(item.kategori)
          ? item.kategori
          : 'Lainnya';
      perKategori[key] = (perKategori[key] ?? 0) + item.nominal;
    }

    final entries = perKategori.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final total = entries.fold<double>(0, (sum, e) => sum + e.value);
    if (total <= 0) return const SizedBox.shrink();

    return _Kaca(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pengeluaran per Kategori',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: w.teks,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 12,
              child: Row(
                children: [
                  for (final e in entries)
                    Expanded(
                      flex: math.max(1, (e.value / total * 1000).round()),
                      child: Container(color: _meta(e.key).warna),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          for (int i = 0; i < entries.length; i++) ...[
            _BarisKategori(
              nama: entries[i].key,
              nominal: entries[i].value,
              persen: entries[i].value / total,
              w: w,
            ),
            if (i != entries.length - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _BarisKategori extends StatelessWidget {
  final String nama;
  final double nominal;
  final double persen;
  final _Warna w;

  const _BarisKategori({
    required this.nama,
    required this.nominal,
    required this.persen,
    required this.w,
  });

  @override
  Widget build(BuildContext context) {
    final meta = _meta(nama);

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: meta.warna.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(meta.ikon, color: meta.warna, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      nama,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: w.teks,
                      ),
                    ),
                  ),
                  Text(
                    _formatRupiah(nominal),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: w.teks,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: persen,
                        minHeight: 6,
                        backgroundColor: w.kacaTebal,
                        valueColor:
                        AlwaysStoppedAnimation<Color>(meta.warna),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 38,
                    child: Text(
                      '${(persen * 100).round()}%',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 12,
                        color: w.teksRedup,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RiwayatSection extends StatelessWidget {
  final RencanaPerjalanan rencana;
  final _Warna w;
  final void Function(Pengeluaran) onEdit;
  final void Function(Pengeluaran) onHapus;
  final VoidCallback onTambah;

  const _RiwayatSection({
    required this.rencana,
    required this.w,
    required this.onEdit,
    required this.onHapus,
    required this.onTambah,
  });

  @override
  Widget build(BuildContext context) {
    final daftar = [...rencana.daftarPengeluaran]
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Riwayat Pengeluaran',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: w.teks,
                ),
              ),
            ),
            if (daftar.isNotEmpty)
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _mint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${daftar.length} transaksi',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _mint,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (daftar.isEmpty)
          _Kaca(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 56,
                  color: w.teksRedup,
                ),
                const SizedBox(height: 12),
                Text(
                  'Belum ada pengeluaran',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: w.teks,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Catat pengeluaran perjalananmu\nagar anggaran tetap terkontrol.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: w.teksRedup, fontSize: 13),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: onTambah,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _mint,
                    side: const BorderSide(color: _mint),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Tambah Pengeluaran'),
                ),
              ],
            ),
          )
        else
          _Kaca(
            padding: EdgeInsets.zero,
            clip: Clip.antiAlias,
            child: Column(
              children: [
                for (int i = 0; i < daftar.length; i++) ...[
                  _ItemPengeluaran(
                    pengeluaran: daftar[i],
                    w: w,
                    onEdit: () => onEdit(daftar[i]),
                    onHapus: () => onHapus(daftar[i]),
                  ),
                  if (i != daftar.length - 1)
                    Divider(
                      height: 1,
                      indent: 72,
                      color: w.garis,
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ItemPengeluaran extends StatelessWidget {
  final Pengeluaran pengeluaran;
  final _Warna w;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  const _ItemPengeluaran({
    required this.pengeluaran,
    required this.w,
    required this.onEdit,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    final meta = _meta(pengeluaran.kategori);

    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: meta.warna.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(meta.ikon, color: meta.warna, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pengeluaran.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: w.teks,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${pengeluaran.kategori} • ${_formatTanggal(pengeluaran.tanggal)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: w.teksRedup,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _formatRupiah(pengeluaran.nominal),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: w.teks,
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Menu',
              color: w.permukaan,
              icon: Icon(Icons.more_vert_rounded, color: w.teksRedup),
              onSelected: (pilihan) {
                if (pilihan == 'edit') onEdit();
                if (pilihan == 'hapus') onHapus();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 20),
                      SizedBox(width: 10),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'hapus',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, size: 20, color: _merah),
                      SizedBox(width: 10),
                      Text('Hapus', style: TextStyle(color: _merah)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration _dekorasiField({
  required String label,
  required _Warna w,
  String? hint,
  String? prefixText,
  IconData? ikon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixText: prefixText,
    prefixIcon: ikon != null ? Icon(ikon) : null,
    filled: true,
    fillColor: w.kaca,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: w.garis),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: w.garis),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: _mint, width: 1.5),
    ),
  );
}

class _SheetAnggaran extends StatefulWidget {
  final double anggaranAwal;

  const _SheetAnggaran({required this.anggaranAwal});

  @override
  State<_SheetAnggaran> createState() => _SheetAnggaranState();
}

class _SheetAnggaranState extends State<_SheetAnggaran> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();

  static const List<int> _saran = [
    500000,
    1000000,
    2000000,
    5000000,
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: _nominalKeField(widget.anggaranAwal),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _parseNominal(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final w = Theme.of(context).brightness == Brightness.dark
        ? _Warna.gelapTema
        : _Warna.terangTema;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Atur Anggaran',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: w.teks,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tentukan total budget untuk perjalanan ini.',
              style: TextStyle(color: w.teksRedup),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _RupiahInputFormatter(),
              ],
              decoration: _dekorasiField(
                label: 'Total anggaran',
                hint: '1.000.000',
                prefixText: 'Rp ',
                w: w,
              ),
              validator: (value) {
                final nominal = _parseNominal(value ?? '');
                if (nominal == null || nominal <= 0) {
                  return 'Masukkan nominal anggaran yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final nilai in _saran)
                  ActionChip(
                    label: Text(_formatRupiah(nilai.toDouble())),
                    backgroundColor: w.kaca,
                    side: BorderSide(color: w.garis),
                    labelStyle: TextStyle(color: w.teks),
                    onPressed: () {
                      setState(() {
                        _controller.text =
                            _nominalKeField(nilai.toDouble());
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _simpan,
                child: const Text(
                  'Simpan Anggaran',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetPengeluaran extends StatefulWidget {
  final Pengeluaran? pengeluaran;

  const _SheetPengeluaran({this.pengeluaran});

  @override
  State<_SheetPengeluaran> createState() => _SheetPengeluaranState();
}

class _SheetPengeluaranState extends State<_SheetPengeluaran> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _nominalController;

  late String _kategori;
  late DateTime _tanggal;

  @override
  void initState() {
    super.initState();

    final data = widget.pengeluaran;

    _judulController = TextEditingController(text: data?.judul ?? '');
    _nominalController = TextEditingController(
      text: data != null ? _nominalKeField(data.nominal) : '',
    );

    _kategori = data != null && _daftarKategori.contains(data.kategori)
        ? data.kategori
        : _daftarKategori.first;

    _tanggal = data?.tanggal ?? DateTime.now();
  }

  @override
  void dispose() {
    _judulController.dispose();
    _nominalController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (hasil == null || !mounted) return;
    setState(() => _tanggal = hasil);
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    final hasil = Pengeluaran(
      id: widget.pengeluaran?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      judul: _judulController.text.trim(),
      kategori: _kategori,
      nominal: _parseNominal(_nominalController.text)!,
      tanggal: _tanggal,
    );

    Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final sedangEdit = widget.pengeluaran != null;
    final w = Theme.of(context).brightness == Brightness.dark
        ? _Warna.gelapTema
        : _Warna.terangTema;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sedangEdit ? 'Edit Pengeluaran' : 'Tambah Pengeluaran',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: w.teks,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _judulController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              style: TextStyle(color: w.teks),
              decoration: _dekorasiField(
                label: 'Nama pengeluaran',
                hint: 'Contoh: Makan siang',
                ikon: Icons.edit_note_rounded,
                w: w,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama pengeluaran harus diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nominalController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _RupiahInputFormatter(),
              ],
              style: TextStyle(color: w.teks),
              decoration: _dekorasiField(
                label: 'Nominal',
                hint: '50.000',
                prefixText: 'Rp ',
                ikon: Icons.payments_outlined,
                w: w,
              ),
              validator: (value) {
                final nominal = _parseNominal(value ?? '');
                if (nominal == null || nominal <= 0) {
                  return 'Masukkan nominal yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            Text(
              'Kategori',
              style: TextStyle(
                color: w.teksRedup,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in _daftarKategori)
                  ChoiceChip(
                    showCheckmark: false,
                    avatar: Icon(
                      _meta(k).ikon,
                      size: 18,
                      color: _meta(k).warna,
                    ),
                    label: Text(k),
                    selected: _kategori == k,
                    selectedColor: _mint.withValues(alpha: 0.22),
                    backgroundColor: w.kaca,
                    side: BorderSide(
                      color: _kategori == k ? _mint : w.garis,
                    ),
                    labelStyle: TextStyle(
                      color: _kategori == k ? _mint : w.teks,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _kategori = k),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            InkWell(
              onTap: _pilihTanggal,
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: _dekorasiField(
                  label: 'Tanggal',
                  ikon: Icons.calendar_month_rounded,
                  w: w,
                ),
                child: Text(
                  _formatTanggal(_tanggal),
                  style: TextStyle(color: w.teks),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _simpan,
                child: Text(
                  sedangEdit ? 'Simpan Perubahan' : 'Simpan',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}