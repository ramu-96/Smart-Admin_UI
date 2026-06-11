import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_provider.dart';
import '../../core/cache/hive_storage.dart';

class GoalsNotifier extends StateNotifier<AsyncValue<List<dynamic>>> {
  final ApiClient _apiClient;

  GoalsNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    loadCached();
    fetchGoals();
  }

  void loadCached() {
    final cached = HiveStorage.get('goals_cache');
    if (cached != null) {
      state = AsyncValue.data(List<dynamic>.from(cached));
    }
  }

  Future<void> fetchGoals() async {
    try {
      final res = await _apiClient.get('/goals');
      if (res.data['success'] == true) {
        final list = res.data['data'] as List<dynamic>;
        await HiveStorage.put('goals_cache', list);
        state = AsyncValue.data(list);
      }
    } catch (e, st) {
      if (state.value == null) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> addGoal(String title, String description, String category, double targetValue, DateTime targetDate, List<Map<String, dynamic>> milestones) async {
    try {
      final res = await _apiClient.post('/goals', data: {
        'title': title,
        'description': description,
        'category': category,
        'targetValue': targetValue,
        'targetDate': targetDate.toIso8601String(),
        'milestones': milestones,
      });
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = [...current, res.data['data']];
        await HiveStorage.put('goals_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      // offline support
    }
  }

  Future<void> updateGoalValue(String id, double currentValue) async {
    try {
      final res = await _apiClient.put('/goals/$id', data: {
        'currentValue': currentValue,
      });
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = current.map((g) => g['_id'] == id ? res.data['data'] : g).toList();
        await HiveStorage.put('goals_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      // offline support
    }
  }

  Future<void> toggleMilestone(String goalId, String milestoneId, bool isCompleted) async {
    try {
      // Fetch current goal milestones, update target milestone
      final currentGoals = state.value ?? [];
      final goal = currentGoals.firstWhere((g) => g['_id'] == goalId);
      final milestones = List<dynamic>.from(goal['milestones']);
      final updatedMilestones = milestones.map((m) {
        if (m['_id'] == milestoneId) {
          return {...m, 'isCompleted': isCompleted};
        }
        return m;
      }).toList();

      final res = await _apiClient.put('/goals/$goalId', data: {
        'milestones': updatedMilestones,
      });
      if (res.data['success'] == true) {
        final updated = currentGoals.map((g) => g['_id'] == goalId ? res.data['data'] : g).toList();
        await HiveStorage.put('goals_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      // offline UX simulation
    }
  }

  Future<void> deleteGoal(String id) async {
    try {
      final res = await _apiClient.delete('/goals/$id');
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = current.where((g) => g['_id'] != id).toList();
        await HiveStorage.put('goals_cache', updated);
        state = AsyncValue.data(updated);
      }
    } catch (e) {
      // offline support
    }
  }
}

final goalsProvider = StateNotifierProvider<GoalsNotifier, AsyncValue<List<dynamic>>>((ref) {
  final client = ref.watch(apiClientProvider);
  return GoalsNotifier(client);
});
