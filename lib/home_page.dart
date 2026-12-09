import 'dart:async';

import 'package:flutter/material.dart';

import 'books_api.dart';
import 'models.dart';
import 'notifications.dart';
import 'store.dart';
import 'widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _ctrl = TextEditingController();
  Timer? _debounce;
  List<BookResult> _results = [];
  bool _loading = false;
  String? _error;
  String _q = '';

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    setState(() => _q = v);
    if (v.trim().isEmpty) {
      setState(() {
        _results = [];
        _error = null;
        _loading = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 600), _search);
  }

  Future<void> _search() async {
    final q = _ctrl.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await BooksApi.search(q);
      if (!mounted || _ctrl.text.trim() != q) return;
      setState(() => _results = r);
    } catch (e) {
      if (!mounted || _ctrl.text.trim() != q) return;
      setState(() {
        _results = [];
        _error = e.toString();
      });
    } finally {
      if (mounted && _ctrl.text.trim() == q) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final searching = _q.trim().isNotEmpty;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const PageTitle('Kitaplığım 📚'),
          AppSearchField(
            controller: _ctrl,
            hint: 'Kitap adı ara...',
            onChanged: _onChanged,
            onSubmitted: (_) {
              _debounce?.cancel();
              _search();
            },
          ),
          const SizedBox(height: 16),
          if (!searching) ...const [
            _ReadingCard(),
            SizedBox(height: 16),
            _AlarmCard(),
            SizedBox(height: 16),
            _StatsCarousel(),
          ] else if (_loading)
            const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.sub, fontSize: 16)))
          else if (_results.isEmpty)
            Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Sonuç bulunamadı.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.sub, fontSize: 16)))
          else
            ListenableBuilder(
              listenable: Store.instance,
              builder: (context, _) => Column(children: [
                for (final r in _results) ...[
                  _ResultCard(result: r),
                  const SizedBox(height: 12),
                ],
              ]),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------- Arama sonucu
class _ResultCard extends StatelessWidget {
  final BookResult result;
  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final r = result;
    final existing = Store.instance.books
        .where((b) => b.googleId == r.googleId)
        .cast<Book?>()
        .firstWhere((_) => true, orElse: () => null);

    Widget pill(ReadStatus s, String text) => GestureDetector(
          onTap: () => Store.instance.addFromResult(r, s),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
                color: statusColor(s), borderRadius: BorderRadius.circular(20)),
            child: Text('+ $text',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13)),
          ),
        );

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        BookCover(url: r.coverUrl, title: r.title, width: 56, height: 84),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: c.text, fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(r.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: c.sub, fontSize: 16)),
            Text(
                '${r.category}${r.pageCount > 0 ? ' · ${r.pageCount} sayfa' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: c.sub, fontSize: 14)),
            const SizedBox(height: 10),
            if (existing != null)
              Text('✓ Kütüphanede · ${existing.status.label}',
                  style: TextStyle(
                      color: statusColor(existing.status),
                      fontWeight: FontWeight.w800,
                      fontSize: 17))
            else
              Wrap(spacing: 6, runSpacing: 6, children: [
                pill(ReadStatus.reading, 'Okunuyor'),
                pill(ReadStatus.toRead, 'Okunacak'),
                pill(ReadStatus.read, 'Okundu'),
              ]),
          ]),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------- 1) Şu an okuduklarım
class _ReadingCard extends StatefulWidget {
  const _ReadingCard();
  @override
  State<_ReadingCard> createState() => _ReadingCardState();
}

class _ReadingCardState extends State<_ReadingCard> {
  final _pc = PageController();
  int _i = 0;

  Future<void> _editPage(Book b) async {
    final ctrl = TextEditingController(text: '${b.currentPage}');
    final page = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kaldığın sayfa'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
              labelText: 'Sayfa numarası',
              suffixText: b.pageCount > 0 ? '/ ${b.pageCount}' : null),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Vazgeç')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text)),
              child: const Text('Kaydet')),
        ],
      ),
    );
    if (page != null) await Store.instance.setPage(b, page);
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return ListenableBuilder(
      listenable: Store.instance,
      builder: (context, _) {
        final list = Store.instance.byStatus(ReadStatus.reading);
        final idx = _i < list.length ? _i : 0;
        return AppCard(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(Icons.menu_book_rounded, 'Şu an okuduklarım'),
                const SizedBox(height: 14),
                if (list.isEmpty)
                  SizedBox(
                    height: 100,
                    child: Center(
                      child: Text(
                          'Şu an okuduğun kitap yok.\nArama yapıp "Okunuyor" olarak ekleyebilirsin.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: c.sub, fontSize: 15)),
                    ),
                  )
                else ...[
                  SizedBox(
                    height: 150,
                    child: PageView.builder(
                      controller: _pc,
                      itemCount: list.length,
                      onPageChanged: (i) => setState(() => _i = i),
                      itemBuilder: (_, i) {
                        final b = list[i];
                        final prog = b.pageCount > 0
                            ? (b.currentPage / b.pageCount).clamp(0.0, 1.0)
                            : 0.0;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _editPage(b),
                          child: Row(children: [
                            BookCover(
                                url: b.coverUrl,
                                title: b.title,
                                width: 98,
                                height: 148),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(b.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: c.text,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 23)),
                                  Text(b.author,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          TextStyle(color: c.sub, fontSize: 17)),
                                  const SizedBox(height: 12),
                                  Text(
                                      'Sayfa ${b.currentPage}${b.pageCount > 0 ? ' / ${b.pageCount}' : ''}',
                                      style: TextStyle(
                                          color: c.text,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 18)),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: prog,
                                      minHeight: 9,
                                      color: c.primary,
                                      backgroundColor: c.soft,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(children: [
                                    Icon(Icons.edit_note_rounded,
                                        color: c.primary, size: 20),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text('Sayfayı güncellemek için dokun',
                                            style: TextStyle(
                                                color: c.primary,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14)),
                                      ),
                                    ),
                                  ]),
                                ],
                              ),
                            ),
                          ]),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Dots(count: list.length, index: idx),
                ],
              ]),
        );
      },
    );
  }
}

class _Dots extends StatelessWidget {
  final int count, index;
  const _Dots({required this.count, required this.index});
  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      for (var i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: i == index ? 26 : 9,
          height: 9,
          decoration: BoxDecoration(
            color: i == index ? c.primary : c.soft,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
    ]);
  }
}

// ---------------------------------------------------------- 2) Okuma saati
class _AlarmCard extends StatelessWidget {
  const _AlarmCard();

  Widget _stepper(BuildContext context, String text, VoidCallback up,
      VoidCallback down) {
    final c = colorsOf(context);
    return Column(children: [
      IconButton(
          onPressed: up,
          icon: Icon(Icons.keyboard_arrow_up_rounded, color: c.primary, size: 34)),
      Text(text,
          style: TextStyle(
              color: c.text, fontSize: 52, fontWeight: FontWeight.w800)),
      IconButton(
          onPressed: down,
          icon:
              Icon(Icons.keyboard_arrow_down_rounded, color: c.primary, size: 34)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final alarm = ReadingAlarm.instance;
    return ListenableBuilder(
      listenable: alarm,
      builder: (context, _) {
        final t = alarm.time;
        String two(int v) => v.toString().padLeft(2, '0');
        void setT(int h, int m) =>
            alarm.setTime(TimeOfDay(hour: (h + 24) % 24, minute: (m + 60) % 60));
        return AppCard(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(Icons.alarm_rounded, 'Okuma saati'),
                const SizedBox(height: 6),
                Row(children: [
                  _stepper(context, two(t.hour), () => setT(t.hour + 1, t.minute),
                      () => setT(t.hour - 1, t.minute)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(':',
                        style: TextStyle(
                            color: c.sub,
                            fontSize: 44,
                            fontWeight: FontWeight.w800)),
                  ),
                  _stepper(context, two(t.minute),
                      () => setT(t.hour, t.minute + 5),
                      () => setT(t.hour, t.minute - 5)),
                  const Spacer(),
                  Column(children: [
                    Switch(
                      value: alarm.enabled,
                      activeTrackColor: c.primary,
                      activeThumbColor: Colors.white,
                      inactiveTrackColor: c.soft,
                      onChanged: (v) async {
                        final ok = await alarm.setEnabled(v);
                        if (!ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Bildirim izni verilmedi. Telefon ayarlarından izin verebilirsin.')));
                        }
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(alarm.enabled ? 'Her gün bildirim gelir' : 'Bildirim kapalı',
                        style: TextStyle(color: c.sub, fontSize: 14)),
                  ]),
                ]),
              ]),
        );
      },
    );
  }
}

// ---------------------------------------------------------- 3) İstatistik özeti
class _StatsCarousel extends StatefulWidget {
  const _StatsCarousel();
  @override
  State<_StatsCarousel> createState() => _StatsCarouselState();
}

class _StatsCarouselState extends State<_StatsCarousel> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return ListenableBuilder(
      listenable: Store.instance,
      builder: (context, _) {
        final sections = statSections();
        return AppCard(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(Icons.bar_chart_rounded, 'İstatistik özeti'),
                const SizedBox(height: 14),
                SizedBox(
                  height: 235,
                  child: PageView(
                    onPageChanged: (i) => setState(() => _i = i),
                    children: [
                      for (final s in sections)
                        SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.$1,
                                    style: TextStyle(
                                        color: c.text,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 16),
                                s.$2,
                              ]),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                _Dots(count: sections.length, index: _i),
              ]),
        );
      },
    );
  }
}
