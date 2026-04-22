import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  String? _tempStatus;
  String? _tempPriority;

  @override
  void initState() {
    super.initState();
    final prov = context.read<TaskProvider>();
    _tempStatus = prov.filterStatus;
    _tempPriority = prov.filterPriority;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Filter Task',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),

          // ─── FILTER STATUS ──────────────────────────────
          const Text('Status',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [null, 'pending', 'in-progress', 'completed', 'cancelled']
                .map((s) => ChoiceChip(
                      label: Text(s == null ? 'Semua' : Task.statusLabel(s)),
                      selected: _tempStatus == s,
                      onSelected: (_) => setState(() => _tempStatus = s),
                      selectedColor:
                          const Color(0xFF4F46E5).withOpacity(0.2),
                    ))
                .toList(),
          ),

          const SizedBox(height: 16),

          // ─── FILTER PRIORITY ────────────────────────────
          const Text('Priority',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [null, 'low', 'medium', 'high', 'urgent']
                .map((p) => ChoiceChip(
                      label: Text(p == null ? 'Semua' : Task.priorityLabel(p)),
                      selected: _tempPriority == p,
                      onSelected: (_) => setState(() => _tempPriority = p),
                      selectedColor:
                          const Color(0xFF4F46E5).withOpacity(0.2),
                    ))
                .toList(),
          ),

          const SizedBox(height: 24),

          // ─── TOMBOL ──────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    context.read<TaskProvider>().clearFilter();
                    Navigator.pop(context);
                  },
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    context.read<TaskProvider>().setFilter(
                          status: _tempStatus,
                          priority: _tempPriority,
                        );
                    Navigator.pop(context);
                  },
                  child: const Text('Terapkan'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
