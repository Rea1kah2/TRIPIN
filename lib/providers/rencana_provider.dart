
import 'dart:async';
import 'package:flutter/foundation.dart';

import '../data/dummy_rencana.dart';
import '../models/rencana_perjalanan.dart';
import '../models/pengeluaran.dart';
import '../services/local_storage_service.dart';
import '../services/user_sync_service.dart';

class RencanaProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  final UserSyncService? _sync;

  RencanaProvider({
    LocalStorageService? storage,
    UserSyncService? sync,
  })  : _storage = storage ?? LocalStorageService(),
        _sync = sync;

  List<RencanaPerjalanan> _daftarRencana = [];
  bool isLoading = true;

  String? _userId;
  bool _sudahDimuat = false;
  bool _sedangMemuat = false;
  int _generasi = 0;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  List<RencanaPerjalanan> get daftarRencana =>
      List.unmodifiable(_daftarRencana);

  /// Sinkronisasi akun aktif agar rencana perjalanan
  /// terisolasi per pengguna.
  Future<void> gantiUser(String? userId) async {
    if (userId == _userId && (_sudahDimuat || _sedangMemuat)) return;
    _userId = userId;
    await muatData();
  }

  Future<void> muatData() async {
    final targetUserId = _userId;
    final generasi = ++_generasi;
    _sedangMemuat = true;

    final sudahDiinisialisasi =
    await _storage.rencanaSudahDiinisialisasi(userId: targetUserId);
    if (_disposed || generasi != _generasi) return;

    if (!sudahDiinisialisasi) {
      _daftarRencana = List.from(dummyRencanaList);
      await _storage.simpanRencana(
        _daftarRencana,
        userId: targetUserId,
      );
    } else {
      _daftarRencana =
      await _storage.muatRencana(userId: targetUserId);
    }

    if (_disposed || generasi != _generasi) return;

    _sudahDimuat = true;
    _sedangMemuat = false;
    isLoading = false;
    notifyListeners();

    if (_sync != null && targetUserId != null && targetUserId.isNotEmpty) {
      unawaited(_sinkronDariCloud(targetUserId, generasi));
    }
  }

  /// Sinkronisasi latar belakang dengan aturan "Server Wins":
  /// akun yang sudah terinisialisasi di Neon tidak pernah ditimpa data dummy perangkat baru.
  Future<void> _sinkronDariCloud(String userId, int generasi) async {
    final cloud = await _sync?.muatDataUser(userId);
    if (cloud == null || _disposed || generasi != _generasi || _userId != userId) return;

    if (cloud.rencanaInitialized) {
      _daftarRencana = List<RencanaPerjalanan>.from(cloud.rencana);
      await _storage.simpanRencana(_daftarRencana, userId: userId);
      if (!_disposed && generasi == _generasi) notifyListeners();
    } else {
      // Akun baru di Neon: unggah rencana awal sekali untuk menandai inisialisasi.
      await _sync?.simpanRencana(userId, _daftarRencana);
    }
  }

  void _simpanSemua() {
    _storage.simpanRencana(_daftarRencana, userId: _userId);
    if (_sync != null && _userId != null && _userId!.isNotEmpty) {
      unawaited(_sync.simpanRencana(_userId!, _daftarRencana));
    }
  }

  RencanaPerjalanan? getById(String id) {
    for (final r in _daftarRencana) {
      if (r.id == id) return r;
    }
    return null;
  }

  void tambahRencana(RencanaPerjalanan rencana) {
    _daftarRencana.add(rencana);
    notifyListeners();
    _simpanSemua();
  }

  void perbaruiRencana(RencanaPerjalanan rencana) {
    final index = _daftarRencana.indexWhere((r) => r.id == rencana.id);
    if (index == -1) return;

    _daftarRencana[index] = rencana;
    notifyListeners();
    _simpanSemua();
  }

  void hapusRencana(String id) {
    _daftarRencana.removeWhere((r) => r.id == id);
    notifyListeners();
    _simpanSemua();
  }

  void tambahDestinasiKeRencana(String rencanaId, String destinasiId) {
    final rencana = getById(rencanaId);
    if (rencana == null) return;
    if (rencana.daftarDestinasiId.contains(destinasiId)) return;

    final daftarBaru = [...rencana.daftarDestinasiId, destinasiId];
    perbaruiRencana(
      rencana.copyWith(daftarDestinasiId: daftarBaru),
    );
  }

  void hapusDestinasiDariRencana(
      String rencanaId,
      String destinasiId,
      ) {
    final rencana = getById(rencanaId);
    if (rencana == null) return;

    final daftarBaru = rencana.daftarDestinasiId
        .where((id) => id != destinasiId)
        .toList();

    perbaruiRencana(
      rencana.copyWith(daftarDestinasiId: daftarBaru),
    );
  }

  /// Memindahkan destinasi pada urutan kunjungan.
  /// [indeksBaru] memakai konvensi ReorderableListView.
  void urutUlangDestinasi(
      String rencanaId,
      int indeksLama,
      int indeksBaru,
      ) {
    final rencana = getById(rencanaId);
    if (rencana == null) return;

    final daftar = [...rencana.daftarDestinasiId];

    if (indeksLama < 0 || indeksLama >= daftar.length) return;

    if (indeksBaru > indeksLama) indeksBaru -= 1;

    indeksBaru = indeksBaru.clamp(0, daftar.length - 1);

    if (indeksBaru == indeksLama) return;

    daftar.insert(indeksBaru, daftar.removeAt(indeksLama));

    perbaruiRencana(
      rencana.copyWith(daftarDestinasiId: daftar),
    );
  }

  // ==========================================
  // FITUR ANGGARAN PERJALANAN
  // ==========================================

  // Mengatur anggaran perjalanan
  void aturAnggaran(String rencanaId, double nominal) {
    final rencana = getById(rencanaId);
    if (rencana == null) return;

    perbaruiRencana(
      rencana.copyWith(anggaran: nominal),
    );
  }

  // Menambahkan pengeluaran
  void tambahPengeluaran(
      String rencanaId,
      Pengeluaran pengeluaran,
      ) {
    final rencana = getById(rencanaId);
    if (rencana == null) return;

    final daftarBaru = [
      ...rencana.daftarPengeluaran,
      pengeluaran,
    ];

    perbaruiRencana(
      rencana.copyWith(daftarPengeluaran: daftarBaru),
    );
  }

  // Mengedit pengeluaran
  void editPengeluaran(
      String rencanaId,
      Pengeluaran pengeluaranBaru,
      ) {
    final rencana = getById(rencanaId);
    if (rencana == null) return;

    final daftarBaru = rencana.daftarPengeluaran.map((item) {
      return item.id == pengeluaranBaru.id
          ? pengeluaranBaru
          : item;
    }).toList();

    perbaruiRencana(
      rencana.copyWith(daftarPengeluaran: daftarBaru),
    );
  }

  // Menghapus pengeluaran
  void hapusPengeluaran(
      String rencanaId,
      String pengeluaranId,
      ) {
    final rencana = getById(rencanaId);
    if (rencana == null) return;

    final daftarBaru = rencana.daftarPengeluaran
        .where((item) => item.id != pengeluaranId)
        .toList();

    perbaruiRencana(
      rencana.copyWith(daftarPengeluaran: daftarBaru),
    );
  }
}
