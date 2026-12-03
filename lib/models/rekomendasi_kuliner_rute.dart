class RekomendasiKulinerRute {
  final String id;
  final String namaTempat;
  final String tipe; // 'Makan Utama' atau 'Minuman & Camilan'
  final String jamRamai;
  final String perkiraanHarga;
  final String catatanSingkat;

  const RekomendasiKulinerRute({
    required this.id,
    required this.namaTempat,
    required this.tipe,
    required this.jamRamai,
    required this.perkiraanHarga,
    required this.catatanSingkat,
  });
}

const List<RekomendasiKulinerRute> daftarKulinerSinggah = [
  RekomendasiKulinerRute(
    id: 'kul-01',
    namaTempat: 'Warung Makan & Kopi Jalur Utama',
    tipe: 'Makan Utama',
    jamRamai: '12.00 - 13.30 WIB',
    perkiraanHarga: 'Rp25.000 - Rp55.000',
    catatanSingkat: 'Cocok untuk isi tenaga sebelum lanjut perjalanan.',
  ),
  RekomendasiKulinerRute(
    id: 'kul-02',
    namaTempat: 'Sudut Es Buah & Camilan Sore',
    tipe: 'Minuman & Camilan',
    jamRamai: '16.00 - 18.00 WIB',
    perkiraanHarga: 'Rp15.000 - Rp35.000',
    catatanSingkat: 'Segar dinikmati saat cuaca hangat atau setelah jalan kaki.',
  ),
  RekomendasiKulinerRute(
    id: 'kul-03',
    namaTempat: 'Kedai Hangat & Kuliner Malam',
    tipe: 'Makan Utama',
    jamRamai: '19.30 - 21.30 WIB',
    perkiraanHarga: 'Rp30.000 - Rp65.000',
    catatanSingkat: 'Pilihan hangat untuk penutup agenda harian.',
  ),
];