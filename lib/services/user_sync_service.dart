import 'package:flutter/foundation.dart';
import '../models/checklist_item.dart';
import '../models/rencana_perjalanan.dart';
import 'api_client.dart';
import 'local_storage_service.dart';

class CloudUserData {
  final Set<String> favoritIds;
  final Map<String, DateTime> riwayatKunjungan;
  final bool rencanaInitialized;
  final List<RencanaPerjalanan> rencana;
  final bool checklistInitialized;
  final List<ChecklistItem> checklist;

  const CloudUserData({
    required this.favoritIds,
    required this.riwayatKunjungan,
    required this.rencanaInitialized,
    required this.rencana,
    required this.checklistInitialized,
    required this.checklist,
  });

  factory CloudUserData.fromJson(Map<String, dynamic> json) {
    final favRaw = json['favoritIds'] as List? ?? const [];
    final favoritIds = favRaw.whereType<String>().toSet();

    final riwRaw = json['riwayatKunjungan'];
    final riwayatKunjungan = <String, DateTime>{};
    if (riwRaw is Map) {
      riwRaw.forEach((k, v) {
        if (k is String && v is String) {
          final dt = DateTime.tryParse(v);
          if (dt != null) riwayatKunjungan[k] = dt;
        }
      });
    }

    final renRaw = json['rencana'] as List? ?? const [];
    final rencana = <RencanaPerjalanan>[];
    for (final item in renRaw) {
      if (item is Map) {
        try {
          rencana.add(RencanaPerjalanan.fromJson(Map<String, dynamic>.from(item)));
        } catch (_) {}
      }
    }

    final chkRaw = json['checklist'] as List? ?? const [];
    final checklist = [
      for (final item in chkRaw)
        if (ChecklistItem.tryFromJson(item) case final c?) c,
    ];

    return CloudUserData(
      favoritIds: favoritIds,
      riwayatKunjungan: riwayatKunjungan,
      rencanaInitialized: json['rencanaInitialized'] == true,
      rencana: rencana,
      checklistInitialized: json['checklistInitialized'] == true,
      checklist: checklist,
    );
  }
}

/// Sinkronisasi data perjalanan pengguna (favorit, riwayat kunjungan, rencana+anggaran, checklist)
/// dengan Neon PostgreSQL melalui backend Render.
/// Permintaan `GET /api/user/data` dideduplikasi per user sehingga banyak provider cukup 1 request.
class UserSyncService {
  final ApiClient _api;
  final LocalStorageService _storage;

  String? _cacheUserId;
  CloudUserData? _cacheData;
  Future<CloudUserData?>? _inflight;
  String? _inflightUserId;

  UserSyncService({
    ApiClient? api,
    LocalStorageService? storage,
  })  : _api = api ?? ApiClient(),
        _storage = storage ?? LocalStorageService();

  /// Membersihkan seluruh cache memori (wajib dipanggil saat logout / ganti akun).
  void resetCache() {
    _cacheUserId = null;
    _cacheData = null;
    _inflight = null;
    _inflightUserId = null;
  }

  Future<CloudUserData?> muatDataUser(String userId, {bool paksa = false}) async {
    if (!paksa && _cacheUserId == userId && _cacheData != null) {
      return _cacheData;
    }
    if (!paksa && _inflightUserId == userId && _inflight != null) {
      return _inflight;
    }

    _inflightUserId = userId;
    final future = _tarikDariServer(userId);
    _inflight = future;
    return future;
  }

  Future<CloudUserData?> _tarikDariServer(String userId) async {
    try {
      final token = await _storage.muatAuthToken();
      if (token == null) return null;
      final res = await _api.getJson('/api/user/data', token: token);
      final data = CloudUserData.fromJson(res);
      if (_inflightUserId == userId) {
        _cacheUserId = userId;
        _cacheData = data;
      }
      return data;
    } catch (e) {
      debugPrint('UserSyncService.muatDataUser dilewati (offline/belum siap): $e');
      return null;
    } finally {
      if (_inflightUserId == userId) {
        _inflight = null;
        _inflightUserId = null;
      }
    }
  }

  Future<void> simpanFavorit(String userId, Set<String> favoritIds) async {
    if (_cacheUserId == userId && _cacheData != null) {
      _cacheData = CloudUserData(
        favoritIds: Set<String>.from(favoritIds),
        riwayatKunjungan: _cacheData!.riwayatKunjungan,
        rencanaInitialized: _cacheData!.rencanaInitialized,
        rencana: _cacheData!.rencana,
        checklistInitialized: _cacheData!.checklistInitialized,
        checklist: _cacheData!.checklist,
      );
    }
    await _kirimAman('/api/user/favorit', {'favoritIds': favoritIds.toList()});
  }

  Future<void> simpanRiwayat(String userId, Map<String, DateTime> riwayat) async {
    if (_cacheUserId == userId && _cacheData != null) {
      _cacheData = CloudUserData(
        favoritIds: _cacheData!.favoritIds,
        riwayatKunjungan: Map<String, DateTime>.from(riwayat),
        rencanaInitialized: _cacheData!.rencanaInitialized,
        rencana: _cacheData!.rencana,
        checklistInitialized: _cacheData!.checklistInitialized,
        checklist: _cacheData!.checklist,
      );
    }
    await _kirimAman('/api/user/riwayat', {
      'riwayatKunjungan': riwayat.map((k, v) => MapEntry(k, v.toIso8601String())),
    });
  }

  Future<void> simpanRencana(String userId, List<RencanaPerjalanan> daftar) async {
    if (_cacheUserId == userId && _cacheData != null) {
      _cacheData = CloudUserData(
        favoritIds: _cacheData!.favoritIds,
        riwayatKunjungan: _cacheData!.riwayatKunjungan,
        rencanaInitialized: true,
        rencana: List<RencanaPerjalanan>.from(daftar),
        checklistInitialized: _cacheData!.checklistInitialized,
        checklist: _cacheData!.checklist,
      );
    }
    await _kirimAman('/api/user/rencana', {
      'rencana': daftar.map((r) => r.toJson()).toList(),
    });
  }

  Future<void> simpanChecklist(String userId, List<ChecklistItem> items) async {
    if (_cacheUserId == userId && _cacheData != null) {
      _cacheData = CloudUserData(
        favoritIds: _cacheData!.favoritIds,
        riwayatKunjungan: _cacheData!.riwayatKunjungan,
        rencanaInitialized: _cacheData!.rencanaInitialized,
        rencana: _cacheData!.rencana,
        checklistInitialized: true,
        checklist: List<ChecklistItem>.from(items),
      );
    }
    await _kirimAman('/api/user/checklist', {
      'checklist': items.map((c) => c.toJson()).toList(),
    });
  }

  Future<void> _kirimAman(String path, Map<String, dynamic> body) async {
    try {
      final token = await _storage.muatAuthToken();
      if (token == null) return;
      await _api.putJson(path, body, token: token);
    } catch (e) {
      debugPrint('UserSyncService($path) ditunda (offline/error): $e');
    }
  }
}
