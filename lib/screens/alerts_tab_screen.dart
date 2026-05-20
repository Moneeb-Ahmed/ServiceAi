import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/booking_provider.dart';
import '../models/alert_model.dart';

class AlertsTabScreen extends StatefulWidget {
  final bool isActive;
  const AlertsTabScreen({super.key, this.isActive = false});

  @override
  State<AlertsTabScreen> createState() => _AlertsTabScreenState();
}

class _AlertsTabScreenState extends State<AlertsTabScreen> {
  final Set<String> _newAlertIds = {};

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      final alerts = context.read<BookingProvider>().myAlerts;
      for (var alert in alerts) {
        if (alert.isNew) {
          _newAlertIds.add('${alert.title}_${alert.time}');
        }
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<BookingProvider>().markAllAlertsAsRead();
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant AlertsTabScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      final alerts = context.read<BookingProvider>().myAlerts;
      _newAlertIds.clear();
      for (var alert in alerts) {
        if (alert.isNew) {
          _newAlertIds.add('${alert.title}_${alert.time}');
        }
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<BookingProvider>().markAllAlertsAsRead();
        }
      });
    }
  }

  String _getGroupHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final compareDate = DateTime(date.year, date.month, date.day);

    if (compareDate == today) {
      return 'Today';
    } else if (compareDate == yesterday) {
      return 'Yesterday';
    } else {
      final difference = today.difference(compareDate).inDays;
      if (difference < 7 && difference > 0) {
        switch (date.weekday) {
          case DateTime.monday:
            return 'Monday';
          case DateTime.tuesday:
            return 'Tuesday';
          case DateTime.wednesday:
            return 'Wednesday';
          case DateTime.thursday:
            return 'Thursday';
          case DateTime.friday:
            return 'Friday';
          case DateTime.saturday:
            return 'Saturday';
          case DateTime.sunday:
            return 'Sunday';
        }
      }
      
      final months = [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final alerts = provider.myAlerts;
    final colors = Theme.of(context).colorScheme;

    if (widget.isActive) {
      bool hasNew = false;
      for (var alert in alerts) {
        if (alert.isNew) {
          _newAlertIds.add('${alert.title}_${alert.time}');
          hasNew = true;
        }
      }
      if (hasNew) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.read<BookingProvider>().markAllAlertsAsRead();
          }
        });
      }
    }

    // Process list to group by date headers
    final List<dynamic> listItems = [];
    String? currentHeader;
    for (var alert in alerts) {
      final header = _getGroupHeader(alert.createdAt);
      if (header != currentHeader) {
        currentHeader = header;
        listItems.add(header);
      }
      listItems.add(alert);
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: alerts.isNotEmpty ? 64.0 : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Notifications',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w900,
                fontSize: 20,
                letterSpacing: -0.6,
              ),
            ),
            if (alerts.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Swipe to remove the notification.',
                style: TextStyle(
                  color: colors.onSurfaceVariant.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: alerts.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: colors.primary.withOpacity(0.06),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        color: colors.primary,
                        size: 38,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'All caught up',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You will see notifications here when there are updates on your bookings or active services.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 0, bottom: 12),
              itemCount: listItems.length,
              itemBuilder: (context, i) {
                final item = listItems[i];
                if (item is String) {
                  return _dateHeader(item, colors, isFirst: i == 0);
                }

                final alert = item as AlertModel;
                IconData icon;
                Color color;

                switch (alert.type) {
                  case 'success':
                    icon = Icons.check_circle_outline_rounded;
                    color = colors.primary;
                    break;
                  case 'warning':
                    icon = Icons.access_time_rounded;
                    color = const Color(0xFFFFB020);
                    break;
                  default:
                    icon = Icons.info_outline_rounded;
                    color = colors.primary;
                }

                final alertKey = alert.id ?? '${alert.title}_${alert.time}_${alert.createdAt.millisecondsSinceEpoch}';

                return Dismissible(
                  key: Key(alertKey),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) {
                    provider.deleteAlert(alert);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Notification dismissed'),
                        action: SnackBarAction(
                          label: 'Undo',
                          textColor: colors.primaryContainer,
                          onPressed: () {
                            provider.addAlert(alert);
                          },
                        ),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  },
                  background: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: colors.error.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.centerRight,
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  child: _alertTile(
                    colors: colors,
                    icon: icon,
                    color: color,
                    alert: alert,
                    isNew: _newAlertIds.contains('${alert.title}_${alert.time}'),
                  ),
                );
              },
            ),
    );
  }

  Widget _dateHeader(String text, ColorScheme colors, {bool isFirst = false}) {
    return Padding(
      padding: EdgeInsets.only(
        top: isFirst ? 4 : 14,
        bottom: 10,
      ),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: colors.border.withOpacity(0.4),
              thickness: 0.8,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              text,
              style: TextStyle(
                color: colors.onSurfaceVariant.withOpacity(0.6),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: colors.border.withOpacity(0.4),
              thickness: 0.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _alertTile({
    required ColorScheme colors,
    required IconData icon,
    required Color color,
    required AlertModel alert,
    bool isNew = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border.withOpacity(0.5), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon container
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            // Text details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          alert.title,
                          style: TextStyle(
                            fontWeight: isNew ? FontWeight.bold : FontWeight.w600,
                            fontSize: 13.5,
                            color: colors.onSurface,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          Text(
                            alert.time,
                            style: TextStyle(
                              color: colors.onSurfaceVariant.withOpacity(0.8),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (isNew) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: colors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    alert.subtitle,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
