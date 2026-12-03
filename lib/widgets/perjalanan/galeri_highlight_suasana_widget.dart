import 'package:flutter/material.dart';
import '../../models/catatan_highlight_destinasi.dart';

class GaleriHighlightSuasanaWidget extends StatefulWidget {
  const GaleriHighlightSuasanaWidget({super.key});

  @override
  State<GaleriHighlightSuasanaWidget> createState() =>
      _GaleriHighlightSuasanaWidgetState();
}

class _GaleriHighlightSuasanaWidgetState
    extends State<GaleriHighlightSuasanaWidget> {
  final Set<String> _disukaiIds = <String>{};

  static const List<List<Color>> _paletGradien = [
    [Color(0xFFF97316), Color(0xFFEC4899)],
    [Color(0xFF8B5CF6), Color(0xFF06B6D4)],
    [Color(0xFF14B8A6), Color(0xFF22C55E)],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const Text(
          'Highlight Suasana & Estimasi Kasar',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tandai kartu suasana favoritmu untuk tampilan rencana hari ini.',
          style: TextStyle(
            fontSize: 12.5,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 185,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: daftarHighlightDestinasi.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = daftarHighlightDestinasi[index];
              final warna = _paletGradien[index % _paletGradien.length];
              final isLiked = _disukaiIds.contains(item.id);

              return Container(
                width: 250,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: warna,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: warna.first.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            item.labelMood,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isLiked) {
                                _disukaiIds.remove(item.id);
                              } else {
                                _disukaiIds.add(item.id);
                              }
                            });
                          },
                          child: Icon(
                            isLiked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isLiked
                                ? Colors.amberAccent
                                : Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      item.lokasiSingkat,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.ringkasanSingkat,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item.estimasiBiayaHarian,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}