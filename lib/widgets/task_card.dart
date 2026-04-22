import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final Function(String) onStatusChange;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onStatusChange,
    required this.onDelete,
  });

  Color get _priorityColor {
    switch (task.priority) {
      case 'urgent': return Colors.red;
      case 'high':   return Colors.orange;
      case 'medium': return Colors.amber;
      case 'low':    return Colors.green;
      default:       return Colors.grey;
    }
  }

  Color get _statusColor {
    switch (task.status) {
      case 'completed':   return Colors.green;
      case 'in-progress': return Colors.blue;
      case 'pending':     return Colors.orange;
      case 'cancelled':   return Colors.red;
      default:            return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return false; // kita handle sendiri di onDelete
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── ROW 1: Judul + Priority ──────────────
                Row(
                  children: [
                    // Left border warna priority
                    Container(
                      width: 4,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _priorityColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              decoration: task.status == 'completed'
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.status == 'cancelled'
                                  ? Colors.grey
                                  : Colors.black87,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (task.description != null &&
                              task.description!.isNotEmpty)
                            Text(
                              task.description!,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    // Dropdown status cepat
                    PopupMenuButton<String>(
                      initialValue: task.status,
                      onSelected: onStatusChange,
                      icon: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _shortStatus(task.status),
                          style: TextStyle(
                              color: _statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      itemBuilder: (_) => [
                        'pending',
                        'in-progress',
                        'completed',
                        'cancelled'
                      ]
                          .map((s) => PopupMenuItem(
                              value: s,
                              child: Text(Task.statusLabel(s))))
                          .toList(),
                    ),
                  ],
                ),

                // ─── ROW 2: Due date + Priority badge ─────
                const SizedBox(height: 8),
                Row(
                  children: [
                    const SizedBox(width: 14),
                    if (task.dueDate != null) ...[
                      Icon(Icons.calendar_today,
                          size: 12, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Text(
                        _formatDueDate(task.dueDate!),
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _priorityColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        task.priority.toUpperCase(),
                        style: TextStyle(
                            color: _priorityColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _shortStatus(String status) {
    switch (status) {
      case 'pending':     return 'Pending';
      case 'in-progress': return 'Progress';
      case 'completed':   return 'Done';
      case 'cancelled':   return 'Cancelled';
      default:            return status;
    }
  }

  String _formatDueDate(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return dateStr;
    }
  }
}
