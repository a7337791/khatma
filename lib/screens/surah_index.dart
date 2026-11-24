import 'package:flutter/material.dart';
import '../core/arabic.dart';
import '../core/globals.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/page_dialog.dart';
import 'reader.dart';

class SurahIndexScreen extends StatelessWidget {
  const SurahIndexScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المصحف'),
          actions: [
            IconButton(
              tooltip: 'الانتقال إلى صفحة',
              icon: const Icon(Icons.find_in_page_outlined),
              onPressed: () async {
                final p = await askPage(context);
                if (p != null && context.mounted) openReader(context, page: p);
              },
            ),
          ],
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Container(
              height: 46,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(12)),
                labelColor: cs.onPrimary,
                unselectedLabelColor: cs.onSurface,
                labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                tabs: const [Tab(height: 36, text: 'السور'), Tab(height: 36, text: 'الأجزاء')],
              ),
            ),
          ),
          const Expanded(child: TabBarView(children: [_SurahList(), _JuzList()])),
        ]),
      ),
    );
  }
}

class _SurahList extends StatefulWidget {
  const _SurahList();
  @override
  State<_SurahList> createState() => _SurahListState();
}

class _SurahListState extends State<_SurahList> {
  String _q = '';

  List<int> get _items {
    final q = normalizeArabic(_q.trim());
    final n = parseDigits(_q);
    return [
      for (var s = 1; s <= 114; s++)
        if (q.isEmpty || (n != null ? s == n : quran.normSurahNames[s - 1].contains(q))) s
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = _items;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: TextField(
          onChanged: (v) => setState(() => _q = v),
          decoration: const InputDecoration(
            hintText: 'ابحث باسم السورة أو رقمها',
            prefixIcon: Icon(Icons.search),
          ),
        ),
      ),
      Expanded(
        child: items.isEmpty
            ? const EmptyState(icon: Icons.search_off, title: 'لا توجد سورة بهذا الاسم')
            : ListenableBuilder(
                listenable: appState,
                builder: (context, _) {
                  final current = quran.suraOf(quran.pageStartIdx[appState.lastPage - 1]);
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final s = items[i];
                      final idx = quran.idx(s, 1);
                      final page = quran.pageOf(idx);
                      final isCurrent = s == current && appState.started;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppCard(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          borderColor: isCurrent ? Pal.gold : null,
                          onTap: () => openReader(context, page: page),
                          child: Row(children: [
                            NumberBadge(s, filled: isCurrent),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(quran.suraName(s), style: quranStyle(22, cs.onSurface, height: 1.6)),
                                Text(
                                  '${toArabicDigits(quran.ayahCounts[s - 1])} آية · صفحة ${toArabicDigits(page)}',
                                  style: TextStyle(fontSize: 12.5, color: cs.onSurface.withOpacity(0.65)),
                                ),
                              ]),
                            ),
                            if (isCurrent)
                              Container(
                                margin: const EdgeInsetsDirectional.only(end: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: cs.secondaryContainer,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('وصلت هنا',
                                    style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSecondaryContainer)),
                              ),
                            Icon(Icons.chevron_right, color: cs.outline),
                          ]),
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    ]);
  }
}

class _JuzList extends StatelessWidget {
  const _JuzList();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      itemCount: 30,
      itemBuilder: (context, i) {
        final j = i + 1;
        final idx = quran.juzStartIdx(j);
        final s = quran.suraOf(idx);
        final a = quran.ayaOf(idx);
        final page = quran.pageOf(idx);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () => openReader(context, page: page, highlight: idx),
            child: Row(children: [
              NumberBadge(j),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('الجزء ${toArabicDigits(j)}',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(
                    'يبدأ من سورة ${quran.suraName(s)} · الآية ${toArabicDigits(a)} · صفحة ${toArabicDigits(page)}',
                    style: TextStyle(fontSize: 12.5, color: cs.onSurface.withOpacity(0.65)),
                  ),
                ]),
              ),
              Icon(Icons.chevron_right, color: cs.outline),
            ]),
          ),
        );
      },
    );
  }
}
