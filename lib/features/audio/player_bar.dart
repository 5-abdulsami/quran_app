import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/audio_download_target.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../ui/toast.dart';
import 'audio_downloads.dart';
import 'player_sheet.dart';
import 'recitation_controller.dart';

/// The mini player: what is being recited, with previous / play-pause / next
/// / stop. Tapping it opens the full player (repeat, speed, sleep timer).
/// Takes no space while nothing is loaded.
///
/// When a verse cannot be played even after a retry (usually no
/// connection), it says so and offers Retry and, for a surah not yet saved,
/// Download.
///
/// Also reports playback failures, so mount exactly one per screen; see
/// [RecitationPlayerBarScope].
class RecitationPlayerBar extends ConsumerWidget {
  const RecitationPlayerBar({this.safeBottom = false, super.key});

  /// Pads for the system navigation area (when nothing below does).
  final bool safeBottom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(recitationControllerProvider.select((s) => s.failures), (
      previous,
      next,
    ) {
      if (previous != null && next > previous) {
        ScaffoldMessenger.of(
          context,
        ).showToast(AppLocalizations.of(context).audioPlayFailed);
      }
    });

    final state = ref.watch(recitationControllerProvider);
    final track = state.current;
    if (track == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(recitationControllerProvider.notifier);
    final subtitle = [
      track.reciter.name,
      if (track.reciter.language == 'ur') l10n.modeUrdu,
      if (state.verseRepeat > 1) l10n.repeatTimes(state.verseRepeat),
    ].join(' · ');

    // A rounded card floating over the page's edge.
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        bottom: safeBottom,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 6, 12, safeBottom ? 8 : 4),
          child: Material(
            color: theme.colorScheme.primaryContainer,
            elevation: 2,
            shadowColor: theme.colorScheme.shadow.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamBuilder<double>(
                  stream: controller.trackProgress,
                  builder: (context, snapshot) => LinearProgressIndicator(
                    value: state.buffering ? null : (snapshot.data ?? 0),
                    minHeight: 3,
                    color: theme.colorScheme.primary,
                    backgroundColor: Colors.transparent,
                  ),
                ),
                if (state.stalled) _StalledRow(surahNumber: track.surah.number),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          key: const ValueKey('player-bar-open'),
                          onTap: () => showPlayerSheet(context),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        '${track.surah.nameSimple} · '
                                        '${track.verseKey}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                    ),
                                    if (state.sleepTimerOn)
                                      Padding(
                                        padding:
                                            const EdgeInsetsDirectional.only(
                                              start: 6,
                                            ),
                                        child: Icon(
                                          Icons.bedtime_outlined,
                                          size: 16,
                                          semanticLabel: l10n.sleepTimer,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                  ],
                                ),
                                Text(
                                  subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.previousVerse,
                        icon: const Icon(Icons.skip_previous),
                        onPressed: controller.previousVerse,
                      ),
                      IconButton(
                        tooltip: state.playing ? l10n.pause : l10n.play,
                        icon: Icon(
                          state.playing ? Icons.pause : Icons.play_arrow,
                        ),
                        onPressed: controller.togglePlay,
                      ),
                      IconButton(
                        tooltip: l10n.nextVerse,
                        icon: const Icon(Icons.skip_next),
                        onPressed: controller.nextVerse,
                      ),
                      IconButton(
                        tooltip: l10n.stopPlayback,
                        icon: const Icon(Icons.close),
                        onPressed: controller.stop,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Couldn't play this verse" with Retry, and Download when the surah is
/// not saved for offline listening yet.
class _StalledRow extends ConsumerWidget {
  const _StalledRow({required this.surahNumber});

  final int surahNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final target = SurahDownload(surahNumber);
    final saved = ref.watch(
      downloadedSurahsProvider.select((s) => s.contains(surahNumber)),
    );
    final downloading = ref.watch(
      audioDownloadsProvider.select((d) => d.progressOf(target) != null),
    );
    final messenger = ScaffoldMessenger.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 0),
      child: Row(
        children: [
          Icon(Icons.wifi_off, size: 18, color: theme.colorScheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.audioStalled,
              style: theme.textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            onPressed: ref.read(recitationControllerProvider.notifier).retry,
            child: Text(l10n.tryAgain),
          ),
          if (!saved && !downloading)
            TextButton(
              onPressed: () {
                ref.read(audioDownloadsProvider.notifier).download(target);
                messenger.showToast(l10n.downloadQueued);
              },
              child: Text(l10n.download),
            ),
        ],
      ),
    );
  }
}

/// Marks a subtree whose screen already shows a [RecitationPlayerBar] (the
/// tab shell), so screens nested inside it do not add a second one.
class RecitationPlayerBarScope extends InheritedWidget {
  const RecitationPlayerBarScope({required super.child, super.key});

  static bool isProvided(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RecitationPlayerBarScope>() != null;

  @override
  bool updateShouldNotify(RecitationPlayerBarScope oldWidget) => false;
}
