import 'package:flutter/material.dart';
import '../../models/spot_foto_destinasi.dart';

class GaleriSpotFotoWidget extends StatefulWidget {
  const GaleriSpotFotoWidget({super.key});

  @override
  State<GaleriSpotFotoWidget> createState() => _GaleriSpotFotoWidgetState();
}

class _GaleriSpotFotoWidgetState extends State<GaleriSpotFotoWidget> {
  final Set<String> _tersimpan = <String>{};

  @override
  Widget build(BuildContext context) {
    const accentMint = Color(0xFF6EE7B7);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF13332E), Color(0xFF0B1E1B)],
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
                  Icons.camera_alt_outlined,
                  color: accentMint,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Panduan Spot Foto & Golden Hour',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF1F5F9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...daftarSpotFotoDestinasi.map((spot) {
            final saved = _tersimpan.contains(spot.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          spot.namaSpot,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFF8FAFC),
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          setState(() {
                            if (saved) {
                              _tersimpan.remove(spot.id);
                            } else {
                              _tersimpan.add(spot.id);
                            }
                          });
                        },
                        icon: Icon(
                          saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: saved ? accentMint : const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Waktu terbaik: ${spot.waktuTerbaik}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: accentMint,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Angle: ${spot.sudutKamera}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFCBD5E1),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tips: ${spot.tipsPose}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}