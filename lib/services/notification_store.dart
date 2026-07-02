import 'package:flutter/foundation.dart';

import '../data/dummy_notifications.dart';
import '../models/notification_model.dart';

class NotificationStore {
  NotificationStore._();

  static final NotificationStore instance = NotificationStore._();

  final ValueNotifier<List<NotificationModel>> notifications =
      ValueNotifier<List<NotificationModel>>(
    DummyNotifications.initial
        .map(
          (n) => NotificationModel(
            id: n.id,
            title: n.title,
            body: n.body,
            preview: n.preview,
            type: n.type,
            timestamp: n.timestamp,
            isRead: n.isRead,
            relatedId: n.relatedId,
          ),
        )
        .toList(),
  );

  int get unreadCount =>
      notifications.value.where((notification) => !notification.isRead).length;

  NotificationModel? findById(String id) {
    try {
      return notifications.value.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  void markAsRead(String id) {
    final index = notifications.value.indexWhere((n) => n.id == id);
    if (index == -1 || notifications.value[index].isRead) return;
    final updated = List<NotificationModel>.from(notifications.value);
    updated[index] = updated[index].copyWith(isRead: true);
    notifications.value = updated;
  }

  void markAllRead() {
    final updated = notifications.value
        .map((n) => n.isRead ? n : n.copyWith(isRead: true))
        .toList();
    notifications.value = updated;
  }
}
