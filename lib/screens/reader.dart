import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/arabic.dart';
import '../core/globals.dart';
import '../core/quran_data.dart';
import '../core/theme.dart';
import '../widgets/appearance.dart';
import '../widgets/common.dart';
import '../widgets/page_dialog.dart';

Future<void> openReader(BuildContext context, {required int page, int? highlight}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ReaderScreen(initialPage: page, highlightIdx: highlight),
    ),
  );
}

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.initialPage, this.highlightIdx});
  final int initialPage;
  final int? highlightIdx;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final PageController _pc;
  late int _page;
  int? _hl;
  int? _selected;
  Timer? _readTimer;
  bool _chrome = true;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage.clamp(1, QuranData.pageCount).toInt();
    _hl = widget.highlightIdx;
    _pc = PageController(initialPage: _page - 1);
    WidgetsBinding.instance.addPostFrameCallback((_) => _track(_page));
  }

  @override
  void dispose() {
    _readTimer?.cancel();
    _pc.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _track(int page) {
    appState.visitPage(page);
    _readTimer?.cancel();
    // A page counts as read after the user stays on it for a few seconds.
    _readTimer = Timer(const Duration(seconds: 4), () => appState.markRead(page));
  }

  void _onPageChanged(int i) {
    final page = i + 1;
    setState(() {
      _page = page;
      if (_hl != null && quran.pageOf(_hl!) != page) _hl = null;
    });
    _track(page);
  }

  void _toggleChrome() {
    setState(() => _chrome = !_chrome);
    SystemChrome.setEnabledSystemUIMode(
        _chrome ? SystemUiMode.edgeToEdge : SystemUiMode.immersiveSticky);
  }

  Future<void> _goToPage() async {
    final p = await askPage(context);
    if (p != null && mounted) _pc.jumpToPage(p - 1);
  }

  Future<void> _onVerseTap(int idx) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _selected = idx);
    final s = quran.suraOf(idx);
    final a = quran.ayaOf(idx);
    final name = quran.suraName(s);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: appState,
        builder: (ctx, _) {
          final cs = Theme.of(ctx).colorScheme;
          final marked = appState.isBookmarked(idx);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    NumberBadge(a, size: 38, filled: true),
                    const SizedBox(width: 10),
                    Text('سورة $name · الآية ${toArabicDigits(a)}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  ]),
                  const SizedBox(height: 12),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 170),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        quran.bodies[idx],
                        textAlign: TextAlign.center,
                        style: quranStyle(24, cs.onSurface),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        icon: Icon(marked ? Icons.bookmark_remove_outlined : Icons.bookmark_add_outlined),
                        label: Text(marked ? 'إزالة العلامة' : 'إضافة علامة'),
                        onPressed: () => appState.toggleBookmark(idx),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.copy_outlined),
                        label: const Text('نسخ الآية'),
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(
                              text: '${quran.texts[idx]} ﴿${toArabicDigits(a)}﴾\n[سورة $name: ${toArabicDigits(a)}]'));
                          if (ctx.mounted) Navigator.pop(ctx);
                          messenger.showSnackBar(const SnackBar(content: Text('تم نسخ الآية')));
                        },
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (mounted) setState(() => _selected = null);
  }

  Widget _fade({required bool visible, required Widget child}) => AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: IgnorePointer(ignoring: !visible, child: child),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final rc = readerColors(context, appState.readBg);
        final dark = Theme.of(context).brightness == Brightness.dark;
        final mq = MediaQuery.of(context);
        final first = quran.pageStartIdx[_page - 1];
        final sura = quran.suraOf(first);
        final juz = quran.juzOf(first);
        final topInset = mq.padding.top + 56;
        final bottomInset = mq.padding.bottom + 64;

        return Scaffold(
          backgroundColor: rc.bg,
          body: AnnotatedRegion<SystemUiOverlayStyle>(
            value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                .copyWith(statusBarColor: Colors.transparent),
            child: Stack(children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _toggleChrome,
                  child: PageView.builder(
                    controller: _pc,
                    itemCount: QuranData.pageCount,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, i) => QuranPageView(
                      page: i + 1,
                      colors: rc,
                      fontSize: appState.fontSize,
                      highlightIdx: _selected ?? _hl,
                      onVerseTap: _onVerseTap,
                      topInset: topInset,
                      bottomInset: bottomInset,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _fade(
                  visible: _chrome,
                  child: Container(
                    height: topInset,
                    padding: EdgeInsets.only(top: mq.padding.top, left: 4, right: 4),
                    color: rc.bg.withOpacity(0.95),
                    child: Row(children: [
                      IconButton(
                        tooltip: 'رجوع',
                        color: rc.ink,
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('سورة ${quran.suraName(sura)}',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800, color: rc.ink)),
                          Text('الجزء ${toArabicDigits(juz)} · صفحة ${toArabicDigits(_page)}',
                              style: TextStyle(fontSize: 12, color: rc.accent)),
                        ]),
                      ),
                      IconButton(
                        tooltip: dark ? 'الوضع الفاتح' : 'الوضع الداكن',
                        color: rc.ink,
                        icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                        onPressed: () =>
                            appState.setThemeMode(dark ? ThemeMode.light : ThemeMode.dark),
                      ),
                      IconButton(
                        tooltip: 'الانتقال إلى صفحة',
                        color: rc.ink,
                        icon: const Icon(Icons.find_in_page_outlined),
                        onPressed: _goToPage,
                      ),
                      IconButton(
                        tooltip: 'مظهر القراءة',
                        color: rc.ink,
                        icon: const Icon(Icons.text_fields),
                        onPressed: () => showAppearanceSheet(context),
                      ),
                    ]),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _fade(
                  visible: _chrome,
                  child: Container(
                    height: bottomInset,
                    padding: EdgeInsets.only(bottom: mq.padding.bottom, left: 4, right: 4),
                    color: rc.bg.withOpacity(0.95),
                    child: Row(children: [
                      IconButton(
                        tooltip: 'الصفحة السابقة',
                        icon: const Icon(Icons.chevron_left),
                        color: rc.ink,
                        onPressed: _page > 1
                            ? () => _pc.previousPage(
                                duration: const Duration(milliseconds: 250), curve: Curves.easeOut)
                            : null,
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: rc.accent,
                            thumbColor: rc.accent,
                            inactiveTrackColor: rc.accent.withOpacity(0.25),
                            valueIndicatorColor: rc.accent,
                          ),
                          child: Slider(
                            min: 1,
                            max: QuranData.pageCount.toDouble(),
                            divisions: QuranData.pageCount - 1,
                            value: _page.toDouble(),
                            label: toArabicDigits(_page),
                            onChanged: (v) {
                              final p = v.round();
                              if (p != _page) _pc.jumpToPage(p - 1);
                            },
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'الصفحة التالية',
                        icon: const Icon(Icons.chevron_right),
                        color: rc.ink,
                        onPressed: _page < QuranData.pageCount
                            ? () => _pc.nextPage(
                                duration: const Duration(milliseconds: 250), curve: Curves.easeOut)
                            : null,
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class QuranPageView extends StatefulWidget {
  const QuranPageView({
    super.key,
    required this.page,
    required this.colors,
    required this.fontSize,
    required this.highlightIdx,
    required this.onVerseTap,
    this.topInset = 0,
    this.bottomInset = 0,
  });
  final int page;
  final ReaderColors colors;
  final double fontSize;
  final int? highlightIdx;
  final ValueChanged<int> onVerseTap;
  final double topInset, bottomInset;

  @override
  State<QuranPageView> createState() => _QuranPageViewState();
}

class _QuranPageViewState extends State<QuranPageView> {
  final List<TapGestureRecognizer> _recs = [];

  void _disposeRecs() {
    for (final r in _recs) {
      r.dispose();
    }
    _recs.clear();
  }

  @override
  void dispose() {
    _disposeRecs();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecs();
    final c = widget.colors;
    final size = widget.fontSize;
    final start = quran.pageStartIdx[widget.page - 1];
    final end = quran.pageEnd(widget.page);
    final base = quranStyle(size, c.ink, height: 2.2);

    final blocks = <Widget>[];
    var spans = <InlineSpan>[];
    void flush() {
      if (spans.isEmpty) return;
      blocks.add(Text.rich(
        TextSpan(children: spans, style: base),
        textAlign: TextAlign.justify,
        textDirection: TextDirection.rtl,
      ));
      spans = <InlineSpan>[];
    }

    // Running header, like the printed Mushaf: surah on the right, juz on the left.
    blocks.add(Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('سورة ${quran.suraName(quran.suraOf(start))}',
            style: TextStyle(fontSize: 13, color: c.muted, fontWeight: FontWeight.w600)),
        Text('الجزء ${toArabicDigits(quran.juzOf(start))}',
            style: TextStyle(fontSize: 13, color: c.muted, fontWeight: FontWeight.w600)),
      ],
    ));

    for (var i = start; i < end; i++) {
      final s = quran.suraOf(i);
      final a = quran.ayaOf(i);
      if (a == 1) {
        flush();
        blocks.add(_SuraBanner(sura: s, colors: c, size: size));
        final b = quran.bismillahOf(s);
        if (b != null) {
          blocks.add(Center(child: Text(b, style: quranStyle(size * 0.9, c.ink))));
        }
      }
      final rec = TapGestureRecognizer()..onTap = () => widget.onVerseTap(i);
      _recs.add(rec);
      final hl = widget.highlightIdx == i;
      spans.add(TextSpan(
        text: '${quran.bodies[i]} ',
        recognizer: rec,
        style: hl ? TextStyle(backgroundColor: c.accent.withOpacity(0.28)) : null,
      ));
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: GestureDetector(
          onTap: () => widget.onVerseTap(i),
          child: _AyahMarker(
            n: a,
            size: size * 0.9,
            color: c.accent,
            ink: c.ink,
            marked: appState.isBookmarked(i),
          ),
        ),
      ));
      spans.add(const TextSpan(text: ' '));
    }
    flush();

    blocks.add(Center(child: NumberBadge(widget.page, size: 40)));

    final children = <Widget>[];
    for (final b in blocks) {
      if (children.isNotEmpty) children.add(const SizedBox(height: 10));
      children.add(b);
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(10, widget.topInset + 4, 10, widget.bottomInset + 4),
      child: CustomPaint(
        painter: _FramePainter(c.accent),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            children: children,
          ),
        ),
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final inner = Paint()
      ..color = color.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final rect = Offset.zero & size;
    canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(1), const Radius.circular(14)), outer);
    canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(6), const Radius.circular(10)), inner);
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.color != color;
}

class _SuraBanner extends StatelessWidget {
  const _SuraBanner({required this.sura, required this.colors, required this.size});
  final int sura;
  final ReaderColors colors;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    Widget diamond() => Transform.rotate(
          angle: 0.7853981634,
          child: Container(width: 8, height: 8, color: c.accent),
        );
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.accent, width: 0.8),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        decoration: BoxDecoration(
          color: c.accent.withOpacity(0.12),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: c.accent, width: 1.3),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          diamond(),
          const SizedBox(width: 12),
          Flexible(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('سورة ${quran.suraName(sura)}',
                  textAlign: TextAlign.center,
                  style: quranStyle(size * 0.95, c.ink, height: 1.7)),
              Text('${toArabicDigits(quran.ayahCounts[sura - 1])} آية',
                  style: TextStyle(fontSize: 11.5, color: c.accent, fontWeight: FontWeight.w600)),
            ]),
          ),
          const SizedBox(width: 12),
          diamond(),
        ]),
      ),
    );
  }
}

class _AyahMarker extends StatelessWidget {
  const _AyahMarker({
    required this.n,
    required this.size,
    required this.color,
    required this.ink,
    this.marked = false,
  });
  final int n;
  final double size;
  final Color color;
  final Color ink;
  final bool marked;

  @override
  Widget build(BuildContext context) {
    final d = size * 1.15;
    return Container(
      width: d,
      height: d,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: marked ? color.withOpacity(0.3) : null,
        border: Border.all(color: color, width: marked ? 2 : 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(toArabicDigits(n),
              style: TextStyle(fontSize: size * 0.45, height: 1.0, color: ink, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}
