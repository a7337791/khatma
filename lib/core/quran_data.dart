import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'arabic.dart';

/// Read-only Quran data loaded from the bundled Tanzil Uthmani text.
/// The text is never modified; [bodies] only separates the leading
/// bismillah of verse 1 (which Tanzil prepends) so it can be shown as its
/// own line. bismillah + body always equals the original text.
class QuranData {
  QuranData._({
    required this.surahNames,
    required this.ayahCounts,
    required this.offsets,
    required this.texts,
    required this.pageStartIdx,
  }) {
    _init();
  }

  static const int pageCount = 604;
  static const int verseTotal = 6236;

  /// Standard verse counts per surah (used as a runtime integrity check).
  static const List<int> _expectedCounts = [
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128,
    111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73,
    54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60,
    49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52,
    44, 28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19,
    26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3,
    6, 3, 5, 4, 5, 6
  ];

  /// Juz start verses as [sura, aya].
  static const List<List<int>> juzStarts = [
    [1, 1], [2, 142], [2, 253], [3, 93], [4, 24], [4, 148], [5, 82],
    [6, 111], [7, 88], [8, 41], [9, 93], [11, 6], [12, 53], [15, 1],
    [17, 1], [18, 75], [21, 1], [23, 1], [25, 21], [27, 56], [29, 46],
    [33, 31], [36, 28], [39, 32], [41, 47], [46, 1], [51, 31], [58, 1],
    [67, 1], [78, 1]
  ];

  final List<String> surahNames; // 114
  final List<int> ayahCounts; // 114
  final List<int> offsets; // global index of verse 1 of each surah
  final List<String> texts; // exact Tanzil text, 6236
  final List<int> pageStartIdx; // 604

  late final List<String> bodies;
  late final List<String?> _bismillah; // per surah
  late final List<String> normalized; // search index (bodies)
  late final List<String> normSurahNames;
  late final List<int> _juzStartIdx;

  int get total => texts.length;

  void _init() {
    final first = texts[0];
    // Last word of 1:1 ("ar-Rahim"), taken from the data itself.
    final marker = first.substring(first.lastIndexOf(' ') + 1);
    bodies = List<String>.of(texts);
    _bismillah = List<String?>.filled(114, null);
    for (var s = 2; s <= 114; s++) {
      if (s == 9) continue;
      final i = offsets[s - 1];
      final t = texts[i];
      final k = t.indexOf(marker);
      if (k > 0 && k < 80) {
        final cut = k + marker.length;
        _bismillah[s - 1] = t.substring(0, cut);
        bodies[i] = t.substring(cut).trim();
      }
    }
    normalized = bodies.map(normalizeArabic).toList(growable: false);
    normSurahNames = surahNames.map(normalizeArabic).toList(growable: false);
    _juzStartIdx = [for (final j in juzStarts) offsets[j[0] - 1] + j[1] - 1];
  }

  static Future<QuranData> load() async {
    final raw = await rootBundle.loadString('assets/quran-uthmani.txt');
    final names = (jsonDecode(await rootBundle.loadString('assets/suras.json')) as List)
        .cast<String>();
    final pages = jsonDecode(await rootBundle.loadString('assets/pages.json')) as List;

    final texts = <String>[];
    final counts = List<int>.filled(114, 0);
    var ps = 0, pa = 0;
    for (final line in const LineSplitter().convert(raw)) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final p1 = line.indexOf('|');
      final p2 = p1 < 0 ? -1 : line.indexOf('|', p1 + 1);
      if (p1 < 0 || p2 < 0) continue;
      final s = int.parse(line.substring(0, p1));
      final a = int.parse(line.substring(p1 + 1, p2));
      final ok = (s == ps && a == pa + 1) || (s == ps + 1 && a == 1);
      if (!ok || s > 114) throw FormatException('Unexpected verse order at $s:$a');
      texts.add(line.substring(p2 + 1));
      counts[s - 1] = a;
      ps = s;
      pa = a;
    }
    if (texts.length != verseTotal || ps != 114 || names.length != 114 || pages.length != pageCount) {
      throw const FormatException('Quran data integrity check failed');
    }
    for (var i = 0; i < 114; i++) {
      if (counts[i] != _expectedCounts[i]) {
        throw FormatException('Verse count mismatch in surah ${i + 1}');
      }
    }
    final offsets = List<int>.filled(114, 0);
    var run = 0;
    for (var i = 0; i < 114; i++) {
      offsets[i] = run;
      run += counts[i];
    }
    final pageStart = <int>[
      for (final p in pages) offsets[(p as List)[0] - 1] + (p[1] as int) - 1
    ];
    return QuranData._(
      surahNames: names,
      ayahCounts: counts,
      offsets: offsets,
      texts: texts,
      pageStartIdx: pageStart,
    );
  }

  int idx(int sura, int aya) => offsets[sura - 1] + aya - 1;

  int suraOf(int i) {
    var lo = 0, hi = 113;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (offsets[mid] <= i) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo + 1;
  }

  int ayaOf(int i) => i - offsets[suraOf(i) - 1] + 1;

  /// 1-based page containing global verse index [i].
  int pageOf(int i) {
    var lo = 0, hi = pageCount - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (pageStartIdx[mid] <= i) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo + 1;
  }

  /// Exclusive end index of [page] (1-based).
  int pageEnd(int page) => page >= pageCount ? total : pageStartIdx[page];

  int juzOf(int i) {
    var j = 0;
    for (var k = 0; k < _juzStartIdx.length; k++) {
      if (_juzStartIdx[k] <= i) j = k;
    }
    return j + 1;
  }

  int juzStartIdx(int juz) => _juzStartIdx[juz - 1];

  String suraName(int sura) => surahNames[sura - 1];

  /// Leading bismillah of the surah, or null (surah 1 and 9 have none to show).
  String? bismillahOf(int sura) => _bismillah[sura - 1];
}
