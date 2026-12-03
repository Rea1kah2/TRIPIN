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

  static const List<List<Color>> _paletGelapSenada = [
    [Color(0xFF13332E), Color(0xFF0A1F1C)],
    [Color(0xFF102A2E), Color(0xFF0A1A20)],
    [Color(0xFF162E26), Color(0xFF0C1D17)],
  ];

  static const List<Color> _aksenKartu = [
    Color(0xFF6EE7B7),
    Color(0xFF5EEAD4),
    Color(0xFFFBBF24),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        const Text(
          'Highlight Suasana & Estimasi Kasar',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFFF1F5F9),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Tandai kartu suasana favoritmu untuk tampilan rencana hari ini.',
          style: TextStyle(
            fontSize: 12.5,
            color: Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 188,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: daftarHighlightDestinasi.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = daftarHighlightDestinasi[index];
              final warna = _paletGelapSenada[index % _paletGelapSenada.length];
              final aksen = _aksenKartu[index % _aksenKartu.length];
              final isLiked = _disukaiIds.contains(item.id);

              return Container(
                width: 255,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: warna,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: aksen.withValues(alpha: 0.28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: aksen.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                            border:
                            Border.all(color: aksen.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            item.labelMood,
                            style: TextStyle(
                              color: aksen,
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
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFFCBD5E1),
                            size: 21,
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
                        color: Color(0xFFF8FAFC),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      item.lokasiSingkat,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.ringkasanSingkat,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item.estimasiBiayaHarian,
                      style: TextStyle(
                        color: aksen,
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