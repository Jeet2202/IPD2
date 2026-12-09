import 'package:flutter/material.dart';

/// Ally design tokens.
///
/// Rules:
///  * Never hard-code a colour in a screen — add/choose a token here.
///  * Brand blue (`primary*`) is for primary actions, active states and links only.
///  * Neutrals follow an Airbnb-style warm-free grey ramp: near-black ink,
///    mid-grey secondary text, hairline borders, very light canvas.
class AppColors {
  AppColors._();

  // ─── Brand · "Cobalt Azure" ────────────────────────────────────────────────
  static const Color primary        = Color(0xFF0B5CFF);
  static const Color primaryLight   = Color(0xFF4D88FF);
  static const Color primaryDark    = Color(0xFF0846CC);
  static const Color primaryDeep    = Color(0xFF062F8C); // headers / dark hero
  static const Color primarySurface = Color(0xFFF2F2F2); // tinted bg (neutral, not blue)
  static const Color primaryTint    = Color(0xFFE8E8E8); // chips / selected (neutral)
  static const Color primaryBorder  = Color(0xFFD4D4D4);
  static const Color accentSky      = Color(0xFF0A7FD0); // AA-contrast secondary blue

  static const Color secondary      = Color(0xFF10B981);
  static const Color secondaryLight = Color(0xFF34D399);
  static const Color secondaryDark  = Color(0xFF059669);

  static const Color accent         = Color(0xFFF59E0B);

  // AI Feature Accent (Dedicated Indigo/Violet scale)
  static const Color aiAccent         = Color(0xFF6366F1);
  static const Color aiSubtleBg       = Color(0xFFEEF2FF);
  static const Color aiBorder         = Color(0xFFC7D2FE);
  static const Color aiSurface        = Color(0xFFF5F3FF);

  // ─── Neutrals ──────────────────────────────────────────────────────────────
  static const Color background     = Color(0xFFF7F7F7);
  static const Color surface        = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF2F2F2);

  static const Color textPrimary    = Color(0xFF222222);
  static const Color textSecondary  = Color(0xFF6A6A6A);
  static const Color textHint       = Color(0xFF9B9B9B);
  static const Color textDisabled   = Color(0xFFD4D4D4);

  static const Color divider        = Color(0xFFEBEBEB);
  static const Color border         = Color(0xFFDDDDDD);
  static const Color cardBorder     = Color(0xFFEBEBEB);
  static const Color cardShadow     = Color(0x14000000); // 8% black

  // ─── Semantic ──────────────────────────────────────────────────────────────
  static const Color success        = Color(0xFF10B981);
  static const Color successDark    = Color(0xFF059669);
  static const Color warning        = Color(0xFFF59E0B);
  static const Color warningDark    = Color(0xFFD97706);
  static const Color error          = Color(0xFFEF4444);
  static const Color errorDark      = Color(0xFFDC2626);
  static const Color info           = Color(0xFF3B82F6);

  // Tinted surfaces for badges, chips, and banners
  static const Color secondarySurface = Color(0xFFD1FAE5);
  static const Color successSurface   = Color(0xFFD1FAE5);
  static const Color warningSurface   = Color(0xFFFEF3C7);
  static const Color errorSurface     = Color(0xFFFEE2E2);
  static const Color infoSurface      = Color(0xFFF2F2F2);

  static const Color starRating     = Color(0xFFFBBF24);

  static const Color shimmerBase      = Color(0xFFEBEBEB);
  static const Color shimmerHighlight = Color(0xFFF7F7F7);

  // ─── Neutral ramp (names kept for backward-compat: slateNNN) ───────────────
  static const Color slate50        = Color(0xFFF7F7F7);
  static const Color slate100       = Color(0xFFF2F2F2);
  static const Color slate200       = Color(0xFFEBEBEB);
  static const Color slate300       = Color(0xFFD4D4D4);
  static const Color slate400       = Color(0xFF9B9B9B);
  static const Color slate500       = Color(0xFF6A6A6A);
  static const Color slate600       = Color(0xFF4F4F4F);
  static const Color slate700       = Color(0xFF363636);
  static const Color slate800       = Color(0xFF262626);
  static const Color slate900       = Color(0xFF222222);

  // ─── Dark theme palette ────────────────────────────────────────────────────
  static const Color darkBackground     = Color(0xFF121212);
  static const Color darkSurface        = Color(0xFF1C1C1E);
  static const Color darkSurfaceVariant = Color(0xFF2C2C2E);
  static const Color darkTextPrimary    = Color(0xFFF7F7F7);
  static const Color darkTextSecondary  = Color(0xFFC7C7C7);
  static const Color darkBorder         = Color(0xFF3A3A3C);

  // ─── Extended status palette (used by badges, banners, trust cues) ─────────
  static const Color aiDark = Color(0xFF4F46E5);
  static const Color amber200 = Color(0xFFFDE68A);
  static const Color amber300 = Color(0xFFFCD34D);
  static const Color amber50 = Color(0xFFFFFBEB);
  static const Color amber700 = Color(0xFFB45309);
  static const Color amber800 = Color(0xFF92400E);
  static const Color amber900 = Color(0xFF78350F);
  static const Color blue300 = Color(0xFF93C5FD);
  static const Color emerald200 = Color(0xFFA7F3D0);
  static const Color emerald50 = Color(0xFFECFDF5);
  static const Color emerald700 = Color(0xFF047857);
  static const Color emerald800 = Color(0xFF065F46);
  static const Color green100 = Color(0xFFDCFCE7);
  static const Color green200 = Color(0xFFBBF7D0);
  static const Color green300 = Color(0xFF86EFAC);
  static const Color green50 = Color(0xFFF0FDF4);
  static const Color green600 = Color(0xFF16A34A);
  static const Color green700 = Color(0xFF15803D);
  static const Color green800 = Color(0xFF166534);
  static const Color green900 = Color(0xFF14532D);
  static const Color orange100 = Color(0xFFFFEDD5);
  static const Color orange50 = Color(0xFFFFF7ED);
  static const Color orange600 = Color(0xFFEA580C);
  static const Color red200 = Color(0xFFFECACA);
  static const Color red300 = Color(0xFFFCA5A5);
  static const Color red50 = Color(0xFFFEF2F2);
  static const Color red700 = Color(0xFFB91C1C);
  static const Color red800 = Color(0xFF991B1B);
  static const Color red900 = Color(0xFF7F1D1D);
  static const Color sky100 = Color(0xFFE0F2FE);
  static const Color sky200 = Color(0xFFBAE6FD);
  static const Color sky400 = Color(0xFF38BDF8);
  static const Color sky50 = Color(0xFFF0F9FF);
  static const Color sky600 = Color(0xFF0284C7);
  static const Color sky700 = Color(0xFF0369A1);
  static const Color teal600 = Color(0xFF0D9488);
  static const Color teal700 = Color(0xFF0F766E);
  static const Color teal800 = Color(0xFF115E59);
  static const Color violet100 = Color(0xFFEDE9FE);
  static const Color violet200 = Color(0xFFDDD6FE);
  static const Color violet500 = Color(0xFF8B5CF6);
  static const Color violet600 = Color(0xFF7C3AED);
  static const Color violet800 = Color(0xFF5B21B6);
  static const Color yellow500 = Color(0xFFEAB308);
  // Black overlays for shadows
  static const Color black04 = Color(0x0A000000);
  static const Color black08 = Color(0x14000000);
  static const Color black10 = Color(0x1A000000);
  // Added for Material-colour migration
  static const Color teal200 = Color(0xFF99F6E4);
  static const Color teal50 = Color(0xFFF0FDFA);
  static const Color violet700 = Color(0xFF6D28D9);
}
