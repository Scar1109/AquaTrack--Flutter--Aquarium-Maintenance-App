import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/local_notification_service.dart';
import '../domain/maintenance_log_model.dart';

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>((ref) {
  return MaintenanceRepository(
    firestore: FirebaseFirestore.instance,
    notificationService: LocalNotificationService(),
  );
});

final allMaintenanceProvider = StreamProvider<List<MaintenanceLogModel>>((ref) {
  return ref.watch(maintenanceRepositoryProvider).watchAllMaintenance();
});

class MaintenanceRepository {
  final FirebaseFirestore _firestore;
  final LocalNotificationService _notificationService;

  MaintenanceRepository({
    required FirebaseFirestore firestore,
    required LocalNotificationService notificationService,
  })  : _firestore = firestore,
        _notificationService = notificationService;

  CollectionReference<Map<String, dynamic>> get _logsRef => _firestore.collection('maintenance_logs');

  Stream<List<MaintenanceLogModel>> watchAllMaintenance() {
    return _logsRef
        .where('userId', isEqualTo: 'user1') // Placeholder
        .orderBy('scheduledDate', descending: false)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MaintenanceLogModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addOrUpdateTask(MaintenanceLogModel task) async {
    int? notificationId = task.reminderId;

    // Schedule notification if uncompleted and in the future
    if (!task.isCompleted && task.scheduledDate.isAfter(DateTime.now())) {
      notificationId = await _notificationService.scheduleMaintenanceReminder(
        existingId: task.reminderId,
        title: 'Maintenance Due: ${task.taskType.displayName}',
        body: task.notes.isNotEmpty ? task.notes : 'Time to check your pond!',
        scheduledDate: task.scheduledDate,
        isRecurring: task.recurrence != RecurrenceFrequency.none,
      );
    } else if (task.isCompleted && task.reminderId != null) {
      // Cancel reminder if marked complete
      await _notificationService.cancelReminder(task.reminderId!);
      notificationId = null;
    }

    final taskToSave = task.copyWith(reminderId: notificationId);

    await _logsRef.doc(taskToSave.id).set(taskToSave.toMap());
  }

  Future<void> deleteTask(String taskId, int? reminderId) async {
    if (reminderId != null) {
      await _notificationService.cancelReminder(reminderId);
    }
    await _logsRef.doc(taskId).delete();
  }

  Future<void> markCompleted(MaintenanceLogModel task) async {
    // If complete and recurring -> Generate the next occurrence and mark this one complete
    if (task.recurrence != RecurrenceFrequency.none) {
      DateTime nextDate = task.scheduledDate;
      if (task.recurrence == RecurrenceFrequency.daily) nextDate = nextDate.add(const Duration(days: 1));
      if (task.recurrence == RecurrenceFrequency.weekly) nextDate = nextDate.add(const Duration(days: 7));
      if (task.recurrence == RecurrenceFrequency.monthly) nextDate = DateTime(nextDate.year, nextDate.month + 1, nextDate.day);

      // Create new future task
      final newTask = MaintenanceLogModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        pondId: task.pondId,
        userId: task.userId,
        scheduledDate: nextDate,
        taskType: task.taskType,
        notes: task.notes,
        recurrence: task.recurrence,
      );
      await addOrUpdateTask(newTask);
    }

    // Mark current complete
    final currentCompleted = task.copyWith(
      isCompleted: true,
      completedDate: DateTime.now(),
      reminderId: null, // Wipe notification since completed
    );
    await addOrUpdateTask(currentCompleted);
  }
}
