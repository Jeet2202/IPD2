import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../l10n/app_translations.dart';
import '../../models/category_model.dart';
import '../../services/api_service.dart';
import '../../widgets/app_shimmer.dart';
import '../../widgets/category_grid.dart';
import '../../widgets/friendly_error_view.dart';

/// Every category in one grid (3 per row), opened from "View all" on Home.
/// Tapping a tile opens that category's services.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<CategoryModel>? _categories;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final list = await ApiService.instance.getCategories();
      if (mounted) setState(() => _categories = list);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _open(CategoryModel cat) {
    Navigator.pushNamed(
      context,
      AppRoutes.customerCategories,
      arguments: {'category_id': cat.id, 'category_name': cat.name},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('all_categories'.tr(context),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(top: false, child: _body()),
    );
  }

  Widget _body() {
    if (_failed && _categories == null) {
      return FriendlyErrorView(onRetry: _load, messageKey: 'categories_load_failed');
    }
    final list = _categories;
    if (list == null) return _skeleton();
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.layoutGrid, size: 44, color: AppColors.slate400),
              const SizedBox(height: 12),
              Text('no_categories_yet'.tr(context),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate700)),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          CategoryGrid(
            categories: list,
            columns: 3,
            gap: 14,
            rowGap: 20,
            onTap: _open,
          ),
        ],
      ),
    );
  }

  Widget _skeleton() {
    return LayoutBuilder(builder: (context, box) {
      const gap = 14.0;
      final w = (box.maxWidth - 40 - gap * 2) / 3;
      return ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Wrap(
            spacing: gap,
            runSpacing: 20,
            children: List.generate(
              9,
              (_) => Column(
                children: [
                  AppShimmer(width: w, height: w, borderRadius: 14),
                  const SizedBox(height: 8),
                  AppShimmer(width: w * 0.7, height: 12),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
}
