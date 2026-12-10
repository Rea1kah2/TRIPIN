import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:tugas_kelompok/models/chat_message.dart';
import 'package:tugas_kelompok/services/chat_service.dart';

class _FakeHttpClient extends http.BaseClient {
  final Future<http.StreamedResponse> Function(http.BaseRequest req) _handler;
  _FakeHttpClient(this._handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) => _handler(request);
}

http.StreamedResponse _sseResponse(List<String> lines, {int status = 200}) {
  final body = lines.map((l) => '$l\n\n').join();
  return http.StreamedResponse(
    Stream<List<int>>.fromIterable([utf8.encode(body)]),
    status,
  );
}

void main() {
  group('ChatService anti cold-start', () {
    setUp(ChatService.resetBangunThrottle);

    test('bangunkanServer mengirim GET /health, dibatasi throttle, dan mengabaikan error', () async {
      var dipanggil = 0;
      http.Client buatClient() => _FakeHttpClient((req) async {
            dipanggil++;
            expect(req.method, 'GET');
            expect(req.url.path, '/health');
            throw http.ClientException('offline');
          });

      await ChatService.bangunkanServer(baseUrl: 'https://contoh.test', clientFactory: buatClient);
      await ChatService.bangunkanServer(baseUrl: 'https://contoh.test', clientFactory: buatClient);
      expect(dipanggil, 1); // panggilan kedua di-throttle

      await ChatService.bangunkanServer(
        baseUrl: 'https://contoh.test',
        clientFactory: buatClient,
        paksa: true,
      );
      expect(dipanggil, 2);
    });

    test('otomatis mengulang 1x saat HTTP 503 (server bangun) lalu berhasil', () async {
      var percobaan = 0;
      final svc = ChatService(
        baseUrl: 'https://contoh.test',
        jedaUlang: Duration.zero,
        clientFactory: () => _FakeHttpClient((_) async {
          percobaan++;
          if (percobaan == 1) {
            return _sseResponse(['{"error":"warming up"}'], status: 503);
          }
          return _sseResponse([
            'data: {"type":"delta","text":"Halo!"}',
            'data: {"type":"done"}',
          ]);
        }),
      );

      final events = await svc
          .kirim(riwayat: [ChatMessage.user('halo')], konteks: const {})
          .toList();

      expect(percobaan, 2);
      expect(events.map((e) => e.runtimeType).toList(), [ChatStatus, ChatDelta, ChatDone]);
      expect((events[0] as ChatStatus).text, statusBangunkanServer);
      expect((events[1] as ChatDelta).text, 'Halo!');
    });

    test('otomatis mengulang 1x saat gagal sambung (ClientException) lalu berhasil', () async {
      var percobaan = 0;
      final svc = ChatService(
        baseUrl: 'https://contoh.test',
        jedaUlang: Duration.zero,
        clientFactory: () => _FakeHttpClient((_) async {
          percobaan++;
          if (percobaan == 1) throw http.ClientException('Connection reset');
          return _sseResponse([
            'data: {"type":"delta","text":"Pulih"}',
            'data: {"type":"done"}',
          ]);
        }),
      );

      final events = await svc
          .kirim(riwayat: [ChatMessage.user('halo')], konteks: const {})
          .toList();

      expect(percobaan, 2);
      expect((events[0] as ChatStatus).text, statusBangunkanServer);
      expect((events[1] as ChatDelta).text, 'Pulih');
    });

    test('tidak mengulang bila gagal terjadi setelah status 200 / teks mulai mengalir', () async {
      var percobaan = 0;
      final svc = ChatService(
        baseUrl: 'https://contoh.test',
        jedaUlang: Duration.zero,
        clientFactory: () => _FakeHttpClient((_) async {
          percobaan++;
          final stream = Stream<List<int>>.multi((ctrl) {
            ctrl.add(utf8.encode('data: {"type":"delta","text":"Sebagian"}\n\n'));
            ctrl.addError(http.ClientException('putus di tengah'));
            ctrl.close();
          });
          return http.StreamedResponse(stream, 200);
        }),
      );

      final events = await svc
          .kirim(riwayat: [ChatMessage.user('halo')], konteks: const {})
          .toList();

      expect(percobaan, 1);
      expect(events.map((e) => e.runtimeType).toList(), [ChatDelta, ChatError]);
    });

    test('mengembalikan error ramah bila semua percobaan gagal', () async {
      var percobaan = 0;
      final svc = ChatService(
        baseUrl: 'https://contoh.test',
        jedaUlang: Duration.zero,
        clientFactory: () => _FakeHttpClient((_) async {
          percobaan++;
          throw TimeoutException('timeout');
        }),
      );

      final events = await svc
          .kirim(riwayat: [ChatMessage.user('halo')], konteks: const {})
          .toList();

      expect(percobaan, 2);
      expect(events.last, isA<ChatError>());
      expect((events.last as ChatError).message, contains('kelamaan mikir'));
    });
  });
}
