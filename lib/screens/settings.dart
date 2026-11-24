import 'package:flutter/material.dart';
import '../core/arabic.dart';
import '../core/globals.dart';
import '../widgets/appearance.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget section(String title, Widget child) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SectionTitle(title),
            AppCard(child: child),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            section(
              'المظهر',
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.light, label: Text('فاتح'), icon: Icon(Icons.light_mode_outlined)),
                  ButtonSegment(value: ThemeMode.dark, label: Text('داكن'), icon: Icon(Icons.dark_mode_outlined)),
                  ButtonSegment(value: ThemeMode.system, label: Text('تلقائي'), icon: Icon(Icons.brightness_auto_outlined)),
                ],
                selected: {appState.themeMode},
                onSelectionChanged: (s) => appState.setThemeMode(s.first),
              ),
            ),
            section('القراءة', const AppearancePanel()),
            section(
              'الورد اليومي',
              Row(children: [
                const Expanded(child: Text('عدد الصفحات يوميًا')),
                IconButton(
                  tooltip: 'إنقاص',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => appState.setDailyGoal(appState.dailyGoal - 1),
                ),
                SizedBox(
                  width: 36,
                  child: Text(toArabicDigits(appState.dailyGoal),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  tooltip: 'زيادة',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => appState.setDailyGoal(appState.dailyGoal + 1),
                ),
              ]),
            ),
            section(
              'البيانات والخصوصية',
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(
                  'يعمل التطبيق دون إنترنت ولا يجمع أي بيانات. تبقى العلامات والتقدم على جهازك فقط.',
                  style: TextStyle(height: 1.6, color: cs.onSurface.withOpacity(0.78)),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('بدء ختمة جديدة (تصفير التقدم)'),
                  onPressed: () async {
                    if (await confirmDialog(context, 'بدء ختمة جديدة',
                        'سيتم تصفير تقدّم الختمة وورد اليوم. العلامات لن تتأثر.')) {
                      appState.resetProgress();
                    }
                  },
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: const Text('حذف كل العلامات'),
                  onPressed: appState.bookmarks.isEmpty
                      ? null
                      : () async {
                          if (await confirmDialog(context, 'حذف العلامات',
                              'سيتم حذف جميع العلامات المحفوظة.')) {
                            appState.clearBookmarks();
                          }
                        },
                ),
              ]),
            ),
            section(
              'حول التطبيق',
              Text(
                'ختمة — الإصدار ٢٫٠٫٠\n\n'
                'نص المصحف: مشروع تنزيل (Tanzil Project)، النص العثماني، الإصدار ١٫١، '
                'رخصة CC BY 3.0 — tanzil.net. النص غير معدَّل.\n\n'
                'الخط: UthmanicHafs.',
                style: TextStyle(height: 1.7, color: cs.onSurface.withOpacity(0.8)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
