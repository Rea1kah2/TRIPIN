class ItemInspirasiPerjalanan {
  final String id;
  final String judul;
  final String durasi;
  final String tingkatSantai;
  final String estimasiTotal;
  final List<String> rangkaianAgenda;

  const ItemInspirasiPerjalanan({
    required this.id,
    required this.judul,
    required this.durasi,
    required this.tingkatSantai,
    required this.estimasiTotal,
    required this.rangkaianAgenda,
  });
}

const List<ItemInspirasiPerjalanan> daftarInspirasiPerjalanan = [
  ItemInspirasiPerjalanan(
    id: 'ins-1',
    judul: 'One-Day Escape Alam & Danau',
    durasi: '1 Hari Penuh',
    tingkatSantai: 'Santai',
    estimasiTotal: 'Rp250.000 / orang',
    rangkaianAgenda: [
      '07.00 — Berangkat pagi menuju titik pandang utama',
      '10.00 — Eksplorasi tepi danau & foto panorama',
      '12.30 — Makan siang kuliner lokal',
      '15.30 — Ngopi sore sebelum perjalanan pulang',
    ],
  ),
  ItemInspirasiPerjalanan(
    id: 'ins-2',
    judul: 'Weekend Kuliner & Sudut Heritage',
    durasi: '2 Hari 1 Malam',
    tingkatSantai: 'Sedang',
    estimasiTotal: 'Rp550.000 / orang',
    rangkaianAgenda: [
      'Hari 1 Pagi — Jelajah bangunan bersejarah & taman kota',
      'Hari 1 Malam — Wisata kuliner malam & pusat jajanan',
      'Hari 2 Pagi — Sarapan khas & belanja oleh-oleh lokal',
    ],
  ),
  ItemInspirasiPerjalanan(
    id: 'ins-3',
    judul: 'Healing Udara Sejuk Dataran Tinggi',
    durasi: '1 - 2 Hari',
    tingkatSantai: 'Sangat Santai',
    estimasiTotal: 'Rp350.000 / orang',
    rangkaianAgenda: [
      'Pagi — Jalan santai menikmati udara dingin & kebun',
      'Siang — Rehat makan hangat di area perbukitan',
      'Sore — Menikmati kabut sore & pemandangan matahari terbenam',
    ],
  ),
];