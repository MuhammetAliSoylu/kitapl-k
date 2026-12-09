import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'store.dart';
import 'widgets.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  ThemeMode mode = ThemeMode.system;

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    mode = ThemeMode.values[p.getInt('theme') ?? 0];
  }

  Future<void> setMode(ThemeMode m) async {
    mode = m;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setInt('theme', m.index);
  }
}

Future<void> showSettingsSheet(BuildContext context) {
  final c = colorsOf(context);
  return showModalBottomSheet(
    context: context,
    backgroundColor: c.bg,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: ListenableBuilder(
          listenable: AppSettings.instance,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ayarlar',
                  style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800, color: c.text)),
              const SizedBox(height: 20),
              Text('TEMA',
                  style: TextStyle(
                      color: c.sub, fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: ThemeMode.system, label: Text('Sistem')),
                    ButtonSegment(value: ThemeMode.light, label: Text('Açık')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Koyu')),
                  ],
                  selected: {AppSettings.instance.mode},
                  onSelectionChanged: (s) => AppSettings.instance.setMode(s.first),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_outline_rounded,
                    color: Color(0xFFE5484D)),
                title: const Text('Verilerimi sıfırla',
                    style: TextStyle(color: Color(0xFFE5484D))),
                onTap: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Tüm veriler silinsin mi?'),
                      content: const Text(
                          'Kütüphanendeki bütün kitaplar, puanlar ve notlar silinir.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Vazgeç')),
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Sil')),
                      ],
                    ),
                  );
                  if (ok == true) {
                    await Store.instance.resetAll();
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(height: 8),
              Text('Kitaplığım · Kitap verileri Google Books üzerinden alınır.',
                  style: TextStyle(color: c.sub, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
