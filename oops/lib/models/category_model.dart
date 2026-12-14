import 'package:flutter/material.dart';
import '../shared/utils/category_helper.dart';

class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String icon;
  final String image;
  final int serviceCount;
  final bool isActive;

  /// Typical arrival time in minutes; null when the admin has not set one.
  final int? etaMinutes;

  const CategoryModel({
    required this.id,
    required this.name,
    this.slug = '',
    this.icon = '',
    this.image = '',
    this.serviceCount = 0,
    this.isActive = true,
    this.etaMinutes,
  });

  String get resolvedImage => image.isNotEmpty ? image : CategoryHelper.getCategoryImageUrl(slug.isNotEmpty ? slug : name);
  IconData get resolvedIcon => CategoryHelper.getCategoryIcon(slug.isNotEmpty ? slug : name);
  Color get resolvedColor => CategoryHelper.getCategoryColor(slug.isNotEmpty ? slug : name);
  Color get resolvedBgLight => CategoryHelper.getCategoryBgLight(slug.isNotEmpty ? slug : name);

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String? ?? json['_id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        icon: json['icon'] as String? ?? '',
        image: json['image_url'] as String? ?? json['image'] as String? ?? '',
        serviceCount: json['service_count'] as int? ?? json['serviceCount'] as int? ?? 0,
        isActive: json['is_active'] as bool? ?? json['isActive'] as bool? ?? true,
        etaMinutes: (json['eta_minutes'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'icon': icon,
        'image_url': image,
        'service_count': serviceCount,
        'is_active': isActive,
        if (etaMinutes != null) 'eta_minutes': etaMinutes,
      };
}
