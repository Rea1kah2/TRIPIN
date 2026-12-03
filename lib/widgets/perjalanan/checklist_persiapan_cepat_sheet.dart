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
    const sheetBg = Color(0xFF0B1D1A);
    const tileBg = Color(0xFF122B27);
    const accentMint = Color(0xFF6EE7B7);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: accentMint.withValues(alpha: 0.22)),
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
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Persiapan: ${widget.judulRencana}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF8FAFC),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Siap $jumlahSiap dari $total perlengkapan',
            style: const TextStyle(
              fontSize: 13,
              color: accentMint,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(widget.daftarItem.length, (index) {
            final item = widget.daftarItem[index];
            final checked = _tercentang[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: checked
                    ? accentMint.withValues(alpha: 0.12)
                    : tileBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: checked
                      ? accentMint.withValues(alpha: 0.4)
                      : Colors.white.withValues(alpha: 0.08),
                ),
              ),
              child: CheckboxListTile(
                value: checked,
                activeColor: accentMint,
                checkColor: const Color(0xFF06201C),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: Text(
                  item,
                  style: TextStyle(
                    fontSize: 14,
                    color: checked
                        ? const Color(0xFFA7F3D0).withValues(alpha: 0.7)
                        : const Color(0xFFF1F5F9),
                    fontWeight: FontWeight.w500,
                    decoration:
                    checked ? TextDecoration.lineThrough : TextDecoration.none,
                    decorationColor: accentMint,
                  ),
                ),
                onChanged: (val) {
                  setState(() {
                    _tercentang[index] = val ?? false;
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