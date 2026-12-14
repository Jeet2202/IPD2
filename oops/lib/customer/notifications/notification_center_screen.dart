import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/notification_model.dart';
import '../../../services/notification_service.dart';
import '../../../utils/token_storage.dart';
import 'notification_preferences_screen.dart';
import '../../l10n/app_translations.dart';
import '../../shared/loaders/list_skeleton.dart';
import '../../widgets/app_loader.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({super.key});

  @override
  State<NotificationCenterScreen> createState() => _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<NotificationModel> _notifications = [];
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Booking', 'Communication', 'System'];
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _loadNotifications(isSilent: true);
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadNotifications({bool isSilent = false}) async {
    if (!mounted) return;
    if (!isSilent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final list = await NotificationService.instance.getNotifications();
      if (!mounted) return;
      setState(() {
        _notifications = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _markAsRead(NotificationModel notif, int index) async {
    if (notif.isRead) return;
    try {
      await NotificationService.instance.markAsRead(notif.id);
      if (mounted) {
        setState(() {
          _notifications[index] = NotificationModel(
            id: notif.id,
            title: notif.title,
            body: notif.body,
            type: notif.type,
            data: notif.data,
            createdAt: notif.createdAt,
            isRead: true,
          );
        });
      }
    } catch (e) {
      debugPrint('Failed to mark read: $e');
    }
  }

  Future<void> _markAllRead() async {
    try {
      await NotificationService.instance.markAllRead();
      _loadNotifications();
    } catch (e) {
      debugPrint('Failed to mark all read: $e');
    }
  }

  Future<void> _deleteNotification(String id) async {
    try {
      await NotificationService.instance.deleteNotification(id);
      if (mounted) {
        setState(() {
          _notifications.removeWhere((n) => n.id == id);
        });
      }
    } catch (e) {
      debugPrint('Failed to delete notification: $e');
    }
  }

  void _handleNotificationTap(NotificationModel notif, int index) {
    _markAsRead(notif, index);

    final data = notif.data;
    if (data != null && data.containsKey('booking_id')) {
      final bookingId = data['booking_id'];
      final role = TokenStorage.userRole;
      final route = role == 'worker' ? '/worker/jobs/details' : '/customer/booking/details';
      Navigator.of(context).pushNamed(
        route,
        arguments: {'booking_id': bookingId},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        centerTitle: true,
        title: Text('notifications'.tr(context),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.slate900,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(LucideIcons.settings, color: AppColors.slate500),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationPreferencesScreen()),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: Icon(LucideIcons.ellipsisVertical, color: AppColors.slate500),
            onSelected: (val) {
              if (val == 'read_all') _markAllRead();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'read_all',
                child: Text('mark_all_as_read'.tr(context)),
              ),
            ],
          ),
        ],
        iconTheme: const IconThemeData(color: AppColors.slate900),
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _filters.map((filter) {
            final isSelected = _selectedFilter == filter;
            return Padding(
              padding: EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(filter),
                selected: isSelected,
                selectedColor: AppColors.textPrimary.withOpacity(0.1),
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.slate500,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
                backgroundColor: AppColors.slate100,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                  ),
                ),
                onSelected: (selected) {
                  setState(() => _selectedFilter = filter);
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const ListSkeleton();
    }
    if (_errorMessage != null) {
      return Center(
        child: Text('Error: $_errorMessage', style: TextStyle(color: AppColors.error)),
      );
    }

    List<NotificationModel> filtered = _notifications;
    if (_selectedFilter != 'All') {
      filtered = _notifications.where((n) {
        if (_selectedFilter == 'Booking') return n.type == 'booking_status_update' || n.type == 'new_booking';
        if (_selectedFilter == 'Communication') return n.type == 'new_message' || n.type == 'new_media';
        if (_selectedFilter == 'System') return n.type == 'system' || n.type == 'promotional';
        return false;
      }).toList();
    }

    if (filtered.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadNotifications,
      color: AppColors.primary,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => SizedBox(height: 12),
        itemBuilder: (context, index) {
          final notif = filtered[index];
          return _buildNotificationCard(notif, index);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.bellOff, size: 64, color: AppColors.slate400),
          SizedBox(height: 16),
          Text('no_notifications_yet'.tr(context),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.slate700,
            ),
          ),
          SizedBox(height: 8),
          Text('${'when_you_get_notifications_they'.tr(context)}ll show up here.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.slate500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel notif, int index) {
    IconData icon;
    Color color;

    if (notif.type == 'booking_status_update' || notif.type == 'new_booking') {
      icon = LucideIcons.calendarDays;
      color = AppColors.primary; // Blue
    } else if (notif.type == 'new_message' || notif.type == 'new_media') {
      icon = LucideIcons.messageCircle;
      color = AppColors.success; // Green
    } else if (notif.type == 'system') {
      icon = LucideIcons.info;
      color = AppColors.warning; // Amber
    } else {
      icon = LucideIcons.bell;
      color = AppColors.slate500; // Slate
    }

    final formattedTime = DateFormat('MMM d, h:mm a').format(notif.createdAt.toLocal());

    return Dismissible(
      key: Key(notif.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _deleteNotification(notif.id),
      background: Container(
        padding: EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(LucideIcons.trash2, color: Colors.white),
      ),
      child: InkWell(
        onTap: () => _handleNotificationTap(notif, index),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: notif.isRead ? Colors.white : AppColors.green50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: notif.isRead ? AppColors.slate200 : AppColors.green300, width: 1),
            boxShadow: [
              if (!notif.isRead)
                BoxShadow(
                  color: AppColors.success.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            notif.title,
                            style: TextStyle(
                              fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.w700,
                              fontSize: 16,
                              color: AppColors.slate900,
                            ),
                          ),
                        ),
                        if (!notif.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      notif.body,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.slate600,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      formattedTime,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.slate400,
                        fontWeight: FontWeight.w500,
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
}
