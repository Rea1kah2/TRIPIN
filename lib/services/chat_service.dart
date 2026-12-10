import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/chat_message.dart';

sealed class ChatEvent {
  const ChatEvent();
}

class ChatDelta extends ChatEvent {
  final String text;
  const ChatDelta(this.text);
}

/// Status singkat langkah yang sedang dikerjakan Tripy (mis. "Tripy lagi nyari tempat…").
class ChatStatus extends ChatEvent {
  final String text;
  const ChatStatus(this.text);
}

class ChatDestinasi extends ChatEvent {
  final List<String> ids;
  const ChatDestinasi(this.ids);
}

class ChatRencana extends ChatEvent {
  final DraftRencana draft;
  const ChatRencana(this.draft);
}

class ChatDone extends ChatEvent {
  const ChatDone();
}

class ChatError extends ChatEvent {
  final String message;
  const ChatError(this.message);
}

/// Kontrak ke backend; dipisah supaya provider bisa diuji dengan versi palsu.
abstract class ChatApi {
  Stream<ChatEvent> kirim({
    required List<ChatMessage> riwayat,
    required Map<String, dynamic> konteks,
  });
}

const pesanTidakTerhubung =
    'Tripy nggak bisa dihubungi. Cek koneksi internetmu terus coba lagi ya.';
const statusBangunkanServer = 'Server lagi bangun, bentar ya…';

class ChatService implements ChatApi {
  final String? _baseUrl;
  final String? _appKey;
  final http.Client Function() _clientFactory;
  final Duration timeoutSambung;
  final Duration timeoutDiam;
  final int maksUlangSambung;
  final Duration jedaUlang;

  static DateTime? _terakhirBangun;
  static const _jedaThrottleBangun = Duration(minutes: 2);

  /// [baseUrl]/[appKey]/[clientFactory] hanya perlu diisi di test; default dari [AppConfig].
  ChatService({
    String? baseUrl,
    String? appKey,
    http.Client Function()? clientFactory,
    this.timeoutSambung = const Duration(seconds: 50),
    this.timeoutDiam = const Duration(seconds: 60),
    this.maksUlangSambung = 1,
    this.jedaUlang = const Duration(milliseconds: 800),
  })  : _baseUrl = baseUrl,
        _appKey = appKey,
        _clientFactory = clientFactory ?? http.Client.new;

  /// Mengirim ping ringan ke `/health` untuk membangunkan backend Render free tier lebih awal.
  /// Error diabaikan dan dibatasi paling sering 1 kali per 2 menit.
  static Future<void> bangunkanServer({
    String? baseUrl,
    http.Client Function()? clientFactory,
    bool paksa = false,
  }) async {
    final sekarang = DateTime.now();
    if (!paksa &&
        _terakhirBangun != null &&
        sekarang.difference(_terakhirBangun!) < _jedaThrottleBangun) {
      return;
    }
    _terakhirBangun = sekarang;

    final client = (clientFactory ?? http.Client.new)();
    final alamat = '${baseUrl ?? AppConfig.apiBaseUrl}/health';
    try {
      await client.get(Uri.parse(alamat)).timeout(const Duration(seconds: 45));
    } catch (_) {
      // Fire-and-forget: kegagalan wake-up tidak boleh mengganggu UX utama.
    } finally {
      client.close();
    }
  }

  @visibleForTesting
  static void resetBangunThrottle() {
    _terakhirBangun = null;
  }

  static bool _statusSementaraServer(int status) =>
      status == 502 || status == 503 || status == 504;

  @override
  Stream<ChatEvent> kirim({
    required List<ChatMessage> riwayat,
    required Map<String, dynamic> konteks,
  }) async* {
    final alamat = '${_baseUrl ?? AppConfig.apiBaseUrl}/api/chat';
    final payload = jsonEncode({
      'pesan': [
        for (final m in riwayat)
          if (m.text.trim().isNotEmpty) {'role': m.role.name, 'text': m.text},
      ],
      'konteks': konteks,
    });
    final kunci = _appKey ?? AppConfig.appKey;

    for (var percobaan = 0; percobaan <= maksUlangSambung; percobaan++) {
      // Satu client per percobaan: membatalkan subscription menutup koneksi.
      final client = _clientFactory();
      var sudahTerhubung = false;
      var ulangi = false;

      try {
        final req = http.Request('POST', Uri.parse(alamat))
          ..headers['content-type'] = 'application/json'
          ..headers['accept'] = 'text/event-stream'
          ..body = payload;
        if (kunci.isNotEmpty) req.headers['x-app-key'] = kunci;

        final res = await client.send(req).timeout(timeoutSambung);

        if (res.statusCode != 200) {
          final body = await res.stream.bytesToString();
          if (_statusSementaraServer(res.statusCode) && percobaan < maksUlangSambung) {
            ulangi = true;
          } else {
            yield ChatError(pesanDariBodyError(res.statusCode, body));
            return;
          }
        } else {
          sudahTerhubung = true;
          final baris = res.stream
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .timeout(timeoutDiam);

          await for (final line in baris) {
            final event = parseSseLine(line);
            if (event != null) yield event;
          }
          return;
        }
      } on TimeoutException {
        if (!sudahTerhubung && percobaan < maksUlangSambung) {
          ulangi = true;
        } else {
          yield const ChatError('Tripy kelamaan mikir. Coba lagi ya.');
          return;
        }
      } on http.ClientException catch (e) {
        debugPrint(
            'ChatService: gagal menghubungi $alamat ($e). Backend jalan? adb reverse terpasang?');
        if (!sudahTerhubung && percobaan < maksUlangSambung) {
          ulangi = true;
        } else {
          yield const ChatError(pesanTidakTerhubung);
          return;
        }
      } catch (e) {
        debugPrint('ChatService: gagal menghubungi $alamat ($e)');
        if (!sudahTerhubung && percobaan < maksUlangSambung) {
          ulangi = true;
        } else {
          yield const ChatError(pesanTidakTerhubung);
          return;
        }
      } finally {
        client.close();
      }

      if (ulangi) {
        yield const ChatStatus(statusBangunkanServer);
        await Future<void>.delayed(jedaUlang);
      }
    }
  }
}

/// Mengurai satu baris SSE (`data: {...}`). Komentar/ping dan baris kosong diabaikan.
@visibleForTesting
ChatEvent? parseSseLine(String line) {
  if (!line.startsWith('data:')) return null;
  final Object? json;
  try {
    json = jsonDecode(line.substring(5).trim());
  } catch (_) {
    return null;
  }
  if (json is! Map<String, dynamic>) return null;

  switch (json['type']) {
    case 'delta':
      final text = json['text'];
      return text is String && text.isNotEmpty ? ChatDelta(text) : null;
    case 'status':
      final text = json['text'];
      return text is String && text.trim().isNotEmpty ? ChatStatus(text.trim()) : null;
    case 'destinasi':
      final ids = json['ids'];
      return ids is List ? ChatDestinasi(ids.whereType<String>().toList()) : null;
    case 'rencana':
      final draft = json['draft'];
      return draft is Map<String, dynamic> ? ChatRencana(_parseDraft(draft)) : null;
    case 'done':
      return const ChatDone();
    case 'error':
      final msg = json['message'];
      return ChatError(msg is String && msg.isNotEmpty ? msg : 'Tripy lagi bermasalah.');
  }
  return null;
}

DraftRencana _parseDraft(Map<String, dynamic> d) {
  final mulai = d['tanggalMulai'];
  return DraftRencana(
    judul: (d['judul'] as String?)?.trim().isNotEmpty == true
        ? (d['judul'] as String).trim()
        : 'Rencana Perjalanan',
    tanggalMulai: mulai is String ? DateTime.tryParse(mulai) : null,
    jumlahHari: ((d['jumlahHari'] as num?)?.toInt() ?? 1).clamp(1, 14),
    destinasiIds: List<String>.from(d['destinasiIds'] as List? ?? const []),
    catatan: d['catatan'] as String? ?? '',
  );
}

@visibleForTesting
String pesanDariBodyError(int status, String body) {
  try {
    final json = jsonDecode(body);
    if (json is Map && json['error'] is String) return json['error'] as String;
  } catch (_) {}
  if (status == 429) return 'Terlalu banyak permintaan. Coba lagi sebentar ya.';
  if (status == 401) return 'Aplikasi tidak diizinkan mengakses Tripy.';
  return 'Tripy lagi bermasalah (kode $status). Coba lagi nanti.';
}
