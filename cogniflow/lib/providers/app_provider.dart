// lib/providers/app_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../models/mental_state.dart';

class AppProvider extends ChangeNotifier {
  MentalState _mentalState = MentalState.balanced;
  List<Task> _tasks = [];
  bool _isLoading = false;
  int _focusSessionMinutes = 0;
  bool _focusActive = false;
  final _uuid = const Uuid();

  MentalState get mentalState => _mentalState;
  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  int get focusSessionMinutes => _focusSessionMinutes;
  bool get focusActive => _focusActive;

  List<Task> get adaptedTasks {
    final pending = _tasks
        .where((t) => t.status != TaskStatus.done)
        .toList();
    // HCI: When overwhelmed, surface light tasks first to create momentum
    if (_mentalState == MentalState.overwhelmed) {
      pending.sort((a, b) => a.weight.index.compareTo(b.weight.index));
    }
    return pending.take(_mentalState.maxVisibleTasks).toList();
  }

  List<Task> get completedTasks =>
      _tasks.where((t) => t.status == TaskStatus.done).toList();

  Map<CognitiveWeight, int> get weightBreakdown {
    final pending = _tasks.where((t) => t.status != TaskStatus.done).toList();
    return {
      CognitiveWeight.light:
          pending.where((t) => t.weight == CognitiveWeight.light).length,
      CognitiveWeight.medium:
          pending.where((t) => t.weight == CognitiveWeight.medium).length,
      CognitiveWeight.heavy:
          pending.where((t) => t.weight == CognitiveWeight.heavy).length,
    };
  }

  double get totalCognitiveLoad {
    final pending = _tasks.where((t) => t.status != TaskStatus.done).toList();
    if (pending.isEmpty) return 0;
    final total = pending.fold<double>(
        0, (sum, t) => sum + (t.weight.index + 1));
    final max = pending.length * 3.0;
    return (total / max).clamp(0.0, 1.0);
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    await _loadFromPrefs();
    _isLoading = false;
    notifyListeners();
  }

  void setMentalState(MentalState state) {
    _mentalState = state;
    notifyListeners();
  }

  void addTask({
    required String title,
    String? description,
    CognitiveWeight weight = CognitiveWeight.medium,
    List<String> tags = const [],
  }) {
    final task = Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      weight: weight,
      createdAt: DateTime.now(),
      tags: tags,
    );
    _tasks.insert(0, task);
    _saveToPrefs();
    notifyListeners();
  }

  void updateTask(Task updated) {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx != -1) {
      _tasks[idx] = updated;
      _saveToPrefs();
      notifyListeners();
    }
  }

  void completeTask(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _tasks[idx] = _tasks[idx].copyWith(
        status: TaskStatus.done,
        completedAt: DateTime.now(),
      );
      _saveToPrefs();
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _saveToPrefs();
    notifyListeners();
  }

  void reorderTask(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex--;
    final item = adaptedTasks[oldIndex];
    final realOldIdx = _tasks.indexWhere((t) => t.id == item.id);
    _tasks.removeAt(realOldIdx);
    _tasks.insert(newIndex, item);
    _saveToPrefs();
    notifyListeners();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('tasks') ?? [];
    _tasks = raw.map((s) => Task.fromJson(jsonDecode(s))).toList();
    final stateIdx = prefs.getInt('mentalState') ?? 1;
    _mentalState = MentalState.values[stateIdx];
    if (_tasks.isEmpty) _seedDemoTasks();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'tasks', _tasks.map((t) => jsonEncode(t.toJson())).toList());
    await prefs.setInt('mentalState', _mentalState.index);
  }

  void _seedDemoTasks() {
    _tasks = [
      Task(
        id: _uuid.v4(),
        title: 'Review design mockups',
        description: 'Check Figma for the new onboarding flow',
        weight: CognitiveWeight.medium,
        status: TaskStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        tags: ['design', 'work'],
      ),
      Task(
        id: _uuid.v4(),
        title: 'Reply to team emails',
        description: 'Three unread threads from this morning',
        weight: CognitiveWeight.light,
        status: TaskStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        tags: ['comms'],
      ),
      Task(
        id: _uuid.v4(),
        title: 'Write architecture doc',
        description: 'Document the new microservices approach',
        weight: CognitiveWeight.heavy,
        status: TaskStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        tags: ['engineering', 'docs'],
      ),
      Task(
        id: _uuid.v4(),
        title: 'Buy groceries',
        weight: CognitiveWeight.light,
        status: TaskStatus.pending,
        createdAt: DateTime.now(),
        tags: ['personal'],
      ),
      Task(
        id: _uuid.v4(),
        title: 'Prepare Q3 presentation',
        description: 'Slides for the leadership review on Friday',
        weight: CognitiveWeight.heavy,
        status: TaskStatus.pending,
        createdAt: DateTime.now(),
        tags: ['work'],
      ),
    ];
  }
}
