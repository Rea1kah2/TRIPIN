import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_kelompok/data/dummy_destinasi.dart';
import 'package:tugas_kelompok/utils/filter_destinasi.dart';

void main() {
  final semua = dummyDestinasiList;

  test('filter bawaan tidak mengubah daftar', () {
    final hasil = terapkanFilterDestinasi(semua, const FilterDestinasi());
    expect(hasil.map((d) => d.id).toList(), semua.map((d) => d.id).toList());
    expect(const FilterDestinasi().aktif, isFalse);
  });

  test('batas harga 0 hanya menampilkan yang gratis', () {
    final hasil = terapkanFilterDestinasi(semua, const FilterDestinasi(hargaMaks: 0));
    expect(hasil.every((d) => d.price == 0), isTrue);
  });

  test('batas harga memotong yang lebih mahal', () {
    final hasil = terapkanFilterDestinasi(semua, const FilterDestinasi(hargaMaks: 10000));
    expect(hasil.every((d) => d.price <= 10000), isTrue);
  });

  test('rating minimum', () {
    final hasil = terapkanFilterDestinasi(semua, const FilterDestinasi(ratingMin: 4.7));
    expect(hasil, isNotEmpty);
    expect(hasil.every((d) => d.rating >= 4.7), isTrue);
  });

  test('urutan rating tertinggi menurun', () {
    final hasil = terapkanFilterDestinasi(
      semua,
      const FilterDestinasi(urutan: UrutanDestinasi.ratingTertinggi),
    );
    for (var i = 1; i < hasil.length; i++) {
      expect(hasil[i - 1].rating >= hasil[i].rating, isTrue);
    }
  });

  test('urutan harga terendah menaik, nama A-Z alfabetis', () {
    final murah = terapkanFilterDestinasi(
      semua,
      const FilterDestinasi(urutan: UrutanDestinasi.hargaTerendah),
    );
    for (var i = 1; i < murah.length; i++) {
      expect(murah[i - 1].price <= murah[i].price, isTrue);
    }
    final az = terapkanFilterDestinasi(
      semua,
      const FilterDestinasi(urutan: UrutanDestinasi.namaAZ),
    );
    for (var i = 1; i < az.length; i++) {
      expect(az[i - 1].name.toLowerCase().compareTo(az[i].name.toLowerCase()) <= 0, isTrue);
    }
  });

  test('hanya favorit', () {
    final dengan = [semua[0].copyWith(isFavorit: true), semua[1]];
    final hasil = terapkanFilterDestinasi(dengan, const FilterDestinasi(hanyaFavorit: true));
    expect(hasil.length, 1);
    expect(hasil.first.id, semua[0].id);
  });

  test('daftar asli tidak berubah urutannya', () {
    final idAwal = semua.map((d) => d.id).toList();
    terapkanFilterDestinasi(semua, const FilterDestinasi(urutan: UrutanDestinasi.hargaTertinggi));
    expect(semua.map((d) => d.id).toList(), idAwal);
  });

  test('jumlahAktif dan copyWith', () {
    const f = FilterDestinasi(
      urutan: UrutanDestinasi.namaAZ,
      hargaMaks: 10000,
      ratingMin: 4.5,
      hanyaFavorit: true,
    );
    expect(f.jumlahAktif, 4);
    expect(f.copyWith(hapusHargaMaks: true).hargaMaks, isNull);
    expect(f.copyWith(hapusHargaMaks: true).jumlahAktif, 3);
  });
}