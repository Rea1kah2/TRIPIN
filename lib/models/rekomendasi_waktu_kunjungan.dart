class RekomendasiWaktuKunjunganUi {
  final String id;
  final String slotWaktu; // 'Pagi (06.30 - 10.00)', 'Siang (11.00 - 14.30)', 'Sore (15.30 - 18.30)', 'Malam (19.00 - 22.00)'
  final String labelPendek;
  final String kondisiUmum;
  final String aktivitasCocok;
  final String catatanSingkat;

  const RekomendasiWaktuKunjunganUi({
    required this.id,
    required this.slotWaktu,
    required this.labelPendek,
    required this.kondisiUmum,
    required this.aktivitasCocok,
    required this.catatanSingkat,
  });
}

const List<RekomendasiWaktuKunjunganUi> daftarWaktuKunjunganRekomendasi = [
  RekomendasiWaktuKunjunganUi(
    id: 'wk-pagi',
    slotWaktu: 'Pagi (06.30 - 10.00 WIB)',
    labelPendek: 'Pagi',
    kondisiUmum: 'Udara segar, cahaya lembut, & lalu lintas relatif lancar',
    aktivitasCocok: 'Panorama danau/bukit, jalan santai, & sarapan lokal',
    catatanSingkat: 'Waktu ideal untuk mengejar spot terbuka sebelum panas siang naik.',
  ),
  RekomendasiWaktuKunjunganUi(
    id: 'wk-siang',
    slotWaktu: 'Siang (11.00 - 14.30 WIB)',
    labelPendek: 'Siang',
    kondisiUmum: 'Matahari cukup terik di area terbuka',
    aktivitasCocok: 'Makan siang, wisata indoor/museum, atau rehat di tempat teduh',
    catatanSingkat: 'Gunakan pelindung matahari, topi, dan cukupi air minum.',
  ),
  RekomendasiWaktuKunjunganUi(
    id: 'wk-sore',
    slotWaktu: 'Sore (15.30 - 18.30 WIB)',
    labelPendek: 'Sore',
    kondisiUmum: 'Suhu mulai turun dengan cahaya senja yang hangat',
    aktivitasCocok: 'Foto golden hour, bersantai di tepi pantai/taman, & camilan sore',
    catatanSingkat: 'Siapkan outer/jaket tipis terutama di daerah berbukit atau berangin.',
  ),
  RekomendasiWaktuKunjunganUi(
    id: 'wk-malam',
    slotWaktu: 'Malam (19.00 - 22.00 WIB)',
    labelPendek: 'Malam',
    kondisiUmum: 'Suasana lebih santai dengan pencahayaan lampu kota/kawasan',
    aktivitasCocok: 'Kuliner malam, minuman hangat, & ngobrol santai',
    catatanSingkat: 'Pastikan rute pulang sudah jelas dan cek jam operasional tempat makan.',
  ),
];