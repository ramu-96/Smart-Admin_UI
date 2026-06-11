import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_provider.dart';
import '../../core/cache/hive_storage.dart';

class DashboardData {
  final String welcomeMessage;
  final int habitCompletionRate;
  final double monthlyExpenseTotal;
  final List<dynamic> tasksToday;
  final List<dynamic> goalsOverview;

  DashboardData({
    required this.welcomeMessage,
    required this.habitCompletionRate,
    required this.monthlyExpenseTotal,
    required this.tasksToday,
    required this.goalsOverview,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      welcomeMessage: json['welcomeMessage'] ?? 'Welcome back!',
      habitCompletionRate: json['habitCompletionRate'] ?? 0,
      monthlyExpenseTotal: (json['monthlyExpenseTotal'] as num?)?.toDouble() ?? 0.0,
      tasksToday: json['tasksToday'] ?? [],
      goalsOverview: json['goalsOverview'] ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
        'welcomeMessage': welcomeMessage,
        'habitCompletionRate': habitCompletionRate,
        'monthlyExpenseTotal': monthlyExpenseTotal,
        'tasksToday': tasksToday,
        'goalsOverview': goalsOverview,
      };
}

class DashboardNotifier extends StateNotifier<AsyncValue<DashboardData>> {
  final ApiClient _apiClient;

  DashboardNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    loadCached();
    fetchDashboard();
  }

  void loadCached() {
    final cached = HiveStorage.get('dashboard_cache');
    if (cached != null) {
      state = AsyncValue.data(DashboardData.fromJson(Map<String, dynamic>.from(cached)));
    }
  }

  Future<void> fetchDashboard() async {
    try {
      final res = await _apiClient.get('/dashboard');
      if (res.data['success'] == true) {
        final data = DashboardData.fromJson(res.data['data']);
        await HiveStorage.put('dashboard_cache', data.toJson());
        state = AsyncValue.data(data);
      } else {
        state = AsyncValue.error(res.data['message'] ?? 'Failed to load dashboard', StackTrace.current);
      }
    } catch (e, st) {
      if (state.value == null) {
        state = AsyncValue.error(e, st);
      }
    }
  }
}

final dashboardProvider = StateNotifierProvider<DashboardNotifier, AsyncValue<DashboardData>>((ref) {
  final client = ref.watch(apiClientProvider);
  return DashboardNotifier(client);
});
