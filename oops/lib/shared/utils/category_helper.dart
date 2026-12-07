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
      imageUrl: 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=500&auto=format&fit=crop&q=80',
    ),
    'plumbing': _CategoryMeta(
      name: 'Plumbing',
      icon: LucideIcons.droplets,
      color: Color(0xFF2196F3),
      bgLight: AppColors.primarySurface,
      imageUrl: 'https://images.unsplash.com/photo-1585704032915-c3400ca199e7?w=500&auto=format&fit=crop&q=80',
    ),
    'cleaning': _CategoryMeta(
      name: 'Cleaning',
      icon: LucideIcons.sparkles,
      color: AppColors.success,
      bgLight: AppColors.emerald50,
      imageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=500&auto=format&fit=crop&q=80',
    ),
    'painting': _CategoryMeta(
      name: 'Painting',
      icon: LucideIcons.paintRoller,
      color: AppColors.violet500,
      bgLight: AppColors.aiSurface,
      imageUrl: 'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=500&auto=format&fit=crop&q=80',
    ),
    'carpentry': _CategoryMeta(
      name: 'Carpentry',
      icon: LucideIcons.hammer,
      color: AppColors.amber700,
      bgLight: AppColors.warningSurface,
      imageUrl: 'https://images.unsplash.com/photo-1538688525198-9b88f6f53126?w=500&auto=format&fit=crop&q=80',
    ),
    'ac-repair': _CategoryMeta(
      name: 'AC Repair',
      icon: LucideIcons.snowflake,
      color: Color(0xFF06B6D4),
      bgLight: Color(0xFFCFFAFE),
      imageUrl: 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=500&auto=format&fit=crop&q=80',
    ),
    'appliance-repair': _CategoryMeta(
      name: 'Appliance Repair',
      icon: LucideIcons.wrench,
      color: Color(0xFFF97316),
      bgLight: AppColors.orange100,
      imageUrl: 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=500&auto=format&fit=crop&q=80',
    ),
    'pest-control': _CategoryMeta(
      name: 'Pest Control',
      icon: LucideIcons.bug,
      color: Color(0xFFE11D48),
      bgLight: Color(0xFFFFE4E6),
      imageUrl: 'https://images.unsplash.com/photo-1611284446314-60a55ac0d49d?w=500&auto=format&fit=crop&q=80',
    ),
  };

  static const Map<String, String> _serviceImageMap = {
    'ceiling-fan-installation': 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=500&auto=format&fit=crop&q=80',
    'ceiling-fan-repair': 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=500&auto=format&fit=crop&q=80',
    'tap-installation': 'https://images.unsplash.com/photo-1585704032915-c3400ca199e7?w=500&auto=format&fit=crop&q=80',
    'tap-repair': 'https://images.unsplash.com/photo-1507652313519-d4e9174996dd?w=500&auto=format&fit=crop&q=80',
    'drain-cleaning': 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=500&auto=format&fit=crop&q=80',
    'deep-home-cleaning': 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=500&auto=format&fit=crop&q=80',
    'kitchen-cleaning': 'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?w=500&auto=format&fit=crop&q=80',
    'bathroom-cleaning': 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=500&auto=format&fit=crop&q=80',
    'interior-painting': 'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=500&auto=format&fit=crop&q=80',
    'texture-painting': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?w=500&auto=format&fit=crop&q=80',
    'furniture-repair': 'https://images.unsplash.com/photo-1538688525198-9b88f6f53126?w=500&auto=format&fit=crop&q=80',
    'door-installation': 'https://images.unsplash.com/photo-1513694203232-719a280e022f?w=500&auto=format&fit=crop&q=80',
    'ac-installation': 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=500&auto=format&fit=crop&q=80',
    'ac-gas-refill': 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=500&auto=format&fit=crop&q=80',
    'ac-deep-cleaning': 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=500&auto=format&fit=crop&q=80',
    'washing-machine-repair': 'https://images.unsplash.com/photo-1610557892470-55d9e80c0bce?w=500&auto=format&fit=crop&q=80',
    'refrigerator-repair': 'https://images.unsplash.com/photo-1571175443880-49e1d25b2bc5?w=500&auto=format&fit=crop&q=80',
    'cockroach-control': 'https://images.unsplash.com/photo-1611284446314-60a55ac0d49d?w=500&auto=format&fit=crop&q=80',
    'termite-treatment': 'https://images.unsplash.com/photo-1611284446314-60a55ac0d49d?w=500&auto=format&fit=crop&q=80',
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
    return 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=500&auto=format&fit=crop&q=80';
  }

  // 3D category art bundled from Microsoft Fluent Emoji (MIT, see
  // assets/icons/fluent/LICENSE). Keyword order matters: first match wins.
  static const List<MapEntry<String, String>> _category3d = [
    MapEntry('electric', 'high_voltage'),
    MapEntry('wiring', 'high_voltage'),
    MapEntry('plumb', 'plunger'),
    MapEntry('pest', 'cockroach'),
    MapEntry('clean', 'broom'),
    MapEntry('paint', 'paintbrush'),
    MapEntry('carpent', 'carpentry_saw'),
    MapEntry('furniture', 'carpentry_saw'),
    MapEntry('ac', 'snowflake'),
    MapEntry('air-condition', 'snowflake'),
    MapEntry('appliance', 'toolbox'),
    MapEntry('repair', 'toolbox'),
    MapEntry('home', 'house'),
    MapEntry('general', 'house'),
  ];

  /// Bundled 3D illustration for a category, or null when none fits
  /// (callers then fall back to the photo / icon).
  static String? getCategory3dAsset(String categorySlugOrName) {
    final slug = _normalizeSlug(categorySlugOrName);
    for (final e in _category3d) {
      final hit = e.key == 'ac'
          ? (slug == 'ac' || slug.startsWith('ac-') || slug.contains('-ac-') || slug.endsWith('-ac'))
          : slug.contains(e.key);
      if (hit) return 'assets/icons/fluent/${e.value}.png';
    }
    return null;
  }

  // Services without their own photo borrow the closest matching one, so a
  // category's cards are not all the same picture.
  static const Map<String, String> _serviceImageAlias = {
    'fan-repair': 'ceiling-fan-repair',
    'light-installation': 'ceiling-fan-installation',
    'mcb-replacement': 'ceiling-fan-repair',
    'switch-board-repair': 'ceiling-fan-installation',
    'house-wiring-inspection': 'ceiling-fan-repair',
    'pipe-leakage-repair': 'tap-repair',
    'bathroom-plumbing': 'tap-installation',
    'water-tank-cleaning': 'drain-cleaning',
    'ac-service': 'ac-installation',
    'ac-compressor-repair': 'ac-deep-cleaning',
    'ac-water-leakage': 'ac-gas-refill',
    'sofa-cleaning': 'kitchen-cleaning',
    'office-cleaning': 'deep-home-cleaning',
    'balcony-cleaning': 'bathroom-cleaning',
    'exterior-painting': 'texture-painting',
    'ceiling-painting': 'interior-painting',
    'room-repainting': 'interior-painting',
    'waterproof-coating': 'texture-painting',
    'cabinet-installation': 'furniture-repair',
    'wooden-shelf-installation': 'furniture-repair',
    'window-repair': 'door-installation',
    'lock-installation': 'door-installation',
    'microwave-repair': 'washing-machine-repair',
    'induction-repair': 'refrigerator-repair',
    'water-purifier-service': 'refrigerator-repair',
    'tv-installation': 'washing-machine-repair',
    'mosquito-control': 'termite-treatment',
    'rodent-control': 'cockroach-control',
    'bed-bug-treatment': 'termite-treatment',
    'general-pest-control': 'cockroach-control',
  };

  static String getServiceImageUrl(String serviceSlug, String categorySlug, String name) {
    var sSlug = _normalizeSlug(serviceSlug.isNotEmpty ? serviceSlug : name);
    if (!_serviceImageMap.containsKey(sSlug) && _serviceImageAlias.containsKey(sSlug)) {
      sSlug = _serviceImageAlias[sSlug]!;
    }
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
