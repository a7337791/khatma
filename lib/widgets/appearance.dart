import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/globals.dart';
import '../core/theme.dart';

/// Font size + reading background controls (used in Settings and the reader).
class AppearancePanel extends StatelessWidget {
  const AppearancePanel({super.key});

  static const _labels = {
    ReadBg.ivory: 'عاجي',
    ReadBg.white: 'أبيض',
    ReadBg.sepia: 'ورقي',
  };
  static const _swatch = {
    ReadBg.ivory: Pal.ivory,
    ReadBg.white: Color(0xFFFFFFFF),
    ReadBg.sepia: Pal.sepia,
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final rc = readerColors(context, appState.readBg);
        final dark = Theme.of(context).brightness == Brightness.dark;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('حجم الخط', style: TextStyle(fontWeight: FontWeight.w800)),
          Row(children: [
            IconButton(
              tooltip: 'تصغير',
              icon: const Icon(Icons.remove),
              onPressed: () => appState.setFontSize(appState.fontSize - 2),
            ),
            Expanded(
              child: Slider(
                min: 20,
                max: 44,
                divisions: 12,
                value: appState.fontSize,
                onChanged: appState.setFontSize,
              ),
            ),
            IconButton(
              tooltip: 'تكبير',
              icon: const Icon(Icons.add),
              onPressed: () => appState.setFontSize(appState.fontSize + 2),
            ),
          ]),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: rc.bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Text(
              quran.texts[0], // real Quranic text (1:1), never placeholder
              textAlign: TextAlign.center,
              style: quranStyle(appState.fontSize, rc.ink),
            ),
          ),
          const SizedBox(height: 18),
          const Text('خلفية القراءة', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            for (final b in ReadBg.values)
              Opacity(
                opacity: dark ? 0.4 : 1,
                child: Semantics(
                  button: true,
                  selected: appState.readBg == b,
                  label: 'خلفية ${_labels[b]}',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: dark ? null : () => appState.setReadBg(b),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: _swatch[b],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: appState.readBg == b ? cs.primary : cs.outline,
                              width: appState.readBg == b ? 3 : 1,
                            ),
                          ),
                          child: appState.readBg == b
                              ? Icon(Icons.check, color: cs.primary)
                              : null,
                        ),
                        const SizedBox(height: 6),
                        Text(_labels[b]!, style: const TextStyle(fontSize: 13)),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
          if (dark)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('في الوضع الداكن تُستخدم خلفية داكنة تلقائيًا.',
                  style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.65))),
            ),
        ]);
      },
    );
  }
}

Future<void> showAppearanceSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: AppearancePanel(),
        ),
      ),
    );
