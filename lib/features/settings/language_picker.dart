import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../ui/language_names.dart';
import '../../ui/widgets/option_card.dart';
import '../reminder/daily_reminders.dart' show appLocaleFor;
import 'settings_controller.dart';

/// Chooses the app's language, or to follow the phone's.
Future<void> showLanguagePicker(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AppLanguageSheet(),
    );

class _AppLanguageSheet extends ConsumerWidget {
  const _AppLanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(
      settingsControllerProvider.select((s) => s.languageCode),
    );
    void choose(String? code) {
      ref.read(settingsControllerProvider.notifier).setLanguage(code);
      Navigator.of(context).pop();
    }

    return LanguageSheet(
      title: l10n.language,
      selected: selected,
      onChoose: choose,
      first: _LanguageOption(
        key: const ValueKey('language-system'),
        mark: const Icon(Icons.phone_android),
        name: l10n.themeSystem,
        // What the phone's language comes to in this app.
        detail: languageEndonym(appLocaleFor(null).languageCode),
        selected: selected == null,
        onTap: () => choose(null),
      ),
    );
  }
}

/// A sheet of the app's languages to choose one from.
class LanguageSheet extends StatelessWidget {
  const LanguageSheet({
    required this.title,
    required this.selected,
    required this.onChoose,
    this.first,
    super.key,
  });

  final String title;
  final String? selected;
  final ValueChanged<String> onChoose;

  /// An option above the languages.
  final Widget? first;

  /// A letter each language's readers know at a glance.
  static const _letters = {'en': 'A', 'ur': 'ے', 'ar': 'ع'};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            ?first,
            for (final MapEntry(key: code, value: letter) in _letters.entries)
              _LanguageOption(
                key: ValueKey('language-$code'),
                mark: Text(letter),
                // In itself, so that its readers find it whatever language
                // the app is in now.
                name: languageEndonym(code),
                detail: switch (code) {
                  'ur' => l10n.languageUrdu,
                  'ar' => l10n.languageArabic,
                  _ => l10n.languageEnglish,
                },
                selected: selected == code,
                onTap: () => onChoose(code),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.mark,
    required this.name,
    required this.detail,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Widget mark;
  final String name;

  /// Left out when it only repeats [name].
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = selected ? scheme.onPrimary : scheme.primary;
    return OptionCard(
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? scheme.primary
                    : scheme.primary.withValues(alpha: 0.12),
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: ink, size: 22),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    color: ink,
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                  child: MediaQuery.withNoTextScaling(child: mark),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (detail != name)
                  Text(
                    detail,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (selected) Icon(Icons.check_circle, color: scheme.primary),
        ],
      ),
    );
  }
}
