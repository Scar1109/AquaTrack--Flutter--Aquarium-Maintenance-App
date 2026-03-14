import 'package:flutter/material.dart';

enum TaskType { 
  water_change, 
  filter_cleaning, 
  dosing, 
  medication, 
  equipment_replacement, 
  other 
}

extension TaskTypeExt on TaskType {
  String get displayName {
    return name.replaceAll('_', ' ').split(' ').map((str) => str[0].toUpperCase() + str.substring(1)).join(' ');
  }

  IconData get icon {
    switch (this) {
      case TaskType.water_change: return Icons.water_drop;
      case TaskType.filter_cleaning: return Icons.filter_alt;
      case TaskType.dosing: return Icons.medication_liquid;
      case TaskType.medication: return Icons.medical_services;
      case TaskType.equipment_replacement: return Icons.build;
      default: return Icons.task_alt;
    }
  }

  Color get color {
    switch (this) {
      case TaskType.water_change: return Colors.blue;
      case TaskType.filter_cleaning: return Colors.purple;
      case TaskType.dosing: return Colors.green;
      case TaskType.medication: return Colors.red;
      case TaskType.equipment_replacement: return Colors.orange;
      default: return Colors.grey;
    }
  }
}

enum RecurrenceFrequency { none, daily, weekly, monthly }

class MaintenanceLogModel {
  final String id;
  final String pondId;
  final String userId;
  final DateTime scheduledDate;
  final TaskType taskType;
  final String notes;
  final bool isCompleted;
  final DateTime? completedDate;
  final RecurrenceFrequency recurrence;
  final int? reminderId;

  MaintenanceLogModel({
    required this.id,
    required this.pondId,
    required this.userId,
    required this.scheduledDate,
    required this.taskType,
    required this.notes,
    this.isCompleted = false,
    this.completedDate,
    this.recurrence = RecurrenceFrequency.none,
    this.reminderId,
  });

  bool get isOverdue => !isCompleted && scheduledDate.isBefore(DateTime.now());

  MaintenanceLogModel copyWith({
    String? id,
    String? pondId,
    String? userId,
    DateTime? scheduledDate,
    TaskType? taskType,
    String? notes,
    bool? isCompleted,
    DateTime? completedDate,
    RecurrenceFrequency? recurrence,
    int? reminderId,
  }) {
    return MaintenanceLogModel(
      id: id ?? this.id,
      pondId: pondId ?? this.pondId,
      userId: userId ?? this.userId,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      taskType: taskType ?? this.taskType,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      completedDate: completedDate ?? this.completedDate,
      recurrence: recurrence ?? this.recurrence,
      reminderId: reminderId ?? this.reminderId,
    );
  }

  factory MaintenanceLogModel.fromMap(Map<String, dynamic> map, String id) {
    return MaintenanceLogModel(
      id: id,
      pondId: map['pondId'] ?? '',
      userId: map['userId'] ?? '',
      scheduledDate: map['scheduledDate'] != null ? DateTime.parse(map['scheduledDate'].toString()) : DateTime.now(),
      taskType: TaskType.values.firstWhere((e) => e.name == map['taskType'], orElse: () => TaskType.other),
      notes: map['notes'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
      completedDate: map['completedDate'] != null ? DateTime.parse(map['completedDate'].toString()) : null,
      recurrence: RecurrenceFrequency.values.firstWhere((e) => e.name == map['recurrence'], orElse: () => RecurrenceFrequency.none),
      reminderId: map['reminderId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pondId': pondId,
      'userId': userId,
      'scheduledDate': scheduledDate.toIso8601String(),
      'taskType': taskType.name,
      'notes': notes,
      'isCompleted': isCompleted,
      'completedDate': completedDate?.toIso8601String(),
      'recurrence': recurrence.name,
      'reminderId': reminderId,
    };
  }
}
