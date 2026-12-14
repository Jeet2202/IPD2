import '../../shared/utils/price_text.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import '../../shared/navigation/bottom_nav_bar.dart';
import '../../widgets/category_art.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../../widgets/icon_3d.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';
import '../../app/routes/app_routes.dart';
import '../../models/category_model.dart';
import '../../models/home_model.dart';
import '../../models/service_model.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/language_selector_widget.dart';
import '../../l10n/app_translations.dart';
import '../../widgets/network_image_x.dart';
import '../../widgets/trust_promises.dart';
import '../../widgets/category_grid.dart';
import '../../shared/utils/service_rating.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;
  final PageController _bannerController = PageController();
  bool _aiFabExpanded = true;
  int _currentBannerIndex = 0;
  Timer? _autoRefreshTimer;

  bool _isLoading = true;
  String? _errorMessage;
  HomeModel? _homeModel;

  /// Total active categories (from /categories); null until known. Home only
  /// gets the first 8, so this decides whether the grid shows "View all +N".
  int? _categoryTotal;
  String? _profilePicUrl;

  // Promos / Promotional Banners
  // Warm accent for the home header (scoped to this screen, not the app theme).
  static const Color _headerBg = Color(0xFFE5583C);

  final List<Map<String, dynamic>> _banners = [
    {
      'titleKey': 'summer_ac_offer',
      'subKey': 'summer_ac_sub',
      'code': 'USE: COOL30',
      'image':
          'https://images.unsplash.com/photo-1642749776312-aa42ce20c9f5?w=900&auto=format&fit=crop&q=80',
    },
    {
      'titleKey': 'inspection_before_repair',
      'subKey': 'diagnosis_at_99',
      'code': 'Book now',
      'image':
          'https://images.unsplash.com/photo-1646640381839-02748ae8ddf0?w=900&auto=format&fit=crop&q=80',
    },
    {
      'titleKey': 'home_deep_cleaning_offer',
      'subKey': 'home_deep_cleaning_sub',
      'code': '20% DISCOUNT',
      'image':
          'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=900&auto=format&fit=crop&q=80',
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

  /// Best effort: if it fails the grid still works, just without the "+N".
  Future<void> _loadCategoryTotal() async {
    try {
      final total = (await ApiService.instance.getCategories()).length;
      if (mounted && total != _categoryTotal)
        setState(() => _categoryTotal = total);
    } catch (_) {}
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
      _loadCategoryTotal();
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
            child: NotificationListener<UserScrollNotification>(
              onNotification: (n) {
                // Collapse the AI pill to an icon while scrolling down; expand it
                // again when scrolling back up or near the top.
                final expand =
                    n.metrics.pixels < 80 ||
                    n.direction == ScrollDirection.forward;
                final collapse =
                    n.direction == ScrollDirection.reverse &&
                    n.metrics.pixels >= 80;
                if (expand && !_aiFabExpanded) {
                  setState(() => _aiFabExpanded = true);
                } else if (collapse && _aiFabExpanded) {
                  setState(() => _aiFabExpanded = false);
                }
                return false;
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header: location + actions + search (one coloured block) ──
                    _buildHeader(),

                    // Rounded sheet that overlaps the coloured header (UC structure).
                    Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: 28,
                          child: const ColoredBox(color: _headerBg),
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.only(top: 22, bottom: 32),
                          decoration: const BoxDecoration(
                            color: AppColors.slate50,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          child: _isLoading
                              ? _buildLoadingShimmer()
                              : _errorMessage != null
                              ? _buildErrorView()
                              : _buildHomeSections(),
                        ),
                      ],
                    ),
                  ],
                ),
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
      // ── AI assistant: labelled pill that collapses to an icon on scroll ──
      floatingActionButton: _buildAiFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // ── 1. Header Section ──────────────────────────────────────────────────────
  Widget _buildHeader() {
    // Urban-Company-style: one coloured block holding location, actions and search.
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topInset + 12, 20, 18),
      color: _headerBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.mapPin,
                      size: 18,
                      color: Colors.white,
                    ),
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
                    const Icon(
                      LucideIcons.chevronDown,
                      size: 18,
                      color: Colors.white,
                    ),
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
                  color: Colors.white.withValues(alpha: 0.22),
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
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.customerProfile),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                  child: _profilePicUrl != null && _profilePicUrl!.isNotEmpty
                      ? ClipOval(
                          child: NetworkImageX(
                            _profilePicUrl!,
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                                  LucideIcons.user,
                                  color: Colors.white,
                                  size: 20,
                                ),
                          ),
                        )
                      : const Icon(
                          LucideIcons.user,
                          color: Colors.white,
                          size: 20,
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildSearchBar(),
          const SizedBox(height: 16),
          _buildBannerCarousel(),
        ],
      ),
    );
  }

  Widget _roundIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.22),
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
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(
              LucideIcons.search,
              color: AppColors.textSecondary,
              size: 20,
            ),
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
          height: 168,
          child: PageView.builder(
            controller: _bannerController,
            onPageChanged: (index) =>
                setState(() => _currentBannerIndex = index),
            itemCount: _banners.length,
            itemBuilder: (context, index) {
              final banner = _banners[index];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      NetworkImageX(
                        banner['image'] as String,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const ColoredBox(color: AppColors.slate900),
                      ),
                      // Dark fade on the text side keeps the copy readable on any photo.
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [Color(0xCC000000), Color(0x00000000)],
                            stops: [0.0, 0.85],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    (banner['titleKey'] as String).tr(context),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      height: 1.15,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    (banner['subKey'] as String).tr(context),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      banner['code'] as String,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(flex: 4),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _currentBannerIndex == index ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _currentBannerIndex == index
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAiFab() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        onTap: () =>
            Navigator.pushNamed(context, AppRoutes.customerAIAssistant),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: 40,
          padding: EdgeInsets.symmetric(horizontal: _aiFabExpanded ? 14 : 11),
          decoration: BoxDecoration(
            color: AppColors.slate900,
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.sparkles, color: Colors.white, size: 18),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: _aiFabExpanded
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          'ai_cta_button'.tr(context),
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickActionCard({
    required String icon3d,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.slate100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon3D(icon3d, size: 26),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                height: 1.25,
                fontWeight: FontWeight.w600,
              ),
            ),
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
                icon3d: 'hammer_and_wrench',
                title: 'booknewservice'.tr(context).tr(context),
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.createBookingDetails,
                  arguments: {'booking_type': 'custom_service'},
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _quickActionCard(
                icon3d: 'magnifying_glass_tilted_left',
                title: 'inspectionvisit'.tr(context).tr(context),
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

        SizedBox(height: 28),

        _buildQuickActionCards(),
        SizedBox(height: 28),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: TrustPromises(),
        ),
        SizedBox(height: 32),

        // ── Rails: each service appears once on the home screen ──────────────
        ..._buildServiceRails(model),
      ],
    );
  }

  /// Featured / Popular / Recommended / Recent rails. A service already shown in
  /// an earlier rail is skipped, and an empty rail is hidden instead of showing
  /// a placeholder. The FEATURED badge appears only on the Featured rail.
  List<Widget> _buildServiceRails(HomeModel model) {
    final seen = <String>{};
    List<ServiceModel> fresh(List<ServiceModel> list) {
      final out = <ServiceModel>[];
      for (final s in list) {
        if (seen.add(s.id)) out.add(s);
      }
      return out;
    }

    final rails = <(String, List<ServiceModel>, bool)>[
      ('featured_services', fresh(model.featuredServices), true),
      ('popular_services', fresh(model.popularServices), false),
      ('recommended_for_you', fresh(model.recommendedServices), false),
      ('recently_added_services', fresh(model.recentServices), false),
    ];
    final out = <Widget>[];
    for (final (key, services, badge) in rails) {
      if (services.isEmpty) continue;
      out.addAll([
        const SizedBox(height: 24),
        _buildSectionHeader(
          key.tr(context),
          onViewAll: () =>
              Navigator.pushNamed(context, AppRoutes.customerServices),
        ),
        const SizedBox(height: 12),
        _buildHorizontalServicesList(
          services,
          emptyMessage: '',
          showFeaturedBadge: badge,
        ),
      ]);
    }
    if (out.isEmpty) {
      out.addAll([
        const SizedBox(height: 24),
        _buildEmptySectionPlaceholder('No services available yet'),
      ]);
    }
    return out;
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
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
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
                  Text(
                    'viewall'.tr(context).tr(context),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    LucideIcons.chevronRight,
                    size: 16,
                    color: AppColors.primary,
                  ),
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

    // Urban-Company-style grid: 4 per row, square 3D art tiles, full names.
    // Two rows at most; when there are more categories the 8th slot becomes
    // "View all +N", which opens the full category grid.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: CategoryGrid(
        categories: categories,
        columns: 4,
        maxItems: 8,
        totalCount: _categoryTotal,
        onTap: (cat) => Navigator.pushNamed(
          context,
          AppRoutes.customerCategories,
          arguments: {'category_id': cat.id, 'category_name': cat.name},
        ),
        onViewAll: () =>
            Navigator.pushNamed(context, AppRoutes.customerAllCategories),
      ),
    );
  }

  // ── Service grid (2 per row) ───────────────────────────────────────────────
  /// Each home rail is a 2-column grid of at most 4 cards; "View all" in the
  /// section header opens the full list. Rows are as tall as their tallest
  /// card, so names get two lines and every price is visible.
  Widget _buildHorizontalServicesList(
    List<ServiceModel> services, {
    required String emptyMessage,
    bool showFeaturedBadge = false,
    int maxItems = 4,
  }) {
    if (services.isEmpty) {
      return _buildEmptySectionPlaceholder(emptyMessage);
    }
    final shown = services.take(maxItems).toList();
    const gap = 12.0;
    final rows = <Widget>[];
    for (var i = 0; i < shown.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildServiceCard(
                  shown[i],
                  showFeaturedBadge: showFeaturedBadge,
                ),
              ),
              const SizedBox(width: gap),
              Expanded(
                child: i + 1 < shown.length
                    ? _buildServiceCard(
                        shown[i + 1],
                        showFeaturedBadge: showFeaturedBadge,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < shown.length) rows.add(const SizedBox(height: gap));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(children: rows),
    );
  }

  // ── Service Card Widget ────────────────────────────────────────────────────
  Widget _buildServiceCard(
    ServiceModel service, {
    bool showFeaturedBadge = false,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.customerServiceDetail,
        arguments: {'service_id': service.id, 'service': service},
      ),
      child: Semantics(
        button: true,
        label: AppTranslations.getLocalizedName(context, service.name),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.slate200),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F0F172A),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image — full-bleed at the top of the card, fades in
              Stack(
                children: [
                  Container(
                    height: 116,
                    width: double.infinity,
                    color: AppColors.slate100,
                    child: ClipRect(
                      child: service.resolvedImage.isEmpty
                          ? CategoryArt(
                              slugOrName: service.categorySlug.isNotEmpty
                                  ? service.categorySlug
                                  : service.name,
                            )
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
                                    : service.name,
                              ),
                            ),
                    ),
                  ),
                  if (showFeaturedBadge && service.isFeatured)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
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

              // Text block
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name without its "(…)" note; the note gets its own line.
                      Builder(
                        builder: (context) {
                          final full = AppTranslations.getLocalizedName(
                            context,
                            service.name,
                          );
                          final m = RegExp(
                            r'^(.*?)\s*\((.+)\)\s*$',
                          ).firstMatch(full);
                          final title = (m != null && m.group(1)!.isNotEmpty)
                              ? m.group(1)!
                              : full;
                          final note = (m != null && m.group(1)!.isNotEmpty)
                              ? m.group(2)!
                              : null;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // At least two lines tall; grows to three for long names.
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight:
                                      MediaQuery.textScalerOf(
                                        context,
                                      ).scale(14.5 * 1.3) *
                                      2,
                                ),
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    height: 1.3,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (note != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    note,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (service.hasRealRating) ...[
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: AppColors.textPrimary,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              service.rating!.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (service.durationDisplay.isNotEmpty)
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    LucideIcons.clock,
                                    size: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      service.durationDisplay,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const Spacer(),
                      Builder(
                        builder: (context) {
                          final price = PriceText.clean(
                            context,
                            service.priceRangeDisplay.isNotEmpty
                                ? service.priceRangeDisplay
                                : '₹${service.basePrice.toStringAsFixed(0)}',
                          );
                          final hasNumber = RegExp(r'\d').hasMatch(price);
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              price,
                              style: TextStyle(
                                fontSize: hasNumber ? 14.5 : 13,
                                fontWeight: hasNumber
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: hasNumber
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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
          Text(
            'unable_to_connect_to_ally'.tr(context),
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
