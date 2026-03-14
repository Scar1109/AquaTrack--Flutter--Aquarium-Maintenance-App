import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../pond_builder/domain/pond_model.dart';
import '../../water_testing/domain/water_test_log_model.dart';
import '../../maintenance/domain/maintenance_log_model.dart';

enum AlertSeverity { info, warning, critical }

class AlertItem {
  final String id;
  final String pondId;
  final String pondName;
  final String title;
  final String message;
  final AlertSeverity severity;
  final DateTime timestamp;

  AlertItem({
    required this.id,
    required this.pondId,
    required this.pondName,
    required this.title,
    required this.message,
    required this.severity,
    required this.timestamp,
  });
}

// A service that processes real-time states and generates dynamic alerts
class AlertGeneratorService {
  static List<AlertItem> generateAlerts({
    required List<PondModel> ponds,
    required List<WaterTestLogModel> waterTests,
    required List<MaintenanceLogModel> maintenanceLogs,
  }) {
    final List<AlertItem> alerts = [];
    final now = DateTime.now();

    for (final pond in ponds) {
      final pondTests = waterTests.where((t) => t.pondId == pond.id).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      
      final pondMaintenance = maintenanceLogs.where((m) => m.pondId == pond.id).toList();

      // 1. Check Overdue Maintenance
      for (final maint in pondMaintenance.where((m) => m.isOverdue)) {
        alerts.add(AlertItem(
          id: 'maint_${maint.id}',
          pondId: pond.id,
          pondName: pond.name,
          title: 'Maintenance Overdue',
          message: '${maint.taskType.displayName} was due on ${maint.scheduledDate.toString().split(' ')[0]}',
          severity: AlertSeverity.warning,
          timestamp: maint.scheduledDate,
        ));
      }

      if (pondTests.isEmpty) {
        alerts.add(AlertItem(
          id: 'notest_${pond.id}',
          pondId: pond.id,
          pondName: pond.name,
          title: 'No Water Tests',
          message: 'You have never recorded a water test for this pond.',
          severity: AlertSeverity.info,
          timestamp: now,
        ));
        continue;
      }

      final latestTest = pondTests.first;

      // 2. Check Test Frequency
      if (now.difference(latestTest.timestamp).inDays >= pond.maxDaysWithoutTest) {
        alerts.add(AlertItem(
          id: 'test_late_${pond.id}',
          pondId: pond.id,
          pondName: pond.name,
          title: 'Water Test Reminder',
          message: 'It has been ${now.difference(latestTest.timestamp).inDays} days since the last water test.',
          severity: AlertSeverity.info,
          timestamp: latestTest.timestamp,
        ));
      }

      // 3. Evaluate Parameters against Thresholds
      if (latestTest.ammonia != null && latestTest.ammonia! > pond.maxAmmonia) {
        alerts.add(AlertItem(
          id: 'nh3_${latestTest.id}',
          pondId: pond.id,
          pondName: pond.name,
          title: 'Critical Ammonia Spike',
          message: 'Ammonia is ${latestTest.ammonia} ppm (Threshold: ${pond.maxAmmonia})',
          severity: AlertSeverity.critical,
          timestamp: latestTest.timestamp,
        ));
      }

      if (latestTest.nitrate != null && latestTest.nitrate! > pond.maxNitrate) {
        alerts.add(AlertItem(
          id: 'no3_${latestTest.id}',
          pondId: pond.id,
          pondName: pond.name,
          title: 'High Nitrate Warning',
          message: 'Nitrate is ${latestTest.nitrate} ppm (Threshold: ${pond.maxNitrate})',
          severity: AlertSeverity.warning,
          timestamp: latestTest.timestamp,
        ));
      }
      
      if (latestTest.temperature != null && 
         (latestTest.temperature! < pond.minTemp || latestTest.temperature! > pond.maxTemp)) {
        alerts.add(AlertItem(
          id: 'temp_${latestTest.id}',
          pondId: pond.id,
          pondName: pond.name,
          title: 'Temperature Out of Bounds',
          message: 'Temp is ${latestTest.temperature}°C (Safe range: ${pond.minTemp}-${pond.maxTemp}°C)',
          severity: AlertSeverity.warning,
          timestamp: latestTest.timestamp,
        ));
      }
    }

    // Sort alerts by severity (critical first) then chronological
    alerts.sort((a, b) {
      if (a.severity == b.severity) return b.timestamp.compareTo(a.timestamp);
      return b.severity.index.compareTo(a.severity.index);
    });

    return alerts;
  }
}
