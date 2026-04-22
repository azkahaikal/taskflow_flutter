class Task {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final String status; // pending, in-progress, completed, cancelled
  final String priority; // low, medium, high, urgent
  final String? dueDate;
  final String createdAt;
  final String updatedAt;

  Task({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.status,
    required this.priority,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      status: json['status'] ?? 'pending',
      priority: json['priority'] ?? 'medium',
      dueDate: json['dueDate'],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'dueDate': dueDate,
    };
  }

  // Helper: warna berdasarkan priority
  static String priorityLabel(String priority) {
    switch (priority) {
      case 'urgent': return '🔴 Urgent';
      case 'high':   return '🟠 High';
      case 'medium': return '🟡 Medium';
      case 'low':    return '🟢 Low';
      default:       return priority;
    }
  }

  // Helper: warna berdasarkan status
  static String statusLabel(String status) {
    switch (status) {
      case 'pending':     return '⏳ Pending';
      case 'in-progress': return '🔄 In Progress';
      case 'completed':   return '✅ Completed';
      case 'cancelled':   return '❌ Cancelled';
      default:            return status;
    }
  }
}

class User {
  final String id;
  final String username;
  final String email;
  final String fullName;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.fullName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'] ?? '',
    );
  }
}

class TaskStats {
  final int total;
  final List<Map<String, dynamic>> byStatus;
  final List<Map<String, dynamic>> byPriority;

  TaskStats({
    required this.total,
    required this.byStatus,
    required this.byPriority,
  });

  factory TaskStats.fromJson(Map<String, dynamic> json) {
    return TaskStats(
      total: json['total'] ?? 0,
      byStatus: List<Map<String, dynamic>>.from(json['byStatus'] ?? []),
      byPriority: List<Map<String, dynamic>>.from(json['byPriority'] ?? []),
    );
  }

  int countByStatus(String status) {
    final found = byStatus.where((s) => s['status'] == status).toList();
    return found.isNotEmpty ? (found.first['count'] ?? 0) : 0;
  }
}
