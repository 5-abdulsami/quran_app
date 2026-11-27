import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The app draws edge to edge: behind a transparent status bar and a
/// transparent system navigation bar, so the bottom bar and the reading
/// surface run to the screen's edge in every theme (never a black strip).
abstract final class SystemBars {
  /// Called once at start-up.
  static Future<void> enableEdgeToEdge() =>
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  /// Transparent bars with icons that contrast with [brightness]'s surfaces.
  static SystemUiOverlayStyle styleFor(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final icons = dark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      // iOS names the bar by its background, not its icons.
      statusBarBrightness: brightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
      // No grey scrim behind the three-button bar: the app's own bottom
      // surfaces already give its icons contrast.
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    );
  }

  /// Light icons on the brand-green splash.
  static SystemUiOverlayStyle get splash => styleFor(Brightness.dark);
}

/// Applies [SystemBars.styleFor] the current theme to everything below.
class SystemBarsRegion extends StatelessWidget {
  const SystemBarsRegion({required this.child, this.style, super.key});

  final Widget child;

  /// Overrides the theme's style (e.g. the splash's).
  final SystemUiOverlayStyle? style;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: style ?? SystemBars.styleFor(Theme.of(context).brightness),
    child: child,
  );
}

/// Room under a scrolling list for the system navigation bar, on screens
/// without a bottom bar of their own (edge to edge, lists run beneath it).
extension SafeBottomPadding on EdgeInsets {
  EdgeInsets withSafeBottom(BuildContext context) =>
      copyWith(bottom: bottom + MediaQuery.paddingOf(context).bottom);
}
