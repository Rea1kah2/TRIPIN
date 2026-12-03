class RekomendasiAktivitas {
  final String id;
  final String gayaJalan;
  final String judulAktivitas;
  final String estimasiDurasi;
  final String tipsSingkat;

  const RekomendasiAktivitas({
    required this.id,
    required this.gayaJalan,
    required this.judulAktivitas,
    required this.estimasiDurasi,
    required this.tipsSingkat,
  });
}

const List<RekomendasiAktivitas> daftarRekomendasiAktivitas = [
  RekomendasiAktivitas(
    id: 'akt-1',
    gayaJalan: 'Santai & Foto',
    judulAktivitas: 'Berburu golden hour & foto pemandangan sekitar',
    estimasiDurasi: '1,5 - 2 jam',
    tipsSingkat: 'Datang 45 menit sebelum matahari terbenam atau pagi hari.',
  ),
  RekomendasiAktivitas(
    id: 'akt-2',
    gayaJalan: 'Kuliner Lokal',
    judulAktivitas: 'Cicipi menu khas daerah & minuman hangat/dingin',
    estimasiDurasi: '1 - 1,5 jam',
    tipsSingkat: 'Catat tempat favorit agar mudah dikunjungi lagi.',
  ),
  RekomendasiAktivitas(
    id: 'akt-3',
    gayaJalan: 'Jelajah Singkat',
    judulAktivitas: 'Jalan kaki keliling spot utama & cek rute lanjutan',
    estimasiDurasi: '45 - 60 menit',
    tipsSingkat: 'Gunakan alas kaki yang nyaman dan simpan rute offline.',
  ),
];