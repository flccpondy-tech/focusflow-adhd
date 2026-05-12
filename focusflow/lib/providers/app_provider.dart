import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';

class AppProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  late Box<Task> _taskBox;
  late Box _settingsBox;

  bool _isDarkMode = false;
  int _streak = 0;
  int _xp = 0;
  int _pomoCount = 0;
  int _focusMinutes = 0;
  String _todayMood = '';

  bool get isDarkMode => _isDarkMode;
  int get streak => _streak;
  int get xp => _xp;
  int get pomoCount => _pomoCount;
  int get focusMinutes => _focusMinutes;
  String get todayMood => _todayMood;

  AppProvider() {
    _taskBox = Hive.box<Task>('tasks');
    _settingsBox = Hive.box('settings');
    _loadSettings();
    _seedDefaultTasks();
  }

  void _loadSettings() {
    _isDarkMode = _settingsBox.get('darkMode', defaultValue: false);
    _streak = _settingsBox.get('streak', defaultValue: 0);
    _xp = _settingsBox.get('xp', defaultValue: 0);
    _pomoCount = _settingsBox.get('pomoCount', defaultValue: 0);
    _focusMinutes = _settingsBox.get('focusMinutes', defaultValue: 0);
    _todayMood = _settingsBox.get('todayMood', defaultValue: '');
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    _settingsBox.put('darkMode', _isDarkMode);
    notifyListeners();
  }

  // ── Tasks ───────────────────────────────────────────────────────────────

  List<Task> getTasksForSession(SessionType session) {
    final tasks = _taskBox.values
        .where((t) => t.session == session)
        .toList()
      ..sort((a, b) {
        if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
        const order = {'high': 0, 'mid': 1, 'low': 2};
        return (order[a.priority] ?? 1).compareTo(order[b.priority] ?? 1);
      });
    return tasks;
  }

  double getSessionProgress(SessionType session) {
    final tasks = _taskBox.values.where((t) => t.session == session).toList();
    if (tasks.isEmpty) return 0;
    return tasks.where((t) => t.isDone).length / tasks.length;
  }

  double get overallProgress {
    final all = _taskBox.values.toList();
    if (all.isEmpty) return 0;
    return all.where((t) => t.isDone).length / all.length;
  }

  int get totalDoneToday =>
      _taskBox.values.where((t) => t.isDone).length;

  void toggleTask(String taskId) {
    final task = _taskBox.values.firstWhere((t) => t.id == taskId);
    task.isDone = !task.isDone;
    task.save();
    if (task.isDone) {
      _xp += 10;
      _settingsBox.put('xp', _xp);
    }
    notifyListeners();
  }

  void addTask(String label, SessionType session,
      {String priority = 'mid', String? deadline}) {
    final task = Task(
      id: _uuid.v4(),
      label: label,
      session: session,
      priority: priority,
      deadline: deadline,
      isDefault: false,
      sortOrder: _taskBox.length,
    );
    _taskBox.put(task.id, task);
    notifyListeners();
  }

  void deleteTask(String taskId) {
    _taskBox.delete(taskId);
    notifyListeners();
  }

  List<Task> get nextPendingTasks {
    return _taskBox.values
        .where((t) => !t.isDone)
        .take(3)
        .toList();
  }

  // ── Pomodoro ─────────────────────────────────────────────────────────────

  void completePomodoro(int minutes) {
    _pomoCount++;
    _focusMinutes += minutes;
    _xp += 20;
    _settingsBox.put('pomoCount', _pomoCount);
    _settingsBox.put('focusMinutes', _focusMinutes);
    _settingsBox.put('xp', _xp);
    notifyListeners();
  }

  // ── Mood & streak ────────────────────────────────────────────────────────

  void logMood(String mood) {
    _todayMood = mood;
    _settingsBox.put('todayMood', mood);
    notifyListeners();
  }

  void incrementStreak() {
    _streak++;
    _settingsBox.put('streak', _streak);
    notifyListeners();
  }

  // ── Seed default tasks ────────────────────────────────────────────────────

  void _seedDefaultTasks() {
    if (_taskBox.isNotEmpty) return;

    final morningTasks = [
      'Drink water', 'Exercise', 'Brushing teeth', 'Bathing',
      'Toilet', 'Dressing up', 'Take medicine', 'Eat protein breakfast',
      'Cooking food', 'Clean room', 'Meditation / Prayer', "Review today's plan",
    ];
    for (var i = 0; i < morningTasks.length; i++) {
      final t = Task(
        id: _uuid.v4(), label: morningTasks[i],
        session: SessionType.morning, isDefault: true, sortOrder: i,
      );
      _taskBox.put(t.id, t);
    }

    final officeTasks = [
      {'label': 'Check emails & messages', 'priority': 'high'},
      {'label': 'Team standup / meeting', 'priority': 'high'},
      {'label': 'Work on main project task', 'priority': 'high'},
      {'label': 'Review pending items', 'priority': 'mid'},
      {'label': 'Respond to messages', 'priority': 'low'},
    ];
    for (var i = 0; i < officeTasks.length; i++) {
      final t = Task(
        id: _uuid.v4(), label: officeTasks[i]['label']!,
        session: SessionType.office, priority: officeTasks[i]['priority']!,
        isDefault: true, sortOrder: i,
      );
      _taskBox.put(t.id, t);
    }

    final eveningTasks = [
      'Exercise or walking', 'Prepare shirt for tomorrow',
      'Prepare trousers', 'Prepare shoes', 'Charge smartwatch',
      'Charge mobile phone', 'Purchase vegetables', 'Purchase eggs',
      'Pack office items', 'Set tomorrow goals', 'Take medicine',
      'Drink water', 'Relaxation / Reading',
      'Put wallet & keys by door', 'Set alarms for tomorrow',
    ];
    for (var i = 0; i < eveningTasks.length; i++) {
      final t = Task(
        id: _uuid.v4(), label: eveningTasks[i],
        session: SessionType.evening, isDefault: true, sortOrder: i,
      );
      _taskBox.put(t.id, t);
    }

    notifyListeners();
  }

  // ── Reset daily (call at midnight) ───────────────────────────────────────

  void resetDay() {
    for (final task in _taskBox.values) {
      task.isDone = false;
      task.save();
    }
    _pomoCount = 0;
    _focusMinutes = 0;
    _todayMood = '';
    _settingsBox.put('pomoCount', 0);
    _settingsBox.put('focusMinutes', 0);
    _settingsBox.put('todayMood', '');
    incrementStreak();
    notifyListeners();
  }
}
