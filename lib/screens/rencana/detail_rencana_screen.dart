
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/destinasi.dart';
import '../../providers/destinasi_provider.dart';
import '../../providers/rencana_provider.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../../utils/geo.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/destinasi_card.dart';
import '../../widgets/glass_scaffold.dart';
import '../../widgets/glass_sheet.dart';
import '../../widgets/glass_app_bar.dart';
import 'peta_rencana_screen.dart';
import 'anggaran_rencana_screen.dart';

class DetailRencanaScreen extends StatefulWidget {
  final String rencanaId;

  const DetailRencanaScreen({super.key, required this.rencanaId});

  @override
  State<DetailRencanaScreen> createState() => _DetailRencanaScreenState();
}

class _DetailRencanaScreenState extends State<DetailRencanaScreen> {
  bool editMode = false;
  bool sudahDiinisialisasi = false;

  final judulController = TextEditingController();
  final catatanController = TextEditingController();
  DateTime tanggalMulai = DateTime.now();
  DateTime tanggalSelesai = DateTime.now();

  @override
  void dispose() {
    judulController.dispose();
    catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal({required bool mulai}) async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: mulai ? tanggalMulai : tanggalSelesai,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (hasil == null) return;

    setState(() {
      if (mulai) {
        tanggalMulai = hasil;
      } else {
        tanggalSelesai = hasil;
      }
    });
  }

  void _simpanEdit() {
    if (judulController.text.trim().isEmpty) {
      showAppSnackbar(context, 'Judul wajib diisi', isError: true);
      return;
    }

    if (tanggalSelesai.isBefore(tanggalMulai)) {
      showAppSnackbar(
        context,
        'Tanggal selesai tidak boleh sebelum tanggal mulai',
        isError: true,
      );
      return;
    }

    final provider = context.read<RencanaProvider>();
    final rencana = provider.getById(widget.rencanaId)!;

    provider.perbaruiRencana(
      rencana.copyWith(
        judul: judulController.text.trim(),
        tanggalMulai: tanggalMulai,
        tanggalSelesai: tanggalSelesai,
        catatan: catatanController.text.trim(),
      ),
    );

    showAppSnackbar(context, 'Rencana diperbarui');
    setState(() => editMode = false);
  }

  void _bukaTambahDestinasi(
      BuildContext context,
      List<String> idSudahAda,
      ) {
    final destinasiProvider = context.read<DestinasiProvider>();
    final rencanaProvider = context.read<RencanaProvider>();

    final belumAda = destinasiProvider.daftarDestinasi
        .where((d) => !idSudahAda.contains(d.id))
        .toList();

    showGlassSheet(
      context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tambah Destinasi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (belumAda.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Semua destinasi sudah ada di rencana ini.',
                      style: TextStyle(
                        color: context.tripin.textSecondary,
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: belumAda.length,
                      itemBuilder: (context, index) {
                        final destinasi = belumAda[index];

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(destinasi.name),
                          subtitle: Text(destinasi.location),
                          trailing: const Icon(
                            Icons.add_circle_outline,
                          ),
                          onTap: () {
                            rencanaProvider.tambahDestinasiKeRencana(
                              widget.rencanaId,
                              destinasi.id,
                            );

                            Navigator.pop(sheetContext);

                            showAppSnackbar(
                              context,
                              '${destinasi.name} ditambahkan',
                            );
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final rencanaProvider = context.watch<RencanaProvider>();
    final destinasiProvider = context.watch<DestinasiProvider>();

    final rencana = rencanaProvider.getById(widget.rencanaId);

    if (rencana == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });

      return const SizedBox.shrink();
    }

    if (!sudahDiinisialisasi) {
      sudahDiinisialisasi = true;
      judulController.text = rencana.judul;
      catatanController.text = rencana.catatan;
      tanggalMulai = rencana.tanggalMulai;
      tanggalSelesai = rencana.tanggalSelesai;
    }

    final daftarDestinasi = rencana.daftarDestinasiId
        .map((id) => destinasiProvider.getById(id))
        .whereType<Destinasi>()
        .toList();

    return GlassScaffold(
      appBar: GlassAppBar(
        judul: editMode ? 'Edit Rencana' : rencana.judul,
        actions: [
          if (!editMode)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => setState(() => editMode = true),
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final konfirmasi = await showConfirmDeleteDialog(
                context,
                judul: rencana.judul,
              );

              if (!context.mounted || !konfirmasi) return;

              rencanaProvider.hapusRencana(rencana.id);

              showAppSnackbar(context, 'Rencana dihapus');

              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (editMode) ...[
            TextFormField(
              controller: judulController,
              decoration: const InputDecoration(
                labelText: 'Judul Rencana',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pilihTanggal(mulai: true),
                    icon: const Icon(
                      Icons.calendar_today,
                      size: 16,
                    ),
                    label: Text(
                      'Mulai: ${formatTanggal(tanggalMulai)}',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pilihTanggal(mulai: false),
                    icon: const Icon(
                      Icons.calendar_today,
                      size: 16,
                    ),
                    label: Text(
                      'Selesai: ${formatTanggal(tanggalSelesai)}',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: catatanController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() => editMode = false);
                    },
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _simpanEdit,
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
          ] else ...[
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: context.tripin.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  '${formatTanggal(rencana.tanggalMulai)} - '
                      '${formatTanggal(rencana.tanggalSelesai)}',
                  style: TextStyle(
                    color: context.tripin.textSecondary,
                  ),
                ),
              ],
            ),
            if (rencana.catatan.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                rencana.catatan,
                style: const TextStyle(height: 1.5),
              ),
            ],
          ],

          // =====================================
          // MENU BARU: ANGGARAN PERJALANAN
          // =====================================
          if (!editMode) ...[
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                  ),
                ),
                title: const Text(
                  'Anggaran Perjalanan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'Atur anggaran dan catat pengeluaran perjalanan',
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AnggaranRencanaScreen(
                        rencanaId: rencana.id,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],

          const SizedBox(height: 24),

          // DAFTAR DESTINASI
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Destinasi (${daftarDestinasi.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (daftarDestinasi.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PetaRencanaScreen(
                            judul: rencana.judul,
                            daftar: daftarDestinasi,
                          ),
                        ),
                      ),
                      icon: const Icon(
                        Icons.map_outlined,
                        size: 18,
                      ),
                      label: const Text('Lihat di peta'),
                    ),
                  TextButton.icon(
                    onPressed: () => _bukaTambahDestinasi(
                      context,
                      rencana.daftarDestinasiId,
                    ),
                    icon: const Icon(
                      Icons.add,
                      size: 18,
                    ),
                    label: const Text('Tambah'),
                  ),
                ],
              ),
            ],
          ),

          if (daftarDestinasi.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                'Tahan dan seret ikon ≡ untuk mengubah urutan kunjungan.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: context.tripin.textSecondary,
                ),
              ),
            ),

          const SizedBox(height: 8),

          if (daftarDestinasi.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Belum ada destinasi di rencana ini.',
                style: TextStyle(
                  color: context.tripin.textSecondary,
                ),
              ),
            )
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: daftarDestinasi.length,
              onReorder: (lama, baru) {
                rencanaProvider.urutUlangDestinasi(
                  rencana.id,
                  lama,
                  baru,
                );
              },
              proxyDecorator: (child, _, __) {
                return Material(
                  color: Colors.transparent,
                  child: child,
                );
              },
              itemBuilder: (context, index) {
                final destinasi = daftarDestinasi[index];

                final sebelumnya = index == 0
                    ? null
                    : daftarDestinasi[index - 1];

                return Padding(
                  key: ValueKey(destinasi.id),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (sebelumnya != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 12,
                            bottom: 6,
                          ),
                          child: Text(
                            '↓ ±${formatJarak(jarakKm(
                              sebelumnya.lat,
                              sebelumnya.lng,
                              destinasi.lat,
                              destinasi.lng,
                            ))} dari tempat sebelumnya (garis lurus)',
                            style: TextStyle(
                              fontSize: 12,
                              color: context.tripin.textSecondary,
                            ),
                          ),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                DestinasiCard(
                                  destinasi: destinasi,
                                  dense: true,
                                  onTap: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.destinasiDetail,
                                      arguments: destinasi.id,
                                    );
                                  },
                                  onFavoriteTap: () {
                                    destinasiProvider.toggleFavorit(
                                      destinasi.id,
                                    );
                                  },
                                ),
                                Positioned(
                                  left: -4,
                                  top: -4,
                                  child: IgnorePointer(
                                    child: CircleAvatar(
                                      radius: 13,
                                      backgroundColor:
                                      context.colors.primary,
                                      child: Text(
                                        '${index + 1}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: context.colors.onPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (daftarDestinasi.length > 1)
                                ReorderableDragStartListener(
                                  index: index,
                                  child: Semantics(
                                    label:
                                    'Seret untuk mengubah urutan ${destinasi.name}',
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Icon(
                                        Icons.drag_handle,
                                        color:
                                        context.tripin.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  Icons.remove_circle_outline,
                                  color: context.tripin.favoriteActive,
                                ),
                                tooltip:
                                'Keluarkan ${destinasi.name}',
                                onPressed: () {
                                  rencanaProvider
                                      .hapusDestinasiDariRencana(
                                    rencana.id,
                                    destinasi.id,
                                  );

                                  showAppSnackbar(
                                    context,
                                    '${destinasi.name} dikeluarkan dari rencana',
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
