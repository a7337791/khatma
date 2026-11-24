import 'package:flutter/material.dart';
import '../core/arabic.dart';
import '../core/globals.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'reader.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('العلامات')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final items = appState.bookmarks;
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.bookmark_border,
              title: 'لا توجد علامات بعد',
              subtitle: 'اضغط على أي آية أثناء القراءة ثم اختر «إضافة علامة».',
            );
          }
          final cs = Theme.of(context).colorScheme;
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final idx = items[i];
              final s = quran.suraOf(idx);
              final a = quran.ayaOf(idx);
              void remove() {
                appState.removeBookmark(idx);
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(SnackBar(
                    content: const Text('تم حذف العلامة'),
                    action: SnackBarAction(label: 'تراجع', onPressed: () => appState.addBookmark(idx)),
                  ));
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Dismissible(
                  key: ValueKey<int>(idx),
                  direction: DismissDirection.horizontal,
                  onDismissed: (_) => remove(),
                  background: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: cs.error.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(Icons.delete_outline, color: cs.error),
                  ),
                  child: AppCard(
                    onTap: () => openReader(context, page: quran.pageOf(idx), highlight: idx),
                    child: Row(children: [
                      NumberBadge(a, size: 40, filled: true),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            'سورة ${quran.suraName(s)} · صفحة ${toArabicDigits(quran.pageOf(idx))}',
                            style: TextStyle(fontWeight: FontWeight.w800, color: cs.secondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            quran.bodies[idx],
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: quranStyle(20, cs.onSurface, height: 1.9),
                          ),
                        ]),
                      ),
                      IconButton(
                        tooltip: 'حذف العلامة',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: remove,
                      ),
                    ]),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
