import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  static const navy = Color(0xFF131921);
  static const navyLight = Color(0xFF232F3E);
  static const navySoft = Color(0xFF37475A);
  static const orange = Color(0xFFFF9900);
  static const yellow = Color(0xFFFFD814);
  static const teal = Color(0xFF007185);
  static const red = Color(0xFFCC0C39);
  static const aqua = Color(0xFF84D8E3);
  static const mint = Color(0xFFA6E6CE);
  static const deliverStrip = Color(0xFFC9EFEA);
  static const plusBlue = Color(0xFF1A98FF);
}

bool isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

Color headerText(BuildContext context) =>
    isDark(context) ? Colors.white : AppColors.navy;

SystemUiOverlayStyle statusBarStyle(BuildContext context) =>
    isDark(context) ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

class HeaderBackground extends StatelessWidget {
  const HeaderBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark(context)
              ? const [AppColors.navy, AppColors.navyLight]
              : const [AppColors.aqua, AppColors.mint],
        ),
      ),
      child: child ?? const SizedBox.expand(),
    );
  }
}

AppBar storeAppBar(
  BuildContext context, {
  Widget? title,
  List<Widget>? actions,
  bool showBack = true,
  double? titleSpacing,
}) {
  return AppBar(
    automaticallyImplyLeading: showBack,
    title: title,
    titleSpacing: titleSpacing,
    actions: actions,
    foregroundColor: headerText(context),
    systemOverlayStyle: statusBarStyle(context),
    titleTextStyle: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: headerText(context),
    ),
    flexibleSpace: const HeaderBackground(),
  );
}

ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final page = isDark ? const Color(0xFF0B0F14) : const Color(0xFFEAEDED);
  final card = isDark ? const Color(0xFF161B22) : Colors.white;
  final text = isDark ? const Color(0xFFE6E8EA) : const Color(0xFF0F1111);
  final muted = isDark ? const Color(0xFF9AA4AE) : const Color(0xFF565959);
  final border = isDark ? const Color(0xFF2A323C) : const Color(0xFFD5D9D9);
  final rounded = BorderRadius.circular(10);

  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: page,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.navyLight,
      brightness: brightness,
      primary: isDark ? const Color(0xFF4FC3D9) : AppColors.teal,
      surface: card,
      onSurface: text,
      onSurfaceVariant: muted,
      outline: muted,
      surfaceContainerHighest: border,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 24, color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: rounded,
        side: BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      enabledBorder: OutlineInputBorder(
        borderRadius: rounded,
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: rounded,
        borderSide: const BorderSide(color: AppColors.orange, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.yellow,
        foregroundColor: Colors.black,
        minimumSize: const Size(0, 52),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? AppColors.orange : null,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      indicatorColor: AppColors.orange.withValues(alpha: 0.25),
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(foregroundColor: text),
    ),
    dividerTheme: DividerThemeData(color: border),
  );
}
