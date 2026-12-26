import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/audio_download_target.dart';
import '../../domain/models/app_settings.dart';
import '../../domain/models/juz.dart';
import '../../domain/models/reciter.dart';
import '../../domain/models/surah.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../ui/system_ui.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/app_loader.dart';
import '../../ui/widgets/number_medallion.dart';
import '../settings/settings_controller.dart';
import 'audio_downloads.dart';

/// What to listen to, which recordings, the default speed, and surahs or
/// juz saved for offline listening.
class RecitationSettingsScreen extends ConsumerStatefulWidget {
  const RecitationSettingsScreen({super.key});

  @override
  ConsumerState<RecitationSettingsScreen> createState() =>
      _RecitationSettingsScreenState();
}

class _RecitationSettingsScreenState
    extends ConsumerState<RecitationSettingsScreen> {
  /// The offline list shows juz instead of surahs.
  bool _byJuz = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final surahs = ref.watch(surahsProvider).value ?? const <Surah>[];
    final juzs = ref.watch(juzsProvider).value ?? const <Juz>[];
    final bytes = ref.watch(audioBytesUsedProvider).value ?? 0;

    ref.listen(audioDownloadsProvider.select((d) => d.failed), (was, failed) {
      if (failed && was != true) {
        ScaffoldMessenger.of(context).showToast(l10n.downloadFailed);
      }
    });

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    Widget reciterTile(Reciter reciter, String selectedId) => ListTile(
      title: Text(reciter.name),
      trailing: reciter.id == selectedId
          ? Icon(Icons.check, color: theme.colorScheme.primary)
          : null,
      selected: reciter.id == selectedId,
      onTap: () => controller.setReciter(reciter),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.recitation)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24).withSafeBottom(context),
        children: [
          section(l10n.listenTo),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<RecitationMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: RecitationMode.arabic,
                  label: Text(l10n.modeArabic),
                ),
                ButtonSegment(
                  value: RecitationMode.urdu,
                  label: Text(l10n.modeUrdu),
                ),
                ButtonSegment(
                  value: RecitationMode.arabicThenUrdu,
                  label: Text(l10n.modeArabicUrdu),
                ),
              ],
              selected: {settings.recitationMode},
              onSelectionChanged: (s) => controller.setRecitationMode(s.single),
            ),
          ),
          if (settings.recitationMode.includesArabic) ...[
            section(l10n.reciter),
            for (final r in Reciters.arabic) reciterTile(r, settings.reciterId),
          ],
          if (settings.recitationMode.includesUrdu) ...[
            section(l10n.urduTranslationAudio),
            if (Reciters.urdu.length == 1)
              ListTile(title: Text(Reciters.urdu.single.name))
            else
              for (final r in Reciters.urdu)
                reciterTile(r, settings.urduReciterId),
          ],
          section(l10n.playbackSpeed),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                for (final speed in AppSettings.playbackSpeeds)
                  ChoiceChip(
                    label: Text(
                      '${speed == speed.roundToDouble() ? speed.round() : speed}×',
                    ),
                    selected: settings.playbackSpeed == speed,
                    onSelected: (_) => controller.setPlaybackSpeed(speed),
                  ),
              ],
            ),
          ),
          section(l10n.offlineAudio),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              l10n.offlineAudioHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SwitchListTile(
            key: const ValueKey('wifi-only'),
            secondary: const Icon(Icons.wifi),
            title: Text(l10n.downloadWifiOnly),
            value: settings.downloadOnWifiOnly,
            onChanged: (wifiOnly) =>
                controller.setDownloadOnWifiOnly(wifiOnly: wifiOnly),
          ),
          const _QueueStatus(),
          if (bytes > 0)
            ListTile(
              leading: const Icon(Icons.sd_storage_outlined),
              title: Text(l10n.audioStorageUsed(formatBytes(bytes))),
              trailing: TextButton(
                onPressed: () => _confirmDeleteAll(context),
                child: Text(l10n.deleteAllDownloads),
              ),
            ),
          const _DownloadAllTile(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(l10n.surahs)),
                ButtonSegment(value: true, label: Text(l10n.navJuz)),
              ],
              selected: {_byJuz},
              onSelectionChanged: (s) => setState(() => _byJuz = s.single),
            ),
          ),
          if (_byJuz)
            for (final juz in juzs)
              _DownloadTile(
                target: JuzDownload(juz.number),
                number: juz.number,
                title:
                    '${l10n.juzNumber(juz.number)} · '
                    '${juz.nameTransliterated}',
                downloaded: ref.watch(
                  downloadedJuzProvider.select((s) => s.contains(juz.number)),
                ),
              )
          else
            for (final surah in surahs)
              _DownloadTile(
                target: SurahDownload(surah.number),
                number: surah.number,
                title: surah.nameSimple,
                downloaded: ref.watch(
                  downloadedSurahsProvider.select(
                    (s) => s.contains(surah.number),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.deleteAllDownloads),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(audioDownloadsProvider.notifier).deleteAll();
    }
  }
}

/// What the download queue is doing, with the way to stop or resume it.
class _QueueStatus extends ConsumerWidget {
  const _QueueStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final downloads = ref.watch(audioDownloadsProvider);
    final controller = ref.read(audioDownloadsProvider.notifier);
    if (downloads.isIdle) return const SizedBox.shrink();

    final (IconData icon, String message, Widget action) = switch (downloads) {
      AudioDownloadsState(failed: true) => (
        Icons.error_outline,
        l10n.downloadsPaused,
        TextButton(onPressed: controller.retry, child: Text(l10n.tryAgain)),
      ),
      AudioDownloadsState(waitingForWifi: true) => (
        Icons.wifi_off,
        l10n.waitingForWifi,
        TextButton(onPressed: controller.cancelAll, child: Text(l10n.cancel)),
      ),
      _ => (
        Icons.downloading,
        l10n.downloadsInProgress(downloads.pending.length),
        TextButton(onPressed: controller.cancelAll, child: Text(l10n.cancel)),
      ),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Card(
        color: theme.colorScheme.primaryContainer,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4),
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.onPrimaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              action,
            ],
          ),
        ),
      ),
    );
  }
}

/// Every surah at once, after confirming the estimated size.
class _DownloadAllTile extends ConsumerWidget {
  const _DownloadAllTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final estimate = ref.watch(downloadAllEstimateProvider).value;
    final complete = ref.watch(
      downloadedSurahsProvider.select((s) => s.length == 114),
    );
    if (complete) return const SizedBox.shrink();
    return ListTile(
      key: const ValueKey('download-all'),
      leading: const Icon(Icons.download_for_offline_outlined),
      title: Text(l10n.downloadWholeQuran),
      subtitle: estimate == null
          ? null
          : Text(l10n.aboutSize(formatBytes(estimate))),
      onTap: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            scrollable: true,
            title: Text(l10n.downloadWholeQuran),
            content: Text(
              l10n.downloadWholeQuranConfirm(formatBytes(estimate ?? 0)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l10n.download),
              ),
            ],
          ),
        );
        if (confirmed ?? false) {
          await ref.read(audioDownloadsProvider.notifier).enqueue([
            for (var surah = 1; surah <= 114; surah++) SurahDownload(surah),
          ]);
        }
      },
    );
  }
}

/// One surah or juz: download (with its estimated size), progress, or
/// delete.
class _DownloadTile extends ConsumerWidget {
  const _DownloadTile({
    required this.target,
    required this.number,
    required this.title,
    required this.downloaded,
  });

  final DownloadTarget target;
  final int number;
  final String title;
  final bool downloaded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final progress = ref.watch(
      audioDownloadsProvider.select((d) => d.progressOf(target)),
    );
    final downloads = ref.read(audioDownloadsProvider.notifier);
    final estimate = downloaded || progress != null
        ? null
        : ref.watch(downloadEstimateProvider(target)).value;

    final Widget trailing;
    if (progress != null) {
      trailing = IconButton(
        tooltip: l10n.cancel,
        onPressed: () => downloads.cancel(target),
        icon: AppLoader.small(value: progress == 0 ? null : progress),
      );
    } else if (downloaded) {
      trailing = IconButton(
        tooltip: l10n.delete,
        icon: const Icon(Icons.delete_outline),
        onPressed: () => downloads.delete(target),
      );
    } else {
      trailing = IconButton(
        tooltip: l10n.download,
        icon: const Icon(Icons.download_outlined),
        onPressed: () => downloads.download(target),
      );
    }

    return ListTile(
      leading: NumberMedallion(number, size: 36),
      title: Text(title),
      subtitle: downloaded
          ? Text(l10n.downloaded)
          : estimate == null
          ? null
          : Text(l10n.aboutSize(formatBytes(estimate))),
      trailing: trailing,
    );
  }
}

/// e.g. "12.4 MB".
String formatBytes(int bytes) {
  const units = ['B', 'KB', 'MB', 'GB'];
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  return '${value.toStringAsFixed(unit < 2 ? 0 : 1)} ${units[unit]}';
}
