import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app.dart';
import '../../core/db/db_bootstrap.dart';
import '../../data/recitation_audio_store.dart';
import '../../data/settings_repository.dart';
import '../../data/storage/backup_exclusion.dart';
import '../../data/storage/unfinished_files.dart';
import '../../data/translation_download_service.dart';
import '../../domain/models/reciter.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../ui/theme/app_theme.dart';
import '../audio/recitation_player.dart';
import '../bookmarks/bookmark_providers.dart';
import 'loading_splash.dart';

/// Opens the databases, then hands over to [QuranApp].
///
/// On a normal launch the system's launch screen is the only splash: [main]
/// holds Flutter's first frame, so it stays up until the app itself is ready
/// and then gives way straight to Home. Only when something takes longer
/// does the in-app [LoadingSplash] (drawn to match it) take over: while the
/// Quran is installed (first launch, or an update with new text, with a
/// progress line), or past [_slowStart]. If opening fails, a recovery screen
/// is shown instead of crashing, with the option to restore the bundled
/// Quran database (bookmarks live in a separate file and are never affected).
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({
    required this.prefs,
    this.backgroundAudio,
    this.firstFrameDeferred = false,
    super.key,
  });

  final SharedPreferences prefs;

  /// Background playback's setup, started by [main]; never fails (errors
  /// are reported and playback works without the notification).
  final Future<void>? backgroundAudio;

  /// [main] called WidgetsBinding.deferFirstFrame, keeping the launch screen
  /// up; this widget allows the frame once there is something to show.
  final bool firstFrameDeferred;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  OpenedDatabases? _databases;

  /// The app's providers, created once the databases are open.
  ProviderContainer? _container;
  late Directory _translationStore;
  late Directory _audioStore;
  late Directory _hadithStore;
  late Directory _semanticStore;
  Object? _error;

  /// The Quran is being copied into place (first launch or a data update).
  bool _installing = false;

  /// Read once: the splash and recovery screen only need the theme and
  /// language, which cannot change before the app opens.
  late final _startupSettings = SettingsRepository(widget.prefs).load();

  /// The in-app splash is up (or fading out). Not on a normal launch.
  bool _splashMounted = false;

  /// Still holding the system launch screen.
  late bool _holdingLaunchScreen = widget.firstFrameDeferred;

  /// Shows the in-app splash if the app is still not ready by then, so a
  /// slow start is never just a frozen launch screen.
  Timer? _slowStartTimer;

  static const _slowStart = Duration(seconds: 2);
  static const _fadeOut = Duration(milliseconds: 300);

  @override
  void initState() {
    super.initState();
    _slowStartTimer = Timer(_slowStart, () {
      if (mounted && _databases == null) _showSplash();
    });
    _open();
  }

  @override
  void dispose() {
    _slowStartTimer?.cancel();
    _releaseLaunchScreen();
    _container?.dispose();
    _databases?.close();
    super.dispose();
  }

  /// Lets Flutter draw, which takes down the system launch screen.
  void _releaseLaunchScreen() {
    if (!_holdingLaunchScreen) return;
    _holdingLaunchScreen = false;
    WidgetsBinding.instance.allowFirstFrame();
  }

  /// Replaces the launch screen with the in-app splash, which looks the same.
  void _showSplash() {
    setState(() => _splashMounted = true);
    _releaseLaunchScreen();
  }

  Future<void> _open({bool forceContentReset = false}) async {
    setState(() {
      _error = null;
      _installing = false;
    });
    try {
      final support = await getApplicationSupportDirectory();
      final dataDir = p.join(support.path, 'quran');
      _translationStore = Directory(p.join(dataDir, 'translations'));
      _audioStore = Directory(p.join(dataDir, 'audio'));
      _hadithStore = Directory(p.join(dataDir, 'hadith'));
      _semanticStore = Directory(p.join(dataDir, 'semantic'));
      // Nothing is downloading yet: clear what an interrupted download left.
      deleteUnfinishedFiles(_hadithStore).ignore();
      deleteUnfinishedFiles(_semanticStore).ignore();
      // Free the space of recordings no longer offered (in the background).
      RecitationAudioStore(directory: _audioStore).removeUnknownReciters({
        for (final r in [...Reciters.arabic, ...Reciters.urdu]) r.id,
      }).ignore();
      final databases =
          await DbBootstrap(
            loadAsset: (key) async =>
                (await rootBundle.load(key)).buffer.asUint8List(),
            dataDirectory: Directory(dataDir),
          ).open(
            forceContentReset: forceContentReset,
            onInstalling: () {
              if (!mounted) return;
              setState(() => _installing = true);
              _showSplash();
            },
          );

      if (databases.contentReplaced) {
        // A fresh content file has no downloaded translations; re-import them.
        await TranslationDownloadService.restoreDownloaded(
          databases.content,
          storeDirectory: _translationStore,
        );
      }
      if (!mounted) {
        await databases.close();
        return;
      }
      _slowStartTimer?.cancel();
      // What can be downloaded or rebuilt stays out of cloud backup (iOS;
      // Android's backup rules already leave it out).
      for (final entity in [
        _audioStore,
        _hadithStore,
        _semanticStore,
        File(p.join(dataDir, 'quran.db')),
      ]) {
        BackupExclusion.exclude(entity).ignore();
      }
      final container = ProviderContainer(overrides: _overrides(databases));
      await _warmUp(container);
      if (!mounted) {
        container.dispose();
        await databases.close();
        return;
      }
      setState(() {
        _databases = databases;
        _container = container;
      });
      _releaseLaunchScreen();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'bootstrap',
        ),
      );
      if (!mounted) return;
      _slowStartTimer?.cancel();
      setState(() => _error = error);
      _showSplash();
    }
  }

  @override
  Widget build(BuildContext context) {
    final databases = _databases;
    final ready = databases != null;

    // The app is built underneath as soon as it can be, and the in-app
    // splash, if it was needed, fades out on top of it: no blank frame, no
    // abrupt cut.
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        if (_container case final container?)
          UncontrolledProviderScope(
            container: container,
            child: const QuranApp(),
          ),
        if (_splashMounted)
          IgnorePointer(
            ignoring: ready,
            child: AnimatedOpacity(
              opacity: ready ? 0 : 1,
              duration: _fadeOut,
              curve: Curves.easeOut,
              onEnd: () {
                if (ready) setState(() => _splashMounted = false);
              },
              child: _startupScreen(),
            ),
          ),
      ],
    );
  }

  /// The app's dependencies, now that the databases are open.
  List<Override> _overrides(OpenedDatabases databases) => [
    sharedPreferencesProvider.overrideWithValue(widget.prefs),
    contentDatabaseProvider.overrideWithValue(databases.content),
    userDatabaseProvider.overrideWithValue(databases.user),
    translationStoreDirectoryProvider.overrideWithValue(_translationStore),
    audioStoreDirectoryProvider.overrideWithValue(_audioStore),
    hadithStoreDirectoryProvider.overrideWithValue(_hadithStore),
    semanticStoreDirectoryProvider.overrideWithValue(_semanticStore),
    if (widget.backgroundAudio case final ready?)
      backgroundAudioReadyProvider.overrideWithValue(ready),
  ];

  /// Loads what Home's first frame shows (surah names, where the reader
  /// left off, recent bookmarks) while the launch screen is still up, so
  /// Home appears complete instead of filling in a moment later. A few
  /// small queries; never more than [_warmUpLimit], and a failure is left
  /// for Home to show.
  static Future<void> _warmUp(ProviderContainer container) =>
      Future.wait<Object?>([
        container.read(surahsProvider.future),
        container.read(juzsProvider.future),
        container.read(mostRecentPositionProvider.future),
        container.read(bookmarkedVersesProvider.future),
      ]).timeout(_warmUpLimit).then((_) {}, onError: (Object _) {});

  static const _warmUpLimit = Duration(seconds: 1);

  /// The splash, or the recovery screen when opening failed.
  Widget _startupScreen() {
    final settings = _startupSettings;
    final language = settings.languageCode;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightFor(settings.themeMode),
      darkTheme: AppTheme.dark(),
      themeMode: AppTheme.themeModeFor(settings.themeMode),
      locale: language == null ? null : Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: _error == null
          ? LoadingSplash(installing: _installing)
          : _RecoveryScreen(
              onRetry: _open,
              onRestore: () => _open(forceContentReset: true),
            ),
    );
  }
}

class _RecoveryScreen extends StatelessWidget {
  const _RecoveryScreen({required this.onRetry, required this.onRestore});

  final VoidCallback onRetry;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.dbErrorTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text(l10n.dbErrorBody, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: onRestore,
                  child: Text(l10n.restoreDatabase),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
