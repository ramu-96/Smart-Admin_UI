import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_provider.dart';
import '../../core/cache/hive_storage.dart';

class FinanceState {
  final List<dynamic> expenses;
  final List<dynamic> budgets;

  FinanceState({
    required this.expenses,
    required this.budgets,
  });
}

class FinanceNotifier extends StateNotifier<AsyncValue<FinanceState>> {
  final ApiClient _apiClient;

  FinanceNotifier(this._apiClient) : super(const AsyncValue.loading()) {
    loadCached();
    fetchFinanceData();
  }

  void loadCached() {
    final cachedExpenses = HiveStorage.get('expenses_cache') ?? [];
    final cachedBudgets = HiveStorage.get('budgets_cache') ?? [];
    state = AsyncValue.data(FinanceState(
      expenses: List<dynamic>.from(cachedExpenses),
      budgets: List<dynamic>.from(cachedBudgets),
    ));
  }

  Future<void> fetchFinanceData() async {
    try {
      final expRes = await _apiClient.get('/expenses');
      final budRes = await _apiClient.get('/budgets');
      
      if (expRes.data['success'] == true && budRes.data['success'] == true) {
        final expenses = expRes.data['data'] as List<dynamic>;
        final budgets = budRes.data['data'] as List<dynamic>;
        
        await HiveStorage.put('expenses_cache', expenses);
        await HiveStorage.put('budgets_cache', budgets);

        state = AsyncValue.data(FinanceState(expenses: expenses, budgets: budgets));
      }
    } catch (e, st) {
      if (state.value == null) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> addExpense(double amount, String type, String category, String description, DateTime date) async {
    try {
      final res = await _apiClient.post('/expenses', data: {
        'amount': amount,
        'type': type,
        'category': category,
        'description': description,
        'date': date.toIso8601String(),
      });
      if (res.data['success'] == true) {
        fetchFinanceData(); // Fetch refreshed list & automatic budget adjustment
      }
    } catch (e) {
      // offline support
    }
  }

  Future<void> deleteExpense(String id) async {
    try {
      final res = await _apiClient.delete('/expenses/$id');
      if (res.data['success'] == true) {
        fetchFinanceData();
      }
    } catch (e) {
      // offline support
    }
  }

  Future<void> createOrUpdateBudget(String month, double limitAmount, String category) async {
    try {
      final res = await _apiClient.post('/budgets', data: {
        'month': month,
        'limitAmount': limitAmount,
        'category': category,
      });
      if (res.data['success'] == true) {
        fetchFinanceData();
      }
    } catch (e) {
      // offline support
    }
  }
}

final financeProvider = StateNotifierProvider<FinanceNotifier, AsyncValue<FinanceState>>((ref) {
  final client = ref.watch(apiClientProvider);
  return FinanceNotifier(client);
});
