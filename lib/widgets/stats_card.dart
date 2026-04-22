import 'package:flutter/material.dart';
import '../models/task.dart';

class StatsCard extends StatelessWidget {
  final TaskStats? stats;

  const StatsCard({super.key, this.stats});

  @override
  Widget build(BuildContext context) {
    if (stats == null) {
      return const SizedBox.shrink();
    }

    final total = stats!.total;
    final completed = stats!.countByStatus('completed');
    final inProgress = stats!.countByStatus('in-progress');
    final pending = stats!.countByStatus('pending');
    final cancelled = stats!.countByStatus('cancelled');

    final progress = total > 0 ? completed / total : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4F46E5).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── HEADER ─────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ringkasan Task',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500),
              ),
              Text(
                '$total Total',
                style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ─── PROGRESS BAR ────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${(progress * 100).toStringAsFixed(0)}% selesai',
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 16),

          // ─── GRID STATS ──────────────────────────────────
          Row(
            children: [
              _statItem('✅', 'Selesai', completed, Colors.greenAccent),
              _statItem('🔄', 'Berlangsung', inProgress, Colors.lightBlueAccent),
              _statItem('⏳', 'Pending', pending, Colors.amberAccent),
              _statItem('❌', 'Batal', cancelled, Colors.redAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(String emoji, String label, int count, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 2),
          Text(
            count.toString(),
            style: TextStyle(
                color: color, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 9),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
