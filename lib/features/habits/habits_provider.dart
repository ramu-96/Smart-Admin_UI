import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_provider.dart';
import '../../core/cache/hive_storage.dart';

class HabitsNotifier extends StateNotifier<AsyncValue<List<dynamic>>> {
  final ApiClient _apiClient;

  HabitsNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    loadCached();
    fetchHabits();
  }

  void loadCached() {
    final cached = HiveStorage.get('habits_cache');
    if (cached != null) {
      state = AsyncValue.data(List<dynamic>.from(cached));
    }
  }

  Future<void> fetchHabits() async {
    try {
      final res = await _apiClient.get('/habits');
      if (res.data['success'] == true) {
        final list = res.data['data'] as List<dynamic>;
        await HiveStorage.put('habits_cache', list);
        state = AsyncValue.data(list);
      }
    } catch (e, st) {
      if (state.value == null) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> addHabit(String name, String description, String category, String frequency) async {
    try {
      final res = await _apiClient.post('/habits', data: {
        'name': name,
        'description': description,
        'category': category,
        'frequency': frequency,
      });
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = [...current, res.data['data']];
        await HiveStorage.put('habits_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      // Handle err
    }
  }

  Future<void> toggleHabit(String id) async {
    try {
      final res = await _apiClient.post('/habits/$id/toggle');
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = current.map((h) => h['_id'] == id ? res.data['data'] : h).toList();
        await HiveStorage.put('habits_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      // Local fallback toggle simulation for offline UX
      final current = state.value ?? [];
      final updated = current.map((h) {
        if (h['_id'] == id) {
          final hist = List<dynamic>.from(h['history'] ?? []);
          var streak = h['streakCount'] ?? 0;
          // Simple toggle logic
          hist.add(DateTime.now().toIso8601String());
          streak += 1;
          return {
            ...h,
            'history': hist,
            'streakCount': streak,
            'lastCompletedDate': DateTime.now().toIso8601String(),
          };
        }
        return h;
      }).toList();
      state = AsyncValue.data(updated);
    }
  }

  Future<void> deleteHabit(String id) async {
    try {
      final res = await _apiClient.delete('/habits/$id');
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = current.where((h) => h['_id'] != id).toList();
        await HiveStorage.put('habits_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      final current = state.value ?? [];
      final updated = current.where((h) => h['_id'] != id).toList();
      state = AsyncValue.data(updated);
    }
  }
}

final habitsProvider = StateNotifierProvider<HabitsNotifier, AsyncValue<List<dynamic>>>((ref) {
  final client = ref.watch(apiClientProvider);
  return HabitsNotifier(client);
});
