// File: lib/customer/profile/saved_addresses/saved_addresses_screen.dart
//
// Phase 4.3.2 — Full backend-integrated Address Management screen.
//
// Features:
//   • Pull-to-refresh
//   • Loading skeleton / empty state / error state
//   • Address cards: label, full_name, phone, address, default badge
//   • Edit → navigates to AddEditAddressScreen (pre-populated)
//   • Delete → confirmation dialog → backend soft-delete → list refresh
//   • Set Default → PATCH /default → optimistic UI update
//   • Add New → navigates to AddEditAddressScreen (blank)

import '../../../utils/extensions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../models/address_model.dart';
import '../../../services/address_service.dart';
import '../../../services/api_service.dart';
import '../../../l10n/app_translations.dart';

class SavedAddressesScreen extends StatefulWidget {
  const SavedAddressesScreen({super.key});

  @override
  State<SavedAddressesScreen> createState() => _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<AddressModel> _addresses = [];

  // ── Colour constants (match existing app palette) ──────────────────────
  static const _blue = AppColors.primary;
  static const _darkText = AppColors.slate900;
  static const _mutedText = AppColors.slate500;
  static const _border = AppColors.slate200;
  static const _bgPage = AppColors.slate50;

  // ─────────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  // ── Data Fetching ─────────────────────────────────────────────────────

  Future<void> _loadAddresses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await AddressService.instance.listAddresses();
      if (mounted) {
        setState(() {
          _addresses = list;
          _isLoading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = _friendlyError(e);
          _isLoading = false;
        });
      }
    } catch (e, stack) {
      debugPrint('SavedAddressesScreen _loadAddresses error: $e\n$stack');
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load addresses: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  // ── Set Default ───────────────────────────────────────────────────────

  Future<void> _setDefault(AddressModel addr) async {
    if (addr.isDefault) return; // Already default — idempotent guard

    // Optimistic UI update
    setState(() {
      _addresses = _addresses.map((a) {
        return a.copyWith(isDefault: a.id == addr.id);
      }).toList();
    });

    try {
      await AddressService.instance.setDefaultAddress(addr.id);
      _showSnack('Default address updated.', isSuccess: true);
    } on ApiException catch (e) {
      // Revert optimistic update
      await _loadAddresses();
      _showSnack(_friendlyError(e));
    } catch (_) {
      await _loadAddresses();
      _showSnack('Failed to update default address. Please try again.');
    }
  }

  // ── Delete ────────────────────────────────────────────────────────────

  Future<void> _confirmDelete(AddressModel addr) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => _DeleteConfirmDialog(addressLabel: addr.label, fullName: addr.fullName),
    );
    if (confirmed != true) return;

    // Optimistic removal
    setState(() {
      _addresses = _addresses.where((a) => a.id != addr.id).toList();
    });

    try {
      await AddressService.instance.deleteAddress(addr.id);
      _showSnack('Address deleted successfully.', isSuccess: true);
      // Reload to get updated default promotion from backend
      _loadAddresses();
    } on ApiException catch (e) {
      await _loadAddresses(); // Revert
      _showSnack(_friendlyError(e));
    } catch (_) {
      await _loadAddresses();
      _showSnack('Failed to delete address. Please try again.');
    }
  }

  // ── Navigation ────────────────────────────────────────────────────────

  Future<void> _navigateToAdd() async {
    final refreshNeeded = await Navigator.pushNamed(
      context,
      AppRoutes.addAddress,
    );
    if (refreshNeeded == true) _loadAddresses();
  }

  Future<void> _navigateToEdit(AddressModel addr) async {
    final refreshNeeded = await Navigator.pushNamed(
      context,
      AppRoutes.editAddress,
      arguments: addr,
    );
    if (refreshNeeded == true) _loadAddresses();
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  String _friendlyError(ApiException e) {
    if (e.statusCode == 408) return 'Request timed out. Check your internet connection.';
    if (e.statusCode == 503) return 'Server unavailable. Please try again later.';
    if (e.statusCode == 401) return 'Session expired. Please log in again.';
    if (e.statusCode == 403) return 'You do not have permission to perform this action.';
    if (e.statusCode == 404) return 'Address not found.';
    return e.message;
  }

  void _showSnack(String message, {bool isSuccess = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? LucideIcons.circleCheck : LucideIcons.circleAlert,
              color: Colors.white,
              size: 18,
            ),
            SizedBox(width: 10),
            Expanded(child: Text(message, style: TextStyle(fontSize: 13))),
          ],
        ),
        backgroundColor: isSuccess ? AppColors.green600 : AppColors.errorDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgPage,
      appBar: AppBar(        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: _darkText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('saved_addresses'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _darkText),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _border),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadAddresses,
          color: _blue,
          child: _isLoading
              ? _buildSkeleton()
              : _errorMessage != null
                  ? _buildError()
                  : _addresses.isEmpty
                      ? _buildEmpty()
                      : _buildList(),
        ),
      ),
      floatingActionButton: Material(
        color: _blue,
        elevation: 3,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: _navigateToAdd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.mapPinPlus, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Text('add_address'.tr(context),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── List View ─────────────────────────────────────────────────────────

  Widget _buildList() {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 100),
      itemCount: _addresses.length,
      separatorBuilder: (_, __) => SizedBox(height: 14),
      itemBuilder: (_, index) => _AddressCard(
        address: _addresses[index],
        onSetDefault: () => _setDefault(_addresses[index]),
        onEdit: () => _navigateToEdit(_addresses[index]),
        onDelete: () => _confirmDelete(_addresses[index]),
      ),
    );
  }

  // ── Skeleton Loader ───────────────────────────────────────────────────

  Widget _buildSkeleton() {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 100),
      itemCount: 3,
      separatorBuilder: (_, __) => SizedBox(height: 14),
      itemBuilder: (_, __) => const _SkeletonCard(),
    );
  }

  // ── Empty State ───────────────────────────────────────────────────────

  Widget _buildEmpty() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primaryBorder, width: 2),
                  ),
                  child: Icon(LucideIcons.mapPinOff, size: 44, color: _blue),
                ),
                SizedBox(height: 24),
                Text('no_saved_addresses'.tr(context),
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _darkText),
                ),
                SizedBox(height: 10),
                Text('add_your_home_office_or'.tr(context),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: _mutedText, height: 1.5),
                ),
                SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: _navigateToAdd,
                  icon: Icon(LucideIcons.mapPinPlus),
                  label: Text('add_first_address'.tr(context), style: TextStyle(fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _blue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Error State ───────────────────────────────────────────────────────

  Widget _buildError() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.red50,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.red200, width: 2),
                  ),
                  child: Icon(LucideIcons.cloudOff, size: 44, color: AppColors.errorDark),
                ),
                SizedBox(height: 24),
                Text('something_went_wrong'.tr(context),
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _darkText),
                ),
                SizedBox(height: 10),
                Text(
                  _errorMessage ?? 'Unable to load addresses.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: _mutedText, height: 1.5),
                ),
                SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: _loadAddresses,
                  icon: Icon(LucideIcons.refreshCw),
                  label: Text('try_again'.tr(context), style: TextStyle(fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _blue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Address Card Widget
// ══════════════════════════════════════════════════════════════════════════════

class _AddressCard extends StatelessWidget {
  final AddressModel address;
  final VoidCallback onSetDefault;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AddressCard({
    required this.address,
    required this.onSetDefault,
    required this.onEdit,
    required this.onDelete,
  });

  IconData _labelIcon(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return LucideIcons.house;
      case 'office':
        return LucideIcons.briefcase;
      default:
        return LucideIcons.mapPin;
    }
  }

  @override
  Widget build(BuildContext context) {
    const blue = AppColors.primary;
    const darkText = AppColors.slate900;
    const mutedText = AppColors.slate500;
    const border = AppColors.slate200;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: address.isDefault ? blue : border,
          width: address.isDefault ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: address.isDefault
                ? blue.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header Row: label chip + default badge ──────────────────
          Row(
            children: [
              // Label chip with icon
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: address.isDefault
                      ? AppColors.primarySurface
                      : AppColors.slate100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _labelIcon(address.label),
                      size: 14,
                      color: address.isDefault ? blue : mutedText,
                    ),
                    SizedBox(width: 5),
                    Text(
                      address.label.humanized,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: address.isDefault ? blue : mutedText,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              Spacer(),
              // Default badge
              if (address.isDefault)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.green100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: 12, color: AppColors.green600),
                      SizedBox(width: 4),
                      Text('default'.tr(context),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          SizedBox(height: 12),

          // ── Full Name ─────────────────────────────────────────────
          Text(
            address.fullName,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: darkText,
            ),
          ),

          SizedBox(height: 6),

          // ── Address ──────────────────────────────────────────────
          Text(
            address.shortAddress,
            style: TextStyle(fontSize: 13, color: mutedText, height: 1.4),
          ),

          // ── Landmark ─────────────────────────────────────────────
          if (address.landmark != null && address.landmark!.isNotEmpty) ...[
            SizedBox(height: 4),
            Row(
              children: [
                Icon(LucideIcons.pin, size: 12, color: AppColors.slate400),
                SizedBox(width: 4),
                Expanded(
                  child: Text(
                    address.landmark!,
                    style: TextStyle(fontSize: 12, color: AppColors.slate400),
                  ),
                ),
              ],
            ),
          ],

          SizedBox(height: 6),

          // ── Phone ─────────────────────────────────────────────────
          Row(
            children: [
              Icon(LucideIcons.phone, size: 13, color: AppColors.slate400),
              SizedBox(width: 5),
              Text(
                address.phone,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slate400,
                ),
              ),
            ],
          ),

          SizedBox(height: 14),
          Divider(color: AppColors.slate100, height: 1),
          SizedBox(height: 10),

          // ── Action Row ────────────────────────────────────────────
          Row(
            children: [
              // Set Default
              if (!address.isDefault)
                GestureDetector(
                  onTap: onSetDefault,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primaryBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_border_rounded, size: 13, color: blue),
                        SizedBox(width: 5),
                        Text('set_default'.tr(context),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (address.isDefault)
                Row(
                  children: [
                    Icon(LucideIcons.circleCheck, size: 14, color: AppColors.green600),
                    SizedBox(width: 5),
                    Text('default_selected'.tr(context),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.green600,
                      ),
                    ),
                  ],
                ),

              Spacer(),

              // Edit Button
              _ActionIconBtn(
                icon: LucideIcons.pencil,
                color: AppColors.slate600,
                tooltip: 'Edit',
                onTap: onEdit,
              ),
              SizedBox(width: 4),

              // Delete Button
              _ActionIconBtn(
                icon: LucideIcons.trash2,
                color: AppColors.error,
                tooltip: 'Delete',
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Small icon action button ───────────────────────────────────────────────

class _ActionIconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _ActionIconBtn({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Delete Confirmation Dialog
// ══════════════════════════════════════════════════════════════════════════════

class _DeleteConfirmDialog extends StatelessWidget {
  final String addressLabel;
  final String fullName;

  const _DeleteConfirmDialog({
    required this.addressLabel,
    required this.fullName,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      icon: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.red50,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.red200),
        ),
        child: Icon(LucideIcons.trash2, color: AppColors.errorDark, size: 28),
      ),
      title: Text('delete_address'.tr(context),
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
      ),
      content: Text(
        'Are you sure you want to delete the $addressLabel address for $fullName? This cannot be undone.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14, color: AppColors.slate500, height: 1.5),
      ),
      actionsPadding: EdgeInsets.fromLTRB(20, 0, 20, 20),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: AppColors.slate200),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('cancel'.tr(context),
                  style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.slate500),
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: AppColors.errorDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('delete'.tr(context), style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Skeleton Loader Card
// ══════════════════════════════════════════════════════════════════════════════

class _SkeletonCard extends StatefulWidget {
  const _SkeletonCard();

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) {
        return Container(
          padding: EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bar(80, 16, _animation.value),
              SizedBox(height: 12),
              _bar(140, 14, _animation.value),
              SizedBox(height: 8),
              _bar(double.infinity, 12, _animation.value),
              SizedBox(height: 4),
              _bar(200, 12, _animation.value),
              SizedBox(height: 4),
              _bar(120, 12, _animation.value),
              SizedBox(height: 16),
              _bar(100, 32, _animation.value, radius: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _bar(double width, double height, double opacity, {double radius = 6}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.slate400.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
