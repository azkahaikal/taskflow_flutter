import 'package:flutter/material.dart';
import '../models/task.dart';
import 'task_card.dart';

/// Wrapper TaskCard dengan animasi slide+fade masuk secara staggered
class AnimatedTaskCard extends StatefulWidget {
  final Task task;
  final int index;
  final VoidCallback onTap;
  final Function(String) onStatusChange;
  final VoidCallback onDelete;

  const AnimatedTaskCard({
    super.key,
    required this.task,
    required this.index,
    required this.onTap,
    required this.onStatusChange,
    required this.onDelete,
  });

  @override
  State<AnimatedTaskCard> createState() => _AnimatedTaskCardState();
}

class _AnimatedTaskCardState extends State<AnimatedTaskCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // Staggered delay berdasarkan index item
    final delay = widget.index * 0.07;
    final delayedCurve = Interval(
      delay.clamp(0.0, 0.7),
      (delay + 0.4).clamp(0.0, 1.0),
      curve: Curves.easeOutCubic,
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: delayedCurve));

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: delayedCurve),
    );

    // Auto-play saat widget dibuild
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: TaskCard(
          task: widget.task,
          onTap: widget.onTap,
          onStatusChange: widget.onStatusChange,
          onDelete: widget.onDelete,
        ),
      ),
    );
  }
}
