import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/quran/references.dart';
import '../../domain/hadith/hadith_library.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../ui/keyboard.dart';
import '../../ui/l10n_labels.dart';
import '../ask/ask_providers.dart';

/// Accepts anything the reference parser does ("2:255", "Yaseen",
/// "juz 30"), and hadith references ("bukhari 733", "muslim 812").
class GoToField extends ConsumerStatefulWidget {
  const GoToField({super.key});

  @override
  ConsumerState<GoToField> createState() => _GoToFieldState();
}

class _GoToFieldState extends ConsumerState<GoToField> {
  static const _maxLines = 6;

  /// Pasted text may hold line breaks; a question has none.
  static final _lineBreaksToSpaces = FilteringTextInputFormatter.deny(
    RegExp(r'[\r\n]+'),
    replacementString: ' ',
  );

  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Numbers only ("2:300", "115"): a reference that does not exist, not a
  /// question.
  static final _looksLikeReference = RegExp(r'^[\s\d:.\-–۰-۹٠-٩]+$');

  Future<void> _submit(String text) async {
    if (text.trim().isEmpty) return;
    final l10n = AppLocalizations.of(context);
    // "bukhari 733", "muslim 812": a hadith. A bare number stays a surah.
    if (parseHadithReference(text) case (
      collection: final collection?,
      :final number,
    )) {
      final name = l10n.hadithCollection(collection);
      final store = ref.read(hadithStoreProvider);
      final entry = store.installed.contains(collection)
          ? store.find(collection, number)
          : null;
      setState(
        () => _error = entry != null
            ? null
            : store.installed.contains(collection)
            ? l10n.hadithNotFound(name)
            : l10n.hadithNotDownloaded(name),
      );
      if (entry == null) return;
      _leave();
      await context.push(AppRoutes.hadithEntry(collection, entry.number));
      return;
    }
    final names = await ref.read(surahNameIndexProvider.future);
    final target = parseNavigationTarget(text, names: names);
    if (!mounted) return;
    if (target == null && _looksLikeReference.hasMatch(text)) {
      setState(() => _error = l10n.invalidReference);
      return;
    }
    if (target == null) {
      // Not a reference: a question, answered by smart search.
      setState(() => _error = null);
      _leave();
      await context.push(AppRoutes.ask(text.trim()));
      return;
    }
    setState(() => _error = null);
    _leave();
    await context.push(AppRoutes.forTarget(target));
  }

  /// Clears the field and lets go of focus before another page opens, so
  /// coming back does not refocus it and bring the keyboard up.
  void _leave() {
    _controller.clear();
    FocusManager.instance.primaryFocus?.unfocus();
  }

  /// The reader is about to type, perhaps a question: load smart search's
  /// model now, in the background, so the answer does not wait for it.
  void _warmUpSmartSearch() {
    if (ref.read(smartSearchInstalledProvider)) {
      ref.read(semanticSearchProvider).warmUp().ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      onTap: _warmUpSmartSearch,
      onTapOutside: dismissKeyboard,
      key: const ValueKey('go-to-verse'),
      controller: _controller,
      // A long question wraps, and the field grows with it, pushing the
      // page below down; past [_maxLines] it scrolls. The keyboard type
      // stays plain text so its action key still submits.
      minLines: 1,
      maxLines: _maxLines,
      keyboardType: TextInputType.text,
      inputFormatters: [_lineBreaksToSpaces],
      textInputAction: TextInputAction.go,
      onSubmitted: _submit,
      onChanged: (_) {
        if (_error != null) setState(() => _error = null);
      },
      decoration: InputDecoration(
        labelText: l10n.goToVerseOrHadith,
        hintText: l10n.goToVerseOrHadithHint,
        // Only a question makes the field taller, never the hint.
        hintMaxLines: 1,
        errorText: _error,
        prefixIcon: const Icon(Icons.auto_awesome_outlined),
        suffixIcon: IconButton(
          tooltip: l10n.goTo,
          icon: const Icon(Icons.arrow_forward),
          onPressed: () => _submit(_controller.text),
        ),
      ),
    );
  }
}
