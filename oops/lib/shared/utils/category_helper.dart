import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Category & Service Visual Identity System Helper.
/// Maps category & service slugs/names to distinct Material Icons, colors,
/// and high-resolution Unsplash images.
class CategoryHelper {
  static const Map<String, _CategoryMeta> _categoryMap = {
    'electrical': _CategoryMeta(
      name: 'Electrical',
      icon: LucideIcons.zap,
      color: Color(0xFFFF5722),
      bgLight: AppColors.orange50,
    ),
    'plumbing': _CategoryMeta(
      name: 'Plumbing',
      icon: LucideIcons.droplets,
      color: Color(0xFF2196F3),
      bgLight: AppColors.primarySurface,
    ),
    'cleaning': _CategoryMeta(
      name: 'Cleaning',
      icon: LucideIcons.sparkles,
      color: AppColors.success,
      bgLight: AppColors.emerald50,
    ),
    'painting': _CategoryMeta(
      name: 'Painting',
      icon: LucideIcons.paintRoller,
      color: AppColors.violet500,
      bgLight: AppColors.aiSurface,
    ),
    'carpentry': _CategoryMeta(
      name: 'Carpentry',
      icon: LucideIcons.hammer,
      color: AppColors.amber700,
      bgLight: AppColors.warningSurface,
    ),
    'ac-repair': _CategoryMeta(
      name: 'AC Repair',
      icon: LucideIcons.snowflake,
      color: Color(0xFF06B6D4),
      bgLight: Color(0xFFCFFAFE),
    ),
    'appliance-repair': _CategoryMeta(
      name: 'Appliance Repair',
      icon: LucideIcons.wrench,
      color: Color(0xFFF97316),
      bgLight: AppColors.orange100,
    ),
    'pest-control': _CategoryMeta(
      name: 'Pest Control',
      icon: LucideIcons.bug,
      color: Color(0xFFE11D48),
      bgLight: Color(0xFFFFE4E6),
    ),
  };

  static const Map<String, String> _serviceImageMap = {
    'ceiling-fan-installation': '',
    'ceiling-fan-repair': '',
    'tap-installation': '',
    'tap-repair': '',
    'drain-cleaning': '',
    'deep-home-cleaning': '',
    'kitchen-cleaning': '',
    'bathroom-cleaning': '',
    'interior-painting': '',
    'texture-painting': '',
    'furniture-repair': '',
    'door-installation': '',
    'ac-installation': '',
    'ac-gas-refill': '',
    'ac-deep-cleaning': '',
    'washing-machine-repair': '',
    'refrigerator-repair': '',
    'cockroach-control': '',
    'termite-treatment': '',
  };

  static String _normalizeSlug(String input) {
    return input.trim().toLowerCase().replaceAll(' ', '-').replaceAll('&', 'and');
  }

  static IconData getCategoryIcon(String categorySlugOrName) {
    final slug = _normalizeSlug(categorySlugOrName);
    for (final entry in _categoryMap.entries) {
      if (slug.contains(entry.key) || entry.key.contains(slug) || slug.contains(entry.value.name.toLowerCase())) {
        return entry.value.icon;
      }
    }
    if (slug.contains('electric') || slug.contains('fan') || slug.contains('wiring')) return LucideIcons.zap;
    if (slug.contains('plumb') || slug.contains('tap') || slug.contains('drain') || slug.contains('pipe')) return LucideIcons.droplets;
    if (slug.contains('clean') || slug.contains('wash') || slug.contains('sofa')) return LucideIcons.sparkles;
    if (slug.contains('paint') || slug.contains('wall') || slug.contains('texture')) return LucideIcons.paintRoller;
    if (slug.contains('carpent') || slug.contains('wood') || slug.contains('door') || slug.contains('lock')) return LucideIcons.hammer;
    if (slug.contains('ac') || slug.contains('cool') || slug.contains('air')) return LucideIcons.snowflake;
    if (slug.contains('appliance') || slug.contains('fridge') || slug.contains('tv') || slug.contains('ro')) return LucideIcons.wrench;
    if (slug.contains('pest') || slug.contains('bug') || slug.contains('rat') || slug.contains('termite')) return LucideIcons.bug;
    return LucideIcons.layoutGrid;
  }

  static Color getCategoryColor(String categorySlugOrName) {
    final slug = _normalizeSlug(categorySlugOrName);
    for (final entry in _categoryMap.entries) {
      if (slug.contains(entry.key) || entry.key.contains(slug)) {
        return entry.value.color;
      }
    }
    return AppColors.primary;
  }

  static Color getCategoryBgLight(String categorySlugOrName) {
    final slug = _normalizeSlug(categorySlugOrName);
    for (final entry in _categoryMap.entries) {
      if (slug.contains(entry.key) || entry.key.contains(slug)) {
        return entry.value.bgLight;
      }
    }
    return AppColors.primarySurface;
  }

  static String getCategoryImageUrl(String categorySlugOrName) {
    final slug = _normalizeSlug(categorySlugOrName);
    for (final entry in _categoryMap.entries) {
      if (slug.contains(entry.key) || entry.key.contains(slug)) {
        return entry.value.imageUrl;
      }
    }
    return '';
  }

  static String getServiceImageUrl(String serviceSlug, String categorySlug, String name) {
    final sSlug = _normalizeSlug(serviceSlug.isNotEmpty ? serviceSlug : name);
    if (_serviceImageMap.containsKey(sSlug)) {
      return _serviceImageMap[sSlug]!;
    }
    return getCategoryImageUrl(categorySlug.isNotEmpty ? categorySlug : name);
  }
}

class _CategoryMeta {
  final String name;
  final IconData icon;
  final Color color;
  final Color bgLight;
  final String imageUrl;

  const _CategoryMeta({
    required this.name,
    required this.icon,
    required this.color,
    required this.bgLight,
    this.imageUrl = '',
  });
}
