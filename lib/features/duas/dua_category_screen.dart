import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../ui/system_ui.dart';
import '../../ui/widgets/async_value_view.dart';
import '../../ui/widgets/readable_width.dart';
import 'dua_card.dart';
import 'duas_screen.dart';

/// The duas of one category, one under the other.
class DuaCategoryScreen extends ConsumerStatefulWidget {
  const DuaCategoryScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<DuaCategoryScreen> createState() => _DuaCategoryScreenState();
}

class _DuaCategoryScreenState extends ConsumerState<DuaCategoryScreen> {
  /// How often each dua was said, while the page is open. Kept here so that a
  /// card scrolled away keeps its count.
  final _said = <String, int>{};

  void _count(String id, int times) {
    final said = _said[id] ?? 0;
    // A tap on a finished counter starts it again.
    setState(() => _said[id] = said >= times ? 0 : said + 1);
    if (said + 1 == times) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(duaCategoriesProvider);
    final category = categories.value
        ?.where((category) => category.id == widget.id)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(category?.title.of(l10n.localeName) ?? l10n.duas),
      ),
      body: AsyncValueView(
        value: categories,
        data: (_) => category == null
            ? const ErrorMessage()
            // The texts can be selected and copied.
            : SelectionArea(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    24,
                  ).withSafeBottom(context),
                  itemCount: category.duas.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final dua = category.duas[i];
                    final times = dua.times;
                    return ReadableWidth(
                      child: DuaCard(
                        dua,
                        said: _said[dua.id] ?? 0,
                        onCount: times == null
                            ? null
                            : () => _count(dua.id, times),
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
