import 'package:material_ui/material_ui.dart';

/// Warm Vanguard / Chocolate & Pure White color tokens derived from
/// `inpo/stitch_remix_of_seman_safe_route_tracker`.
abstract final class AppColors {
  // Base canvas & pure white surfaces
  static const canvas = Color(0xFFFFFFFF);
  static const surface = Color(0xFFFFFFFF);
  static const logoCanvas = Color(0xFFF8F5EE);
  static const mapCanvas = Color(0xFFFAF8F7);
  static const mapGrid = Color(0xFFEBE4E0);
  static const buildingTop = Color(0xFFFFFFFF);
  static const buildingRight = Color(0xFFEFE8E3);
  static const buildingLeft = Color(0xFFE4DCD6);

  // Deep Chocolate & Warm Cocoa hierarchy
  static const primary = Color(0xFF3E2723);
  static const primaryDark = Color(0xFF271310);
  static const primaryDeep = Color(0xFF2B1611);
  static const primarySecondary = Color(0xFF4E342E);
  static const cocoa = Color(0xFF8D6E63);
  static const cocoaMuted = Color(0xFF6D4C41);
  static const cocoaLight = Color(0xFFD7CCC8);
  static const cocoaSurface = Color(0xFFF5EBE6);
  static const pillNeutralBg = Color(0xFFF5F2F0);
  static const outlineSoft = Color(0xFFEFEBE9);
  static const headerBorder = Color(0xFFF0EAE6);

  // Warm Stone neutrals (Report & Config cards)
  static const stoneBorder = Color(0xFFE7E5E4);
  static const stoneSubtle = Color(0xFFF5F5F4);
  static const stoneMuted = Color(0xFF78716C);
  static const stoneLabel = Color(0xFF57534E);
  static const stoneText = Color(0xFF1C1917);

  // Navigation bar active highlight (warm coral-peach on deep chocolate)
  static const navActivePeach = Color(0xFFFFCCBC);
  static const navActiveWarm = Color(0xFFFFB5A0);

  // Safety-critical SOS & Dim Path alert palette (strictly reserved)
  static const sosRed = Color(0xFFD84315);
  static const sosBright = Color(0xFFE65100);
  static const sosSurface = Color(0xFFFBE9E7);
  static const sosText = Color(0xFFBF360C);
  static const sosBorder = Color(0xFFFFCCBC);

  // Illumination & Safety Status semantics
  static const wellLitAmber = Color(0xFFF57C00);
  static const activeGreen = Color(0xFF2E7D32);

  static const safeGreen = Color(0xFF16A34A);
  static const safeBg = Color(0xFFDCFCE7);
  static const safeBorder = Color(0xFF86EFAC);
  static const safeChipBg = Color(0xFFECFDF5);
  static const safeChipBorder = Color(0xFFA7F3D0);
  static const safeChipText = Color(0xFF065F46);

  static const cautionAmber = Color(0xFFD97706);
  static const cautionBg = Color(0xFFFEF3C7);
  static const cautionBorder = Color(0xFFFCD34D);

  static const unsafeRed = Color(0xFFDC2626);
  static const unsafeBg = Color(0xFFFEE2E2);
  static const unsafeBorder = Color(0xFFFCA5A5);
}
