import '../models/review.dart';
import 'api_client.dart';
import 'local_storage_service.dart';
import 'review_repository.dart';

/// Repository ulasan cloud (Neon PostgreSQL) dengan cache lokal untuk bacaan offline.
class RemoteReviewRepository implements ReviewRepository {
  final ApiClient _api;
  final LocalStorageService _storage;

  RemoteReviewRepository({
    ApiClient? api,
    LocalStorageService? storage,
  })  : _api = api ?? ApiClient(),
        _storage = storage ?? LocalStorageService();

  @override
  Future<List<Review>> muatSemua() async {
    try {
      final res = await _api.getJson('/api/reviews');
      final list = res['reviews'];
      if (list is List) {
        final parsed = [
          for (final item in list)
            if (Review.tryFromJson(item) case final r?) r,
        ];
        await _storage.simpanReview(parsed);
        return parsed;
      }
    } catch (_) {
      // Fallback mulus ke cache lokal bila offline atau server belum dikonfigurasi.
    }
    return _storage.muatReview();
  }

  @override
  Future<void> simpan(Review review) async {
    final token = await _storage.muatAuthToken();
    if (token == null) {
      throw const ApiException('Silakan masuk kembali untuk mengirim ulasan.', statusCode: 401);
    }

    final res = await _api.putJson(
      '/api/reviews/${Uri.encodeComponent(review.destinasiId)}',
      {
        'rating': review.rating,
        'komentar': review.komentar,
        'namaPenulis': review.namaPenulis,
      },
      token: token,
    );

    final tersimpan = Review.tryFromJson(res['review']) ?? review;
    final semua = await _storage.muatReview();
    final lain = semua.where((r) => r.id != tersimpan.id).toList();
    await _storage.simpanReview([...lain, tersimpan]);
  }

  @override
  Future<void> hapus(String destinasiId, String userId) async {
    final token = await _storage.muatAuthToken();
    if (token == null) {
      throw const ApiException('Silakan masuk kembali untuk menghapus ulasan.', statusCode: 401);
    }

    await _api.deleteJson(
      '/api/reviews/${Uri.encodeComponent(destinasiId)}',
      token: token,
    );

    final id = '${destinasiId}_$userId';
    final semua = await _storage.muatReview();
    await _storage.simpanReview(semua.where((r) => r.id != id).toList());
  }
}
