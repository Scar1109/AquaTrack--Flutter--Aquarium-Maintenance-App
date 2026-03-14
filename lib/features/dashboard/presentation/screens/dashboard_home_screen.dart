import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../widgets/ios_rounded_card.dart';
import '../../../ponds/data/pond_repository.dart';
import '../../../maintenance/data/maintenance_repository.dart';
import '../../../maintenance/domain/maintenance_log_model.dart';
import '../../../alerts/data/alert_service.dart';
import '../../../alerts/presentation/screens/alerts_screen.dart';

class DashboardHomeScreen extends ConsumerWidget {
  const DashboardHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pondsAsync = ref.watch(pondsProvider);
    final maintAsync = ref.watch(allMaintenanceProvider);
    final alertsAsync = ref.watch(activeAlertsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AquaTrack'),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_none),
                if (alertsAsync.asData?.value.isNotEmpty ?? false)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      constraints: const BoxConstraints(minWidth: 12, minHeight: 12),
                      child: Text(
                        '${alertsAsync.value!.length}',
                        style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
              ],
            ),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertsScreen()));
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(pondsProvider);
            ref.invalidate(allMaintenanceProvider);
            ref.invalidate(activeAlertsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Overview', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 16),
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: IosRoundedCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Ponds', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
                                Icon(Icons.water, color: Colors.blue),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              pondsAsync.when(
                                data: (p) => p.length.toString(),
                                loading: () => '-',
                                error: (_, __) => '!',
                              ),
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: IosRoundedCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Alerts', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
                                Icon(Icons.error_outline, color: Colors.red),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              alertsAsync.when(
                                data: (a) => a.length.toString(),
                                loading: () => '-',
                                error: (_, __) => '!',
                              ),
                              style: TextStyle(
                                fontSize: 28, 
                                fontWeight: FontWeight.bold,
                                color: (alertsAsync.asData?.value.isNotEmpty ?? false) ? Colors.red : null
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Upcoming Maintenance', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),

              maintAsync.when(
                data: (tasks) {
                  final upcoming = tasks.where((t) => !t.isCompleted).take(3).toList();
                  
                  if (upcoming.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: IosRoundedCard(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Text('You are all caught up!', style: TextStyle(color: Colors.grey)),
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: upcoming.map((task) {
                      final isOverdue = task.isOverdue;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: IosRoundedCard(
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isOverdue ? Colors.red.withOpacity(0.1) : task.taskType.color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(task.taskType.icon, color: isOverdue ? Colors.red : task.taskType.color),
                            ),
                            title: Text(
                              task.taskType.displayName, 
                              style: TextStyle(fontWeight: FontWeight.bold, color: isOverdue ? Colors.red : null)
                            ),
                            subtitle: Text(
                              isOverdue 
                                ? 'Overdue since ${DateFormat('MMM d').format(task.scheduledDate)}'
                                : 'Due ${DateFormat('MMM d').format(task.scheduledDate)}',
                              style: TextStyle(color: isOverdue ? Colors.red.shade300 : Colors.grey)
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/maintenance'),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator.adaptive()),
                error: (e, st) => const Center(child: Text('Failed to load upcoming tasks')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
