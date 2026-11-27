import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:quran_app/l10n/generated/app_localizations.dart';
import 'package:quran_app/ui/time_ago.dart';

void main() {
  test('time ago reads naturally at every scale', () async {
    // The app's Material localisations load the date symbols; here, by hand.
    await initializeDateFormatting('en');
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final now = DateTime(2026, 3, 10, 12);
    String ago(Duration d) => timeAgo(l10n, now.subtract(d), now);

    expect(ago(const Duration(seconds: 20)), 'just now');
    expect(ago(const Duration(minutes: 1)), '1 minute ago');
    expect(ago(const Duration(minutes: 45)), '45 minutes ago');
    expect(ago(const Duration(hours: 2)), '2 hours ago');
    expect(ago(const Duration(days: 1)), 'yesterday');
    expect(ago(const Duration(days: 3)), '3 days ago');
    expect(ago(const Duration(days: 30)), 'Feb 8, 2026');
  });
}
