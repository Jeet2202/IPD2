import 'package:oops/widgets/lucide_3d.dart';
// File: lib/worker/profile/profile_screen.dart

import '../../utils/localized_labels.dart';
import '../../services/language_service.dart';
import '../../shared/utils/category_helper.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../app/routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/api_service.dart';
import '../../services/location_service.dart';
import '../../l10n/app_translations.dart';
import '../../widgets/language_selector_widget.dart';
import '../widgets/worker_bottom_navigation_bar.dart';
import 'service_area/service_area_screen.dart';

class WorkerProfileScreen extends StatefulWidget {
  const WorkerProfileScreen({super.key});

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _profileData;
  String? _resolvedAddress;
  bool _isResolvingAddress = false;
  String? _verificationStatus;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _resolvedAddress = null;
      _isResolvingAddress = false;
      _verificationStatus = null;
    });

    try {
      final res = await AuthService.instance.fetchWorkerProfile();
      if (mounted) {
        setState(() {
          _profileData = res;
          _isLoading = false;
        });
        _resolveWorkerAddress(res);
        _fetchVerificationStatus();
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
          _errorMessage = 'failed_load_profile_retry'.tr(context);
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchVerificationStatus() async {
    try {
      final res = await ApiService.instance.get('/verification/status');
      if (mounted && res is Map<String, dynamic>) {
        final overall = res['overall_status'] as String? ?? 'draft';
        setState(() {
          _verificationStatus = overall;
        });
      }
    } catch (_) {
      if (mounted && _profileData != null) {
        final data = _profileData!['data'] as Map<String, dynamic>? ?? _profileData!;
        final isVerified = data['is_verified'] == true;
        setState(() {
          _verificationStatus = isVerified ? 'approved' : 'draft';
        });
      }
    }
  }

  Future<void> _resolveWorkerAddress(Map<String, dynamic> res) async {
    final data = res['data'] as Map<String, dynamic>? ?? res;

    // 1. Check if profile already contains a human-readable address field
    final existingAddress = data['address'] as String? ?? data['formatted_address'] as String?;
    if (existingAddress != null && existingAddress.trim().isNotEmpty) {
      if (mounted) {
        setState(() {
          _resolvedAddress = existingAddress.trim();
        });
      }
      return;
    }

    // 2. Check current_location GeoJSON Point
    final loc = data['current_location'] as Map<String, dynamic>?;
    if (loc == null) {
      if (mounted) {
        setState(() {
          _resolvedAddress = null;
        });
      }
      return;
    }

    final coords = loc['coordinates'] as List<dynamic>?;
    if (coords == null || coords.length < 2) {
      if (mounted) {
        setState(() {
          _resolvedAddress = null;
        });
      }
      return;
    }

    final double lng = (coords[0] as num).toDouble();
    final double lat = (coords[1] as num).toDouble();

    if (lat == 0.0 && lng == 0.0) {
      if (mounted) {
        setState(() {
          _resolvedAddress = null;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isResolvingAddress = true;
      });
    }

    try {
      final latLng = LatLng(lat, lng);
      final geo = await LocationService.instance.reverseGeocode(latLng);

      final addressParts = <String>[];
      if (geo.addressLine != null && geo.addressLine!.trim().isNotEmpty) {
        addressParts.add(geo.addressLine!.trim());
      }
      if (geo.city != null && geo.city!.trim().isNotEmpty) {
        addressParts.add(geo.city!.trim());
      }
      if (geo.state != null && geo.state!.trim().isNotEmpty) {
        addressParts.add(geo.state!.trim());
      }

      if (!mounted) return;

      String? formattedAddress;
      if (addressParts.isNotEmpty) {
        formattedAddress = addressParts.join(', ');
      } else if (geo.displayName != null && geo.displayName!.trim().isNotEmpty) {
        formattedAddress = geo.displayName!.trim();
      } else {
        formattedAddress = 'location_set'.tr(context);
      }

      setState(() {
        _resolvedAddress = formattedAddress;
        _isResolvingAddress = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _resolvedAddress = 'location_set'.tr(context);
          _isResolvingAddress = false;
        });
      }
    }
  }

  Color _getAvailabilityColor(String availability) {
    switch (availability.toLowerCase()) {
      case 'available':
        return AppColors.success;
      case 'on_job':
      case 'busy':
        return AppColors.primary;
      case 'unavailable':
      default:
        return AppColors.error;
    }
  }

  String _getAvailabilityLabel(String availability) {
    switch (availability.toLowerCase()) {
      case 'available':
        return 'available_jobs'.tr(context);
      case 'on_job':
        return 'currently_on_job'.tr(context);
      case 'busy':
        return 'busy'.tr(context);
      case 'unavailable':
      default:
        return 'unavailable'.tr(context);
    }
  }

  String _getCompletionText(int percentage) {
    if (percentage >= 100) return 'profile_complete'.tr(context);
    if (percentage >= 70) return 'almost_complete'.tr(context);
    if (percentage >= 31) return 'keep_going'.tr(context);
    return 'getting_started'.tr(context);
  }

  List<String> _getSuggestions(Map<String, dynamic> data) {
    final suggestions = <String>[];
    if (data['profile_photo_url'] == null) suggestions.add('add_partner_photo_10'.tr(context));
    final bio = data['bio'] as String?;
    if (bio == null || bio.trim().length < 20) suggestions.add('write_detailed_bio_15'.tr(context));
    final skills = data['skills'] as List?;
    if (skills == null || skills.isEmpty) suggestions.add('add_skills_services_20'.tr(context));
    final exp = (data['experience_years'] as num?)?.toDouble() ?? 0.0;
    if (exp <= 0) suggestions.add('add_years_experience_10'.tr(context));
    final langs = data['languages'] as List?;
    if (langs == null || langs.isEmpty) suggestions.add('add_spoken_languages_10'.tr(context));
    final rate = (data['hourly_rate'] as num?)?.toDouble() ?? 0.0;
    if (rate <= 0) suggestions.add('set_hourly_rate_5'.tr(context));
    return suggestions;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(      appBar: AppBar(        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'profile'.tr(context),
          style: const TextStyle(
            color: AppColors.slate900,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.globe, color: AppColors.primary),
            tooltip: 'Select Language',
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
          IconButton(
            icon: const Icon(LucideIcons.settings, color: AppColors.slate900),
            onPressed: () => Navigator.pushNamed(context, '/worker/settings'),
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
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Hero Profile Header Card ────────────────────
                          _buildHeroCard(),

                          const SizedBox(height: 20),

                          // ── Backend Profile Completion Progress Card ───
                          _buildCompletionCard(),

                          const SizedBox(height: 24),

                          // ── Availability Status Badge ──────────────────
                          _buildAvailabilityBadge(),

                          const SizedBox(height: 20),

                          // ── Skills & Experience Section ────────────────
                          _buildSkillsSection(),

                          const SizedBox(height: 20),

                          // ── Professional Bio Section ───────────────────
                          _buildBioSection(),

                          const SizedBox(height: 24),

                          // ── Settings Menu Items ───────────────────────
                          _buildMenuCard(),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
        ),
      ),
      bottomNavigationBar: const WorkerBottomNavigationBar(currentIndex: 4),
    );
  }

  Widget _buildHeroCard() {
    final data = _profileData!;
    final fullName = (data['full_name'] as String?) ?? 'Partner';
    final phone = (data['phone'] as String?) ?? '';
    final photoUrl = data['profile_photo_url'] as String?;
    final expYears = (data['experience_years'] as num?)?.toDouble() ?? 0.0;
    final hourlyRate = (data['hourly_rate'] as num?)?.toDouble();
    final rating = (data['rating'] as num?)?.toDouble() ?? 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: AppColors.slate100,
                backgroundImage: (photoUrl != null && photoUrl.isNotEmpty) ? NetworkImage(photoUrl) : null,
                child: (photoUrl == null || photoUrl.isEmpty)
                    ? Padding(
                        padding: const EdgeInsets.all(8),
                        child: Lucide3D.asset('assets/icons/doodle/construction_worker.png'),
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
                            maxLines: 2,
                            style: const TextStyle(
                              color: AppColors.slate900,
                              fontSize: 19,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(LucideIcons.badgeCheck, color: AppColors.successDark, size: 22),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(LucideIcons.phone, size: 16, color: AppColors.slate500),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(phone,
                              style: const TextStyle(color: AppColors.slate600, fontSize: 15, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(color: AppColors.slate200, height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              _WorkerHeroStat(title: 'rating'.tr(context), value: rating > 0 ? rating.toStringAsFixed(1) : LocalizedLabels.newRating(LanguageService.instance.currentLanguageCode), asset: 'assets/icons/doodle/star.png'),
              _WorkerHeroStat(title: 'experience'.tr(context), value: LocalizedLabels.years(expYears.toStringAsFixed(expYears.truncateToDouble() == expYears ? 0 : 1), LanguageService.instance.currentLanguageCode), asset: 'assets/icons/doodle/briefcase.png'),
              _WorkerHeroStat(title: 'hourly_rate'.tr(context), value: hourlyRate != null && hourlyRate > 0 ? '₹${hourlyRate.toInt()}/hr' : 'flexible_rate'.tr(context), asset: 'assets/icons/doodle/purse.png'),
            ],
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
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              percentage >= 100
                  ? const SizedBox(
                      width: 50,
                      height: 46,
                      child: Icon(LucideIcons.circleCheck, color: AppColors.success, size: 50),
                    )
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 50,
                          height: 46,
                          child: CircularProgressIndicator(
                            value: percentage / 100.0,
                            strokeWidth: 6,
                            backgroundColor: AppColors.slate200,
                            color: isCompleted ? AppColors.success : AppColors.primary,
                          ),
                        ),
                        Text(
                          '$percentage%',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.slate900),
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
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.slate900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isCompleted ? 'profile_fully_verified'.tr(context) : 'complete_profile_rank_higher'.tr(context),
                      style: const TextStyle(fontSize: 12, color: AppColors.slate500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (suggestions.isNotEmpty && !isCompleted) ...[
            const SizedBox(height: 16),
            const Divider(color: AppColors.slate200, height: 1),
            const SizedBox(height: 12),
            Text(
              'suggestions_boost_ranking'.tr(context),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.slate900),
            ),
            const SizedBox(height: 6),
            ...suggestions.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Row(
                  children: [
                    const Icon(LucideIcons.circleCheck, color: AppColors.primary, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(s, style: const TextStyle(fontSize: 11, color: AppColors.slate700, fontWeight: FontWeight.w500)),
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

  Widget _buildAvailabilityBadge() {
    final data = _profileData!;
    final availability = (data['availability'] as String?) ?? 'available';
    final radius = (data['working_radius_km'] as num?)?.toDouble() ?? 10.0;
    final color = _getAvailabilityColor(availability);
    final label = _getAvailabilityLabel(availability);

    final isOn = availability == 'available';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Row(
        children: [
          Lucide3D.asset(isOn ? 'assets/icons/doodle/check_mark_button.png' : 'assets/icons/doodle/cross_mark.png', width: 36, height: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color)),
          ),
          const Icon(LucideIcons.navigation, size: 18, color: AppColors.slate500),
          const SizedBox(width: 4),
          Text('${radius.toInt()} ${'km_radius'.tr(context)}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate600)),
        ],
      ),
    );
  }

  Widget _buildSkillsSection() {
    final data = _profileData!;
    final rawSkills = data['skills'] as List?;
    final rawSkillsList = rawSkills?.map((s) => s.toString().toLowerCase()).toList() ?? [];

    // (slug for the 3D picture, label)
    final displaySkills = <(String, String)>[];
    bool hasAcOrAppliance = false;
    for (final s in rawSkillsList) {
      if (s == 'ac-repair' || s == 'appliance-repair') {
        if (!hasAcOrAppliance) {
          hasAcOrAppliance = true;
          displaySkills.add(('ac-repair', 'AC & Appliance Repair'));
        }
      } else {
        displaySkills.add((s, AppTranslations.getLocalizedName(context, s)));
      }
    }

    final rawLangs = data['languages'] as List?;
    final langs = rawLangs?.map((l) => l.toString().toUpperCase()).toList() ?? [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('offered_services_skills'.tr(context), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.slate900)),
          const SizedBox(height: 12),
          displaySkills.isNotEmpty
              ? Wrap(
                  spacing: 12,
                  runSpacing: 14,
                  children: displaySkills.map((sk) => SizedBox(
                    width: 92,
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.slate100,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Lucide3D.asset(
                            (CategoryHelper.getCategory3dAsset(sk.$1) ?? 'assets/icons/fluent/toolbox.png').replaceFirst('/fluent/', '/doodle/'),
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(sk.$2,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, height: 1.2, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                      ],
                    ),
                  )).toList(),
                )
              : Text('no_skills_added'.tr(context), style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
          if (langs.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('spoken_languages'.tr(context), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.slate900)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: langs.map((l) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(8)),
                child: Text(l, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.slate600)),
              )).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBioSection() {
    final data = _profileData!;
    final bio = (data['bio'] as String?) ?? 'no_professional_bio'.tr(context);

    final String addressDisplay = _isResolvingAddress
        ? 'loading_location'.tr(context)
        : (_resolvedAddress != null && _resolvedAddress!.isNotEmpty)
            ? _resolvedAddress!
            : 'location_not_set'.tr(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('professional_bio'.tr(context), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.slate900)),
          const SizedBox(height: 8),
          Text(
            bio,
            style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.slate600),
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.slate100, height: 1),
          const SizedBox(height: 16),
          Text('address'.tr(context), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.slate900)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(LucideIcons.mapPin, size: 16, color: AppColors.slate500),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  addressDisplay,
                  style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.slate600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard() {
    final String locationSubtitle = _isResolvingAddress
        ? 'loading_location'.tr(context)
        : (_resolvedAddress != null && _resolvedAddress!.isNotEmpty)
            ? _resolvedAddress!
            : 'set_location_radius'.tr(context);

    final isVerified = (_profileData?['is_verified'] == true) || (_profileData?['data']?['is_verified'] == true) || (_verificationStatus == 'approved');
    final String verificationSubtitle = isVerified
        ? 'verified'.tr(context)
        : (_verificationStatus == 'submitted' || _verificationStatus == 'under_review')
            ? 'verification_pending'.tr(context)
            : (_verificationStatus == 'rejected' || _verificationStatus == 'resubmission_required')
                ? 'verification_rejected'.tr(context)
                : 'not_verified'.tr(context);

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
            subtitle: 'change_language'.tr(context),
            onTap: () => LanguageSelectorWidget.show(context),
          ),
          _MenuItem(
            icon: LucideIcons.squarePen,
            title: 'edit_profile'.tr(context),
            onTap: () async {
              await Navigator.pushNamed(context, AppRoutes.workerEditProfile);
              _loadProfile();
            },
          ),
          _MenuItem(
            icon: LucideIcons.shieldCheck,
            title: 'verification'.tr(context),
            subtitle: verificationSubtitle,
            onTap: () async {
              await Navigator.pushNamed(context, '/worker/verification/kyc');
              _loadProfile();
            },
          ),
          _MenuItem(
            icon: LucideIcons.mapPin,
            title: 'service_area_location'.tr(context),
            subtitle: locationSubtitle,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WorkerServiceAreaScreen()),
              );
              _loadProfile(); // Refresh profile to show updated radius & location
            },
          ),
          _MenuItem(
            icon: LucideIcons.lockKeyhole,
            title: 'change_password'.tr(context),
            onTap: () => Navigator.pushNamed(context, '/worker/settings'),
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
          Container(height: 160, decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(24))),
          const SizedBox(height: 20),
          Container(height: 100, decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(24))),
          const SizedBox(height: 20),
          Container(height: 140, decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(24))),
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
            Text('failed_load_profile'.tr(context), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.slate900)),
            const SizedBox(height: 8),
            Text(_errorMessage ?? 'network_error'.tr(context), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppColors.slate500)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadProfile,
              icon: const Icon(LucideIcons.refreshCw),
              label: Text('retry'.tr(context)),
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
        title: Text('confirm_logout'.tr(context), style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text('confirm_logout'.tr(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('cancel'.tr(context), style: const TextStyle(color: AppColors.slate500)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.instance.logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.workerLogin, (route) => false);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('yes_logout'.tr(context), style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _WorkerHeroStat extends StatelessWidget {
  final String title;
  final String value;
  final String asset;

  const _WorkerHeroStat({required this.title, required this.value, required this.asset});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Lucide3D.asset(asset, width: 40, height: 40),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.slate900)),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.slate500)),
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isRed;

  const _MenuItem({required this.icon, required this.title, required this.onTap, this.subtitle, this.isRed = false});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: isRed ? AppColors.error : AppColors.slate600),
      title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isRed ? AppColors.error : AppColors.slate900)),
      subtitle: subtitle != null ? Text(subtitle!, style: const TextStyle(fontSize: 11, color: AppColors.slate400)) : null,
      trailing: const Icon(LucideIcons.chevronRight, color: AppColors.slate400),
      onTap: onTap,
    );
  }
}
