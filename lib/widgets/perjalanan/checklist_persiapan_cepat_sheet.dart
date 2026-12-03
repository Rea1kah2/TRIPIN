import 'package:flutter/material.dart';

class ChecklistPersiapanCepatSheet extends StatefulWidget {
  final String judulRencana;
  final List<String> daftarItem;

  const ChecklistPersiapanCepatSheet({
    super.key,
    required this.judulRencana,
    required this.daftarItem,
  });

  @override
  State<ChecklistPersiapanCepatSheet> createState() =>
      _ChecklistPersiapanCepatSheetState();
}

class _ChecklistPersiapanCepatSheetState
    extends State<ChecklistPersiapanCepatSheet> {
  late final List<bool> _tercentang;

  @override
  void initState() {
    super.initState();
    _tercentang = List<bool>.filled(widget.daftarItem.length, false);
  }

  @override
  Widget build(BuildContext context) {
    final jumlahSiap = _tercentang.where((e) => e).length;
    final total = widget.daftarItem.length;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Persiapan: ${widget.judulRencana}',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Siap $jumlahSiap dari $total perlengkapan',
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF0284C7),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(widget.daftarItem.length, (index) {
            final item = widget.daftarItem[index];
            return CheckboxListTile(
              value: _tercentang[index],
              activeColor: const Color(0xFF0EA5E9),
              contentPadding: EdgeInsets.zero,
              title: Text(
                item,
                style: TextStyle(
                  fontSize: 14,
                  decoration: _tercentang[index]
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
              onChanged: (val) {
                setState(() {
                  _tercentang[index] = val ?? false;
                });
              },
            );
          }),
        ],
      ),
    );
  }
}