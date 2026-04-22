import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';
import 'auth_service.dart';

class TaskService {
  static const String baseUrl = 'http://192.168.1.6:5000/api';
  final AuthService _authService = AuthService();

  // ─── HELPER: Headers dengan JWT ──────────────────────
  Future<Map<String, String>> _headers() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ─── GET SEMUA TASKS (dengan filter opsional) ────────
  // API kamu support: ?status=&priority=&search=&sortBy=&order=
  Future<List<Task>> getTasks({
    String? status,
    String? priority,
    String? search,
    String sortBy = 'createdAt',
    String order = 'DESC',
  }) async {
    final params = <String, String>{
      'sortBy': sortBy,
      'order': order,
    };
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (priority != null && priority.isNotEmpty) params['priority'] = priority;
    if (search != null && search.isNotEmpty) params['search'] = search;

    final uri = Uri.parse('$baseUrl/tasks').replace(queryParameters: params);

    final response = await http.get(uri, headers: await _headers())
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List tasks = data['data']['tasks'];
      return tasks.map((t) => Task.fromJson(t)).toList();
    } else if (response.statusCode == 401) {
      throw Exception('TOKEN_EXPIRED');
    }
    throw Exception('Gagal memuat tasks');
  }

  // ─── GET TASK BY ID ───────────────────────────────────
  Future<Task> getTaskById(String id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/tasks/$id'),
      headers: await _headers(),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Task.fromJson(data['data']['task']);
    }
    throw Exception('Task tidak ditemukan');
  }

  // ─── CREATE TASK ──────────────────────────────────────
  Future<Task> createTask({
    required String title,
    String? description,
    String status = 'pending',
    String priority = 'medium',
    String? dueDate,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tasks'),
      headers: await _headers(),
      body: jsonEncode({
        'title': title,
        'description': description,
        'status': status,
        'priority': priority,
        if (dueDate != null) 'dueDate': dueDate,
      }),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Task.fromJson(data['data']['task']);
    }
    final err = jsonDecode(response.body);
    throw Exception(err['message'] ?? 'Gagal membuat task');
  }

  // ─── UPDATE TASK ──────────────────────────────────────
  Future<Task> updateTask(String id, Map<String, dynamic> fields) async {
    final response = await http.put(
      Uri.parse('$baseUrl/tasks/$id'),
      headers: await _headers(),
      body: jsonEncode(fields),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Task.fromJson(data['data']['task']);
    }
    throw Exception('Gagal mengupdate task');
  }

  // ─── DELETE TASK ──────────────────────────────────────
  Future<void> deleteTask(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/tasks/$id'),
      headers: await _headers(),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus task');
    }
  }

  // ─── GET STATS ────────────────────────────────────────
  Future<TaskStats> getStats() async {
    final response = await http.get(
      Uri.parse('$baseUrl/tasks/stats'),
      headers: await _headers(),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return TaskStats.fromJson(data['data']);
    }
    throw Exception('Gagal memuat statistik');
  }
}
