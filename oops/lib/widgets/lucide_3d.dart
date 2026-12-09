import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Flat Lucide line icon, keyed by the old emoji asset name so existing call
/// sites keep working. Neutral ink by default; `color` overrides it.
class Lucide3D extends StatelessWidget {
  final String name;
  final double? size;
  final Color? color;
  const Lucide3D(this.name, {super.key, this.size, this.color});

  /// Drop-in for `Image.asset('assets/icons/<set>/<name>.png', width:, height:)`.
  /// Any other named argument of Image.asset is ignored.
  static Widget asset(
    String path, {
    double? width,
    double? height,
    BoxFit? fit,
    Key? key,
  }) {
    final base = path.split('/').last.replaceAll('.png', '');
    return Lucide3D(base, key: key, size: width ?? height);
  }

  /// Accent colour for an asset path/name (used to tint category tiles).
  static Color accentFor(String path) {
    final base = path.split('/').last.replaceAll('.png', '');
    return _spec(base).$2.last;
  }

  static const _gold = [Color(0xFFFFD54F), Color(0xFFF59E0B)];
  static const _green = [Color(0xFF4ADE80), Color(0xFF16A34A)];
  static const _red = [Color(0xFFFB7185), Color(0xFFE11D48)];
  static const _blue = [Color(0xFF60A5FA), Color(0xFF2563EB)];
  static const _teal = [Color(0xFF2DD4BF), Color(0xFF0D9488)];
  static const _violet = [Color(0xFFA78BFA), Color(0xFF7C3AED)];
  static const _orange = [Color(0xFFFB923C), Color(0xFFEA580C)];
  static const _slate = [Color(0xFF94A3B8), Color(0xFF475569)];
  static const _pink = [Color(0xFFF9A8D4), Color(0xFFDB2777)];

  static (IconData, List<Color>) _spec(String n) {
    switch (n) {
      case 'alarm_clock':
        return (LucideIcons.alarmClock, _orange);
      case 'bell':
        return (LucideIcons.bell, _gold);
      case 'briefcase':
        return (LucideIcons.briefcase, _orange);
      case 'broom':
        return (LucideIcons.brushCleaning, _teal);
      case 'bust_in_silhouette':
        return (LucideIcons.user, _slate);
      case 'calendar':
      case 'spiral_calendar':
        return (LucideIcons.calendarDays, _red);
      case 'camera':
        return (LucideIcons.camera, _slate);
      case 'carpentry_saw':
        return (LucideIcons.hammer, _orange);
      case 'check_mark_button':
        return (LucideIcons.check, _green);
      case 'clipboard':
        return (LucideIcons.clipboardList, _blue);
      case 'cockroach':
        return (LucideIcons.bug, _red);
      case 'construction_worker':
        return (LucideIcons.hardHat, _gold);
      case 'credit_card':
        return (LucideIcons.creditCard, _blue);
      case 'cross_mark':
        return (LucideIcons.x, _red);
      case 'door':
        return (LucideIcons.doorOpen, _orange);
      case 'envelope':
        return (LucideIcons.mail, _blue);
      case 'gear':
        return (LucideIcons.settings, _slate);
      case 'globe_with_meridians':
        return (LucideIcons.globe, _blue);
      case 'hammer_and_wrench':
        return (LucideIcons.hammer, _orange);
      case 'headphone':
        return (LucideIcons.headphones, _violet);
      case 'high_voltage':
        return (LucideIcons.zap, _gold);
      case 'hourglass_not_done':
        return (LucideIcons.hourglass, _gold);
      case 'house':
        return (LucideIcons.house, _teal);
      case 'locked':
        return (LucideIcons.lock, _slate);
      case 'magnifying_glass_tilted_left':
        return (LucideIcons.search, _blue);
      case 'memo':
        return (LucideIcons.fileText, _blue);
      case 'spiral_notepad':
        return (LucideIcons.clipboardList, _violet);
      case 'money_bag':
        return (LucideIcons.banknote, _green);
      case 'purse':
        return (LucideIcons.wallet, _green);
      case 'paintbrush':
        return (LucideIcons.paintbrush, _pink);
      case 'party_popper':
        return (LucideIcons.partyPopper, _pink);
      case 'pencil':
        return (LucideIcons.pencil, _gold);
      case 'plunger':
        return (LucideIcons.droplets, _blue);
      case 'receipt':
        return (LucideIcons.receipt, _teal);
      case 'red_heart':
        return (LucideIcons.heart, _red);
      case 'red_question_mark':
        return (LucideIcons.info, _blue);
      case 'robot':
        return (LucideIcons.bot, _violet);
      case 'round_pushpin':
        return (LucideIcons.mapPin, _red);
      case 'shield':
        return (LucideIcons.shield, _blue);
      case 'snowflake':
        return (LucideIcons.snowflake, _blue);
      case 'speaker_high_volume':
        return (LucideIcons.volume2, _blue);
      case 'speech_balloon':
        return (LucideIcons.messageCircle, _teal);
      case 'star':
        return (LucideIcons.star, _gold);
      case 'telephone_receiver':
        return (LucideIcons.phone, _green);
      case 'warning':
        return (LucideIcons.triangleAlert, _orange);
      case 'wastebasket':
        return (LucideIcons.trash2, _red);
      case 'wrapped_gift':
        return (LucideIcons.gift, _pink);
      case 'toolbox':
      default:
        return (LucideIcons.wrench, _violet);
    }
  }

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder breaks inside IntrinsicHeight, so only use it when the
    // size has to come from the parent.
    if (size != null) return _tile(size!);
    return LayoutBuilder(
      builder: (context, c) {
        final s = c.biggest.shortestSide.isFinite
            ? c.biggest.shortestSide
            : 24.0;
        return _tile(s);
      },
    );
  }

  // Flat line icon: neutral ink by default, colour only where it carries
  // meaning (done / failed / rating / warning).
  Widget _tile(double s) {
    final (icon, g) = _spec(name);
    return SizedBox(
      width: s,
      height: s,
      child: Center(
        child: Icon(icon, size: s * 0.8, color: color ?? _ink(name, g)),
      ),
    );
  }

  static Color _ink(String n, List<Color> g) {
    switch (n) {
      case 'check_mark_button':
        return const Color(0xFF059669);
      case 'cross_mark':
      case 'wastebasket':
        return const Color(0xFFDC2626);
      case 'star':
        return const Color(0xFFD97706);
      case 'warning':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF1F2937);
    }
  }
}
