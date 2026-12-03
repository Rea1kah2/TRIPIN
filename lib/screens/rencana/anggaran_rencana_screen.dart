
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pengeluaran.dart';
import '../../models/rencana_perjalanan.dart';
import '../../providers/rencana_provider.dart';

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

class _AnggaranRencanaScreenState
    extends State<AnggaranRencanaScreen> {
  final List<String> _kategori = [
    'Transportasi',
    'Makanan',
    'Penginapan',
    'Tiket Wisata',
    'Belanja',
    'Lainnya',
  ];

  String _formatRupiah(double nominal) {
    final angka = nominal.toStringAsFixed(0);
    final hasil = angka.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
    );
    return 'Rp $hasil';
  }

  String _formatTanggal(DateTime tanggal) {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = tanggal.month.toString().padLeft(2, '0');
    return '$hari/$bulan/${tanggal.year}';
  }

  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Transportasi':
        return Icons.directions_car;
      case 'Makanan':
        return Icons.restaurant;
      case 'Penginapan':
        return Icons.hotel;
      case 'Tiket Wisata':
        return Icons.confirmation_number;
      case 'Belanja':
        return Icons.shopping_bag;
      default:
        return Icons.receipt_long;
    }
  }

  Color _warnaKategori(String kategori) {
    switch (kategori) {
      case 'Transportasi':
        return Colors.blue;
      case 'Makanan':
        return Colors.orange;
      case 'Penginapan':
        return Colors.purple;
      case 'Tiket Wisata':
        return Colors.green;
      case 'Belanja':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  // ATUR TOTAL ANGGARAN
  Future<void> _aturAnggaran(
      RencanaPerjalanan rencana,
      ) async {
    final nominal = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return _DialogAturAnggaran(
          anggaranAwal: rencana.anggaran,
        );
      },
    );

    if (!mounted || nominal == null) return;

    context.read<RencanaProvider>().aturAnggaran(
      rencana.id,
      nominal,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Anggaran berhasil diperbarui.'),
      ),
    );
  }

  // TAMBAH DAN EDIT PENGELUARAN
  Future<void> _tambahPengeluaran({
    required RencanaPerjalanan rencana,
    Pengeluaran? pengeluaran,
  }) async {
    final hasil = await showDialog<Pengeluaran>(
      context: context,
      builder: (dialogContext) {
        return _FormPengeluaranDialog(
          pengeluaran: pengeluaran,
          kategori: _kategori,
        );
      },
    );

    if (!mounted || hasil == null) return;

    final provider = context.read<RencanaProvider>();

    if (pengeluaran == null) {
      provider.tambahPengeluaran(rencana.id, hasil);
    } else {
      provider.editPengeluaran(rencana.id, hasil);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          pengeluaran == null
              ? 'Pengeluaran berhasil ditambahkan.'
              : 'Pengeluaran berhasil diperbarui.',
        ),
      ),
    );
  }

  // HAPUS PENGELUARAN
  Future<void> _hapusPengeluaran(
      RencanaPerjalanan rencana,
      Pengeluaran pengeluaran,
      ) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Pengeluaran?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus '
                '"${pengeluaran.judul}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || konfirmasi != true) return;

    context.read<RencanaProvider>().hapusPengeluaran(
      rencana.id,
      pengeluaran.id,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengeluaran berhasil dihapus.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RencanaProvider>();
    final rencana = provider.getById(widget.rencanaId);

    if (rencana == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Anggaran Perjalanan'),
        ),
        body: const Center(
          child: Text('Rencana perjalanan tidak ditemukan.'),
        ),
      );
    }

    final totalAnggaran = rencana.anggaran;
    final totalPengeluaran = rencana.totalPengeluaran;
    final sisaAnggaran = rencana.sisaAnggaran;

    final double progress = totalAnggaran > 0
        ? (totalPengeluaran / totalAnggaran).clamp(0.0, 1.0)
        : 0.0;

    final bool melebihiAnggaran =
        totalAnggaran > 0 && totalPengeluaran > totalAnggaran;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anggaran Perjalanan'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _tambahPengeluaran(rencana: rencana);
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Pengeluaran'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // RINGKASAN ANGGARAN
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Anggaran',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Ubah anggaran',
                        onPressed: () => _aturAnggaran(rencana),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatRupiah(totalAnggaran),
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // PENGELUARAN DAN SISA ANGGARAN
                  Row(
                    children: [
                      Expanded(
                        child: _InfoAnggaran(
                          judul: 'Sudah Digunakan',
                          nominal: _formatRupiah(totalPengeluaran),
                          warna: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoAnggaran(
                          judul: 'Sisa Anggaran',
                          nominal: _formatRupiah(sisaAnggaran),
                          warna: melebihiAnggaran
                              ? Colors.red
                              : Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // PROGRESS ANGGARAN
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Penggunaan Anggaran',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        totalAnggaran > 0
                            ? '${(totalPengeluaran / totalAnggaran * 100).toStringAsFixed(1)}%'
                            : '0%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        melebihiAnggaran
                            ? Colors.red
                            : Colors.blue,
                      ),
                    ),
                  ),

                  if (totalAnggaran <= 0) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Atur anggaran terlebih dahulu untuk '
                          'melihat persentase penggunaannya.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],

                  if (melebihiAnggaran) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.red,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pengeluaran sudah melebihi '
                                  'anggaran perjalanan!',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // PENGELUARAN PER KATEGORI
          const Text(
            'Pengeluaran per Kategori',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          if (rencana.daftarPengeluaran.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'Belum ada pengeluaran yang dicatat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ..._kategori.map((kategori) {
              final totalKategori = rencana.daftarPengeluaran
                  .where((item) => item.kategori == kategori)
                  .fold<double>(
                0,
                    (total, item) => total + item.nominal,
              );

              if (totalKategori <= 0) {
                return const SizedBox.shrink();
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: Colors.transparent,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _warnaKategori(kategori)
                          .withValues(alpha: 0.12),
                      child: Icon(
                        _ikonKategori(kategori),
                        color: _warnaKategori(kategori),
                      ),
                    ),
                    title: Text(kategori),
                    trailing: Text(
                      _formatRupiah(totalKategori),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            }),

          const SizedBox(height: 24),

          // RIWAYAT PENGELUARAN
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Riwayat Pengeluaran',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${rencana.daftarPengeluaran.length} transaksi',
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (rencana.daftarPengeluaran.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Belum ada riwayat pengeluaran.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tekan tombol Tambah Pengeluaran '
                          'untuk mulai mencatat.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...rencana.daftarPengeluaran.reversed.map(
                  (pengeluaran) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: Colors.transparent,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                        _warnaKategori(pengeluaran.kategori)
                            .withValues(alpha: 0.12),
                        child: Icon(
                          _ikonKategori(pengeluaran.kategori),
                          color: _warnaKategori(
                            pengeluaran.kategori,
                          ),
                        ),
                      ),
                      title: Text(
                        pengeluaran.judul,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          '${pengeluaran.kategori} • '
                              '${_formatTanggal(pengeluaran.tanggal)}',
                        ),
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (pilihan) {
                          if (pilihan == 'edit') {
                            _tambahPengeluaran(
                              rencana: rencana,
                              pengeluaran: pengeluaran,
                            );
                          } else if (pilihan == 'hapus') {
                            _hapusPengeluaran(
                              rencana,
                              pengeluaran,
                            );
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined),
                                SizedBox(width: 8),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'hapus',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                SizedBox(width: 8),
                                Text('Hapus'),
                              ],
                            ),
                          ),
                        ],
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _formatRupiah(pengeluaran.nominal),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Icon(
                              Icons.more_vert,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// WIDGET INFORMASI ANGGARAN
class _InfoAnggaran extends StatelessWidget {
  final String judul;
  final String nominal;
  final Color warna;

  const _InfoAnggaran({
    required this.judul,
    required this.nominal,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            nominal,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }
}

// DIALOG ATUR ANGGARAN
class _DialogAturAnggaran extends StatefulWidget {
  final double anggaranAwal;

  const _DialogAturAnggaran({
    required this.anggaranAwal,
  });

  @override
  State<_DialogAturAnggaran> createState() =>
      _DialogAturAnggaranState();
}

class _DialogAturAnggaranState
    extends State<_DialogAturAnggaran> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: widget.anggaranAwal > 0
          ? widget.anggaranAwal.toStringAsFixed(0)
          : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _simpan() {
    final teks = _controller.text.trim();

    final nominal = double.tryParse(
      teks.replaceAll(RegExp(r'[^0-9]'), ''),
    );

    if (nominal == null || nominal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nominal anggaran yang valid.'),
        ),
      );
      return;
    }

    Navigator.pop(context, nominal);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Atur Anggaran'),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Total anggaran',
          prefixText: 'Rp ',
          hintText: 'Contoh: 1000000',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _simpan,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

// FORM TAMBAH DAN EDIT PENGELUARAN
class _FormPengeluaranDialog extends StatefulWidget {
  final Pengeluaran? pengeluaran;
  final List<String> kategori;

  const _FormPengeluaranDialog({
    this.pengeluaran,
    required this.kategori,
  });

  @override
  State<_FormPengeluaranDialog> createState() =>
      _FormPengeluaranDialogState();
}

class _FormPengeluaranDialogState
    extends State<_FormPengeluaranDialog> {
  late final TextEditingController _judulController;
  late final TextEditingController _nominalController;

  late String _kategoriTerpilih;
  late DateTime _tanggal;

  @override
  void initState() {
    super.initState();

    final data = widget.pengeluaran;

    _judulController = TextEditingController(
      text: data?.judul ?? '',
    );

    _nominalController = TextEditingController(
      text: data != null
          ? data.nominal.toStringAsFixed(0)
          : '',
    );

    _kategoriTerpilih =
        data?.kategori ?? widget.kategori.first;

    _tanggal = data?.tanggal ?? DateTime.now();
  }

  @override
  void dispose() {
    _judulController.dispose();
    _nominalController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (!mounted || tanggal == null) return;

    setState(() {
      _tanggal = tanggal;
    });
  }

  void _simpan() {
    final judul = _judulController.text.trim();
    final teksNominal = _nominalController.text.trim();

    final nominal = double.tryParse(
      teksNominal.replaceAll(RegExp(r'[^0-9]'), ''),
    );

    if (judul.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama pengeluaran harus diisi.'),
        ),
      );
      return;
    }

    if (nominal == null || nominal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nominal pengeluaran yang valid.'),
        ),
      );
      return;
    }

    final hasil = Pengeluaran(
      id: widget.pengeluaran?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      judul: judul,
      kategori: _kategoriTerpilih,
      nominal: nominal,
      tanggal: _tanggal,
    );

    Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    final sedangEdit = widget.pengeluaran != null;

    return AlertDialog(
      title: Text(
        sedangEdit ? 'Edit Pengeluaran' : 'Tambah Pengeluaran',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _judulController,
              decoration: const InputDecoration(
                labelText: 'Nama Pengeluaran',
                hintText: 'Contoh: Makan siang',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit_note),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nominalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                hintText: 'Contoh: 50000',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.payments_outlined),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _kategoriTerpilih,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: widget.kategori.map((kategori) {
                return DropdownMenuItem<String>(
                  value: kategori,
                  child: Text(kategori),
                );
              }).toList(),
              onChanged: (nilai) {
                if (nilai == null) return;

                setState(() {
                  _kategoriTerpilih = nilai;
                });
              },
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pilihTanggal,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Pengeluaran',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_month),
                ),
                child: Text(
                  '${_tanggal.day.toString().padLeft(2, '0')}/'
                      '${_tanggal.month.toString().padLeft(2, '0')}/'
                      '${_tanggal.year}',
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _simpan,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
