import 'package:flutter/material.dart';
import '../../models/agenda_harian_ui.dart';

class JadwalSesiHarianWidget extends StatefulWidget {
  const JadwalSesiHarianWidget({super.key});

  @override
  State<JadwalSesiHarianWidget> createState() => _JadwalSesiHarianWidgetState();
}

class _JadwalSesiHarianWidgetState extends State<JadwalSesiHarianWidget> {
  String _sesiAktif = 'Semua';
  final List<String> _daftarSesi = const [
    'Semua',
    'Pagi',
    'Siang',
    'Sore',
    'Malam',
  ];

  late List<ItemAgendaHarianUi> _items;
  final Set<String> _selesaiIds = <String>{};
  final TextEditingController _kegiatanController = TextEditingController();
  String _sesiInputBaru = 'Pagi';

  @override
  void initState() {
    super.initState();
    _items = List<ItemAgendaHarianUi>.from(daftarAgendaAwalUi);
  }

  @override
  void dispose() {
    _kegiatanController.dispose();
    super.dispose();
  }

  void _tambahAgenda() {
    final teks = _kegiatanController.text.trim();
    if (teks.isEmpty) return;
    setState(() {
      _items.add(
        ItemAgendaHarianUi(
          id: 'ag-${DateTime.now().microsecondsSinceEpoch}',
          sesi: _sesiInputBaru,
          judulKegiatan: teks,
          catatanLokasi: 'Catatan tambahan di UI',
        ),
      );
      _kegiatanController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    const accentMint = Color(0xFF6EE7B7);
    const accentAmber = Color(0xFFFBBF24);

    final tersaring = _sesiAktif == 'Semua'
        ? _items
        : _items.where((item) => item.sesi == _sesiAktif).toList();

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
                  color: accentMint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.view_timeline_outlined,
                  color: accentMint,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Susunan Sesi Harian (${_selesaiIds.length}/${_items.length} selesai)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF1F5F9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _daftarSesi.map((sesi) {
                final terpilih = _sesiAktif == sesi;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(sesi),
                    selected: terpilih,
                    selectedColor: accentMint.withValues(alpha: 0.22),
                    backgroundColor: Colors.white.withValues(alpha: 0.06),
                    side: BorderSide(
                      color: terpilih
                          ? accentMint
                          : Colors.white.withValues(alpha: 0.14),
                    ),
                    labelStyle: TextStyle(
                      color: terpilih ? accentMint : const Color(0xFFE2E8F0),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _sesiAktif = sesi;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border:
                  Border.all(color: Colors.white.withValues(alpha: 0.14)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _sesiInputBaru,
                    dropdownColor: const Color(0xFF102824),
                    style: const TextStyle(
                      color: accentAmber,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                    items: const ['Pagi', 'Siang', 'Sore', 'Malam']
                        .map(
                          (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s),
                      ),
                    )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _sesiInputBaru = val);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _kegiatanController,
                  style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Tambah kegiatan sesi...',
                    hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.06),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                      BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                      BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                  ),
                  onSubmitted: (_) => _tambahAgenda(),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _tambahAgenda,
                style: OutlinedButton.styleFrom(
                  backgroundColor: accentMint.withValues(alpha: 0.16),
                  foregroundColor: accentMint,
                  side: BorderSide(color: accentMint.withValues(alpha: 0.45)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                child: const Icon(Icons.add_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...tersaring.map((item) {
            final selesai = _selesaiIds.contains(item.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: selesai
                    ? accentMint.withValues(alpha: 0.1)
                    : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selesai
                      ? accentMint.withValues(alpha: 0.35)
                      : Colors.white.withValues(alpha: 0.09),
                ),
              ),
              child: CheckboxListTile(
                value: selesai,
                activeColor: accentMint,
                checkColor: const Color(0xFF06201C),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Text(
                  '[${item.sesi}] ${item.judulKegiatan}',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: selesai
                        ? const Color(0xFFA7F3D0).withValues(alpha: 0.72)
                        : const Color(0xFFF8FAFC),
                    decoration:
                    selesai ? TextDecoration.lineThrough : TextDecoration.none,
                    decorationColor: accentMint,
                  ),
                ),
                subtitle: Text(
                  item.catatanLokasi,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _selesaiIds.add(item.id);
                    } else {
                      _selesaiIds.remove(item.id);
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