import 'package:flutter/material.dart';
import '../../models/tips_perjalanan.dart';

class KartuInfoMusimWidget extends StatelessWidget {
  final TipsPerjalanan tips;
  final VoidCallback? onBukaPersiapan;

  const KartuInfoMusimWidget({
    super.key,
    required this.tips,
    this.onBukaPersiapan,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0EA5E9), Color(0xFF6366F1), Color(0xFFEC4899)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  tips.kategori,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.wb_sunny_rounded, color: Colors.amberAccent, size: 22),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Panduan Waktu & Suasana',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          _barisInfo(Icons.schedule_rounded, 'Waktu ideal: ${tips.musimTerbaik}'),
          const SizedBox(height: 6),
          _barisInfo(Icons.cloud_outlined, 'Cuaca: ${tips.catatanCuaca}'),
          const SizedBox(height: 6),
          _barisInfo(Icons.auto_awesome_rounded, tips.suasanaHighlight),
          if (onBukaPersiapan != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onBukaPersiapan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1E293B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                ),
                icon: const Icon(Icons.checklist_rounded, size: 18),
                label: const Text(
                  'Cek Perlengkapan Cepat',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _barisInfo(IconData icon, String teks) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.92), size: 17),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            teks,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.95),
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}