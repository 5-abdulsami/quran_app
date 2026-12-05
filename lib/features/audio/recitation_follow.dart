/// How the readers keep the verse being recited in view (the surah and juz
/// readers, and the mushaf).
library;

/// After the reader scrolls by hand, recitation stops moving the screen for
/// this long: they are looking at something else.
const recitationFollowPause = Duration(seconds: 4);

/// The verse being recited is in view while its top is between the top of
/// the screen and this fraction of the way down.
const recitationFollowBand = 0.6;

/// Where a verse is brought to when followed, as a fraction of the screen
/// from the top: near the top, so the verses after it show too.
const recitationFollowAlignment = 0.08;

/// Whether the reader scrolled by hand ([lastUserScroll]) too recently for
/// recitation to move the screen.
bool recitationFollowPaused(DateTime? lastUserScroll, {DateTime? now}) =>
    lastUserScroll != null &&
    (now ?? DateTime.now()).difference(lastUserScroll) < recitationFollowPause;
