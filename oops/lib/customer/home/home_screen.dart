import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../shared/navigation/bottom_nav_bar.dart';
import '../../widgets/category_art.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/routes/app_routes.dart';
import '../../models/category_model.dart';
import '../../shared/utils/category_helper.dart';
import '../../models/home_model.dart';
import '../../models/service_model.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/language_selector_widget.dart';
import '../../l10n/app_translations.dart';
import '../../widgets/network_image_x.dart';
import '../../widgets/trust_promises.dart';
import '../../shared/utils/service_rating.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;
  final PageController _bannerController = PageController();
  int _currentBannerIndex = 0;
  Timer? _autoRefreshTimer;

  bool _isLoading = true;
  String? _errorMessage;
  HomeModel? _homeModel;
  String? _profilePicUrl;

  // Promos / Promotional Banners
  final List<Map<String, dynamic>> _banners = [
    {
      'titleKey': 'summer_ac_offer',
      'subKey': 'summer_ac_sub',
      'code': 'USE: COOL30',
      'bg': AppColors.primaryDeep,
      'icon': LucideIcons.snowflake,
    },
    {
      'titleKey': 'inspection_before_repair',
      'subKey': 'diagnosis_at_99',
      'code': 'Book now',
      'bg': AppColors.teal700,
      'icon': LucideIcons.badgeCheck,
    },
    {
      'titleKey': 'home_deep_cleaning_offer',
      'subKey': 'home_deep_cleaning_sub',
      'code': '20% DISCOUNT',
      'bg': AppColors.slate900,
      'icon': LucideIcons.badgePercent,
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchHomeData();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _fetchHomeData(isSilent: true);
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _fetchHomeData({bool isSilent = false}) async {
    if (!isSilent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final homeData = await ApiService.instance.getHomeData();
      String? picUrl;
      try {
        final profile = await AuthService.instance.fetchCustomerProfile();
        picUrl = profile['profile_photo_url'] as String?;
      } catch (_) {}

      if (mounted) {
        setState(() {
          _homeModel = homeData;
          _profilePicUrl = picUrl;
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
          _errorMessage = 'Failed to load home screen. Please try again.';
          _isLoading = false;
        });
      }
    }
  }

  void _onBottomNavTapped(int index) async {
    if (index == 0) {
      setState(() => _currentNavIndex = 0);
      return;
    }
    setState(() => _currentNavIndex = index);
    switch (index) {
      case 1:
        await Navigator.pushNamed(context, AppRoutes.myBookings);
        break;
      case 2:
        await Navigator.pushNamed(context, AppRoutes.helpSupport);
        break;
      case 3:
        await Navigator.pushNamed(context, AppRoutes.customerProfile);
        break;
    }
    if (mounted) {
      setState(() => _currentNavIndex = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _fetchHomeData,
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header: location + actions + search (one coloured block) ──
                _buildHeader(),

                SizedBox(height: 22),

                // ── Body Content (Loading / Error / Success) ───────────
                if (_isLoading)
                  _buildLoadingShimmer()
                else if (_errorMessage != null)
                  _buildErrorView()
                else
                  _buildHomeSections(),

                SizedBox(height: 32),
              ],
            ),
          ),
        ),
        ),
      ),

      // ── Bottom Navigation Bar ──────────────────────────────────────
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentNavIndex,
        onTap: _onBottomNavTapped,
      ),
      // ── AI Assistant Floating Button ──────────────────────────────────
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: GestureDetector(
          onTap: () => Navigator.pushNamed(context, AppRoutes.customerAIAssistant),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.slate900,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.black10,
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(LucideIcons.sparkles, color: Colors.white, size: 24),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // ── 1. Header Section ──────────────────────────────────────────────────────
  Widget _buildHeader() {
    // Urban-Company-style: one coloured block holding location, actions and search.
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topInset + 12, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(LucideIcons.mapPin, size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'mumbai'.tr(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(LucideIcons.chevronDown, size: 18, color: Colors.white),
                  ],
                ),
              ),
              _roundIconButton(
                icon: LucideIcons.globe,
                onTap: () => LanguageSelectorWidget.show(context),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: NotificationBell(
                  iconColor: Colors.white,
                  iconSize: 20.0,
                  onBellPressed: () {
                    Navigator.pushNamed(context, AppRoutes.notifications);
                  },
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.customerProfile),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                  child: _profilePicUrl != null && _profilePicUrl!.isNotEmpty
                      ? ClipOval(
                          child: NetworkImageX(
                            _profilePicUrl!,
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(
                                LucideIcons.user,
                                color: Colors.white,
                                size: 20),
                          ),
                        )
                      : const Icon(LucideIcons.user, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildSearchBar(),
        ],
      ),
    );
  }

  Widget _roundIconButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: Colors.white),
      ),
    );
  }

  // ── 2. Search Bar (sits inside the header) ─────────────────────────────────
  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.customerSearch),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(LucideIcons.search, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'searchplaceholder'.tr(context).tr(context),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 3. Banner Carousel ─────────────────────────────────────────────────────
  Widget _buildBannerCarousel() {
    return Column(
      children: [
        SizedBox(
          height: 176,
          child: PageView.builder(
            controller: _bannerController,
            onPageChanged: (index) => setState(() => _currentBannerIndex = index),
            itemCount: _banners.length,
            itemBuilder: (context, index) {
              final banner = _banners[index];
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: banner['bg'] as Color,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            (banner['titleKey'] as String).tr(context),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            (banner['subKey'] as String).tr(context),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 12,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 10),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              banner['code'] as String,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      banner['icon'] as IconData,
                      size: 64,
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: EdgeInsets.symmetric(horizontal: 3),
              width: _currentBannerIndex == index ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _currentBannerIndex == index
                    ? AppColors.primary
                    : AppColors.slate300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _quickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool filled = false,
  }) {
    final fg = filled ? Colors.white : AppColors.textPrimary;
    final sub = filled ? Colors.white.withValues(alpha: 0.82) : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: filled ? null : Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: filled
                    ? Colors.white.withValues(alpha: 0.18)
                    : AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon,
                  color: filled ? Colors.white : AppColors.primary, size: 20),
            ),
            const SizedBox(height: 14),
            Text(title,
                style: TextStyle(
                    color: fg, fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: sub, fontSize: 12, height: 1.35)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _quickActionCard(
              filled: true,
              icon: LucideIcons.circlePlus,
              title: 'booknewservice'.tr(context).tr(context),
              subtitle: 'customservicerequest'.tr(context).tr(context),
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.createBookingDetails,
                arguments: {'booking_type': 'custom_service'},
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _quickActionCard(
              icon: LucideIcons.search,
              title: 'inspectionvisit'.tr(context).tr(context),
              subtitle: 'unsurewhatisbroken'.tr(context).tr(context),
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.problemDetails,
                arguments: {'booking_type': 'inspection_request'},
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }

  // ── 4. Main Home Sections ──────────────────────────────────────────────────
  Widget _buildHomeSections() {
    final model = _homeModel ?? const HomeModel();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Categories (straight under the header, no title; like Urban Company) ──
        _buildCategoriesList(model.featuredCategories),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 20, top: 4),
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(context, AppRoutes.customerCategories),
              behavior: HitTestBehavior.opaque,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('viewall'.tr(context).tr(context),
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                  const SizedBox(width: 2),
                  const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.primary),
                ],
              ),
            ),
          ),
        ),

        SizedBox(height: 28),

        // ── In the spotlight: promo banners ─────────────────────────────────
        _buildSectionHeader('in_the_spotlight'.tr(context)),
        SizedBox(height: 14),
        _buildBannerCarousel(),

        SizedBox(height: 28),
        _buildQuickActionCards(),
        SizedBox(height: 28),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: TrustPromises(),
        ),
        SizedBox(height: 32),

        // ── Featured Services ────────────────────────────────────────────────
        _buildSectionHeader(
          'featured_services'.tr(context),
          onViewAll: () => Navigator.pushNamed(context, AppRoutes.customerServices),
        ),
        SizedBox(height: 12),
        _buildHorizontalServicesList(model.featuredServices, emptyMessage: 'No featured services available'),

        SizedBox(height: 28),

        // ── Popular Services ─────────────────────────────────────────────────
        _buildSectionHeader(
          'popular_services'.tr(context),
          onViewAll: () => Navigator.pushNamed(context, AppRoutes.customerServices),
        ),
        SizedBox(height: 12),
        _buildHorizontalServicesList(model.popularServices, emptyMessage: 'No popular services found'),

        SizedBox(height: 28),

        // ── Recommended Services ─────────────────────────────────────────────
        _buildSectionHeader(
          'recommended_for_you'.tr(context),
          onViewAll: () => Navigator.pushNamed(context, AppRoutes.customerServices),
        ),
        SizedBox(height: 12),
        _buildHorizontalServicesList(model.recommendedServices, emptyMessage: 'No recommendations at this moment'),

        SizedBox(height: 28),

        // ── Recently Added Services ──────────────────────────────────────────
        _buildSectionHeader(
          'recently_added_services'.tr(context),
          onViewAll: () => Navigator.pushNamed(context, AppRoutes.customerServices),
        ),
        SizedBox(height: 12),
        _buildHorizontalServicesList(model.recentServices, emptyMessage: 'No recent services found'),
      ],
    );
  }

  // ── Section Header Widget ──────────────────────────────────────────────────
  Widget _buildSectionHeader(String title, {VoidCallback? onViewAll}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Expanded so a long title wraps instead of overflowing into
          // "View all" on narrow screens (360 dp) or long Hindi/Marathi text.
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (onViewAll != null) const SizedBox(width: 12),
          if (onViewAll != null)
            GestureDetector(
              onTap: onViewAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('viewall'.tr(context).tr(context),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(LucideIcons.chevronRight,
                      size: 16, color: AppColors.primary),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── Categories List Widget ─────────────────────────────────────────────────
  Widget _buildCategoriesList(List<CategoryModel> categories) {
    if (categories.isEmpty) {
      return _buildEmptySectionPlaceholder('No categories available');
    }

    // Urban-Company-style grid: 4 per row, full names (2 lines), 3D art tiles.
    // Row height comes from the measured tile width and the text scale, so
    // two-line labels never overflow on narrow screens, in the desktop
    // phone-frame, or with a large system font.
    final shown = categories.take(8).toList();
    const hPad = 20.0, gap = 10.0, labelGap = 6.0;
    // Room for 3 lines: long names such as "General Home Services" must not be cut.
    final labelH = MediaQuery.textScalerOf(context).scale(12 * 1.25) * 3;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: hPad),
      child: LayoutBuilder(builder: (context, box) {
        final tileW = (box.maxWidth - gap * 3) / 4;
        return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: shown.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: gap,
          mainAxisSpacing: 14,
          mainAxisExtent: tileW + labelGap + labelH + 2,
        ),
        itemBuilder: (context, index) {
          final cat = shown[index];
          // An image uploaded by an admin wins; otherwise 3D art (generic fallback).
          final art = cat.image.isNotEmpty
              ? null
              : (CategoryHelper.getCategory3dAsset(cat.slug.isNotEmpty ? cat.slug : cat.name) ??
                  'assets/icons/fluent/toolbox.png');
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.customerCategories,
              arguments: {'category_id': cat.id, 'category_name': cat.name},
            ),
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      // Tinted per category, fading to white: gives the 3D icon a
                      // coloured "stage" instead of a flat white card.
                      gradient: art != null
                          ? LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                CategoryHelper.getCategoryBgLight(
                                    cat.slug.isNotEmpty ? cat.slug : cat.name),
                                AppColors.surface,
                              ],
                            )
                          : null,
                      color: art != null ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.divider),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: art != null
                        ? Stack(
                            alignment: Alignment.center,
                            children: [
                              // Soft ground shadow under the object.
                              Positioned(
                                bottom: tileW * 0.12,
                                child: Container(
                                  width: tileW * 0.46,
                                  height: tileW * 0.09,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(100),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x33000000),
                                        blurRadius: 9,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                    tileW * 0.1, tileW * 0.08, tileW * 0.1, tileW * 0.14),
                                child: Image.asset(art,
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.high),
                              ),
                            ],
                          )
                        : NetworkImageX(
                            cat.resolvedImage,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              cat.resolvedIcon,
                              color: cat.resolvedColor,
                              size: 28,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppTranslations.getLocalizedName(context, cat.name),
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.25,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slate700,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
        );
      }),
    );
  }

  // ── Reusable Horizontal Service List ───────────────────────────────────────
  Widget _buildHorizontalServicesList(
    List<ServiceModel> services, {
    required String emptyMessage,
  }) {
    if (services.isEmpty) {
      return _buildEmptySectionPlaceholder(emptyMessage);
    }

    return SizedBox(
      height: 212,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: services.length,
        itemBuilder: (context, index) {
          final service = services[index];
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: _buildServiceCard(service),
          );
        },
      ),
    );
  }

  // ── Service Card Widget ────────────────────────────────────────────────────
  /// Short description, plus duration when the description is short enough
  /// to leave room for it. Falls back to a generic line only when both are empty.
  String _serviceSubtitle(ServiceModel service) {
    final parts = <String>[
      if (service.shortDescription.isNotEmpty) service.shortDescription,
      if (service.durationDisplay.isNotEmpty &&
          service.shortDescription.length < 24)
        service.durationDisplay,
    ];
    return parts.isEmpty ? 'Professional Service' : parts.join(' · ');
  }

  Widget _buildServiceCard(ServiceModel service) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.customerServiceDetail,
        arguments: {'service_id': service.id, 'service': service},
      ),
      child: SizedBox(
        width: 188,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image — big rounded tile, fades in, soft placeholder
            Stack(
              children: [
                Container(
                  height: 124,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.slate100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: service.resolvedImage.isEmpty
                        ? CategoryArt(
                            slugOrName: service.categorySlug.isNotEmpty
                                ? service.categorySlug
                                : service.name)
                        : NetworkImageX(
                            service.resolvedImage,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            frameBuilder: (context, child, frame, sync) {
                              if (sync) return child;
                              return AnimatedOpacity(
                                opacity: frame == null ? 0 : 1,
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOut,
                                child: child,
                              );
                            },
                            errorBuilder: (_, __, ___) => CategoryArt(
                                slugOrName: service.categorySlug.isNotEmpty
                                    ? service.categorySlug
                                    : service.name),
                          ),
                  ),
                ),
                if (service.isFeatured)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1F000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        'featured'.tr(context),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // Text block (no box — sits on the canvas like a listing)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 10, 2, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppTranslations.getLocalizedName(context, service.name),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (service.hasRealRating) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.star_rounded,
                            size: 14, color: AppColors.textPrimary),
                        const SizedBox(width: 2),
                        Text(
                          service.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _serviceSubtitle(service),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    service.priceRangeDisplay.isNotEmpty
                        ? service.priceRangeDisplay
                        : '₹${service.basePrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Empty Section Placeholder ──────────────────────────────────────────────
  Widget _buildEmptySectionPlaceholder(String message) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            color: AppColors.slate400,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ── Loading Shimmer State ──────────────────────────────────────────────────
  Widget _buildLoadingShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('featured_categories'.tr(context)),
        SizedBox(height: 12),
        SizedBox(
          height: 95,
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            itemBuilder: (_, __) => Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Container(
                width: 76,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 28),
        _buildSectionHeader('featured_services'.tr(context)),
        SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (_, __) => Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Container(
                width: 190,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Error View with Retry ──────────────────────────────────────────────────
  Widget _buildErrorView() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.red300),
      ),
      child: Column(
        children: [
          Icon(LucideIcons.wifiOff, size: 48, color: AppColors.error),
          SizedBox(height: 12),
          Text('unable_to_connect_to_ally'.tr(context),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.slate900,
            ),
          ),
          SizedBox(height: 6),
          Text(
            _errorMessage ?? 'Please check your connection and try again.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.slate500),
          ),
          SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _fetchHomeData,
            icon: Icon(LucideIcons.refreshCw, size: 18),
            label: Text('try_again'.tr(context)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
