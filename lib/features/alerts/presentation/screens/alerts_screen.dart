import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../widgets/ios_rounded_card.dart';
import '../../data/alert_service.dart';
import '../../../ponds/data/pond_repository.dart';
import '../../../water_testing/data/water_test_repository.dart';
import '../../../maintenance/data/maintenance_repository.dart';

import '../../../water_testing/domain/water_test_log_model.dart';
import '../../../maintenance/domain/maintenance_log_model.dart';

final allWaterTestsProvider = StreamProvider<List<WaterTestLogModel>>((ref) {
  return ref.watch(waterTestRepositoryProvider).watchAllWaterTests();
});

// Provider that aggregates all data to generate active alerts
final activeAlertsProvider = Provider<AsyncValue<List<AlertItem>>>((ref) {
  final pondsAsync = ref.watch(pondsProvider);
  final testsAsync = ref.watch(allWaterTestsProvider);
  final maintAsync = ref.watch(allMaintenanceProvider);

  if (pondsAsync is AsyncLoading || testsAsync is AsyncLoading || maintAsync is AsyncLoading) {
    return const AsyncValue.loading();
  }

  if (pondsAsync.hasError) return AsyncValue.error(pondsAsync.error!, pondsAsync.stackTrace!);
  if (testsAsync.hasError) return AsyncValue.error(testsAsync.error!, testsAsync.stackTrace!);
  if (maintAsync.hasError) return AsyncValue.error(maintAsync.error!, maintAsync.stackTrace!);

  final alerts = AlertGeneratorService.generateAlerts(
    ponds: pondsAsync.value ?? [],
    waterTests: testsAsync.value ?? [],
    maintenanceLogs: maintAsync.value ?? [],
  );
  
  return AsyncValue.data(alerts);
});

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(activeAlertsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Active Alerts')),
      body: alertsAsync.when(
        data: (alerts) {
          if (alerts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 64, color: Colors.green.shade300),
                  const SizedBox(height: 16),
                  const Text('All Clear!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const Text('No active alerts across your ponds.', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 16),
            itemCount: alerts.length,
            itemBuilder: (context, index) {
              return AlertCard(alert: alerts[index]);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator.adaptive()),
        error: (e, st) => Center(child: Text('Error analyzing alerts: $e')),
      ),
    );
  }
}

class AlertCard extends StatelessWidget {
  final AlertItem alert;
  const AlertCard({super.key, required this.alert});

  Color _getSeverityColor() {
    switch (alert.severity) {
      case AlertSeverity.critical: return Colors.red;
      case AlertSeverity.warning: return Colors.orange;
      case AlertSeverity.info: return Colors.blue;
    }
  }

  IconData _getSeverityIcon() {
    switch (alert.severity) {
      case AlertSeverity.critical: return Icons.error;
      case AlertSeverity.warning: return Icons.warning;
      case AlertSeverity.info: return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getSeverityColor();

    return IosRoundedCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(_getSeverityIcon(), color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(alert.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: color)),
                    ),
                    Text(
                      DateFormat('MMM d').format(alert.timestamp),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Pond: ${alert.pondName}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 4),
                Text(alert.message),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
