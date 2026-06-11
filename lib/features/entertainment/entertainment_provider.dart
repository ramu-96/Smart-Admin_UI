import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_provider.dart';
import '../../core/cache/hive_storage.dart';

class EntertainmentNotifier extends StateNotifier<AsyncValue<List<dynamic>>> {
  final ApiClient _apiClient;

  EntertainmentNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    loadCached();
    fetchLogs();
  }

  void loadCached() {
    final cached = HiveStorage.get('entertainment_cache');
    if (cached != null) {
      state = AsyncValue.data(List<dynamic>.from(cached));
    }
  }

  Future<void> fetchLogs() async {
    try {
      final res = await _apiClient.get('/entertainment');
      if (res.data['success'] == true) {
        final list = res.data['data'] as List<dynamic>;
        await HiveStorage.put('entertainment_cache', list);
        state = AsyncValue.data(list);
      }
    } catch (e, st) {
      if (state.value == null) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> addLog(String activityName, int durationMinutes, String category) async {
    try {
      final res = await _apiClient.post('/entertainment', data: {
        'activityName': activityName,
        'durationMinutes': durationMinutes,
        'category': category,
        'date': DateTime.now().toIso8601String(),
      });
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = [...current, res.data['data']];
        await HiveStorage.put('entertainment_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      // offline support
    }
  }

  Future<void> deleteLog(String id) async {
    try {
      final res = await _apiClient.delete('/entertainment/$id');
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = current.where((l) => l['_id'] != id).toList();
        await HiveStorage.put('entertainment_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      // offline support
    }
  }
}

final entertainmentProvider = StateNotifierProvider<EntertainmentNotifier, AsyncValue<List<dynamic>>>((ref) {
  final client = ref.watch(apiClientProvider);
  return EntertainmentNotifier(client);
});
