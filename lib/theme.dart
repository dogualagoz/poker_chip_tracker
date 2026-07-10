import 'package:flutter/material.dart';

/// Design palette: dark green felt + gold accents (converted from the
/// design's oklch values).
abstract final class AppColors {
  static const bgDeep = Color(0xFF030704);
  static const bg = Color(0xFF030F05);
  static const surface = Color(0xFF041C0B);
  static const surfaceBorder = Color(0xFF183B23);
  static const inputBg = Color(0xFF030F05);
  static const inputBorder = Color(0xFF26422D);
  static const felt = Color(0xFF0B2B16);
  static const feltLight = Color(0xFF12361E);
  static const tableRim = Color(0xFF937636);
  static const gold = Color(0xFFDEB866);
  static const goldText = Color(0xFFECC980);
  static const goldBright = Color(0xFFF6D389);
  static const goldGradTop = Color(0xFFEBC166);
  static const goldGradBottom = Color(0xFFD19936);
  static const text = Color(0xFFEEE7D9);
  static const textMuted = Color(0xFFA49E91);
  static const textDim = Color(0xFF958E82);
  static const textFaint = Color(0xFF887F6C);
  static const redBg = Color(0xFF590A0E);
  static const redFg = Color(0xFFFFE2DE);
  static const redBtnBg = Color(0xFF4C1010);
  static const redBtnFg = Color(0xFFFED2CD);
  static const redBorder = Color(0xFFA83634);
  static const stackRed = Color(0xFFAD524D);
  static const tealBg = Color(0xFF004041);
  static const tealFg = Color(0xFFD8F5F5);
  static const tealBorder = Color(0xFF008687);
  static const orangeTop = Color(0xFFF4A25C);
  static const orangeBottom = Color(0xFFD27830);
  static const allinBorder = Color(0xFFE78A45);
  static const allinText = Color(0xFFFFB880);
  static const allinBg = Color(0xFF022710);
  static const avatarGold = Color(0xFFCBA960);
  static const avatarFolded = Color(0xFF574240);
  static const onGold = Color(0xFF041107);
  static const cardFace = Color(0xFFE4DDCF);
  static const cardBorder = Color(0xFF9C7B31);
  static const cardHidden = Color(0xFF16261A);
  static const cardHiddenBorder = Color(0xFF374E3D);
  static const seatSelected = Color(0xFFFFB972);
  static const seatSelectedBorder = Color(0xFFFFE7CE);
  static const seatBorder = Color(0xFF2D5137);
  static const dealerBg = Color(0xFFE4DDCF);
  static const dealerText = Color(0xFF061B0D);
  static const rankGrey = Color(0xFF495A4D);
  static const chipDark = Color(0xFF142A1A);
  static const chipDarkBorder = Color(0xFF33503A);
  static const confirmedBg = Color(0xFF223226);
  static const goldFaint = Color(0xFF785F28);
  static const divider = Color(0xFF1E3A26);
  static const panelBg = Color(0xFF021106);
  static const panelBorder = Color(0xFF2D5137);
  static const btnDark = Color(0xFF0F2516);
  static const btnDarkBorder = Color(0xFF405D48);
}

const kSerif = 'PlayfairDisplay';
const kSans = 'Inter';

/// Playfair Display numerals for stacks/pots.
TextStyle serif(double size,
        {FontWeight weight = FontWeight.w700, Color color = AppColors.goldText}) =>
    TextStyle(fontFamily: kSerif, fontSize: size, fontWeight: weight, color: color);

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bg,
      fontFamily: kSans,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        onPrimary: AppColors.onGold,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        secondary: AppColors.orangeTop,
        error: AppColors.redBorder,
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.orangeTop,
        thumbColor: AppColors.orangeTop,
        inactiveTrackColor: AppColors.chipDarkBorder,
        overlayColor: Color(0x33F4A25C),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.gold,
        selectionColor: Color(0x55DEB866),
        selectionHandleColor: AppColors.gold,
      ),
    );

/// Shared gold call-to-action button (design's gold gradient).
class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double fontSize;
  final EdgeInsets padding;

  const GoldButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.fontSize = 17,
    this.padding = const EdgeInsets.symmetric(vertical: 18),
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: enabled ? 1 : 0.4,
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.goldGradTop, AppColors.goldGradBottom],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: AppColors.onGold,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}

/// Card-like section container used across setup/showdown/summary.
class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const SectionCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.surfaceBorder),
          borderRadius: BorderRadius.circular(18),
        ),
        child: child,
      );
}
