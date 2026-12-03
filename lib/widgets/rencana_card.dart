import 'package:flutter/material.dart';
import '../models/rencana_perjalanan.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../utils/status_rencana.dart';
import 'glass_panel.dart';
import 'pressable_scale.dart';

class RencanaCard extends StatelessWidget {
  final RencanaPerjalanan rencana;
  final int jumlahDestinasi;
  final VoidCallback onTap;

  const RencanaCard({
    super.key,
    required this.rencana,
    required this.jumlahDestinasi,
    required this.onTap,
  });

  Color _warnaStatus(BuildContext context, StatusRencana status) {
    switch (status) {
      case StatusRencana.akanDatang:
        return context.colors.primary;
      case StatusRencana.berjalan:
        return Colors.orange.shade700;
      case StatusRencana.selesai:
        return context.tripin.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textSecondary = context.tripin.textSecondary;
    final status = statusRencana(rencana);
    final warna = _warnaStatus(context, status);

    return PressableScale(
      onTap: onTap,
      child: GlassPanel(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: warna.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          status.label,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: warna),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          keteranganWaktuRencana(rencana),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: textSecondary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(rencana.judul,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(
                    '${formatTanggal(rencana.tanggalMulai)} - ${formatTanggal(rencana.tanggalSelesai)}',
                    style: TextStyle(color: textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$jumlahDestinasi destinasi · ${durasiHariRencana(rencana)} hari',
                    style: TextStyle(
                        color: context.colors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 15, color: textSecondary),
          ],
        ),
      ),
    );
  }
}