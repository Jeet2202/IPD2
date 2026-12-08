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
      imageUrl: 'https://images.unsplash.com/photo-1670989292166-8b20b9530438?w=500&auto=format&fit=crop&q=80',
    ),
  };

  static const Map<String, String> _serviceImageMap = {
    'ceiling-fan-installation': 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=500&auto=format&fit=crop&q=80',
    'ceiling-fan-repair': 'https://images.unsplash.com/photo-1758118680010-8dedc15a9542?w=500&auto=format&fit=crop&q=80',
    'tap-installation': 'https://images.unsplash.com/photo-1585704032915-c3400ca199e7?w=500&auto=format&fit=crop&q=80',
    'tap-repair': 'https://images.unsplash.com/photo-1507652313519-d4e9174996dd?w=500&auto=format&fit=crop&q=80',
    'drain-cleaning': 'https://images.unsplash.com/photo-1654440122140-f1fc995ddb34?w=500&auto=format&fit=crop&q=80',
    'deep-home-cleaning': 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=500&auto=format&fit=crop&q=80',
    'kitchen-cleaning': 'https://images.unsplash.com/photo-1556911220-e15b29be8c8f?w=500&auto=format&fit=crop&q=80',
    'bathroom-cleaning': 'https://images.unsplash.com/photo-1776585617123-84cb50100bd0?w=500&auto=format&fit=crop&q=80',
    'interior-painting': 'https://images.unsplash.com/photo-1562259949-e8e7689d7828?w=500&auto=format&fit=crop&q=80',
    'texture-painting': 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?w=500&auto=format&fit=crop&q=80',
    'furniture-repair': 'https://images.unsplash.com/photo-1538688525198-9b88f6f53126?w=500&auto=format&fit=crop&q=80',
    'door-installation': 'https://images.unsplash.com/photo-1513694203232-719a280e022f?w=500&auto=format&fit=crop&q=80',
    'ac-installation': 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?w=500&auto=format&fit=crop&q=80',
    'ac-gas-refill': 'https://images.unsplash.com/photo-1792799881226-e841c0f9c125?w=500&auto=format&fit=crop&q=80',
    'ac-deep-cleaning': 'https://images.unsplash.com/photo-1792799888905-8696bd32a11a?w=500&auto=format&fit=crop&q=80',
    'washing-machine-repair': 'https://images.unsplash.com/photo-1610557892470-55d9e80c0bce?w=500&auto=format&fit=crop&q=80',
    'refrigerator-repair': 'https://images.unsplash.com/photo-1571175443880-49e1d25b2bc5?w=500&auto=format&fit=crop&q=80',
    'cockroach-control': 'https://images.unsplash.com/photo-1759379077720-b099c6cf2f71?w=500&auto=format&fit=crop&q=80',
    'termite-treatment': 'https://images.unsplash.com/photo-1776755807939-be6d81079f2c?w=500&auto=format&fit=crop&q=80',
    // Unsplash (free licence); photographers are credited in assets/images/services/UNSPLASH_CREDITS.txt
    'fan-repair': 'https://images.unsplash.com/photo-1609519479841-5fd3b2884e17?w=500&auto=format&fit=crop&q=80',
    'light-installation': 'https://images.unsplash.com/photo-1542768581-0ddb91c116ef?w=500&auto=format&fit=crop&q=80',
    'switch-board-repair': 'https://images.unsplash.com/photo-1635335874521-7987db781153?w=500&auto=format&fit=crop&q=80',
    'house-wiring-inspection': 'https://images.unsplash.com/photo-1646640381839-02748ae8ddf0?w=500&auto=format&fit=crop&q=80',
    'pipe-leakage-repair': 'https://images.unsplash.com/photo-1676210134188-4c05dd172f89?w=500&auto=format&fit=crop&q=80',
    'bathroom-plumbing': 'https://images.unsplash.com/photo-1620626011761-996317b8d101?w=500&auto=format&fit=crop&q=80',
    'ac-service': 'https://images.unsplash.com/photo-1642749776312-aa42ce20c9f5?w=500&auto=format&fit=crop&q=80',
    'ac-compressor-repair': 'https://images.unsplash.com/photo-1718203862467-c33159fdc504?w=500&auto=format&fit=crop&q=80',
    'ac-water-leakage': 'https://images.unsplash.com/photo-1762341123870-d706f257a12e?w=500&auto=format&fit=crop&q=80',
    'sofa-cleaning': 'https://images.unsplash.com/photo-1686178827149-6d55c72d81df?w=500&auto=format&fit=crop&q=80',
    'office-cleaning': 'https://images.unsplash.com/photo-1627905646269-7f034dcc5738?w=500&auto=format&fit=crop&q=80',
    'exterior-painting': 'https://images.unsplash.com/photo-1688573156630-950f631f1c38?w=500&auto=format&fit=crop&q=80',
    'ceiling-painting': 'https://images.unsplash.com/photo-1511822148790-e7b58ba14c72?w=500&auto=format&fit=crop&q=80',
    'room-repainting': 'https://images.unsplash.com/photo-1693985120993-e9b203ce7631?w=500&auto=format&fit=crop&q=80',
    'waterproof-coating': 'https://images.unsplash.com/photo-1635424709845-3a85ad5e1f5e?w=500&auto=format&fit=crop&q=80',
    'cabinet-installation': 'https://images.unsplash.com/photo-1602028915047-37269d1a73f7?w=500&auto=format&fit=crop&q=80',
    'wooden-shelf-installation': 'https://images.unsplash.com/photo-1659930087003-2d64e33181f7?w=500&auto=format&fit=crop&q=80',
    'lock-installation': 'https://images.unsplash.com/flagged/photo-1564767609213-c75ee685263a?w=500&auto=format&fit=crop&q=80',
    'microwave-repair': 'https://images.unsplash.com/photo-1585659722983-3a675dabf23d?w=500&auto=format&fit=crop&q=80',
    'induction-repair': 'https://images.unsplash.com/photo-1759239572496-4ec13e7643d6?w=500&auto=format&fit=crop&q=80',
    'tv-installation': 'https://images.unsplash.com/photo-1665827488605-7717598fdf78?w=500&auto=format&fit=crop&q=80',
    'mosquito-control': 'https://images.unsplash.com/photo-1698566445612-b6e552371334?w=500&auto=format&fit=crop&q=80',
    'rodent-control': 'https://images.unsplash.com/photo-1624116518496-993146f67f4a?w=500&auto=format&fit=crop&q=80',
    'general-pest-control': 'https://images.unsplash.com/photo-1670989292166-8b20b9530438?w=500&auto=format&fit=crop&q=80',
    'bed-bug-treatment': 'https://images.unsplash.com/photo-1729294428628-6d97177fd053?w=500&auto=format&fit=crop&q=80',
    'water-tank-cleaning': 'https://images.unsplash.com/photo-1787672357817-0840af8debbf?w=500&auto=format&fit=crop&q=80',
    'balcony-cleaning': 'https://images.unsplash.com/photo-1758273238415-01ec03d9ef27?w=500&auto=format&fit=crop&q=80',
    'mcb-replacement': 'https://images.unsplash.com/photo-1758101755915-462eddc23f57?w=500&auto=format&fit=crop&q=80',
    'window-repair': 'https://images.unsplash.com/photo-1783587616528-a37972228563?w=500&auto=format&fit=crop&q=80',
    'water-purifier-service': 'https://images.unsplash.com/photo-1662460150087-541eed218e0b?w=500&auto=format&fit=crop&q=80',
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
    return getVariedServiceImageUrl(serviceSlug, categorySlug, name);
  }

  // Services (by key in [_serviceImageMap]) whose photos can stand in for a
  // job/service that has no photo of its own, so unmatched items in one list do
  // not all show the same picture.
  static const Map<String, List<String>> _categoryPhotoPools = {
    'electrical': ['ceiling-fan-installation', 'fan-repair', 'light-installation', 'mcb-replacement', 'switch-board-repair', 'house-wiring-inspection', 'ceiling-fan-repair'],
    'plumbing': ['tap-installation', 'tap-repair', 'drain-cleaning', 'pipe-leakage-repair', 'bathroom-plumbing'],
    'cleaning': ['deep-home-cleaning', 'kitchen-cleaning', 'bathroom-cleaning', 'sofa-cleaning', 'office-cleaning', 'balcony-cleaning', 'water-tank-cleaning'],
    'painting': ['interior-painting', 'exterior-painting', 'texture-painting', 'ceiling-painting', 'room-repainting', 'waterproof-coating'],
    'carpentry': ['furniture-repair', 'door-installation', 'cabinet-installation', 'wooden-shelf-installation', 'lock-installation', 'window-repair'],
    'ac-repair': ['ac-service', 'ac-installation', 'ac-gas-refill', 'ac-deep-cleaning', 'ac-compressor-repair', 'ac-water-leakage'],
    'appliance-repair': ['washing-machine-repair', 'refrigerator-repair', 'microwave-repair', 'induction-repair', 'tv-installation', 'water-purifier-service'],
    'pest-control': ['general-pest-control', 'termite-treatment', 'cockroach-control', 'bed-bug-treatment', 'rodent-control', 'mosquito-control'],
    'general': ['deep-home-cleaning', 'ceiling-fan-installation', 'tap-installation', 'interior-painting', 'furniture-repair', 'ac-service', 'light-installation', 'drain-cleaning'],
  };

  /// Photo for a service/job. A service with its own photo always gets it.
  /// Otherwise a photo is picked from the category's pool, spread by the name
  /// and by [variant] (pass the list index so neighbours differ).
  static String getVariedServiceImageUrl(
    String serviceSlug,
    String categorySlug,
    String name, {
    int variant = 0,
  }) {
    var sSlug = _normalizeSlug(serviceSlug.isNotEmpty ? serviceSlug : name);
    if (!_serviceImageMap.containsKey(sSlug) && _serviceImageAlias.containsKey(sSlug)) {
      sSlug = _serviceImageAlias[sSlug]!;
    }
    if (_serviceImageMap.containsKey(sSlug)) return _serviceImageMap[sSlug]!;

    final cat = _normalizeSlug(categorySlug.isNotEmpty ? categorySlug : name);
    String? poolKey;
    for (final k in _categoryPhotoPools.keys) {
      if (k != 'general' && (cat.contains(k) || k.contains(cat))) {
        poolKey = k;
        break;
      }
    }
    final pool = _categoryPhotoPools[poolKey ?? 'general']!;
    var h = 0;
    for (final c in name.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    final key = pool[(h + variant) % pool.length];
    return _serviceImageMap[key] ?? getCategoryImageUrl(categorySlug.isNotEmpty ? categorySlug : name);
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
