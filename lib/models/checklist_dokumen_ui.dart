class ItemDokumenEsensialUi {
  final String id;
  final String kategori; // 'Identitas & Tiket', 'Keuangan', 'Digital'
  final String namaItem;
  final String catatanSingkat;

  const ItemDokumenEsensialUi({
    required this.id,
    required this.kategori,
    required this.namaItem,
    required this.catatanSingkat,
  });
}

const List<ItemDokumenEsensialUi> daftarDokumenEsensial = [
  ItemDokumenEsensialUi(
    id: 'doc-01',
    kategori: 'Identitas & Tiket',
    namaItem: 'Kartu Identitas (KTP / SIM / Kartu Pelajar)',
    catatanSingkat: 'Wajib dibawa untuk verifikasi check-in atau keperluan administrasi.',
  ),
  ItemDokumenEsensialUi(
    id: 'doc-02',
    kategori: 'Identitas & Tiket',
    namaItem: 'Bukti Reservasi / Tiket Masuk / Rute Tersimpan',
    catatanSingkat: 'Siapkan salinan digital maupun tangkapan layar agar mudah diakses.',
  ),
  ItemDokumenEsensialUi(
    id: 'doc-03',
    kategori: 'Keuangan',
    namaItem: 'Uang Tunai Pecahan Kecil & E-Wallet / Kartu',
    catatanSingkat: 'Berguna untuk parkir, jajanan lokal, dan transaksi darurat.',
  ),
  ItemDokumenEsensialUi(
    id: 'doc-04',
    kategori: 'Digital',
    namaItem: 'Power Bank, Kabel Pengisi Daya, & Kuota/Peta Offline',
    catatanSingkat: 'Pastikan baterai ponsel penuh sebelum berangkat.',
  ),
];