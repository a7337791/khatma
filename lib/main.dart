import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/app_state.dart';
import 'core/globals.dart';
import 'core/quran_data.dart';
import 'core/theme.dart';
import 'screens/shell.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const Root());
}

MaterialApp _app({required Widget home, ThemeMode mode = ThemeMode.system}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'ختمة',
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    themeMode: mode,
    // Respect the user's system text size, but keep layouts from breaking.
    builder: (context, child) {
      final mq = MediaQuery.of(context);
      return MediaQuery(
        data: mq.copyWith(textScaler: mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.3)),
        child: child ?? const SizedBox.shrink(),
      );
    },
    home: home,
  );
}

class Root extends StatefulWidget {
  const Root({super.key});
  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  late Future<void> _init = _boot();

  Future<void> _boot() async {
    final r = await Future.wait<Object?>([
      AppState.create(),
      QuranData.load(),
      Future<void>.delayed(const Duration(milliseconds: 1100)),
    ]);
    appState = r[0] as AppState;
    quran = r[1] as QuranData;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _init,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.done && !snap.hasError) {
          return const AppView();
        }
        return _app(
          mode: ThemeMode.dark,
          home: _Splash(
            error: snap.hasError ? snap.error : null,
            onRetry: () => setState(() => _init = _boot()),
          ),
        );
      },
    );
  }
}

class AppView extends StatelessWidget {
  const AppView({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) => _app(home: const Shell(), mode: appState.themeMode),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({this.error, required this.onRetry});
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Pal.forest,
      body: Stack(children: [
        Positioned.fill(
          child: CustomPaint(painter: PatternPainter(Pal.goldLight.withOpacity(0.07), cell: 52)),
        ),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, v, child) => Opacity(
              opacity: v,
              child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: child),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                width: 96,
                height: 96,
                child: CustomPaint(
                  painter: StarPainter(
                      stroke: Pal.goldLight, fill: Pal.goldLight.withOpacity(0.12), strokeWidth: 1.6),
                  child: const Center(child: Icon(Icons.auto_stories, color: Pal.goldLight, size: 30)),
                ),
              ),
              const SizedBox(height: 26),
              Text('ختمة', style: quranStyle(54, Pal.ivory, height: 1.3)),
              const SizedBox(height: 2),
              const Text('مصحف وختمة',
                  style: TextStyle(color: Colors.white60, fontSize: 15, letterSpacing: 0.4)),
              const SizedBox(height: 40),
              if (error == null)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Pal.goldLight),
                )
              else ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Text('تعذّر تحميل بيانات المصحف.',
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                ),
                const SizedBox(height: 12),
                FilledButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
              ],
            ]),
          ),
        ),
      ]),
    );
  }
}
