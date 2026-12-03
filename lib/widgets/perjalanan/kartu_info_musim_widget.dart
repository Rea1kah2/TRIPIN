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
    const accentMint = Color(0xFF6EE7B7);
    const surfaceDark = Color(0xFF0D2421);
    const surfaceCard = Color(0xFF13332E);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [surfaceCard, surfaceDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accentMint.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: accentMint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accentMint.withValues(alpha: 0.3)),
                ),
                child: Text(
                  tips.kategori,
                  style: const TextStyle(
                    color: accentMint,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.wb_sunny_outlined,
                  color: Color(0xFFFCD34D),
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Panduan Waktu & Suasana',
            style: TextStyle(
              color: Color(0xFFF1F5F9),
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          _barisInfo(Icons.schedule_outlined, 'Waktu ideal: ${tips.musimTerbaik}'),
          const SizedBox(height: 7),
          _barisInfo(Icons.cloud_outlined, 'Cuaca: ${tips.catatanCuaca}'),
          const SizedBox(height: 7),
          _barisInfo(Icons.auto_awesome_outlined, tips.suasanaHighlight),
          if (onBukaPersiapan != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onBukaPersiapan,
                style: OutlinedButton.styleFrom(
                  backgroundColor: accentMint.withValues(alpha: 0.14),
                  foregroundColor: const Color(0xFFECFDF5),
                  side: BorderSide(color: accentMint.withValues(alpha: 0.45)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                icon: const Icon(Icons.checklist_rounded, size: 18),
                label: const Text(
                  'Cek Perlengkapan Cepat',
                  style: TextStyle(fontWeight: FontWeight.w600),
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
        Icon(
          icon,
          color: const Color(0xFF6EE7B7).withValues(alpha: 0.88),
          size: 17,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            teks,
            style: const TextStyle(
              color: Color(0xFFD1FAE5),
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}