import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../domain/models/app_settings.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/language_names.dart';
import '../../ui/system_ui.dart';
import '../../ui/toast.dart';
import '../../ui/widgets/readable_width.dart';
import '../../ui/widgets/social_accounts.dart';
import '../alarm/alarm_providers.dart';
import '../daily/daily_card_settings.dart';
import '../reader/reader_controls.dart';
import '../reader/reader_display_sheet.dart';
import '../search/voice_search.dart';
import 'language_picker.dart';
import 'settings_controller.dart';
import 'social_links.dart';

/// Appearance, language, reading preferences, translations and user data.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24).withSafeBottom(context),
        children: readableChildren([
          _Section(l10n.appearance),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<AppThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: AppThemeMode.system,
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: AppThemeMode.light,
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: AppThemeMode.dark,
                  label: Text(l10n.themeDark),
                ),
                ButtonSegment(
                  value: AppThemeMode.sepia,
                  label: Text(l10n.themeSepia),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => controller.setThemeMode(s.single),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            subtitle: Text(switch (settings.languageCode) {
              null => l10n.themeSystem,
              final code => languageEndonym(code),
            }),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLanguagePicker(context),
          ),
          _Section(l10n.reading),
          ListTile(
            leading: const Icon(Icons.library_books_outlined),
            title: Text(l10n.translations),
            subtitle: Text(l10n.manageTranslations),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.translations),
          ),
          const FontChoices(showMarkers: false),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: TextSizeControls(),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.bookmark_border),
            title: Text(l10n.showMarkers),
            value: settings.showMarkers,
            onChanged: (show) => controller.setShowMarkers(show: show),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.light_mode_outlined),
            title: Text(l10n.keepScreenAwake),
            value: settings.keepScreenAwake,
            onChanged: (keep) => controller.setKeepScreenAwake(keepAwake: keep),
          ),
          _Section(l10n.recitation),
          ListTile(
            leading: const Icon(Icons.headphones_outlined),
            title: Text(l10n.recitation),
            subtitle: Text(l10n.recitationSettingsHint),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.recitation),
          ),
          if (ref.watch(alarmSupportedProvider)) ...[
            _Section(l10n.fajrAlarm),
            ListTile(
              key: const ValueKey('settings-alarm'),
              leading: const Icon(Icons.alarm),
              title: Text(l10n.fajrAlarm),
              subtitle: Text(l10n.fajrAlarmHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.alarm),
            ),
          ],
          _Section(l10n.search),
          if (ref.watch(voiceSearchSupportedProvider))
            ListTile(
              key: const ValueKey('settings-voice-language'),
              leading: const Icon(Icons.mic_none),
              title: Text(l10n.voiceSearchLanguage),
              subtitle: switch (settings.voiceLanguage) {
                final code? => Text(languageEndonym(code)),
                null => null,
              },
              trailing: const Icon(Icons.chevron_right),
              onTap: () => chooseVoiceLanguage(context, ref),
            ),
          SwitchListTile(
            key: const ValueKey('smart-search-auto'),
            secondary: const Icon(Icons.auto_awesome_outlined),
            title: Text(l10n.smartSearchAutoDownload),
            subtitle: Text(l10n.smartSearchAutoDownloadHint),
            value: settings.autoDownloadSmartSearch,
            onChanged: (on) => controller.setAutoDownloadSmartSearch(on: on),
          ),
          _Section(l10n.dailyCardSettings),
          const DailyCardSettings(),
          _Section(l10n.yourData),
          ListTile(
            leading: const Icon(Icons.upload_outlined),
            title: Text(l10n.exportBookmarks),
            onTap: () => _exportBookmarks(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text(l10n.importBookmarks),
            onTap: () => _importBookmarks(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.restart_alt),
            title: Text(l10n.resetProgress),
            onTap: () => _resetProgress(context, ref),
          ),
          _Section(l10n.followUs),
          for (final account in SocialAccount.values) SocialLinkTile(account),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.aboutSources),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.about),
          ),
        ]),
      ),
    );
  }

  Future<void> _exportBookmarks(BuildContext context, WidgetRef ref) async {
    final subject = AppLocalizations.of(context).exportBookmarks;
    final json = await ref.read(bookmarkRepositoryProvider).exportJson();
    final file = File(
      p.join(Directory.systemTemp.path, 'quran-bookmarks.json'),
    );
    await file.writeAsString(json, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: subject,
      ),
    );
  }

  Future<void> _importBookmarks(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (picked == null) return;
    try {
      final count = await ref
          .read(bookmarkRepositoryProvider)
          .importJson(await picked.xFile.readAsString());
      messenger.showToast(l10n.importedBookmarks(count));
    } on FormatException {
      messenger.showToast(l10n.importFailed);
    }
  }

  Future<void> _resetProgress(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.resetProgress),
        content: Text(l10n.resetProgressConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.reset),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(readingPositionRepositoryProvider).clear();
    messenger.showToast(l10n.progressReset);
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}
