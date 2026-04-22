import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class DetailScreen extends StatefulWidget {
  final Task task;

  const DetailScreen({super.key, required this.task});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Task _task;
  bool _isEditing = false;
  bool _isSaving = false;

  late TextEditingController _titleController;
  late TextEditingController _descController;
  late String _selectedStatus;
  late String _selectedPriority;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
    _titleController = TextEditingController(text: _task.title);
    _descController = TextEditingController(text: _task.description ?? '');
    _selectedStatus = _task.status;
    _selectedPriority = _task.priority;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

Future<void> _handleDelete() async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Hapus Task'),
      content: Text('Yakin ingin menghapus "${_task.title}"?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );

  if (confirm == true && mounted) {
    final success =
        await context.read<TaskProvider>().deleteTask(_task.id);

    if (success && mounted) {
      Navigator.pop(context, true); // balik ke HomeScreen

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task berhasil dihapus'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

  Future<void> _saveChanges() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul tidak boleh kosong')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final success = await context.read<TaskProvider>().updateTask(
      _task.id,
      {
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'status': _selectedStatus,
        'priority': _selectedPriority,
      },
    );

    setState(() => _isSaving = false);

    if (success && mounted) {
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task berhasil diupdate!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy, HH:mm').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'urgent': return Colors.red;
      case 'high':   return Colors.orange;
      case 'medium': return Colors.amber;
      case 'low':    return Colors.green;
      default:       return Colors.grey;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':   return Colors.green;
      case 'in-progress': return Colors.blue;
      case 'pending':     return Colors.orange;
      case 'cancelled':   return Colors.red;
      default:            return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Task'),
        actions: [
  if (!_isEditing) ...[
    IconButton(
      icon: const Icon(Icons.delete),
      onPressed: _handleDelete,
    ),
    IconButton(
      icon: const Icon(Icons.edit),
      onPressed: () => setState(() => _isEditing = true),
    ),
  ],
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => setState(() {
                _isEditing = false;
                _titleController.text = _task.title;
                _descController.text = _task.description ?? '';
                _selectedStatus = _task.status;
                _selectedPriority = _task.priority;
              }),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── JUDUL ────────────────────────────────────
            _isEditing
                ? TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Judul Task'),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  )
                : Text(
                    _task.title,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),

            const SizedBox(height: 16),

            // ─── STATUS & PRIORITY BADGES ─────────────────
            if (!_isEditing)
              Row(
                children: [
                  _buildBadge(Task.statusLabel(_task.status),
                      _statusColor(_task.status)),
                  const SizedBox(width: 8),
                  _buildBadge(Task.priorityLabel(_task.priority),
                      _priorityColor(_task.priority)),
                ],
              ),

            // ─── STATUS & PRIORITY DROPDOWN (edit mode) ───
            if (_isEditing) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: const InputDecoration(
                          labelText: 'Status', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                      items: ['pending', 'in-progress', 'completed', 'cancelled']
                          .map((s) => DropdownMenuItem(
                              value: s, child: Text(Task.statusLabel(s))))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedStatus = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedPriority,
                      decoration: const InputDecoration(
                          labelText: 'Priority', contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                      items: ['low', 'medium', 'high', 'urgent']
                          .map((p) => DropdownMenuItem(
                              value: p, child: Text(Task.priorityLabel(p))))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedPriority = v!),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),

            // ─── DESKRIPSI ────────────────────────────────
            const Text('Deskripsi',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 8),
            _isEditing
                ? TextFormField(
                    controller: _descController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: 'Tambahkan deskripsi...',
                    ),
                  )
                : Text(
                    _task.description?.isEmpty ?? true
                        ? 'Tidak ada deskripsi'
                        : _task.description!,
                    style: TextStyle(
                      fontSize: 15,
                      color: _task.description?.isEmpty ?? true
                          ? Colors.grey
                          : Colors.black87,
                    ),
                  ),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),

            // ─── INFO TANGGAL ─────────────────────────────
            _infoRow(Icons.calendar_today_outlined, 'Due Date',
                _formatDate(_task.dueDate)),
            const SizedBox(height: 8),
            _infoRow(Icons.access_time, 'Dibuat',
                _formatDate(_task.createdAt)),
            const SizedBox(height: 8),
            _infoRow(Icons.update, 'Diupdate',
                _formatDate(_task.updatedAt)),

            const SizedBox(height: 32),

            // ─── TOMBOL SIMPAN ────────────────────────────
            if (_isEditing)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: _isSaving
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton.icon(
                        onPressed: _saveChanges,
                        icon: const Icon(Icons.save),
                        label: const Text('Simpan Perubahan',
                            style: TextStyle(fontSize: 16)),
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Expanded(
          child: Text(value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}
