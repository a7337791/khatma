import 'package:flutter/material.dart';
import '../core/arabic.dart';
import '../core/globals.dart';
import '../core/quran_data.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'reader.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  /// Fraction of each juz's pages that were marked read (index 0 = juz 1).
  static List<double> _juzProgress() {
    final starts = <int>[
      for (var j = 1; j <= 30; j++) quran.pageOf(quran.juzStartIdx(j)),
    ];
    final out = <double>[];
    for (var j = 0; j < 30; j++) {
      final s = starts[j];
      var e = j == 29 ? QuranData.pageCount : starts[j + 1] - 1;
      if (e < s) e = s;
      var n = 0;
      for (var p = s; p <= e; p++) {
        if (appState.readPages.contains(p)) n++;
      }
      out.add(n / (e - s + 1));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final page = appState.lastPage;
        final first = quran.pageStartIdx[page - 1];
        final sura = quran.suraOf(first);
        final aya = quran.ayaOf(first);
        final juz = quran.juzOf(first);
        final greeting = DateTime.now().hour < 12 ? 'صباح الخير' : 'مساء الخير';
        final readCount = appState.readPages.length;
        final khatma = readCount / QuranData.pageCount;
        final goal = appState.dailyGoal;
        final today = appState.todayCount;
        final juzProg = _juzProgress();
        final juzStarts = <int>[
          for (var j = 1; j <= 30; j++) quran.pageOf(quran.juzStartIdx(j)),
        ];
        final lastMark = appState.bookmarks.isEmpty ? null : appState.bookmarks.first;

        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(greeting,
                        style: TextStyle(color: cs.onSurface.withOpacity(0.7), fontSize: 14)),
                    const SizedBox(height: 2),
                    Text('ختمة', style: quranStyle(36, cs.onSurface, height: 1.4)),
                  ]),
                ),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: CustomPaint(
                    painter: StarPainter(stroke: Pal.gold, fill: cs.secondaryContainer.withOpacity(0.6)),
                    child: Icon(Icons.auto_stories, size: 20, color: cs.secondary),
                  ),
                ),
              ]),
              const SizedBox(height: 18),
              _ContinueCard(
                started: appState.started,
                suraName: quran.suraName(sura),
                aya: aya,
                page: page,
                juz: juz,
                khatma: khatma,
                onTap: () => openReader(context, page: page),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Row(children: [
                  ProgressRing(
                    value: today / goal,
                    size: 72,
                    stroke: 8,
                    color: today >= goal ? Pal.gold : cs.primary,
                    child: Text('${toArabicDigits(today)}/${toArabicDigits(goal)}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('ورد اليوم',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                        today >= goal
                            ? 'أتممت وردك اليوم، تقبّل الله منك.'
                            : 'تبقّى ${toArabicDigits(goal - today)} من ${toArabicDigits(goal)} صفحات لإتمام وردك.',
                        style: TextStyle(height: 1.6, color: cs.onSurface.withOpacity(0.72)),
                      ),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 26),
              SectionTitle(
                'تقدّم الختمة',
                trailing: Text(
                  '${toArabicDigits(readCount)} من ${toArabicDigits(QuranData.pageCount)} صفحة',
                  style: TextStyle(fontSize: 12.5, color: cs.onSurface.withOpacity(0.65)),
                ),
              ),
              AppCard(
                padding: const EdgeInsets.all(14),
                child: GridView.count(
                  crossAxisCount: 6,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    for (var j = 0; j < 30; j++)
                      _JuzCell(
                        n: j + 1,
                        progress: juzProg[j],
                        onTap: () => openReader(context, page: juzStarts[j]),
                      ),
                  ],
                ),
              ),
              if (lastMark != null) ...[
                const SizedBox(height: 26),
                SectionTitle(
                  'آخر علامة',
                  trailing: TextButton(onPressed: () => onNavigate(2), child: const Text('عرض الكل')),
                ),
                AppCard(
                  onTap: () => openReader(context,
                      page: quran.pageOf(lastMark), highlight: lastMark),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(
                      'سورة ${quran.suraName(quran.suraOf(lastMark))} · الآية ${toArabicDigits(quran.ayaOf(lastMark))}',
                      style: TextStyle(fontWeight: FontWeight.w700, color: cs.secondary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      quran.bodies[lastMark],
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: quranStyle(22, cs.onSurface, height: 2.0),
                    ),
                  ]),
                ),
              ],
              const SizedBox(height: 26),
              const OrnamentDivider(),
            ],
          ),
        );
      },
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.started,
    required this.suraName,
    required this.aya,
    required this.page,
    required this.juz,
    required this.khatma,
    required this.onTap,
  });
  final bool started;
  final String suraName;
  final int aya, page, juz;
  final double khatma;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '${started ? 'تابع القراءة' : 'ابدأ القراءة'}، سورة $suraName، صفحة ${toArabicDigits(page)}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Pal.emerald, Pal.forest],
            ),
          ),
          child: Stack(children: [
            Positioned.fill(
              child: CustomPaint(painter: PatternPainter(Colors.white.withOpacity(0.05))),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(started ? 'تابع القراءة' : 'ابدأ القراءة',
                          style: const TextStyle(
                              color: Pal.goldLight, fontSize: 13.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('سورة $suraName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: quranStyle(34, Colors.white, height: 1.6)),
                      Text(
                        'الآية ${toArabicDigits(aya)} · صفحة ${toArabicDigits(page)} · الجزء ${toArabicDigits(juz)}',
                        style: const TextStyle(color: Colors.white70, fontSize: 13.5),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 12),
                  ProgressRing(
                    value: khatma,
                    size: 74,
                    stroke: 7,
                    color: Pal.goldLight,
                    track: Colors.white24,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('${toArabicDigits((khatma * 100).floor())}٪',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                      const Text('الختمة', style: TextStyle(color: Colors.white60, fontSize: 10.5)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 18),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Pal.goldLight,
                    foregroundColor: const Color(0xFF1C1500),
                  ),
                  onPressed: onTap,
                  icon: const Icon(Icons.menu_book, size: 20),
                  label: Text(started ? 'متابعة القراءة' : 'ابدأ القراءة'),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _JuzCell extends StatelessWidget {
  const _JuzCell({required this.n, required this.progress, required this.onTap});
  final int n;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final done = progress >= 0.999;
    final fill = Color.lerp(cs.surface, cs.primary, (progress * 0.9).clamp(0.0, 0.9).toDouble())!;
    final onFill = progress > 0.5 ? cs.onPrimary : cs.onSurface;
    return Semantics(
      button: true,
      label: 'الجزء ${toArabicDigits(n)}، تمت قراءة ${toArabicDigits((progress * 100).floor())} بالمئة',
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: done ? Pal.gold : cs.outlineVariant, width: done ? 1.6 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Center(
            child: Text(toArabicDigits(n),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: onFill)),
          ),
        ),
      ),
    );
  }
}
