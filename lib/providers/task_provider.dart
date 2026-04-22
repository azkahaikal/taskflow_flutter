import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';

// THREE-STATE untuk UI
enum LoadState { idle, loading, loaded, error }

class TaskProvider extends ChangeNotifier {
  final TaskService _taskService = TaskService();

  // ─── STATE ────────────────────────────────────────────
  List<Task> _tasks = [];
  TaskStats? _stats;
  LoadState _state = LoadState.idle;
  LoadState _statsState = LoadState.idle;
  String? _errorMessage;

  // ─── FILTER STATE ─────────────────────────────────────
  String? _filterStatus;
  String? _filterPriority;
  String _searchQuery = '';

  // ─── GETTERS ──────────────────────────────────────────
  List<Task> get tasks => _tasks;
  TaskStats? get stats => _stats;
  LoadState get state => _state;
  LoadState get statsState => _statsState;
  String? get errorMessage => _errorMessage;
  String? get filterStatus => _filterStatus;
  String? get filterPriority => _filterPriority;
  String get searchQuery => _searchQuery;

  bool get isLoading => _state == LoadState.loading;
  bool get hasError => _state == LoadState.error;
  bool get hasData => _state == LoadState.loaded;

  // ─── FETCH TASKS ──────────────────────────────────────
  Future<void> fetchTasks() async {
    _state = LoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _taskService.getTasks(
        status: _filterStatus,
        priority: _filterPriority,
        search: _searchQuery.isEmpty ? null : _searchQuery,
      );
      _state = LoadState.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _state = LoadState.error;
    }

    notifyListeners();
  }

  // ─── FETCH STATS ─────────────────────────────────────
  Future<void> fetchStats() async {
    _statsState = LoadState.loading;
    notifyListeners();

    try {
      _stats = await _taskService.getStats();
      _statsState = LoadState.loaded;
    } catch (_) {
      _statsState = LoadState.error;
    }

    notifyListeners();
  }

  // ─── CREATE TASK ──────────────────────────────────────
  Future<bool> createTask({
    required String title,
    String? description,
    String status = 'pending',
    String priority = 'medium',
    String? dueDate,
  }) async {
    try {
      final newTask = await _taskService.createTask(
        title: title,
        description: description,
        status: status,
        priority: priority,
        dueDate: dueDate,
      );
      _tasks.insert(0, newTask);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // ─── UPDATE TASK STATUS (cepat dari list) ─────────────
  Future<bool> updateTaskStatus(String id, String newStatus) async {
    try {
      final updated = await _taskService.updateTask(id, {'status': newStatus});
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tasks[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  // ─── UPDATE TASK LENGKAP ──────────────────────────────
  Future<bool> updateTask(String id, Map<String, dynamic> fields) async {
    try {
      final updated = await _taskService.updateTask(id, fields);
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tasks[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // ─── DELETE TASK ──────────────────────────────────────
  Future<bool> deleteTask(String id) async {
    try {
      await _taskService.deleteTask(id);
      _tasks.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // ─── FILTER ───────────────────────────────────────────
  void setFilter({String? status, String? priority}) {
    _filterStatus = status;
    _filterPriority = priority;
    fetchTasks();
  }

  void clearFilter() {
    _filterStatus = null;
    _filterPriority = null;
    _searchQuery = '';
    fetchTasks();
  }

  void setSearch(String query) {
    _searchQuery = query;
    fetchTasks();
  }
}
