import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/spoken_query.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../ui/keyboard.dart';
import '../../ui/toast.dart';
import '../settings/language_picker.dart';
import '../settings/settings_controller.dart';

/// Whether voice search is offered: it uses Android's own speech window.
final voiceSearchSupportedProvider = Provider<bool>(
  (ref) => !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
);

/// Opens the phone's speech window and returns what it heard, likeliest
/// first; empty when nothing was said. Throws a [PlatformException] on a
/// phone without speech recognition. Overridden in tests.
final voiceListenerProvider =
    Provider<
      Future<List<String>> Function({
        required String language,
        required String prompt,
      })
    >(
      (ref) =>
          ({required language, required prompt}) async =>
              await const MethodChannel(
                'quran_app/voice',
              ).invokeListMethod<String>('listen', {
                'language': _locales[language] ?? language,
                'prompt': prompt,
              }) ??
              const [],
    );

/// The accents most readers speak with.
const _locales = {'en': 'en-IN', 'ur': 'ur-PK', 'ar': 'ar-SA'};

/// Asks which language the reader speaks to search, and saves it. Null when
/// closed without choosing.
Future<String?> chooseVoiceLanguage(BuildContext context, WidgetRef ref) async {
  final controller = ref.read(settingsControllerProvider.notifier);
  final chosen = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (context) => LanguageSheet(
      title: AppLocalizations.of(context).voiceSearchLanguage,
      selected: ref.read(settingsControllerProvider).voiceLanguage,
      onChoose: Navigator.of(context).pop,
    ),
  );
  if (chosen != null) await controller.setVoiceLanguage(chosen);
  return chosen;
}

/// A microphone that searches for what is said. The first time it asks for
/// the language, which Settings can change later. Nothing where the phone
/// cannot do it.
class VoiceSearchButton extends ConsumerWidget {
  const VoiceSearchButton({required this.onQuery, super.key});

  /// Given the search, tidied by [spokenQuery].
  final ValueChanged<String> onQuery;

  Future<void> _listen(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final listen = ref.read(voiceListenerProvider);
    final names = ref.read(surahNameIndexProvider.future);
    dismissKeyboard();
    final language =
        ref.read(settingsControllerProvider).voiceLanguage ??
        await chooseVoiceLanguage(context, ref);
    if (language == null) return;
    try {
      final heard = await listen(
        language: language,
        prompt: l10n.voiceSearchPrompt,
      );
      final query = spokenQuery(heard, await names);
      if (query.isNotEmpty && context.mounted) onQuery(query);
    } on PlatformException {
      messenger.showToast(l10n.voiceSearchUnavailable);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(voiceSearchSupportedProvider)
      ? IconButton(
          key: const ValueKey('voice-search'),
          tooltip: AppLocalizations.of(context).voiceSearch,
          icon: const Icon(Icons.mic_none),
          onPressed: () => _listen(context, ref),
        )
      : const SizedBox.shrink();
}
