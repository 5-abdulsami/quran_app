# Quran Urdu

An offline-first Quran reader for Android and iOS, built with Flutter. It is a
standalone port of the Quran reader in the IslamIndex web app
(`../islamic-platform`). That web app remains the reference for behaviour, but
this app never contacts its server or database.

- The complete Quran (Uthmani script, AlQuran.cloud `quran-uthmani`) with
  Saheeh International (English) and Abul A'ala Maududi and Fateh Muhammad Jalandhry (Urdu) bundled.
- It works fully offline. The only network use is optionally downloading
  more translations and streaming or downloading recitation audio.
- Recitation (EveryAyah.com): seven Arabic reciters and an Urdu translation
  recording, verse by verse, with background playback and lock-screen
  controls; repeat each verse, loop, a verse range, speed and a sleep timer.
  Surahs or juz can be saved for offline listening (queued, resumable,
  optionally Wi-Fi only, with a size estimate before downloading).
- Read by surah or by juz, go to any verse, search Arabic and translations,
  keep bookmarks, and resume reading where you stopped.
- A mushaf page view: the 604 Madani pages in one vertical scroll, Arabic
  only on paper, each verse tappable for its translation and actions.
- Quran text, translations and hadith are selectable and copyable.
- Ayah / Hadith of the Day on the home screen: a curated, offline list of
  self-contained ayat and short sahih hadith from Bukhari and Muslim, with
  their own lists for Ramadan, the first days of Dhu al-Hijjah and Fridays.
- Three bundled Quran fonts (KFGQPC Nastaleeq by default), chosen in
  Settings, and Urdu translations in Nastaliq (Noto Nastaliq Urdu) or the
  device's Naskh font.
- Bookmarks with notes and collections; reading progress and "Continue
  reading" with how long ago and how far through.
- Light, dark and sepia themes. The UI is in English, Urdu or Arabic, and
  the Urdu and Arabic UIs are right-to-left.

## Setup

Requires Flutter 3.38.4 / Dart 3.10.

```sh
flutter pub get
flutter run
```

The Quran database (`assets/db/quran.db`) is committed, so the app runs
without any build step. To rebuild it from the source:

```sh
dart run tool/build_quran_db.dart
```

The first run downloads the editions once into `tool/cache/` (git-ignored).
Later runs are offline and deterministic. The script validates the whole
corpus and writes nothing if any check fails (see "Data pipeline" below).

Other maintenance commands:

```sh
# Regenerate drift code (JIT mode is needed because sqlite3 uses build hooks)
dart run build_runner build --force-jit --delete-conflicting-outputs

# Regenerate localisations from lib/l10n/*.arb
flutter gen-l10n

# Rebuild the Ayah / Hadith of the Day from tool/daily/curation.json and
# sunnah.com's HadithTable dump (not committed; ~100 MB)
dart run tool/build_daily_content.dart path/to/HadithTable.sql
# Refresh the Urdu hadith translations first, in this order (both cached in
# tool/cache/, so re-runs are offline): HadeethEnc.com, then the standard
# Bukhari / Muslim translations for the rest
dart run tool/fetch_hadeethenc.dart ur
dart run tool/fetch_sahihayn_urdu.dart

# Rebuild the downloadable hadith collections (Hadith tab) from the same dump
# and hadith-api's Urdu: writes build/hadith_packs/{bukhari,muslim}.json.gz and
# prints each file's size and SHA-256. Upload both as assets of a GitHub
# release of this repo (AppConfig.hadithPacksRelease, e.g. hadith-data-v1),
# then put the printed sizes and hashes in lib/data/hadith/hadith_catalog.dart.
# A changed pack goes in a NEW release (bump the tag): the app checks hashes.
dart run tool/build_hadith_packs.dart path/to/HadithTable.sql

# Fail if any source file contains an invisible / bidi-control character
dart run tool/check_invisible_chars.dart

# Re-build the subset Noto Nastaliq Urdu font (needs `pip install fonttools`)
python tool/fonts/optimize_fonts.py

# Re-render the icon artwork (launcher, themed/monochrome, splash and the
# notification vector, all from MihrabMark), then the platform icons and
# splash screens (then delete android/.../drawable-night-*, see
# flutter_native_splash.yaml)
flutter test tool/icon/generate_icon_test.dart --update-goldens
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Tests

```sh
flutter test                    # unit + widget tests (host)
flutter test integration_test   # end-to-end, needs a device or emulator
```

The unit and widget tests run against a private copy of the real bundled
database, so the shipped asset can never be modified by a test.

## Release builds

```sh
# Google Play: an app bundle, so each phone downloads only its own CPU's
# native code. Obfuscation shrinks the compiled Dart; keep build/symbols
# (not shipped) to decode crash reports with `flutter symbolize`.
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols

# A directly shared APK: one per CPU type instead of one fat APK.
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols

flutter build ipa --obfuscate --split-debug-info=build/symbols   # macOS only
```

Android release signing reads `android/key.properties` (never committed):

```properties
storeFile=/path/to/upload-keystore.jks
storePassword=…
keyAlias=upload
keyPassword=…
```

Without that file a release build fails on purpose, so a store upload can
never be signed with the debug key. For a local release build (e.g. to
profile), set `ALLOW_DEBUG_SIGNING=true`. R8 shrinking is enabled, with keep
rules for SQLite and audio in `android/app/proguard-rules.pro`. Every native
library is aligned for 16 KB memory pages (Google Play requirement).

Before publishing, set the privacy policy URL and support email in
`lib/core/app/app_config.dart`; About shows "Privacy policy" and "Report a
problem" once they are set.

The app collects no data and uses no analytics or crash-reporting SDK:
uncaught errors are logged (`lib/ui/error_handling.dart`) and release
builds show a quiet placeholder instead of an error box; native crashes and
ANRs reach Google Play's Android vitals.

App identifiers:
- Android: `com.samionyx.quran_app`.
- iOS: `com.samionyx.quranApp`, because iOS bundle identifiers cannot contain
  underscores.
- Minimum versions: Android 7.0 (API 24, Flutter 3.38's minimum) and iOS 13.

## Architecture

```
lib/
  main.dart, app.dart, router.dart, providers.dart
  core/                 pure Dart, no Flutter imports
    quran/              bismillah, references, attribution, citation
    text/               normalisation, search terms, highlighting, digits
    db/                 drift schemas (content + user) and the bootstrap
  data/                 repositories; QuranRepository is the ONLY place rows
                        become Ayah models and the only caller of presentVerse
  domain/               immutable models and the surah filter
  features/             home, surahs, juz, reader, ayah_detail, search,
                        bookmarks, settings, about, bootstrap
  ui/                   theme, shared widgets (QuranText, AttributionText, …)
  l10n/                 ARB files (en, ur, ar) and generated localisations
tool/
  build_quran_db.dart   builds and validates assets/db/quran.db
  build_daily_content.dart  builds assets/daily/daily_content.json
  fetch_hadeethenc.dart  fetches matching hadith translations (Urdu)
  fetch_sahihayn_urdu.dart  Urdu for the rest, from Dawood Raz / Jalalpuri
  build_hadith_packs.dart  the Hadith tab's downloadable collections
  daily/urdu_excerpts.json  where each Bukhari Urdu text starts (and ends)
  daily/curation.json   the hand-picked daily ayat and hadith (references only)
  daily/translations/   generated translation files, bundled by the build
  check_invisible_chars.dart
  icon/                 icon and splash artwork generator
```

**Two databases.** The Quran content (`quran.db`) is copied from the assets
on first launch, and copied again whenever an app update ships new data (the
data version in `assets/db/manifest.json` changes). Bookmarks and reading
positions live in a separate `user.db`, so replacing the content can never
touch user data. Downloaded translations are kept as validated JSON outside
the content database and re-imported after a content upgrade.

**State and navigation.** Riverpod providers sit on top of the repositories.
go_router provides deep-linkable routes:

| Route | Screen |
|---|---|
| `/` | Home |
| `/surahs` | Surah index |
| `/surah/:n` (`?ayah=N`) | Surah reader |
| `/juz` | Juz index |
| `/juz/:n` (`?verse=2:150`) | Juz reader |
| `/mushaf` (`?page=N&verse=2:255`) | Mushaf page view |
| `/ayah/:surah/:ayah` | Ayah detail |
| `/search?q=` | Search |
| `/bookmarks` | Bookmarks |
| `/settings` | Settings |
| `/settings/translations` | Translations |
| `/about` | About & Sources |

Impossible references, such as `/surah/115` or `/ayah/2/300`, show a
not-found screen.

## Ported files

Every port names its TypeScript origin at the top of the file and keeps the
original's explanatory comments, so the two can be kept in sync.

| Dart | TypeScript origin (`islamic-platform/`) |
|---|---|
| `lib/core/quran/bismillah.dart` | `src/modules/quran/bismillah.ts` |
| `lib/core/quran/references.dart` | `src/lib/references.ts` (Quran half) |
| `lib/core/text/normalize.dart` | `src/lib/text.ts` |
| `lib/core/text/direction.dart` | `directionFor` in `src/lib/text.ts` |
| `lib/core/quran/attribution.dart` | `src/modules/ingestion/adapters/alquran-cloud.ts` (attribution) and `creditLine` in `src/app/quran/[surah]/[ayah]/page.tsx` |
| `lib/core/quran/citation.dart` | the copy payload in `src/ui/verse-actions.tsx` |
| `lib/data/quran_repository.dart` (`_toAyah`) | `toAyahView` in `src/modules/quran/service.ts` |
| `lib/core/db/content_db.dart` | `src/db/schema/quran.ts` |
| `tool/build_quran_db.dart` | `src/modules/ingestion/quran-sync.ts` and the field mapping in `alquran-cloud.ts` |
| `lib/features/reader/ayah_tile.dart` | `src/ui/ayah-row.tsx` |
| `lib/features/reader/surah_header.dart` | the header in `src/app/quran/[surah]/page.tsx` |
| `lib/l10n/app_{en,ur,ar}.arb` | `src/lib/i18n/dictionaries/{en,ur,ar}.ts` |
| `test/core/quran/bismillah_test.dart` | `tests/unit/bismillah.test.ts` |
| `test/core/quran/references_test.dart` | `tests/unit/references.test.ts` (Quran cases) |
| `test/core/text/normalize_test.dart` | `tests/unit/text.test.ts` (ported functions) |

## Mushaf view

`features/mushaf/` lays the verses out by their `page` number (1–604, the
Madani mushaf the database follows), one paper card per page in a lazy
vertical list. It is opened from a reader's menu (at the page on screen),
from Home's Quick access, or by Continue reading, which saves mushaf pages as
`ReadingMode.page`. Line breaks follow the screen, not the printed page: each
page holds exactly the printed page's verses.

An IndoPak (Pakistani 15-line style) script is not included: the IndoPak
text and fonts available today are not licensed for bundling in an app.

## Ayah / Hadith of the Day

`features/daily/` shows one entry a day on Home, alternating an ayah and a
hadith (or only one kind, chosen in Settings). The choice is deterministic:
everyone sees the same entry on the same day, with no state stored.

- **Curation.** `tool/daily/curation.json` lists references only: whole ayat
  that stand on their own, and short hadith from Sahih al-Bukhari and Sahih
  Muslim. Order matters (day N shows entry N).
- **Text is never typed in.** Ayat are rendered from `quran.db`, in the
  reader's chosen translations. Hadith text is copied by the build from
  sunnah.com's dump: the English with HTML removed, and the Arabic matn (the
  span sunnah.com marks `[matn]`) with markup removed. The full chain is on
  sunnah.com, which every hadith links to.
- **Build checks.** Every hadith must be in the dump, graded Sahih, have a
  marked matn, and have English under 450 characters without translator's
  cross-references; ayat must exist and be at most five verses. Duplicates
  fail. Nothing is written unless everything passes.
- **Occasions.** `domain/daily/daily_selector.dart` gives Ramadan, Dhu
  al-Hijjah 1–13 and Fridays their own lists, in that priority. Each is an
  `OccasionRule`, so adding one does not touch the selector.
- **Hijri date.** `core/calendar/hijri_date.dart` is the tabular calendar.
  It matches announced dates in recent years but can differ from local moon
  sighting, so Settings offers a ±2 day adjustment, which also moves the
  occasions.
- **Translations.** English is sunnah.com's. Urdu comes from HadeethEnc.com
  (`dart run tool/fetch_hadeethenc.dart ur`, then rebuild), used unmodified
  and credited as its terms require. A HadeethEnc entry is taken only if its
  reference cites the same Bukhari / Muslim number AND its Arabic matn has
  exactly the same words as ours, so the Urdu never translates a different
  narration from the Arabic above it. Every other hadith takes the standard
  Urdu translation of its book (`dart run tool/fetch_sahihayn_urdu.dart`):
  Bukhari by Maulana Muhammad Dawood Raz, Muslim by Sultan Mahmood
  Jalalpuri, from the hadith-api dataset pinned to one commit. Each is taken
  only if the dataset's Arabic under that number contains every word of our
  matn. Dawood Raz translates the whole chain, so the card begins at the
  Companion (`tool/daily/urdu_excerpts.json`); otherwise only spacing and
  quotation marks are typeset, and the tool checks no letter changed. The
  build fails if any hadith lacks Urdu, and the card always shows the Urdu
  (Arabic on request); the English stays as the fallback.

## Accuracy safeguards

- **Verbatim text.** The Arabic is stored exactly as the source supplies it.
  The only change is `sanitizeSourceText`, which removes the BOM that
  AlQuran.cloud places on 1:1. Folding for search lives in separate
  `text_search` columns that are never displayed.
- **The basmalah** is never removed from the stored text. `presentVerse`
  separates it from the display text of ayah 1 only where the header shows
  it. That is 112 surahs: not al-Fatihah (where it is ayah 1) and not
  at-Tawbah. Both orthographic variants (surahs 95 and 97) are handled, and
  27:30 is never touched. A corpus test checks every surah, and architecture
  tests check that `presentVerse` has one caller and that no other code
  special-cases surah 1 or 9.
- **Build-time validation:** 114 surahs and 6236 ayat; per-surah counts; no
  empty text; complete translations; juz starts against a fixed table and
  the provider's `/meta`; juz 1–30 and pages 1–604 with no gaps; and the
  bismillah cross-check.
- **References are never clamped.** 2:300 and 115:1 resolve to nothing.
- **Citations travel with the text.** Copied and shared text always ends
  with the citation, e.g. "Qur'an 2:255 (Surah Al-Baqara)".
- **Attribution.** The Arabic text and every translator are credited on
  About & Sources and under the translations in each reader.

## Data pipeline

`tool/build_quran_db.dart` fetches `/surah`, `/meta`, `/edition` and
`/quran/{edition}` for `quran-uthmani`, `en.sahih` and `ur.jalandhry`. It
sanitises before it validates, and it computes a deterministic data version
from the content. It then writes `assets/db/quran.db` and
`assets/db/manifest.json`.

The content schema mirrors the web app's:
- `surah`
- `ayah` (with `juz`, `hizb`, `rub_el_hizb`, `ruku`, `manzil`, `page`, `sajdah_type`)
- `translation_edition`
- `translation`
- `juz`
- `meta`

## Known limitations

- **No revelation-order sort.** AlQuran.cloud does not publish revelation
  order, and, like the web adapter, the app leaves it absent rather than
  guessing.
- **Search** is lexical (word-prefix for Latin text, in-word matching for
  Arabic) with a light English stem. It is not morphological, so Arabic
  roots and broken plurals are not expanded.
- **iOS** was not built or run locally: the development machine runs
  Windows. The iOS project is configured (iOS 13, icons, launch screen) but
  needs a macOS build to verify.
- **Arabic fallback in the Latin UI font.** Arabic typed into the search
  field, and Urdu translations, use the device's system Arabic fonts (as
  every Android and iOS device ships them). Only Quranic text uses the
  bundled Quran fonts.
- **Out of scope for v1:** tafsir, a page-image mushaf,
  word-by-word translation, widgets and sync. The schema and routing leave
  room for them.

## Licences

- Quranic text and translations: AlQuran.cloud terms
  (https://alquran.cloud/terms-and-conditions). Credits are shown in the app.
- Indo-Pak text: Quran.com's `indopak_nastaleeq` text, the text QUL
  (qul.tarteel.ai) pairs with the IndoPak Nastaleeq font. Built into the
  database by `tool/build_quran_db.dart`, which checks every verse-end glyph.
- QPC Nastaleeq text: the King Fahd Complex's Indo-Pak text from QUL
  (qul.tarteel.ai), downloaded (sign-in required) as "QPC Nastaleeq script -
  Word by Word" into `tool/sources/`; the build joins and checks it.
- KFGQPC Nastaleeq (default Quran font) by the King Fahd Complex: free to
  use, copy and distribute, never sold or modified
  (`assets/fonts/LICENSE-kfgqpc-nastaleeq.txt`). Ship it unmodified: never
  subset it.
- IndoPak Nastaleeq by QuranWBW: NOT an open licence.
  Its notice (`assets/fonts/LICENSE-indopak-nastaleeq.txt`) forbids
  distribution without written notice from quranwbw.com, so keep that
  written permission on file.
- Other fonts, SIL Open Font License 1.1 (`assets/fonts/OFL-*.txt`, shown
  on the licence page): Scheherazade New (Uthmani text and hadith Arabic) by
  SIL Global; Amiri Quran (the Uthmani verse ornament) by The Amiri Project
  Authors; Noto Nastaliq Urdu (Urdu translations) by The Noto Project
  Authors.
- Noto Nastaliq Urdu is shipped pinned to its regular weight and subset to
  the Arabic script (`tool/fonts/optimize_fonts.py`, from the upstream
  variable font in `tool/fonts/source/`), about 220 KB in the APK. All
  OpenType shaping features are kept. Only fonts whose licence reserves no
  font name are modified. A test checks it draws every character of the
  bundled Urdu translations and hadith.
- Every Quran font must cover every code point of the Uthmani text
  (`test/core/quran_fonts_test.dart`). The end-of-ayah ornament is always
  drawn with Amiri Quran, which composes the verse number inside it.
