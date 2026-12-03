import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/filter_destinasi.dart';
import '../utils/formatters.dart';
import 'glass_button.dart';
import 'glass_sheet.dart';
import 'kategori_chip.dart';

/// Pilihan batas harga pada sheet: null = tanpa batas.
const _pilihanHarga = <int?>[null, 0, 10000, 25000, 50000];
const _pilihanRating = <double>[0, 4.0, 4.5, 4.7];

/// Membuka sheet filter. Mengembalikan filter baru bila "Terapkan" ditekan, null bila ditutup.
Future<FilterDestinasi?> tampilkanFilterDestinasi(
    BuildContext context,
    FilterDestinasi awal,
    ) {
  return showGlassSheet<FilterDestinasi>(
    context,
    builder: (_) => _IsiFilter(awal: awal),
  );
}

class _IsiFilter extends StatefulWidget {
  final FilterDestinasi awal;
  const _IsiFilter({required this.awal});

  @override
  State<_IsiFilter> createState() => _IsiFilterState();
}

class _IsiFilterState extends State<_IsiFilter> {
  late FilterDestinasi _filter = widget.awal;

  String _labelHarga(int? nilai) {
    if (nilai == null) return 'Semua';
    if (nilai == 0) return 'Gratis';
    return '≤ ${formatRupiah(nilai)}';
  }

  Widget _judul(String teks) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 4),
    child: Text(teks, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Filter & Urutan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              ),
              TextButton(
                onPressed: () => setState(() => _filter = const FilterDestinasi()),
                child: const Text('Reset'),
              ),
            ],
          ),
          _judul('Urutkan'),
          Wrap(
            spacing: 8,
            children: [
              for (final u in UrutanDestinasi.values)
                PilihanChip(
                  label: u.label,
                  selected: _filter.urutan == u,
                  onTap: () => setState(() => _filter = _filter.copyWith(urutan: u)),
                ),
            ],
          ),
          _judul('Harga tiket maksimum'),
          Wrap(
            spacing: 8,
            children: [
              for (final h in _pilihanHarga)
                PilihanChip(
                  label: _labelHarga(h),
                  selected: _filter.hargaMaks == h,
                  onTap: () => setState(
                        () => _filter = h == null
                        ? _filter.copyWith(hapusHargaMaks: true)
                        : _filter.copyWith(hargaMaks: h),
                  ),
                ),
            ],
          ),
          _judul('Rating minimum'),
          Wrap(
            spacing: 8,
            children: [
              for (final r in _pilihanRating)
                PilihanChip(
                  label: r == 0 ? 'Semua' : '$r+',
                  icon: r == 0 ? null : Icons.star_rounded,
                  selected: _filter.ratingMin == r,
                  onTap: () => setState(() => _filter = _filter.copyWith(ratingMin: r)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: context.colors.primary,
            title: const Text('Hanya favorit', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              'Tampilkan destinasi yang sudah kamu simpan',
              style: TextStyle(fontSize: 12, color: context.tripin.textSecondary),
            ),
            value: _filter.hanyaFavorit,
            onChanged: (v) => setState(() => _filter = _filter.copyWith(hanyaFavorit: v)),
          ),
          const SizedBox(height: 12),
          GlassButton(
            label: 'Terapkan',
            variant: GlassButtonVariant.prominent,
            melebar: true,
            onPressed: () => Navigator.pop(context, _filter),
          ),
        ],
      ),
    );
  }
}