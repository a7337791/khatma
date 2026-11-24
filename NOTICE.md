# Third-party content and licences

- **Quran text** — Tanzil Project, Uthmani text v1.1 (assets/quran-uthmani.txt).
  Licence: CC BY 3.0. Attribution to tanzil.net is required and the text must not be altered.
  The app displays this attribution in Settings > About.
- **Font** — assets/fonts/UthmanicHafs.otf, carried over from the original APK.
  Its licence terms were NOT verified here. Confirm them with the font's publisher
  (King Fahd Complex for the Printing of the Holy Quran distributes this font family)
  before publishing to Google Play.
- **Page boundaries (assets/pages.json) and surah names (assets/suras.json)** — carried over
  from the original APK. Page boundaries were checked for count (604) and ordering only.
- **Juz start verses** — written from standard references in lib/core/quran_data.dart. Checked only
  for consistency with the page table (26 of 30 coincide with page starts; the other four start
  mid-page). Compare against a trusted juz table before release.
