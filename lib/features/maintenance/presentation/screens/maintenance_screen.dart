import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../widgets/ios_rounded_card.dart';
import '../../data/maintenance_repository.dart';
import '../../domain/maintenance_log_model.dart';

class MaintenanceScreen extends ConsumerWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(allMaintenanceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/maintenance/add'),
          ),
        ],
      ),
      body: tasksAsync.when(
        data: (tasks) {
          final overdue = tasks.where((t) => t.isOverdue).toList();
          final upcoming = tasks.where((t) => !t.isCompleted && !t.isOverdue).toList();
          final history = tasks.where((t) => t.isCompleted).toList()
            ..sort((a, b) => b.completedDate!.compareTo(a.completedDate!));

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              if (overdue.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('Overdue', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
                ),
                ...overdue.map((task) => _TaskCard(task: task, isOverdue: true)),
                const SizedBox(height: 16),
              ],
              
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text('Upcoming', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              if (upcoming.isEmpty) 
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('No upcoming maintenance scheduled.', style: TextStyle(color: Colors.grey)),
                ),
              ...upcoming.map((task) => _TaskCard(task: task)),
              
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text('History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              if (history.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('No completed tasks yet.', style: TextStyle(color: Colors.grey)),
                ),
              ...history.take(10).map((task) => _TaskCard(task: task, isHistory: true)), // Show last 10
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator.adaptive()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

class _TaskCard extends ConsumerWidget {
  final MaintenanceLogModel task;
  final bool isOverdue;
  final bool isHistory;

  const _TaskCard({required this.task, this.isOverdue = false, this.isHistory = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = isOverdue ? Colors.red : task.taskType.color;

    return IosRoundedCard(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(task.taskType.icon, color: color),
        ),
        title: Text(task.taskType.displayName, style: TextStyle(fontWeight: FontWeight.bold, color: isOverdue ? Colors.red : null)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              isHistory 
                ? 'Completed: ${DateFormat('MMM d, yyyy').format(task.completedDate!)}'
                : 'Due: ${DateFormat('MMM d • h:mm a').format(task.scheduledDate)}',
              style: TextStyle(color: isOverdue ? Colors.red.shade300 : Colors.grey, fontSize: 13),
            ),
            if (task.notes.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(task.notes, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
            ]
          ],
        ),
        trailing: isHistory
            ? const Icon(Icons.check_circle, color: Colors.green)
            : IconButton(
                icon: const Icon(Icons.circle_outlined),
                onPressed: () {
                  // Mark as completed
                  ref.read(maintenanceRepositoryProvider).markCompleted(task);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked as completed!')));
                },
              ),
        onTap: () {
          // Could open edit screen if not history
        },
      ),
    );
  }
}
