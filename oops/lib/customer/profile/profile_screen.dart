// File: lib/customer/profile/profile_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../app/routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/api_service.dart';
import '../../l10n/app_translations.dart';
import '../../widgets/language_selector_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _profileData;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await AuthService.instance.fetchCustomerProfile();
      if (mounted) {
        setState(() {
          _profileData = res;
          _isLoading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load profile details. Please try again.';
          _isLoading = false;
        });
      }
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'CS';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  String _getCompletionText(int percentage) {
    if (percentage >= 100) return 'Profile Complete';
    if (percentage >= 70) return 'Almost Complete';
    if (percentage >= 31) return 'Keep Going';
    return 'Getting Started';
  }

  List<String> _getSuggestions(Map<String, dynamic> data) {
    final suggestions = <String>[];
    if (data['profile_photo_url'] == null) suggestions.add('Add profile photo (+10%)');
    if (data['alternate_phone'] == null) suggestions.add('Add alternate phone number');
    if (data['gender'] == null) suggestions.add('Select gender (+10%)');
    if (data['date_of_birth'] == null) suggestions.add('Set date of birth (+10%)');
    final addresses = data['addresses'] as List?;
    if (addresses == null || addresses.isEmpty) suggestions.add('Add primary service address (+20%)');
    return suggestions;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, AppRoutes.customerHome);
            }
          },
        ),
        title: Text('profile'.tr(context).tr(context),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.globe, color: AppColors.primary),
            tooltip: 'Select Language',
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
          IconButton(
            icon: const Icon(LucideIcons.settings, color: AppColors.slate900),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.customerSettings),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadProfile,
          color: AppColors.primary,
          child: _isLoading
              ? _buildSkeletonLoader()
              : _errorMessage != null
                  ? _buildErrorView()
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Hero Profile Header ───────────────────────────
                          _buildProfileHeaderCard(),

                          const SizedBox(height: 20),

                          // ── Profile Completion Card (Backend Powered) ─────
                          _buildCompletionCard(),

                          const SizedBox(height: 20),

                          // ── Detailed Personal Info Card ──────────────────
                          _buildPersonalInfoCard(),

                          const SizedBox(height: 24),

                          // ── Action Menu Items ────────────────────────────
                          _buildMenuCard(),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }

  Widget _buildProfileHeaderCard() {
    final data = _profileData!;
    final fullName = (data['full_name'] as String?) ?? 'Customer';
    final email = (data['email'] as String?) ?? '';
    final phone = (data['phone'] as String?) ?? '';
    final photoUrl = data['profile_photo_url'] as String?;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.primaryTint,
            backgroundImage: (photoUrl != null && photoUrl.isNotEmpty) ? NetworkImage(photoUrl) : null,
            child: (photoUrl == null || photoUrl.isEmpty)
                ? Text(
                    _getInitials(fullName),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primary),
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        fullName,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.slate900),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Tooltip(
                      message: 'Verified Account',
                      child: Icon(LucideIcons.badgeCheck, color: AppColors.primary, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(phone, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.slate500)),
                const SizedBox(height: 2),
                Text(email, style: const TextStyle(fontSize: 12, color: AppColors.slate400), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionCard() {
    final data = _profileData!;
    final percentage = (data['profile_completion_percentage'] as num?)?.toInt() ?? 0;
    final isCompleted = data['profile_completed'] as bool? ?? false;
    final suggestions = _getSuggestions(data);

    if (isCompleted || percentage >= 100) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isCompleted ? AppColors.success : AppColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: (isCompleted ? AppColors.success : AppColors.primary).withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              percentage >= 100
                  ? const SizedBox(
                      width: 54,
                      height: 54,
                      child: Icon(LucideIcons.circleCheck, color: Colors.white, size: 54),
                    )
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 54,
                          height: 54,
                          child: CircularProgressIndicator(
                            value: percentage / 100.0,
                            strokeWidth: 6,
                            backgroundColor: Colors.white24,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '$percentage%',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ],
                    ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getCompletionText(percentage),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isCompleted ? 'Your profile meets all booking requirements!' : 'Complete your profile for faster booking checkout.',
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (suggestions.isNotEmpty && !isCompleted) ...[
            const SizedBox(height: 16),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 12),
            Text('suggestions_to_reach_100'.tr(context),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 6),
            ...suggestions.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Row(
                  children: [
                    const Icon(LucideIcons.circlePlus, color: Colors.white70, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(s, style: const TextStyle(fontSize: 11, color: Color(0xE6FFFFFF))),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    final data = _profileData!;
    final rawGender = (data['gender'] as String?)?.trim() ?? '';
    final gender = rawGender.isEmpty
        ? 'Not Set'
        : rawGender[0].toUpperCase() + rawGender.substring(1).toLowerCase().replaceAll('_', ' ');
    const languageNames = {'en': 'English', 'hi': 'हिंदी (Hindi)', 'mr': 'मराठी (Marathi)'};
    final langCode = ((data['preferred_language'] as String?) ?? 'hi').trim().toLowerCase();
    final lang = languageNames[langCode] ?? langCode.toUpperCase();
    final dob = data['date_of_birth'] as String? ?? 'Not Set';
    final altPhone = data['alternate_phone'] as String? ?? 'Not Set';
    final addresses = data['addresses'] as List?;
    String defaultAddr = 'No saved addresses';
    if (addresses != null && addresses.isNotEmpty) {
      final first = addresses.first as Map<String, dynamic>;
      defaultAddr = '${first['address_line1'] ?? ''}, ${first['city'] ?? ''}'.trim();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('customerprofile'.tr(context).tr(context), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.slate900)),
          const SizedBox(height: 16),
          _InfoRow(icon: Icons.phone_android_rounded, label: 'alternate_phone'.tr(context), value: altPhone),
          const SizedBox(height: 12),
          _InfoRow(icon: LucideIcons.cake, label: 'date_of_birth'.tr(context), value: dob),
          const SizedBox(height: 12),
          _InfoRow(icon: LucideIcons.user, label: 'gender'.tr(context), value: gender),
          const SizedBox(height: 12),
          _InfoRow(icon: LucideIcons.globe, label: 'language'.tr(context), value: lang),
          const SizedBox(height: 12),
          _InfoRow(icon: LucideIcons.mapPin, label: 'service_address'.tr(context), value: defaultAddr),
        ],
      ),
    );
  }

  Widget _buildMenuCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        children: [
          _MenuItem(
            icon: LucideIcons.globe,
            title: 'select_language'.tr(context),
            onTap: () => LanguageSelectorWidget.show(context),
          ),
          _MenuItem(
            icon: LucideIcons.user,
            title: 'edit_profile'.tr(context),
            onTap: () async {
              await Navigator.pushNamed(context, AppRoutes.editProfile);
              _loadProfile();
            },
          ),
          _MenuItem(
            icon: LucideIcons.receipt,
            title: 'my_bookings'.tr(context),
            onTap: () => Navigator.pushNamed(context, AppRoutes.myBookings),
          ),
          _MenuItem(
            icon: LucideIcons.mapPin,
            title: 'saved_addresses'.tr(context),
            onTap: () async {
              await Navigator.pushNamed(context, AppRoutes.savedAddresses);
              _loadProfile();
            },
          ),
          _MenuItem(
            icon: LucideIcons.lockKeyhole,
            title: 'change_password'.tr(context),
            onTap: () => Navigator.pushNamed(context, AppRoutes.customerSettings),
          ),
          _MenuItem(
            icon: LucideIcons.bell,
            title: 'notifications'.tr(context),
            onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
          ),
          _MenuItem(
            icon: LucideIcons.circleHelp,
            title: 'help_support'.tr(context),
            onTap: () => Navigator.pushNamed(context, AppRoutes.helpSupport),
          ),
          _MenuItem(
            icon: LucideIcons.logOut,
            title: 'logout'.tr(context),
            isRed: true,
            onTap: _showLogoutDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Container(
            height: 100,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
          ),
          const SizedBox(height: 20),
          Container(
            height: 120,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
          ),
          const SizedBox(height: 20),
          Container(
            height: 200,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.cloudOff, size: 64, color: AppColors.slate400),
            const SizedBox(height: 16),
            Text('failed_to_load_profile'.tr(context), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.slate900)),
            const SizedBox(height: 8),
            Text(_errorMessage ?? 'Network error', textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.slate500)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadProfile,
              icon: const Icon(LucideIcons.refreshCw),
              label: Text('retry_2'.tr(context).tr(context)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('confirmlogout'.tr(context).tr(context), style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text('confirmlogout'.tr(context).tr(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('cancel_2'.tr(context).tr(context), style: const TextStyle(color: AppColors.slate500)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.instance.logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.customerLogin, (route) => false);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('yeslogout'.tr(context).tr(context), style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.slate500)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.slate900),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isRed;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isRed = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: isRed ? AppColors.error : AppColors.slate600),
      title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isRed ? AppColors.error : AppColors.slate900)),
      trailing: const Icon(LucideIcons.chevronRight, color: AppColors.slate400),
      onTap: onTap,
    );
  }
}
