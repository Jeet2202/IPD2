// File: lib/customer/quotations/quotation_history_timeline_screen.dart

import '../../utils/extensions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../models/quotation_model.dart';
import '../../services/quotation_service.dart';
import '../../l10n/app_translations.dart';
import '../../widgets/app_loader.dart';

class QuotationHistoryTimelineScreen extends StatefulWidget {
  final String quotationId;
  final String bookingNumber;
  final bool isCustomer;

  const QuotationHistoryTimelineScreen({
    super.key,
    required this.quotationId,
    required this.bookingNumber,
    this.isCustomer = true,
  });

  @override
  State<QuotationHistoryTimelineScreen> createState() =>
      _QuotationHistoryTimelineScreenState();
}

class _QuotationHistoryTimelineScreenState
    extends State<QuotationHistoryTimelineScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<QuotationHistoryLogItem> _logs = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await QuotationService.instance.fetchQuotationHistory(
        widget.quotationId,
        isCustomer: widget.isCustomer,
      );
      if (!mounted) return;
      setState(() {
        _logs = list;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('audit_trail_history'.tr(context),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.slate900,
              ),
            ),
            Text(
              'Ref: ${widget.bookingNumber}',
              style: TextStyle(fontSize: 11, color: AppColors.slate500),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadHistory,
          color: AppColors.primary,
          child: _isLoading
              ? const AppLoader()
              : _errorMessage != null
                  ? _buildErrorView()
                  : _logs.isEmpty
                      ? _buildEmptyView()
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.0,
                            vertical: 24.0,
                          ),
                          itemCount: _logs.length,
                          itemBuilder: (context, index) {
                            final log = _logs[index];
                            final isFirst = index == 0;
                            final isLast = index == _logs.length - 1;
                            return _buildTimelineTile(log, isFirst, isLast);
                          },
                        ),
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.7,
        alignment: Alignment.center,
        padding: EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.circleAlert,
                size: 56, color: AppColors.errorDark),
            SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.slate500),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadHistory,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text('retry'.tr(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.7,
        alignment: Alignment.center,
        padding: EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.history, size: 64, color: AppColors.slate400),
            SizedBox(height: 16),
            Text('no_history_events_found'.tr(context),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.slate900,
              ),
            ),
            SizedBox(height: 8),
            Text('audit_log_entries_for_this'.tr(context),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.slate500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineTile(
      QuotationHistoryLogItem log, bool isFirst, bool isLast) {
    final eventStyle = _getEventStyle(log.eventType);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline Node & Line Column
          Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: eventStyle.bgColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: eventStyle.fgColor, width: 2),
                ),
                child: Icon(
                  eventStyle.icon,
                  size: 18,
                  color: eventStyle.fgColor,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.slate300,
                  ),
                ),
            ],
          ),

          SizedBox(width: 14),

          // Event Card Box
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: 20),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.slate200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Actor Badge Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        eventStyle.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.slate900,
                        ),
                      ),
                      _buildActorBadge(log.actorRole),
                    ],
                  ),

                  SizedBox(height: 6),

                  // Timestamp text
                  Text(
                    _formatTimestamp(log.createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate500,
                    ),
                  ),

                  if (log.previousStatus != null ||
                      log.newStatus.isNotEmpty) ...[
                    SizedBox(height: 10),
                    Row(
                      children: [
                        if (log.previousStatus != null) ...[
                          _buildStatusPill(log.previousStatus!, isOld: true),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(LucideIcons.arrowRight,
                                size: 14, color: AppColors.slate400),
                          ),
                        ],
                        _buildStatusPill(log.newStatus, isOld: false),
                      ],
                    ),
                  ],

                  if (log.notes != null && log.notes!.isNotEmpty) ...[
                    SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.slate100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        log.notes!,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.slate700,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActorBadge(String role) {
    final isCustomer = role == 'customer';
    final isWorker = role == 'worker';

    final label = isCustomer
        ? 'Customer'
        : isWorker
            ? 'Worker'
            : 'Admin';

    final bg = isCustomer
        ? AppColors.primarySurface
        : isWorker
            ? AppColors.green50
            : AppColors.aiSurface;

    final fg = isCustomer
        ? AppColors.primary
        : isWorker
            ? AppColors.green800
            : AppColors.violet600;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }

  Widget _buildStatusPill(String status, {required bool isOld}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isOld ? AppColors.slate200 : AppColors.sky100,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.humanized,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: isOld ? AppColors.slate500 : AppColors.sky700,
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime dt) {
    final local = dt.toLocal();
    final dateStr =
        '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
    final timeStr =
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    return '$dateStr at $timeStr';
  }

  _EventStyle _getEventStyle(String eventType) {
    switch (eventType.toLowerCase()) {
      case 'created':
        return _EventStyle(
          title: 'Quotation Created',
          icon: Icons.note_add_rounded,
          bgColor: AppColors.primarySurface,
          fgColor: AppColors.primary,
        );
      case 'updated':
        return _EventStyle(
          title: 'Quotation Updated',
          icon: LucideIcons.squarePen,
          bgColor: AppColors.aiSurface,
          fgColor: AppColors.violet600,
        );
      case 'submitted':
        return _EventStyle(
          title: 'Quotation Submitted',
          icon: LucideIcons.send,
          bgColor: AppColors.warningSurface,
          fgColor: AppColors.warningDark,
        );
      case 'accepted':
        return _EventStyle(
          title: 'Quotation Accepted',
          icon: LucideIcons.circleCheck,
          bgColor: AppColors.successSurface,
          fgColor: AppColors.successDark,
        );
      case 'worker_assigned':
        return _EventStyle(
          title: 'Worker Assigned',
          icon: Icons.person_add_alt_1_rounded,
          bgColor: AppColors.emerald50,
          fgColor: AppColors.emerald700,
        );
      case 'rejected':
        return _EventStyle(
          title: 'Quotation Rejected',
          icon: LucideIcons.circleX,
          bgColor: AppColors.errorSurface,
          fgColor: AppColors.errorDark,
        );
      case 'expired':
        return _EventStyle(
          title: 'Quotation Expired',
          icon: Icons.timer_off_rounded,
          bgColor: AppColors.slate100,
          fgColor: AppColors.slate500,
        );
      default:
        return _EventStyle(
          title: 'Event Logged',
          icon: LucideIcons.info,
          bgColor: AppColors.slate100,
          fgColor: AppColors.slate600,
        );
    }
  }
}

class _EventStyle {
  final String title;
  final IconData icon;
  final Color bgColor;
  final Color fgColor;

  _EventStyle({
    required this.title,
    required this.icon,
    required this.bgColor,
    required this.fgColor,
  });
}
