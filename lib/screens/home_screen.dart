import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../widgets/animated_task_card.dart';
import '../widgets/stats_card.dart';
import '../widgets/filter_sheet.dart';
import '../utils/page_transitions.dart';
import 'login_screen.dart';
import 'add_task_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchTasks();
      context.read<TaskProvider>().fetchStats();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Yakin ingin keluar?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Logout')),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<AuthProvider>().logout();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => const FilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final taskProv = context.watch<TaskProvider>();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                  hintText: 'Cari task...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                  filled: false,
                ),
                onChanged: (v) => context.read<TaskProvider>().setSearch(v),
              )
            : Text('Hi, ${auth.user?.fullName.split(' ').first ?? "User"} 👋'),
        actions: [
          // Tombol Search
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() => _showSearch = !_showSearch);
              if (!_showSearch) {
                _searchController.clear();
                context.read<TaskProvider>().setSearch('');
              }
            },
          ),
          // Tombol Filter
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: _showFilterSheet,
              ),
              if (taskProv.filterStatus != null || taskProv.filterPriority != null)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          // Tombol Logout
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<TaskProvider>().fetchTasks();
          await context.read<TaskProvider>().fetchStats();
        },
        child: CustomScrollView(
          slivers: [
            // ─── STATS CARD ───────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: StatsCard(stats: taskProv.stats),
              ),
            ),

            // ─── FILTER CHIPS AKTIF ───────────────────────
            if (taskProv.filterStatus != null || taskProv.filterPriority != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      const Text('Filter aktif: ',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                      if (taskProv.filterStatus != null)
                        _buildChip(Task.statusLabel(taskProv.filterStatus!)),
                      if (taskProv.filterPriority != null)
                        _buildChip(Task.priorityLabel(taskProv.filterPriority!)),
                      TextButton(
                        onPressed: () =>
                            context.read<TaskProvider>().clearFilter(),
                        child: const Text('Hapus filter',
                            style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ),

            // ─── JUDUL LIST ───────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tasks (${taskProv.tasks.length})',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),

            // ─── THREE-STATE BODY ─────────────────────────
            _buildTaskList(taskProv),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.push<bool>(
            context,
            SlideUpRoute(page: const AddTaskScreen()),
          );
          if (created == true && mounted) {
            context.read<TaskProvider>().fetchStats();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Task'),
        backgroundColor: const Color(0xFF4F46E5),
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildTaskList(TaskProvider taskProv) {
    // STATE: LOADING
    if (taskProv.state == LoadState.loading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // STATE: ERROR
    if (taskProv.state == LoadState.error) {
      return SliverFillRemaining(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  taskProv.errorMessage ?? 'Terjadi kesalahan',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => context.read<TaskProvider>().fetchTasks(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // STATE: LOADED tapi kosong
    if (taskProv.tasks.isEmpty) {
      return const SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('Belum ada task',
                  style: TextStyle(fontSize: 18, color: Colors.grey)),
              SizedBox(height: 8),
              Text('Tap tombol + untuk menambah task baru',
                  style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    // STATE: LOADED — tampilkan list
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => _buildTaskItem(context, index, taskProv),
          childCount: taskProv.tasks.length,
        ),
      ),
    );
  }

  // Helper build task item dengan AnimatedTaskCard
  Widget _buildTaskItem(BuildContext context, int index, TaskProvider taskProv) {
    final task = taskProv.tasks[index];
    return AnimatedTaskCard(
              task: task,
              index: index,
              onTap: () async {
                await Navigator.push(
                  context,
                  FadeScaleRoute(page: DetailScreen(task: task)),
                );
                context.read<TaskProvider>().fetchTasks();
                context.read<TaskProvider>().fetchStats();
              },
              onStatusChange: (newStatus) async {
                await context
                    .read<TaskProvider>()
                    .updateTaskStatus(task.id, newStatus);
              },
              onDelete: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Hapus Task'),
                    content: Text('Hapus "${task.title}"?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Batal')),
                      ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red),
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Hapus')),
                    ],
                  ),
                );
                if (confirm == true && mounted) {
                  await context.read<TaskProvider>().deleteTask(task.id);
                  context.read<TaskProvider>().fetchStats();
                }
              },
            );
  }

  Widget _buildChip(String label) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF4F46E5).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF4F46E5))),
    );
  }
}
