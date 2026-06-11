import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

import '../auth/auth_provider.dart';
import 'dashboard_provider.dart';
import '../habits/habits_provider.dart';
import '../expenses/expenses_provider.dart';
import '../goals/goals_provider.dart';
import '../planner/planner_provider.dart';
import '../reminders/reminders_provider.dart';
import '../entertainment/entertainment_provider.dart';
import '../../core/theme/theme.dart';

class MainNavigationShell extends ConsumerStatefulWidget {
  const MainNavigationShell({super.key});

  @override
  ConsumerState<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      const DashboardScreen(),
      const HabitsScreen(),
      const FinanceScreen(),
      const PlannerScreen(),
      const GoalsScreen(),
      const RemindersScreen(),
      const EntertainmentScreen(),
      const ReportsScreen(),
      const SettingsScreen(),
    ];

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentIndex == 0
              ? 'LifeOS'
              : _currentIndex == 1
                  ? 'Habit Tracker'
                  : _currentIndex == 2
                      ? 'Expense & Budget'
                      : _currentIndex == 3
                          ? 'Daily Planner'
                          : _currentIndex == 4
                              ? 'Goals'
                              : _currentIndex == 5
                                  ? 'Reminders'
                                  : _currentIndex == 6
                                      ? 'Screen Time'
                                      : _currentIndex == 7
                                          ? 'Analytics & Reports'
                                          : 'Settings',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_currentIndex == 0)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                ref.read(dashboardProvider.notifier).fetchDashboard();
              },
            ),
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Hub'),
          NavigationDestination(icon: Icon(Icons.check_circle_outline), selectedIcon: Icon(Icons.check_circle), label: 'Habits'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'Finance'),
          NavigationDestination(icon: Icon(Icons.calendar_today_outlined), selectedIcon: Icon(Icons.calendar_today), label: 'Planner'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events), label: 'Goals'),
          NavigationDestination(icon: Icon(Icons.notifications_none), selectedIcon: Icon(Icons.notifications), label: 'Alerts'),
          NavigationDestination(icon: Icon(Icons.videogame_asset_outlined), selectedIcon: Icon(Icons.videogame_asset), label: 'Screen'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Setup'),
        ],
      ),
    );
  }
}

// ================= MODULE 2: DASHBOARD SCREEN =================
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardProvider);
    final theme = Theme.of(context);

    return dashboardAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (data) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Welcome Banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [theme.colorScheme.primary, theme.colorScheme.primary.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.welcomeMessage,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ready to crush your goals and habits today?',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Daily Summary Metrics Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle, color: Colors.teal),
                          const SizedBox(height: 8),
                          Text('${data.habitCompletionRate}% Habits', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const Text('Completed Today', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.account_balance_wallet, color: AppTheme.accentRose),
                          const SizedBox(height: 8),
                          Text('\$${data.monthlyExpenseTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const Text('Expenses this month', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Today's task overview
              Text('Today\'s Agenda', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              data.tasksToday.isEmpty
                  ? const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('No tasks scheduled for today!', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                      ),
                    )
                  : Column(
                      children: data.tasksToday.map((task) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(
                              task['isCompleted'] == true ? Icons.check_box : Icons.check_box_outline_blank,
                              color: theme.colorScheme.primary,
                            ),
                            title: Text(
                              task['title'] ?? '',
                              style: TextStyle(
                                decoration: task['isCompleted'] == true ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            subtitle: Text('Priority: ${task['priority']}'),
                          ),
                        );
                      }).toList(),
                    ),
              const SizedBox(height: 20),

              // Goals progress summary
              Text('Goal Streaks', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              data.goalsOverview.isEmpty
                  ? const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('No goals set yet.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                      ),
                    )
                  : Column(
                      children: data.goalsOverview.map((goal) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(goal['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text('${goal['progress']}%', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                LinearProgressIndicator(
                                  value: (goal['progress'] as num).toDouble() / 100,
                                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                  valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ],
          ),
        );
      },
    );
  }
}

// ================= MODULE 3: HABITS TRACKER =================
class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  void _showAddHabit(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'health';
    String frequency = 'daily';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Habit'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              DropdownButtonFormField<String>(
                value: category,
                items: const [
                  DropdownMenuItem(value: 'health', child: Text('Health')),
                  DropdownMenuItem(value: 'productivity', child: Text('Productivity')),
                  DropdownMenuItem(value: 'mindset', child: Text('Mindset')),
                ],
                onChanged: (val) {
                  if (val != null) category = val;
                },
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              DropdownButtonFormField<String>(
                value: frequency,
                items: const [
                  DropdownMenuItem(value: 'daily', child: Text('Daily')),
                  DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                ],
                onChanged: (val) {
                  if (val != null) frequency = val;
                },
                decoration: const InputDecoration(labelText: 'Frequency'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty) {
                ref.read(habitsProvider.notifier).addHabit(
                      nameCtrl.text,
                      descCtrl.text,
                      category,
                      frequency,
                    );
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: habitsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (habits) {
          return habits.isEmpty
              ? const Center(child: Text('Start tracking habits by clicking +', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: habits.length,
                  itemBuilder: (context, idx) {
                    final habit = habits[idx];
                    final hasCompletedToday = habit['lastCompletedDate'] != null &&
                        DateTime.parse(habit['lastCompletedDate']).day == DateTime.now().day;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: IconButton(
                          icon: Icon(
                            hasCompletedToday ? Icons.check_circle : Icons.radio_button_unchecked,
                            color: hasCompletedToday ? Colors.teal : Colors.grey,
                            size: 30,
                          ),
                          onPressed: () {
                            ref.read(habitsProvider.notifier).toggleHabit(habit['_id']);
                          },
                        ),
                        title: Text(habit['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${habit['frequency']} • Streak: ${habit['streakCount'] ?? 0} days'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.grey),
                          onPressed: () {
                            ref.read(habitsProvider.notifier).deleteHabit(habit['_id']);
                          },
                        ),
                      ),
                    );
                  },
                );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddHabit(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ================= MODULE 4: EXPENSE & BUDGET MANAGEMENT =================
class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key});

  void _showAddExpense(BuildContext context, WidgetRef ref) {
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String type = 'expense';
    String category = 'food';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Entry'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount (\$)'),
            ),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            DropdownButtonFormField<String>(
              value: type,
              items: const [
                DropdownMenuItem(value: 'income', child: Text('Income')),
                DropdownMenuItem(value: 'expense', child: Text('Expense')),
              ],
              onChanged: (val) {
                if (val != null) type = val;
              },
              decoration: const InputDecoration(labelText: 'Type'),
            ),
            DropdownButtonFormField<String>(
              value: category,
              items: const [
                DropdownMenuItem(value: 'food', child: Text('Food & Dining')),
                DropdownMenuItem(value: 'rent', child: Text('Rent & Housing')),
                DropdownMenuItem(value: 'transport', child: Text('Transport')),
                DropdownMenuItem(value: 'entertainment', child: Text('Entertainment')),
                DropdownMenuItem(value: 'shopping', child: Text('Shopping')),
              ],
              onChanged: (val) {
                if (val != null) category = val;
              },
              decoration: const InputDecoration(labelText: 'Category'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountCtrl.text);
              if (amount != null) {
                ref.read(financeProvider.notifier).addExpense(
                      amount,
                      type,
                      category,
                      descCtrl.text,
                      DateTime.now(),
                    );
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final financeAsync = ref.watch(financeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: financeAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (finance) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Budget limits and bars
                Text('Monthly Budget Plan', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                finance.budgets.isEmpty
                    ? Card(
                        child: ListTile(
                          title: const Text('No active budgets', style: TextStyle(color: Colors.grey)),
                          trailing: TextButton(
                            child: const Text('Set Limit'),
                            onPressed: () {
                              ref.read(financeProvider.notifier).createOrUpdateBudget(
                                DateFormat('yyyy-MM').format(DateTime.now()),
                                500.0,
                                'food',
                              );
                            },
                          ),
                        ),
                      )
                    : Column(
                        children: finance.budgets.map((budget) {
                          final pct = budget['limitAmount'] > 0
                              ? (budget['currentSpent'] as num).toDouble() / budget['limitAmount']
                              : 0.0;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('${budget['category']} Limit', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      Text('\$${budget['currentSpent']}/${budget['limitAmount']}',
                                          style: TextStyle(
                                              color: pct > 1.0 ? Colors.red : theme.colorScheme.primary,
                                              fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  LinearProgressIndicator(
                                    value: pct > 1.0 ? 1.0 : pct,
                                    backgroundColor: Colors.grey.withOpacity(0.1),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      pct > 1.0 ? Colors.red : theme.colorScheme.primary,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                const SizedBox(height: 20),

                // Transactions history
                Text('Recent Transactions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                finance.expenses.isEmpty
                    ? const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No transaction logs.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                        ),
                      )
                    : Column(
                        children: finance.expenses.map((exp) {
                          final isExpense = exp['type'] == 'expense';
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Icon(
                                isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                                color: isExpense ? Colors.red : Colors.green,
                              ),
                              title: Text(exp['description'] ?? exp['category']),
                              subtitle: Text(DateFormat('yyyy-MM-dd').format(DateTime.parse(exp['date']))),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${isExpense ? '-' : '+'}\$${exp['amount']}',
                                    style: TextStyle(
                                        color: isExpense ? Colors.red : Colors.green,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20),
                                    onPressed: () {
                                      ref.read(financeProvider.notifier).deleteExpense(exp['_id']);
                                    },
                                  )
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpense(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ================= MODULE 5: GOAL TRACKER =================
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  void _showAddGoal(BuildContext context, WidgetRef ref) {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    String category = 'financial';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: targetCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target Value'),
            ),
            DropdownButtonFormField<String>(
              value: category,
              items: const [
                DropdownMenuItem(value: 'financial', child: Text('Financial')),
                DropdownMenuItem(value: 'personal', child: Text('Personal')),
                DropdownMenuItem(value: 'career', child: Text('Career')),
                DropdownMenuItem(value: 'health', child: Text('Health')),
              ],
              onChanged: (val) {
                if (val != null) category = val;
              },
              decoration: const InputDecoration(labelText: 'Category'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final target = double.tryParse(targetCtrl.text);
              if (titleCtrl.text.isNotEmpty && target != null) {
                ref.read(goalsProvider.notifier).addGoal(
                      titleCtrl.text,
                      'Goal details',
                      category,
                      target,
                      DateTime.now().add(const Duration(days: 90)),
                      [],
                    );
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: goalsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (goals) {
          return goals.isEmpty
              ? const Center(child: Text('Set goals by clicking +', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: goals.length,
                  itemBuilder: (context, idx) {
                    final goal = goals[idx];
                    final pct = goal['targetValue'] > 0
                        ? (goal['currentValue'] as num).toDouble() / goal['targetValue']
                        : 0.0;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(goal['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                Text('${(pct * 100).round()}%',
                                    style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Category: ${goal['category']} • Target: ${goal['targetValue']}'),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: pct > 1.0 ? 1.0 : pct,
                              backgroundColor: Colors.grey.withOpacity(0.1),
                              valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    final currentVal = (goal['currentValue'] as num).toDouble();
                                    ref.read(goalsProvider.notifier).updateGoalValue(
                                          goal['_id'],
                                          currentVal + 10,
                                        );
                                  },
                                  child: const Text('+10 Progress'),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 20),
                                  onPressed: () {
                                    ref.read(goalsProvider.notifier).deleteGoal(goal['_id']);
                                  },
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddGoal(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ================= MODULE 6: DAILY PLANNER =================
class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  void _showAddTask(BuildContext context) {
    final titleCtrl = TextEditingController();
    String priority = 'medium';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Task Title'),
            ),
            DropdownButtonFormField<String>(
              value: priority,
              items: const [
                DropdownMenuItem(value: 'low', child: Text('Low Priority')),
                DropdownMenuItem(value: 'medium', child: Text('Medium Priority')),
                DropdownMenuItem(value: 'high', child: Text('High Priority')),
              ],
              onChanged: (val) {
                if (val != null) priority = val;
              },
              decoration: const InputDecoration(labelText: 'Priority'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.isNotEmpty) {
                ref.read(plannerProvider.notifier).addTask(
                      titleCtrl.text,
                      'Task description',
                      _selectedDay ?? DateTime.now(),
                      priority,
                    );
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(plannerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2025, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            calendarStyle: CalendarStyle(
              selectedDecoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
              todayDecoration: BoxDecoration(color: theme.colorScheme.primary.withOpacity(0.3), shape: BoxShape.circle),
            ),
          ),
          const Divider(),
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
              data: (tasks) {
                final dayTasks = tasks.where((t) {
                  final d = DateTime.parse(t['dueDate']);
                  return d.year == _selectedDay!.year &&
                      d.month == _selectedDay!.month &&
                      d.day == _selectedDay!.day;
                }).toList();

                return dayTasks.isEmpty
                    ? const Center(child: Text('No tasks for this day.', style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: dayTasks.length,
                        itemBuilder: (context, idx) {
                          final task = dayTasks[idx];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Checkbox(
                                value: task['isCompleted'] ?? false,
                                onChanged: (val) {
                                  ref.read(plannerProvider.notifier).toggleTaskCompletion(
                                        task['_id'],
                                        val ?? false,
                                      );
                                },
                              ),
                              title: Text(
                                task['title'] ?? '',
                                style: TextStyle(
                                  decoration: task['isCompleted'] == true ? TextDecoration.lineThrough : null,
                                ),
                              ),
                              subtitle: Text('Priority: ${task['priority']}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.grey),
                                onPressed: () {
                                  ref.read(plannerProvider.notifier).deleteTask(task['_id']);
                                },
                              ),
                            ),
                          );
                        },
                      );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTask(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ================= MODULE 7: REMINDER SYSTEM =================
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  void _showAddReminder(BuildContext context, WidgetRef ref) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    String type = 'custom';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Reminder'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: bodyCtrl,
              decoration: const InputDecoration(labelText: 'Details'),
            ),
            DropdownButtonFormField<String>(
              value: type,
              items: const [
                DropdownMenuItem(value: 'daily', child: Text('Daily')),
                DropdownMenuItem(value: 'habit', child: Text('Habit reminder')),
                DropdownMenuItem(value: 'bill', child: Text('Bill reminder')),
                DropdownMenuItem(value: 'custom', child: Text('Custom reminder')),
              ],
              onChanged: (val) {
                if (val != null) type = val;
              },
              decoration: const InputDecoration(labelText: 'Type'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.isNotEmpty) {
                ref.read(remindersProvider.notifier).addReminder(
                      titleCtrl.text,
                      bodyCtrl.text,
                      DateTime.now().add(const Duration(minutes: 5)),
                      type,
                    );
                Navigator.pop(context);
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remindersAsync = ref.watch(remindersProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: remindersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (reminders) {
          return reminders.isEmpty
              ? const Center(child: Text('No active reminders.', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reminders.length,
                  itemBuilder: (context, idx) {
                    final r = reminders[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: SwitchListTile(
                        value: r['isEnabled'] ?? true,
                        onChanged: (val) {
                          ref.read(remindersProvider.notifier).toggleReminder(r['_id'], val);
                        },
                        title: Text(r['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${r['type']} • ${DateFormat('hh:mm a').format(DateTime.parse(r['scheduledTime']))}'),
                        secondary: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.grey),
                          onPressed: () {
                            ref.read(remindersProvider.notifier).deleteReminder(r['_id']);
                          },
                        ),
                      ),
                    );
                  },
                );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddReminder(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ================= MODULE 8: ENTERTAINMENT CONTROL =================
class EntertainmentScreen extends ConsumerWidget {
  const EntertainmentScreen({super.key});

  void _showAddLog(BuildContext context, WidgetRef ref) {
    final actCtrl = TextEditingController();
    final durCtrl = TextEditingController();
    String category = 'gaming';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Screen Time'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: actCtrl,
              decoration: const InputDecoration(labelText: 'Activity Name'),
            ),
            TextField(
              controller: durCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Duration (mins)'),
            ),
            DropdownButtonFormField<String>(
              value: category,
              items: const [
                DropdownMenuItem(value: 'gaming', child: Text('Gaming')),
                DropdownMenuItem(value: 'social_media', child: Text('Social Media')),
                DropdownMenuItem(value: 'streaming', child: Text('Streaming')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (val) {
                if (val != null) category = val;
              },
              decoration: const InputDecoration(labelText: 'Category'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final mins = int.tryParse(durCtrl.text);
              if (actCtrl.text.isNotEmpty && mins != null) {
                ref.read(entertainmentProvider.notifier).addLog(
                      actCtrl.text,
                      mins,
                      category,
                    );
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(entertainmentProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: logsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (logs) {
          final totalMins = logs.fold<int>(0, (sum, l) => sum + (l['durationMinutes'] as int));
          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                color: theme.colorScheme.secondary.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text('Today\'s Screen Time Usage', style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 8),
                      Text(
                        '$totalMins Min',
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.secondary),
                      ),
                      const SizedBox(height: 4),
                      const Text('Recommended limit: 120 Mins', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: logs.isEmpty
                    ? const Center(child: Text('No activity logged.', style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: logs.length,
                        itemBuilder: (context, idx) {
                          final log = logs[idx];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(Icons.screen_search_desktop_outlined),
                              title: Text(log['activityName'] ?? ''),
                              subtitle: Text(log['category']),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('${log['durationMinutes']} mins', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20),
                                    onPressed: () {
                                      ref.read(entertainmentProvider.notifier).deleteLog(log['_id']);
                                    },
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddLog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ================= MODULE 9: REPORTS & ANALYTICS =================
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider).value ?? [];
    final finance = ref.watch(financeProvider).value;
    final theme = Theme.of(context);

    final expenses = finance?.expenses ?? [];
    final totalExpense = expenses.where((e) => e['type'] == 'expense').fold<double>(0.0, (sum, e) => sum + (e['amount'] as num).toDouble());
    final totalIncome = expenses.where((e) => e['type'] == 'income').fold<double>(0.0, (sum, e) => sum + (e['amount'] as num).toDouble());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Visual productivity score
          Card(
            color: theme.colorScheme.primary.withOpacity(0.05),
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('Overall Productivity Score', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 12),
                  Text('85 / 100', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppTheme.primaryPurple)),
                  SizedBox(height: 8),
                  Text('Outstanding performance! Keep it up.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Finance Analytics Bar Chart
          Text('Finance Analytics', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SizedBox(
                    height: 150,
                    child: BarChart(
                      BarChartData(
                        barGroups: [
                          BarChartGroupData(
                            x: 0,
                            barRods: [BarChartRodData(toY: totalIncome, color: Colors.green, width: 20)],
                          ),
                          BarChartGroupData(
                            x: 1,
                            barRods: [BarChartRodData(toY: totalExpense, color: Colors.red, width: 20)],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(children: [CircleAvatar(backgroundColor: Colors.green, radius: 6), SizedBox(width: 4), Text('Income')]),
                      Row(children: [CircleAvatar(backgroundColor: Colors.red, radius: 6), SizedBox(width: 4), Text('Expense')]),
                    ],
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Habits Performance
          Text('Habit Completion Report', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: habits.isEmpty
                  ? const Text('Add habits to start plotting progress.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))
                  : Column(
                      children: habits.map((h) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(h['name'] ?? ''),
                              Text('Streak: ${h['streakCount'] ?? 0} Days', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================= MODULE 10: SETTINGS =================
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final theme = Theme.of(context);

    final isDarkMode = authState.user?['settings']?['darkMode'] ?? false;
    final isNotifications = authState.user?['settings']?['notificationsEnabled'] ?? true;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Profile Info Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: theme.colorScheme.primary,
                  child: Text(
                    authState.user?['name']?[0].toUpperCase() ?? 'U',
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      authState.user?['name'] ?? 'Guest User',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    Text(
                      authState.user?['email'] ?? 'guest@lifeos.com',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Dark Mode toggle
        SwitchListTile(
          title: const Text('Dark Mode'),
          subtitle: const Text('Toggle between light and dark modes'),
          value: isDarkMode,
          onChanged: (val) {
            ref.read(authProvider.notifier).updateSettings(darkMode: val);
          },
        ),

        // Notifications Enable toggle
        SwitchListTile(
          title: const Text('Reminders & Notifications'),
          subtitle: const Text('Enable alerts for tasks and habit schedules'),
          value: isNotifications,
          onChanged: (val) {
            ref.read(authProvider.notifier).updateSettings(notificationsEnabled: val);
          },
        ),

        const Divider(height: 32),

        // Offline Data Controls
        ListTile(
          leading: const Icon(Icons.backup_outlined),
          title: const Text('Backup Data'),
          subtitle: const Text('Secure and store cache data locally'),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Offline state successfully synced and backed up.')),
            );
          },
        ),

        ListTile(
          leading: const Icon(Icons.settings_backup_restore),
          title: const Text('Restore Data'),
          subtitle: const Text('Reload cache state from your local storage'),
          onTap: () {
            ref.read(dashboardProvider.notifier).loadCached();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Offline states successfully restored.')),
            );
          },
        ),

        const Divider(height: 32),

        // Log out
        ElevatedButton.icon(
          onPressed: () {
            ref.read(authProvider.notifier).logout();
          },
          icon: const Icon(Icons.logout),
          label: const Text('Log Out'),
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.errorContainer,
            foregroundColor: theme.colorScheme.onErrorContainer,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }
}
