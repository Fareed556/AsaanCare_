enum NotificationType { appointment, promo, healthTip }

class NotificationModel {
  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.preview,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.relatedId,
  });

  final String id;
  final String title;
  final String body;
  final String preview;
  final NotificationType type;
  final DateTime timestamp;
  bool isRead;
  final String? relatedId;

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    String? preview,
    NotificationType? type,
    DateTime? timestamp,
    bool? isRead,
    String? relatedId,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      preview: preview ?? this.preview,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      relatedId: relatedId ?? this.relatedId,
    );
  }
}
