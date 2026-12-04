class ItemAgendaHarianUi {
  final String id;
  final String sesi; // 'Pagi', 'Siang', 'Sore', 'Malam'
  final String judulKegiatan;
  final String catatanLokasi;

  const ItemAgendaHarianUi({
    required this.id,
    required this.sesi,
    required this.judulKegiatan,
    required this.catatanLokasi,
  });
}

const List<ItemAgendaHarianUi> daftarAgendaAwalUi = [
  ItemAgendaHarianUi(
    id: 'ag-pagi',
    sesi: 'Pagi',
    judulKegiatan: 'Sarapan lokal & eksplorasi spot udara segar',
    catatanLokasi: 'Titik awal perjalanan',
  ),
  ItemAgendaHarianUi(
    id: 'ag-siang',
    sesi: 'Siang',
    judulKegiatan: 'Makan siang & rehat teduh di area sekitar',
    catatanLokasi: 'Pusat kuliner terdekat',
  ),
  ItemAgendaHarianUi(
    id: 'ag-sore',
    sesi: 'Sore',
    judulKegiatan: 'Berburu foto golden hour & santai sore',
    catatanLokasi: 'Gardu pandang / taman',
  ),
  ItemAgendaHarianUi(
    id: 'ag-malam',
    sesi: 'Malam',
    judulKegiatan: 'Kuliner malam hangat & evaluasi rencana besok',
    catatanLokasi: 'Kawasan kota',
  ),
];