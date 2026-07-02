import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../../models/notification_model.dart';
import '../../routes/app_routes.dart';
import '../../services/notification_store.dart';
import '../../theme/app_colors.dart';
import '../../utils/page_transitions.dart';
import 'notification_detail_screen.dart';

// Use AppColors.warning for promo-type notifications.

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _store = NotificationStore.instance;

  @override
  void initState() {
    super.initState();
    _store.notifications.addListener(_onChanged);
  }

  @override
  void dispose() {
    _store.notifications.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() => setState(() {});

  void _openDetail(NotificationModel notification) {
    _store.markAsRead(notification.id);
    Navigator.push(
      context,
      PageTransitions.smooth(
        NotificationDetailScreen(notificationId: notification.id),
        RouteSettings(
          name: AppRoutes.notificationDetail,
          arguments: notification.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = List<NotificationModel>.from(_store.notifications.value);
    final flatItems = _flattenGroups(_groupNotifications(items));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.dark,
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          'Notifications',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _store.unreadCount == 0 ? null : _store.markAllRead,
            child: Text(
              'Mark all read',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      body: flatItems.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Iconsax.notification,
                      size: 44,
                      color: AppColors.grey,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No notifications yet',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Appointment reminders and care updates will appear here.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: flatItems.length,
              itemBuilder: (context, index) {
                final entry = flatItems[index];
                if (entry.isHeader) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10, top: 8),
                    child: Text(
                      entry.header!,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.dark,
                      ),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _NotificationTile(
                    item: entry.notification!,
                    onTap: () => _openDetail(entry.notification!),
                  ),
                );
              },
            ),
    );
  }

  List<_NotificationListEntry> _flattenGroups(
    Map<String, List<NotificationModel>> groups,
  ) {
    final flat = <_NotificationListEntry>[];
    for (final group in groups.entries) {
      flat.add(_NotificationListEntry.header(group.key));
      for (final item in group.value) {
        flat.add(_NotificationListEntry.item(item));
      }
    }
    return flat;
  }

  Map<String, List<NotificationModel>> _groupNotifications(
    List<NotificationModel> items,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final weekStart = today.subtract(const Duration(days: 7));

    final todayItems = <NotificationModel>[];
    final yesterdayItems = <NotificationModel>[];
    final earlierItems = <NotificationModel>[];

    for (final item in items) {
      final date = DateTime(
        item.timestamp.year,
        item.timestamp.month,
        item.timestamp.day,
      );
      if (!date.isBefore(today)) {
        todayItems.add(item);
      } else if (!date.isBefore(yesterday)) {
        yesterdayItems.add(item);
      } else if (!date.isBefore(weekStart)) {
        earlierItems.add(item);
      } else {
        earlierItems.add(item);
      }
    }

    final groups = <String, List<NotificationModel>>{};
    if (todayItems.isNotEmpty) groups['Today'] = todayItems;
    if (yesterdayItems.isNotEmpty) groups['Yesterday'] = yesterdayItems;
    if (earlierItems.isNotEmpty) groups['Earlier this week'] = earlierItems;
    return groups;
  }
}

class _NotificationListEntry {
  const _NotificationListEntry._({
    this.header,
    this.notification,
  });

  factory _NotificationListEntry.header(String title) {
    return _NotificationListEntry._(header: title);
  }

  factory _NotificationListEntry.item(NotificationModel model) {
    return _NotificationListEntry._(notification: model);
  }

  final String? header;
  final NotificationModel? notification;

  bool get isHeader => header != null;
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final NotificationModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconData = _iconForType(item.type);
    final iconColor = _colorForType(item.type);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: item.isRead
                ? AppColors.white
                : AppColors.lightBlue.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.lightBlue),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!item.isRead)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6, right: 8),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(iconData, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight:
                            item.isRead ? FontWeight.w500 : FontWeight.w700,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.preview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.grey,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatTimestamp(item.timestamp),
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.grey.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.appointment:
        return Iconsax.calendar;
      case NotificationType.promo:
        return Iconsax.gift;
      case NotificationType.healthTip:
        return Iconsax.health;
    }
  }

  static Color _colorForType(NotificationType type) {
    switch (type) {
      case NotificationType.appointment:
        return AppColors.primary;
      case NotificationType.promo:
        return AppColors.warning;
      case NotificationType.healthTip:
        return AppColors.green;
    }
  }

  static String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }
}
