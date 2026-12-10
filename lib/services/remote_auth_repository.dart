import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'auth_repository.dart';
import 'local_storage_service.dart';

/// Autentikasi cloud melalui backend Render -> Neon PostgreSQL.
/// Strategi cache-first: sesi lokal langsung dipulihkan (<50ms) saat buka aplikasi,
/// lalu diverifikasi di latar belakang agar tidak pernah menahan splash/AppGate.
class RemoteAuthRepository implements AuthRepository {
  final ApiClient _api;
  final LocalStorageService _storage;
  VoidCallback? onSesiInvalid;

  RemoteAuthRepository({
    ApiClient? api,
    LocalStorageService? storage,
    this.onSesiInvalid,
  })  : _api = api ?? ApiClient(),
        _storage = storage ?? LocalStorageService();

  @override
  Future<User?> pulihkanSesi() async {
    final token = await _storage.muatAuthToken();
    final cached = await _storage.muatCachedUser();
    if (token == null || cached == null) return null;

    // Verifikasi token di latar belakang tanpa memblokir AppGate.
    unawaited(_verifikasiLatarBelakang(token));
    return cached;
  }

  Future<void> _verifikasiLatarBelakang(String token) async {
    try {
      final res = await _api.getJson('/api/auth/me', token: token);
      final raw = res['user'];
      if (raw is Map<String, dynamic>) {
        final user = User(
          id: raw['id'] as String,
          nama: raw['nama'] as String,
          email: raw['email'] as String,
        );
        await _storage.simpanCachedUser(user);
      }
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await keluar();
        onSesiInvalid?.call();
      }
    } catch (_) {
      // Offline atau gangguan jaringan sementara: tetap pertahankan sesi cache lokal.
    }
  }

  @override
  Future<String?> daftar(String nama, String email, String password) async {
    try {
      await _api.postJson('/api/auth/register', {
        'nama': nama.trim(),
        'email': normalisasiEmail(email),
        'password': password,
      });
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  @override
  Future<HasilMasuk> masuk(String email, String password) async {
    try {
      final res = await _api.postJson('/api/auth/login', {
        'email': normalisasiEmail(email),
        'password': password,
      });
      final token = res['token'];
      final rawUser = res['user'];
      if (token is! String || token.isEmpty || rawUser is! Map<String, dynamic>) {
        return const HasilMasuk.gagal('Respons login dari server tidak valid.');
      }
      final user = User(
        id: rawUser['id'] as String,
        nama: rawUser['nama'] as String,
        email: rawUser['email'] as String,
      );
      await _storage.simpanAuthToken(token);
      await _storage.simpanCachedUser(user);
      await _storage.simpanSessionUserId(user.id);
      return HasilMasuk.berhasil(user);
    } on ApiException catch (e) {
      return HasilMasuk.gagal(e.message);
    }
  }

  @override
  Future<void> keluar() async {
    await _storage.simpanAuthToken(null);
    await _storage.simpanCachedUser(null);
    await _storage.simpanSessionUserId(null);
  }
}
