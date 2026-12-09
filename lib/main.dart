import 'package:flutter/material.dart';

import 'home_page.dart';
import 'library_page.dart';
import 'notifications.dart';
import 'settings.dart';
import 'stats_page.dart';
import 'store.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.instance.init();
  await AppSettings.instance.init();
  try {
    await ReadingAlarm.instance.init();
  } catch (e) {
    debugPrint('Bildirim başlatılamadı: $e');
  }
  runApp(const KitaplikApp());
}

class KitaplikApp extends StatelessWidget {
  const KitaplikApp({super.key});

  ThemeData _theme(Brightness b) {
    final c = b == Brightness.dark ? AppColors.dark : AppColors.light;
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: c.primary, brightness: b),
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      dialogTheme: DialogThemeData(backgroundColor: c.card),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) => MaterialApp(
        title: 'Kitaplığım',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: AppSettings.instance.mode,
        home: const RootShell(),
      ),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});
  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 1; // açılışta ortadaki "Ana Menü"

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    const items = [
      (Icons.collections_bookmark_rounded, 'Kütüphanem'),
      (Icons.home_rounded, 'Ana Menü'),
      (Icons.bar_chart_rounded, 'İstatistik'),
    ];
    return Scaffold(
      body: Stack(children: [
        IndexedStack(
          index: _index,
          children: const [LibraryPage(), HomePage(), StatsPage()],
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          right: 16,
          child: GestureDetector(
            onTap: () => showSettingsSheet(context),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF1E88E5),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x661E88E5), width: 4),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x551E88E5),
                      blurRadius: 14,
                      offset: Offset(0, 4))
                ],
              ),
              child: const Icon(Icons.settings_rounded,
                  color: Colors.white, size: 28),
            ),
          ),
        ),
      ]),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.card,
          border: Border(top: BorderSide(color: c.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 70,
            child: Row(children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () {
                      FocusManager.instance.primaryFocus?.unfocus();
                      setState(() => _index = i);
                    },
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(items[i].$1,
                              size: 32,
                              color: _index == i ? c.primary : c.sub),
                          const SizedBox(height: 2),
                          Text(items[i].$2,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _index == i ? c.primary : c.sub)),
                        ]),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
