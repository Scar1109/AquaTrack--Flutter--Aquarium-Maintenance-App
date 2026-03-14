enum RecurrencePattern { none, daily, weekly, monthly }

class AlertReminderModel {
  final String id;
  final String pondId;
  final String userId;
  final String title;
  final String description;
  final DateTime scheduledTime;
  final bool isRecurring;
  final RecurrencePattern recurrencePattern;
  final bool isActive;

  AlertReminderModel({
    required this.id,
    required this.pondId,
    required this.userId,
    required this.title,
    required this.description,
    required this.scheduledTime,
    this.isRecurring = false,
    this.recurrencePattern = RecurrencePattern.none,
    this.isActive = true,
  });

  factory AlertReminderModel.fromMap(Map<String, dynamic> map, String id) {
    return AlertReminderModel(
      id: id,
      pondId: map['pondId'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      scheduledTime: map['scheduledTime'] != null ? DateTime.parse(map['scheduledTime'].toString()) : DateTime.now(),
      isRecurring: map['isRecurring'] ?? false,
      recurrencePattern: RecurrencePattern.values.firstWhere((e) => e.name == map['recurrencePattern'], orElse: () => RecurrencePattern.none),
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pondId': pondId,
      'userId': userId,
      'title': title,
      'description': description,
      'scheduledTime': scheduledTime.toIso8601String(),
      'isRecurring': isRecurring,
      'recurrencePattern': recurrencePattern.name,
      'isActive': isActive,
    };
  }
}
