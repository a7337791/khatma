# ختمة (quran_khatma) v2 — Flutter

Offline Quran reader and khatmah tracker. Rebuilt from the assets of the original APK
(the original Dart source was not available). Only dependency added: `flutter_localizations`
(SDK package). Existing: `shared_preferences`.

## Run / build
```
cd quran_khatma
flutter create . --platforms=android --org com.example   # generates android/ (keeps lib/ and pubspec.yaml)
flutter pub get
python3 tool/verify_data.py                              # optional data integrity check
flutter run
flutter build apk --release
```
Status: this code has NOT been compiled or run (no Flutter SDK was available when it was written).
Expect to fix small compile errors on first build; send them back and they can be corrected.

## Implemented
Splash, Home (continue reading, khatmah and daily progress), surah/juz index with search and go-to-page,
page-based reader (604 Madani pages, tap-a-verse actions: bookmark/copy, font size, 3 backgrounds),
bookmarks, text search over the Uthmani text, light/dark/system theme, settings, persistence.

## Not implemented (no verified source available)
Audio recitation, tafsir/translations, Azkar, notifications, hizb navigation, Meccan/Medinan labels.

## UI redesign (v2.1)
Design system applied (following the ui-ux-pro-max approach: style, palette, type, anti-patterns, a11y):
- Style: soft, warm "paper" UI, emerald + gold, geometric 8-point-star motif. No gradients outside the hero card.
- Reader: Mushaf-style page frame, running header, surah banners, bookmarked-verse markers, tap-to-hide chrome
  (immersive), page scrubber slider, quick light/dark toggle.
- Home: continue card with khatma ring, daily wird ring, 30-juz progress grid, last bookmark.
- Index: pill tabs, current surah highlighted. Bookmarks: swipe to delete. Touch targets >= 48dp.
- Data layer (lib/core/quran_data.dart, assets/) is untouched; Quran text is never modified.
- Optional UI font: add Cairo to assets/fonts and declare family `Cairo` in pubspec.yaml (theme already refers to it).
Still NOT compiled here (no Flutter SDK): run `flutter analyze` and send back any errors.
