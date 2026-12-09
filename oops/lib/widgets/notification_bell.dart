import 'package:oops/widgets/lucide_3d.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/in_app_notification_service.dart';
import '../utils/token_storage.dart';
import '../app/theme/app_colors.dart';

class NotificationBell extends StatefulWidget {
  final VoidCallback? onBellPressed; // Usually navigates to NotificationCenter
  final Color? iconColor;
  final double? iconSize;

  /// Optional full-colour image shown instead of the line icon (worker app).
  final String? imageAsset;

  const NotificationBell({
    super.key, 
    this.onBellPressed,
    this.iconColor,
    this.iconSize,
    this.imageAsset,
  });

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  int _unreadCount = 0;
  bool _isLoading = true;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    InAppNotificationService.instance.startPolling();
    _fetchUnreadCount();
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _fetchUnreadCount(isSilent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchUnreadCount({bool isSilent = false}) async {
    if (!mounted) return;
    if (!isSilent) setState(() => _isLoading = true);
    try {
      final count = await NotificationService.instance.getUnreadCount();
      if (mounted) {
        setState(() {
          _unreadCount = count;
        });
      }
    } catch (e) {
      debugPrint('Failed to fetch unread count: $e');
    } finally {
      if (mounted && !isSilent) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: widget.imageAsset != null
              ? Lucide3D.asset(widget.imageAsset!,
                  width: widget.iconSize ?? 30.0, height: widget.iconSize ?? 30.0)
              : Icon(
                  LucideIcons.bell,
                  color: widget.iconColor ?? Colors.black87,
                  size: widget.iconSize ?? 24.0,
                ),
          onPressed: () async {
            if (widget.onBellPressed != null) {
              widget.onBellPressed!();
            } else {
              final targetRoute = TokenStorage.userRole == 'worker'
                  ? '/worker/notifications'
                  : '/customer/notifications';
              await Navigator.of(context).pushNamed(targetRoute);
              _fetchUnreadCount(); // Refresh after coming back
            }
          },
        ),
        if (!_isLoading && _unreadCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                _unreadCount > 99 ? '99+' : '$_unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
