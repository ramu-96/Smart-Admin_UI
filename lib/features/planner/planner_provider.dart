import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_provider.dart';
import '../../core/cache/hive_storage.dart';

class PlannerNotifier extends StateNotifier<AsyncValue<List<dynamic>>> {
  final ApiClient _apiClient;

  PlannerNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    loadCached();
    fetchTasks();
  }

  void loadCached() {
    final cached = HiveStorage.get('tasks_cache');
    if (cached != null) {
      state = AsyncValue.data(List<dynamic>.from(cached));
    }
  }

  Future<void> fetchTasks() async {
    try {
      final res = await _apiClient.get('/tasks');
      if (res.data['success'] == true) {
        final list = res.data['data'] as List<dynamic>;
        await HiveStorage.put('tasks_cache', list);
        state = AsyncValue.data(list);
      }
    } catch (e, st) {
      if (state.value == null) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> addTask(String title, String description, DateTime dueDate, String priority) async {
    try {
      final res = await _apiClient.post('/tasks', data: {
        'title': title,
        'description': description,
        'dueDate': dueDate.toIso8601String(),
        'priority': priority,
      });
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = [...current, res.data['data']];
        await HiveStorage.put('tasks_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      // offline support
    }
  }

  Future<void> toggleTaskCompletion(String id, bool isCompleted) async {
    try {
      final res = await _apiClient.put('/tasks/$id', data: {
        'isCompleted': isCompleted,
      });
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = current.map((t) => t['_id'] == id ? res.data['data'] : t).toList();
        await HiveStorage.put('tasks_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      // offline fallback
      final current = state.value ?? [];
      final updated = current.map((t) => t['_id'] == id ? {...t, 'isCompleted': isCompleted} : t).toList();
      state = AsyncValue.data(updated);
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      final res = await _apiClient.delete('/tasks/$id');
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = current.where((t) => t['_id'] != id).toList();
        await HiveStorage.put('tasks_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      // offline support
    }
  }
}

final plannerProvider = StateNotifierProvider<PlannerNotifier, AsyncValue<List<dynamic>>>((ref) {
  final client = ref.watch(apiClientProvider);
  return PlannerNotifier(client);
});
