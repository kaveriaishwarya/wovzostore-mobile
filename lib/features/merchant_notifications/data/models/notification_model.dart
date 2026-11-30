class NotificationModel {
  final String id;
  final String recipientId;
  final String subject;
  final String body;
  final int priority;
  final bool isRead;
  final DateTime? readAtUtc;
  final String? eventType;
  final String? referenceType;
  final String? referenceId;
  final String? referenceNumber;
  final String? actionUrl;
  final DateTime createdAtUtc;

  const NotificationModel({
    required this.id,
    required this.recipientId,
    required this.subject,
    required this.body,
    this.priority = 1,
    required this.isRead,
    this.readAtUtc,
    this.eventType,
    this.referenceType,
    this.referenceId,
    this.referenceNumber,
    this.actionUrl,
    required this.createdAtUtc,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final rawPriority = json['priority'];
    int parsedPriority = 1;
    if (rawPriority is int) {
      parsedPriority = rawPriority;
    } else if (rawPriority is String) {
      parsedPriority = int.tryParse(rawPriority) ?? 1;
    }

    return NotificationModel(
      id: json['id']?.toString() ?? '',
      recipientId: json['recipientId']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      priority: parsedPriority,
      isRead: json['isRead'] is bool ? json['isRead'] as bool : false,
      readAtUtc: json['readAtUtc'] != null
          ? DateTime.tryParse(json['readAtUtc'].toString())
          : null,
      eventType: json['eventType']?.toString(),
      referenceType: json['referenceType']?.toString(),
      referenceId: json['referenceId']?.toString(),
      referenceNumber: json['referenceNumber']?.toString(),
      actionUrl: json['actionUrl']?.toString(),
      createdAtUtc: DateTime.tryParse(json['createdAtUtc']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  NotificationModel copyWith({
    bool? isRead,
    DateTime? readAtUtc,
  }) {
    return NotificationModel(
      id: id,
      recipientId: recipientId,
      subject: subject,
      body: body,
      priority: priority,
      isRead: isRead ?? this.isRead,
      readAtUtc: readAtUtc ?? this.readAtUtc,
      eventType: eventType,
      referenceType: referenceType,
      referenceId: referenceId,
      referenceNumber: referenceNumber,
      actionUrl: actionUrl,
      createdAtUtc: createdAtUtc,
    );
  }
}
