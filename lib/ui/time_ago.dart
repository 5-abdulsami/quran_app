import '../l10n/generated/app_localizations.dart';

/// "Just now", "5 minutes ago", "2 hours ago", "3 days ago"; beyond a week,
/// the date.
String timeAgo(AppLocalizations l10n, DateTime then, DateTime now) {
  final elapsed = now.difference(then);
  if (elapsed.inMinutes < 1) return l10n.justNow;
  if (elapsed.inHours < 1) return l10n.minutesAgo(elapsed.inMinutes);
  if (elapsed.inDays < 1) return l10n.hoursAgo(elapsed.inHours);
  if (elapsed.inDays < 7) return l10n.daysAgo(elapsed.inDays);
  return l10n.onDate(then);
}
