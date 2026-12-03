class InfoTransportasiRute {
  final String id;
  final String modaTransportasi;
  final String estimasiJarak;
  final String kisaranOngkos;
  final String kenyamanan;
  final String saranKeberangkatan;

  const InfoTransportasiRute({
    required this.id,
    required this.modaTransportasi,
    required this.estimasiJarak,
    required this.kisaranOngkos,
    required this.kenyamanan,
    required this.saranKeberangkatan,
  });
}

const List<InfoTransportasiRute> daftarInfoTransportasiRute = [
  InfoTransportasiRute(
    id: 'tr-01',
    modaTransportasi: 'Kendaraan Pribadi / Sewa Mobil',
    estimasiJarak: 'Fleksibel antar titik',
    kisaranOngkos: 'Rp250.000 - Rp450.000 / hari',
    kenyamanan: 'Sangat Fleksibel',
    saranKeberangkatan: 'Berangkat sebelum pukul 07.30 WIB agar bebas macet keluar kota.',
  ),
  InfoTransportasiRute(
    id: 'tr-02',
    modaTransportasi: 'Transportasi Online / Ojek Lokal',
    estimasiJarak: 'Dalam kota & jarak menengah',
    kisaranOngkos: 'Rp15.000 - Rp60.000 / trip',
    kenyamanan: 'Praktis & Cepat',
    saranKeberangkatan: 'Cocok untuk pindah antar spot kuliner dan pusat kota.',
  ),
  InfoTransportasiRute(
    id: 'tr-03',
    modaTransportasi: 'Shuttle / Angkutan Antar Daerah',
    estimasiJarak: 'Rute antar kota wisata',
    kisaranOngkos: 'Rp45.000 - Rp120.000 / orang',
    kenyamanan: 'Hemat Biaya',
    saranKeberangkatan: 'Pesan kursi minimal 1 hari sebelumnya saat akhir pekan.',
  ),
];