import 'package:flutter/material.dart';
import '../core/arabic.dart';
import '../core/quran_data.dart';

/// Asks for a page number (1-604). Returns null if cancelled.
Future<int?> askPage(BuildContext context) =>
    showDialog<int>(context: context, builder: (_) => const _PageDialog());

class _PageDialog extends StatefulWidget {
  const _PageDialog();
  @override
  State<_PageDialog> createState() => _PageDialogState();
}

class _PageDialogState extends State<_PageDialog> {
  final _c = TextEditingController();
  String? _err;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _ok() {
    final n = parseDigits(_c.text);
    if (n == null || n < 1 || n > QuranData.pageCount) {
      setState(() => _err = 'أدخل رقمًا بين ١ و ٦٠٤');
      return;
    }
    Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('الانتقال إلى صفحة'),
      content: TextField(
        controller: _c,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(hintText: '١ – ٦٠٤', errorText: _err),
        onSubmitted: (_) => _ok(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(onPressed: _ok, child: const Text('انتقال')),
      ],
    );
  }
}
