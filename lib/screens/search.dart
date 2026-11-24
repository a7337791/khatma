import 'package:flutter/material.dart';
import '../core/arabic.dart';
import '../core/globals.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'reader.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const int _limit = 100;
  final _c = TextEditingController();
  String _q = '';
  List<int> _hits = [];
  List<int> _suras = [];
  int _total = 0;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _run(String v) {
    final q = normalizeArabic(v.trim());
    final hits = <int>[];
    var total = 0;
    final suras = <int>[];
    if (q.length >= 2) {
      for (var i = 0; i < quran.total; i++) {
        if (quran.normalized[i].contains(q)) {
          total++;
          if (hits.length < _limit) hits.add(i);
        }
      }
      for (var s = 1; s <= 114; s++) {
        if (quran.normSurahNames[s - 1].contains(q)) suras.add(s);
      }
    }
    setState(() {
      _q = q;
      _hits = hits;
      _suras = suras;
      _total = total;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget body;
    if (_q.length < 2) {
      body = const EmptyState(
        icon: Icons.search,
        title: 'ابحث في القرآن الكريم',
        subtitle: 'اكتب حرفين على الأقل للبحث في نص المصحف وأسماء السور. لا يشترط التشكيل.',
      );
    } else if (_hits.isEmpty && _suras.isEmpty) {
      body = const EmptyState(icon: Icons.search_off, title: 'لا توجد نتائج');
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          if (_suras.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(spacing: 8, children: [
                for (final s in _suras)
                  ActionChip(
                    label: Text('سورة ${quran.suraName(s)}'),
                    onPressed: () => openReader(context, page: quran.pageOf(quran.idx(s, 1))),
                  ),
              ]),
            ),
          if (_hits.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _total > _limit
                    ? 'أول ${toArabicDigits(_limit)} من ${toArabicDigits(_total)} نتيجة'
                    : '${toArabicDigits(_total)} نتيجة',
                style: TextStyle(color: cs.onSurface.withOpacity(0.65), fontSize: 13),
              ),
            ),
          for (final i in _hits)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => openReader(context, page: quran.pageOf(i), highlight: i),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                      child: Text(
                          'سورة ${quran.suraName(quran.suraOf(i))} · الآية ${toArabicDigits(quran.ayaOf(i))}',
                          style: TextStyle(fontWeight: FontWeight.w800, color: cs.secondary, fontSize: 13.5)),
                    ),
                    Text('صفحة ${toArabicDigits(quran.pageOf(i))}',
                        style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.6))),
                  ]),
                  const SizedBox(height: 6),
                  Text(quran.bodies[i],
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: quranStyle(21, cs.onSurface, height: 1.95)),
                ]),
              ),
            ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('البحث')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _c,
            onChanged: _run,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'ابحث في الآيات وأسماء السور',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _c.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'مسح',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _c.clear();
                        _run('');
                      },
                    ),
            ),
          ),
        ),
        Expanded(child: body),
      ]),
    );
  }
}
