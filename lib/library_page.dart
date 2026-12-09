import 'package:flutter/material.dart';

import 'book_detail.dart';
import 'models.dart';
import 'store.dart';
import 'widgets.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final _search = TextEditingController();
  String _query = '';
  ReadStatus? _status;
  int? _rating;
  String? _genre;

  Widget _row(List<Widget> children) => SizedBox(
        height: 48,
        child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: children),
      );

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: Store.instance,
        builder: (context, _) {
          final all = Store.instance.books;
          final genres = {for (final b in all) b.category}.toList()..sort();
          final q = _query.toLowerCase();
          final shown = all.where((b) {
            if (_status != null && b.status != _status) return false;
            if (_rating != null && b.rating != _rating) return false;
            if (_genre != null && b.category != _genre) return false;
            if (q.isNotEmpty &&
                !b.title.toLowerCase().contains(q) &&
                !b.author.toLowerCase().contains(q)) {
              return false;
            }
            return true;
          }).toList();

          // Başlık, arama ve filtreler kitaplarla BİRLİKTE kayar:
          // aşağı kaydırınca yukarı çıkar, ekranda daha çok kitap kalır.
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: PageTitle('Kütüphanem'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: AppSearchField(
                      controller: _search,
                      hint: 'Kütüphanede ara (kitap / yazar)',
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  _row([
                    PillChip(
                        label: 'Tümü',
                        selected: _status == null,
                        onTap: () => setState(() => _status = null)),
                    for (final s in [
                      ReadStatus.reading,
                      ReadStatus.read,
                      ReadStatus.toRead
                    ])
                      PillChip(
                          label: s == ReadStatus.toRead ? 'Okunacak' : s.label,
                          selected: _status == s,
                          onTap: () => setState(() => _status = s)),
                  ]),
                  const SizedBox(height: 4),
                  _row([
                    PillChip(
                        label: 'Tüm türler',
                        selected: _genre == null,
                        onTap: () => setState(() => _genre = null)),
                    for (final g in genres)
                      PillChip(
                          label: g,
                          selected: _genre == g,
                          onTap: () => setState(() => _genre = g)),
                  ]),
                  const SizedBox(height: 4),
                  _row([
                    PillChip(
                        label: 'Tüm puanlar',
                        selected: _rating == null,
                        onTap: () => setState(() => _rating = null)),
                    for (var r = 5; r >= 1; r--)
                      PillChip(
                          label: '$r ★',
                          selected: _rating == r,
                          onTap: () => setState(() => _rating = r)),
                  ]),
                  const SizedBox(height: 8),
                ]),
              ),
              if (shown.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                          all.isEmpty
                              ? 'Kütüphanen boş.\nAna menüden kitap arayıp ekleyebilirsin.'
                              : 'Filtreye uyan kitap yok.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: c.sub, fontSize: 16)),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.5,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _BookTile(book: shown[i]),
                      childCount: shown.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BookTile extends StatelessWidget {
  final Book book;
  const _BookTile({required this.book});

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final sc = statusColor(book.status);
    return GestureDetector(
      onTap: () => showBookDetail(context, book),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Stack(fit: StackFit.expand, children: [
            BookCover(url: book.coverUrl, title: book.title, radius: 14),
            Positioned(
              left: 6,
              top: 6,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                    color: sc, borderRadius: BorderRadius.circular(12)),
                child: Text(
                    book.status == ReadStatus.toRead
                        ? 'Okunacak'
                        : book.status.label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 6),
        Text(book.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: c.text, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Row(children: [
          Icon(Icons.star_rounded,
              size: 17, color: book.rating > 0 ? starColor : c.soft),
          const SizedBox(width: 4),
          Text(book.rating > 0 ? '${book.rating}/5' : 'Puan yok',
              style: TextStyle(color: c.sub, fontSize: 14)),
        ]),
      ]),
    );
  }
}
