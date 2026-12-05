import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/reminder/daily_reminders.dart';
import 'features/settings/settings_controller.dart';
import 'l10n/generated/app_localizations.dart';
import 'router.dart';
import 'ui/system_ui.dart';
import 'ui/theme/app_theme.dart';
import 'ui/theme/quran_typography.dart';
import 'ui/theme/translation_typography.dart';

/// The root widget: theme, locale and router, all driven by settings.
class QuranApp extends ConsumerStatefulWidget {
  const QuranApp({this.initialLocation = AppRoutes.home, super.key});

  /// Lets tests start on any deep link.
  final String initialLocation;

  @override
  ConsumerState<QuranApp> createState() => _QuranAppState();
}

class _QuranAppState extends ConsumerState<QuranApp> {
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the daily reminder notifications in step with the settings,
    // without rebuilding the app.
    ref.listen(reminderSyncProvider, (_, _) {});
    // Only what the root uses: other settings must not rebuild the app.
    final (themeMode, language, quranFont, urduFont) = ref.watch(
      settingsControllerProvider.select(
        (s) => (s.themeMode, s.languageCode, s.quranFont, s.urduFont),
      ),
    );

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightFor(themeMode),
      darkTheme: AppTheme.dark(),
      themeMode: AppTheme.themeModeFor(themeMode),
      locale: language == null ? null : Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
      // Every QuranText and translation below reads the chosen fonts from
      // these scopes; the system bars follow the theme.
      builder: (context, child) => SystemBarsRegion(
        child: QuranFontScope(
          font: QuranFonts.of(quranFont),
          child: TranslationFontScope(
            urduFont: urduFont,
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
