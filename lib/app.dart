import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/alarm/alarm_providers.dart';
import 'features/ask/ask_providers.dart';
import 'features/home_widget/home_widget_sync.dart';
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
  StreamSubscription<Uri?>? _widgetTaps;
  Timer? _syncTimer;
  final _syncs = <ProviderSubscription<Object?>>[];

  // An alarm may have started ringing while the app was in the background.
  late final _lifecycle = AppLifecycleListener(
    onResume: () => ref.read(ringingAlarmProvider.notifier).refresh(),
  );

  /// The reminder and home-widget syncs plan days of verses and load the
  /// time zone database: work Home must not wait for at launch.
  static const _syncDelay = Duration(seconds: 4);

  @override
  void initState() {
    super.initState();
    // The home screen widget's "Continue reading" opens the place last read,
    // whether it started the app or found it running.
    final bridge = ref.read(homeWidgetBridgeProvider);
    bridge.initialLaunch().then(_openFromWidget, onError: (_) {});
    _widgetTaps = bridge.taps.listen(_openFromWidget, onError: (_) {});
    _syncTimer = Timer(_syncDelay, _startSyncs);
    _lifecycle;
    // At once, not with the syncs: the alarm may be why the app was opened.
    _syncs.add(
      ref.listenManual(ringingAlarmProvider, (before, ringing) {
        if (before == null && ringing != null) _openRinging();
      }),
    );
  }

  /// Keeps the daily reminder notifications and the home screen widget in
  /// step with the settings, without rebuilding the app.
  void _startSyncs() {
    if (!mounted) return;
    _syncs.addAll([
      ref.listenManual(reminderPermissionProvider, (_, _) {}),
      ref.listenManual(reminderSyncProvider, (_, _) {}),
      ref.listenManual(alarmSyncProvider, (_, _) {}),
      ref.listenManual(homeWidgetSyncProvider, (_, _) {}),
      // Smart search's pack, on Wi-Fi, before it is first needed.
      ref.listenManual(smartSearchAutoDownloadProvider, (_, _) {}),
    ]);
  }

  /// Shows the ringing alarm, once the router has its first page to put it
  /// over.
  Future<void> _openRinging() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || ref.read(ringingAlarmProvider) == null) return;
    _router.push(AppRoutes.alarmRinging).ignore();
  }

  void _openFromWidget(Uri? uri) {
    final target = homeWidgetTarget(uri);
    if (target != null && mounted) _router.push(target).ignore();
  }

  @override
  void dispose() {
    _widgetTaps?.cancel();
    _syncTimer?.cancel();
    _lifecycle.dispose();
    for (final sync in _syncs) {
      sync.close();
    }
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
