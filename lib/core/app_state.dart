import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ReadBg { ivory, white, sepia }

/// All persisted user state: preferences, last position, bookmarks, progress.
class AppState extends ChangeNotifier {
  AppState._(this._p);
  final SharedPreferences _p;

  static Future<AppState> create() async {
    final s = AppState._(await SharedPreferences.getInstance());
    s._load();
    return s;
  }

  ThemeMode themeMode = ThemeMode.system;
  ReadBg readBg = ReadBg.ivory;
  double fontSize = 28;
  int lastPage = 1;
  int dailyGoal = 5;
  List<int> bookmarks = []; // global verse indices, newest first
  Set<int> readPages = {};
  Set<int> _todayPages = {};
  String _today = '';

  static String _dayKey() {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  void _load() {
    themeMode = ThemeMode.values[(_p.getInt('theme') ?? 0).clamp(0, 2).toInt()];
    readBg = ReadBg.values[(_p.getInt('readBg') ?? 0).clamp(0, 2).toInt()];
    fontSize = (_p.getDouble('fontSize') ?? 28.0).clamp(20.0, 44.0).toDouble();
    lastPage = (_p.getInt('lastPage') ?? 1).clamp(1, 604).toInt();
    dailyGoal = (_p.getInt('dailyGoal') ?? 5).clamp(1, 60).toInt();
    bookmarks = (_p.getStringList('bookmarks') ?? const <String>[])
        .map(int.tryParse)
        .whereType<int>()
        .toList();
    readPages = (_p.getStringList('readPages') ?? const <String>[])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
    _today = _p.getString('todayDate') ?? '';
    _todayPages = (_p.getStringList('todayPages') ?? const <String>[])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
    _rollDay();
  }

  void _rollDay() {
    final k = _dayKey();
    if (_today != k) {
      _today = k;
      _todayPages = {};
      _p.setString('todayDate', k);
      _p.setStringList('todayPages', <String>[]);
    }
  }

  bool get started => _p.containsKey('lastPage');

  int get todayCount {
    _rollDay();
    return _todayPages.length;
  }

  // ---- preferences ----
  void setThemeMode(ThemeMode m) {
    themeMode = m;
    _p.setInt('theme', m.index);
    notifyListeners();
  }

  void setReadBg(ReadBg b) {
    readBg = b;
    _p.setInt('readBg', b.index);
    notifyListeners();
  }

  void setFontSize(double v) {
    fontSize = v.clamp(20.0, 44.0).toDouble();
    _p.setDouble('fontSize', fontSize);
    notifyListeners();
  }

  void setDailyGoal(int v) {
    dailyGoal = v.clamp(1, 60).toInt();
    _p.setInt('dailyGoal', dailyGoal);
    notifyListeners();
  }

  // ---- reading position & progress ----
  void visitPage(int page) {
    lastPage = page;
    _p.setInt('lastPage', page);
    notifyListeners();
  }

  void markRead(int page) {
    _rollDay();
    readPages.add(page);
    _todayPages.add(page);
    _p.setStringList('readPages', readPages.map((e) => e.toString()).toList());
    _p.setStringList('todayPages', _todayPages.map((e) => e.toString()).toList());
    notifyListeners();
  }

  void resetProgress() {
    readPages = {};
    _todayPages = {};
    _p.setStringList('readPages', <String>[]);
    _p.setStringList('todayPages', <String>[]);
    notifyListeners();
  }

  // ---- bookmarks ----
  bool isBookmarked(int idx) => bookmarks.contains(idx);

  void _saveBookmarks() {
    _p.setStringList('bookmarks', bookmarks.map((e) => e.toString()).toList());
    notifyListeners();
  }

  void addBookmark(int idx) {
    if (bookmarks.contains(idx)) return;
    bookmarks = [idx, ...bookmarks];
    _saveBookmarks();
  }

  void removeBookmark(int idx) {
    bookmarks = bookmarks.where((e) => e != idx).toList();
    _saveBookmarks();
  }

  void toggleBookmark(int idx) =>
      isBookmarked(idx) ? removeBookmark(idx) : addBookmark(idx);

  void clearBookmarks() {
    bookmarks = [];
    _saveBookmarks();
  }
}
