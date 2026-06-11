import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_provider.dart';
import '../../core/cache/hive_storage.dart';
import '../../core/notifications/local_notifications.dart';

class RemindersNotifier extends StateNotifier<AsyncValue<List<dynamic>>> {
  final ApiClient _apiClient;

  RemindersNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    loadCached();
    fetchReminders();
  }

  void loadCached() {
    final cached = HiveStorage.get('reminders_cache');
    if (cached != null) {
      state = AsyncValue.data(List<dynamic>.from(cached));
    }
  }

  Future<void> fetchReminders() async {
    try {
      final res = await _apiClient.get('/reminders');
      if (res.data['success'] == true) {
        final list = res.data['data'] as List<dynamic>;
        await HiveStorage.put('reminders_cache', list);
        state = AsyncValue.data(list);
      }
    } catch (e, st) {
      if (state.value == null) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> addReminder(String title, String body, DateTime scheduledTime, String type) async {
    try {
      final res = await _apiClient.post('/reminders', data: {
        'title': title,
        'body': body,
        'scheduledTime': scheduledTime.toIso8601String(),
        'type': type,
      });
      if (res.data['success'] == true) {
        final data = res.data['data'];
        final current = state.value ?? [];
        final updated = [...current, data];
        await HiveStorage.put('reminders_cache', updated);
        state = AsyncValue.data(updated);

        // Schedule local notification trigger (using hash of _id as notification ID)
        final notifId = data['_id'].hashCode;
        await LocalNotifications.showNotification(
          id: notifId,
          title: title,
          body: body,
        );
      }
    } catch (e) {
      // offline support
    }
  }

  Future<void> toggleReminder(String id, bool isEnabled) async {
    try {
      final res = await _apiClient.put('/reminders/$id', data: {
        'isEnabled': isEnabled,
      });
      if (res.data['success'] == true) {
        final data = res.data['data'];
        final current = state.value ?? [];
        final updated = current.map((r) => r['_id'] == id ? data : r).toList();
        await HiveStorage.put('reminders_cache', updated);
        state = AsyncValue.data(updated);

        final notifId = data['_id'].hashCode;
        if (isEnabled) {
          await LocalNotifications.showNotification(
            id: notifId,
            title: data['title'],
            body: data['body'] ?? '',
          );
        } else {
          await LocalNotifications.cancelNotification(notifId);
        }
      }
    } catch (e) {
      // offline support
    }
  }

  Future<void> deleteReminder(String id) async {
    try {
      final res = await _apiClient.delete('/reminders/$id');
      if (res.data['success'] == true) {
        final current = state.value ?? [];
        final updated = current.where((r) => r['_id'] != id).toList();
        await HiveStorage.put('reminders_cache', updated);
        state = AsyncValue.data(updated);

        await LocalNotifications.cancelNotification(id.hashCode);
      }
    } catch (e) {
      // offline support
    }
  }
}

final remindersProvider = StateNotifierProvider<RemindersNotifier, AsyncValue<List<dynamic>>>((ref) {
  final client = ref.watch(apiClientProvider);
  return RemindersNotifier(client);
});
