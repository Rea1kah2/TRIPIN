import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tugas_kelompok/models/review.dart';
import 'package:tugas_kelompok/providers/auth_provider.dart';
import 'package:tugas_kelompok/providers/destinasi_provider.dart';
import 'package:tugas_kelompok/providers/rencana_provider.dart';
import 'package:tugas_kelompok/services/api_client.dart';
import 'package:tugas_kelompok/services/local_storage_service.dart';
import 'package:tugas_kelompok/services/remote_auth_repository.dart';
import 'package:tugas_kelompok/services/remote_review_repository.dart';
import 'package:tugas_kelompok/services/user_sync_service.dart';

class _MockClient extends http.BaseClient {
  final Future<http.Response> Function(http.Request req) _handler;
  _MockClient(this._handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final req = request as http.Request;
    final res = await _handler(req);
    return http.StreamedResponse(
      Stream<List<int>>.fromIterable([res.bodyBytes]),
      res.statusCode,
      headers: res.headers,
    );
  }
}

http.Response _json(Map<String, dynamic> body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('RemoteAuthRepository', () {
    test('daftar, masuk, pulihkanSesi cache-first, dan auto-logout saat token 401', () async {
      var meStatus = 200;
      final api = ApiClient(
        baseUrl: 'https://tripin.test',
        clientFactory: () => _MockClient((req) async {
          if (req.url.path == '/api/auth/register') {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            if (body['email'] == 'dup@test.id') {
              return _json({'error': 'Email sudah terdaftar'}, 409);
            }
            return _json({
              'user': {'id': 'u-neon-1', 'nama': body['nama'], 'email': body['email']},
            }, 201);
          }
          if (req.url.path == '/api/auth/login') {
            return _json({
              'token': 'tok-abc',
              'user': {'id': 'u-neon-1', 'nama': 'Ariel', 'email': 'ariel@test.id'},
            });
          }
          if (req.url.path == '/api/auth/me') {
            if (meStatus == 401) return _json({'error': 'Sesi berakhir'}, 401);
            return _json({
              'user': {'id': 'u-neon-1', 'nama': 'Ariel Updated', 'email': 'ariel@test.id'},
            });
          }
          return _json({'error': 'not found'}, 404);
        }),
      );

      final storage = LocalStorageService();
      var sesiInvalidDipanggil = false;
      final repo = RemoteAuthRepository(
        api: api,
        storage: storage,
        onSesiInvalid: () => sesiInvalidDipanggil = true,
      );
      final auth = AuthProvider(repository: repo);

      // Register baru & duplikat
      expect(await auth.register('Ariel', 'ariel@test.id', 'sandi123'), isNull);
      expect(await auth.register('Lain', 'dup@test.id', 'sandi123'), 'Email sudah terdaftar');

      // Login -> simpan token & user
      expect(await auth.login('ariel@test.id', 'sandi123'), isNull);
      expect(auth.currentUser?.id, 'u-neon-1');
      expect(await storage.muatAuthToken(), 'tok-abc');

      // Pulihkan sesi saat token valid: langsung kembali dari cache
      final dipulihkan = await repo.pulihkanSesi();
      expect(dipulihkan?.id, 'u-neon-1');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(sesiInvalidDipanggil, isFalse);

      // Pulihkan sesi saat server balas 401 -> hapus token & panggil onSesiInvalid
      meStatus = 401;
      await repo.pulihkanSesi();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(sesiInvalidDipanggil, isTrue);
      expect(await storage.muatAuthToken(), isNull);
    });

    test('pulihkanSesi tetap memakai cache lokal saat HP offline', () async {
      final storage = LocalStorageService();
      await storage.simpanAuthToken('tok-offline');
      final apiOffline = ApiClient(
        baseUrl: 'https://tripin.test',
        clientFactory: () => _MockClient((_) async => throw http.ClientException('offline')),
      );
      var invalid = false;
      final repo = RemoteAuthRepository(
        api: apiOffline,
        storage: storage,
        onSesiInvalid: () => invalid = true,
      );
      // Simpan cache user manual
      await storage.simpanCachedUser(
        (await RemoteAuthRepository(
          api: ApiClient(
            baseUrl: 'https://tripin.test',
            clientFactory: () => _MockClient((_) async => _json({
                  'token': 'tok-offline',
                  'user': {'id': 'u1', 'nama': 'Indah', 'email': 'indah@test.id'},
                })),
          ),
          storage: storage,
        ).masuk('indah@test.id', '123456'))
            .user,
      );

      final user = await repo.pulihkanSesi();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(user?.nama, 'Indah');
      expect(invalid, isFalse);
      expect(await storage.muatAuthToken(), 'tok-offline');
    });
  });

  group('RemoteReviewRepository & UserSyncService', () {
    test('RemoteReviewRepository memuat dari Neon lalu fallback ke cache saat offline', () async {
      final storage = LocalStorageService();
      await storage.simpanAuthToken('tok-1');

      final apiOnline = ApiClient(
        baseUrl: 'https://tripin.test',
        clientFactory: () => _MockClient((req) async {
          if (req.method == 'GET' && req.url.path == '/api/reviews') {
            return _json({
              'reviews': [
                {
                  'destinasiId': 'd01',
                  'userId': 'u1',
                  'namaPenulis': 'Ariel',
                  'rating': 5,
                  'komentar': 'Mantap!',
                  'dibuat': '2026-12-10T08:00:00.000Z',
                  'diubah': '2026-12-10T08:00:00.000Z',
                },
              ],
            });
          }
          if (req.method == 'PUT' && req.url.path == '/api/reviews/d46') {
            expect(req.headers['authorization'], 'Bearer tok-1');
            return _json({
              'review': {
                'destinasiId': 'd46',
                'userId': 'u1',
                'namaPenulis': 'Ariel',
                'rating': 4,
                'komentar': 'Bagus',
                'dibuat': '2026-12-10T09:00:00.000Z',
                'diubah': '2026-12-10T09:00:00.000Z',
              },
            });
          }
          return _json({});
        }),
      );

      final repoOnline = RemoteReviewRepository(api: apiOnline, storage: storage);
      final semua = await repoOnline.muatSemua();
      expect(semua, hasLength(1));
      expect(semua.first.destinasiId, 'd01');

      await repoOnline.simpan(Review(
        destinasiId: 'd46',
        userId: 'u1',
        namaPenulis: 'Ariel',
        rating: 4,
        komentar: 'Bagus',
        dibuat: DateTime.utc(2026, 12, 10, 9),
        diubah: DateTime.utc(2026, 12, 10, 9),
      ));

      // Saat offline: tetap dapat membaca 2 ulasan dari cache lokal
      final repoOffline = RemoteReviewRepository(
        api: ApiClient(
          baseUrl: 'https://tripin.test',
          clientFactory: () => _MockClient((_) async => throw http.ClientException('offline')),
        ),
        storage: storage,
      );
      final cached = await repoOffline.muatSemua();
      expect(cached.map((r) => r.destinasiId).toSet(), {'d01', 'd46'});
    });

    test('Server Wins: login di HP kedua memuat rencana & favorit dari Neon tanpa menimpa data cloud', () async {
      final storage = LocalStorageService();
      await storage.simpanAuthToken('tok-hp2');

      var getDataCalls = 0;
      var putRencanaCalls = 0;
      final api = ApiClient(
        baseUrl: 'https://tripin.test',
        clientFactory: () => _MockClient((req) async {
          if (req.method == 'GET' && req.url.path == '/api/user/data') {
            getDataCalls++;
            return _json({
              'favoritIds': ['d01', 'd46'],
              'riwayatKunjungan': {'d01': '2026-12-09T10:00:00.000Z'},
              'rencanaInitialized': true,
              'rencana': [
                {
                  'id': 'trip-cloud',
                  'judul': 'Liburan Samosir Cloud',
                  'tanggalMulai': '2026-12-20T00:00:00.000Z',
                  'tanggalSelesai': '2026-12-22T00:00:00.000Z',
                  'daftarDestinasiId': ['d01'],
                  'catatan': 'Dari Android',
                  'anggaran': 2000000,
                  'daftarPengeluaran': [],
                },
              ],
              'checklistInitialized': true,
              'checklist': [
                {'id': 'c99', 'nama': 'Kamera', 'selesai': true},
              ],
            });
          }
          if (req.method == 'PUT' && req.url.path == '/api/user/rencana') {
            putRencanaCalls++;
            return _json({'ok': true});
          }
          return _json({'ok': true});
        }),
      );

      final sync = UserSyncService(api: api, storage: storage);
      final destinasi = DestinasiProvider(storage: storage, sync: sync);
      final rencana = RencanaProvider(storage: storage, sync: sync);

      // Kedua provider gantiUser ke akun yang sama secara paralel -> hanya 1 GET /api/user/data!
      await Future.wait([
        destinasi.gantiUser('u-hp2'),
        rencana.gantiUser('u-hp2'),
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(getDataCalls, 1); // deduplikasi request bekerja
      expect(putRencanaCalls, 0); // tidak menimpa data Neon dengan dummy lokal!
      expect(destinasi.daftarFavorit.map((d) => d.id).toSet(), {'d01', 'd46'});
      expect(destinasi.sudahDikunjungi('d01'), isTrue);
      expect(rencana.daftarRencana, hasLength(1));
      expect(rencana.daftarRencana.first.judul, 'Liburan Samosir Cloud');
      expect(rencana.daftarRencana.first.anggaran, 2000000);
    });
  });
}
