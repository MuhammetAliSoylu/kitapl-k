import 'package:flutter/material.dart';

import 'models.dart';
import 'store.dart';
import 'widgets.dart';

Future<void> showBookDetail(BuildContext context, Book book) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    backgroundColor: colorsOf(context).bg,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.92,
        child: BookDetailSheet(book: book),
      ),
    ),
  );
}

class BookDetailSheet extends StatefulWidget {
  final Book book;
  const BookDetailSheet({super.key, required this.book});
  @override
  State<BookDetailSheet> createState() => _BookDetailSheetState();
}

class _BookDetailSheetState extends State<BookDetailSheet> {
  late int _rating = widget.book.rating;
  late ReadStatus _status = widget.book.status;
  late final _page = TextEditingController(text: '${widget.book.currentPage}');
  late final _total = TextEditingController(
      text: widget.book.pageCount > 0 ? '${widget.book.pageCount}' : '');
  late final _note = TextEditingController(text: widget.book.note);

  Future<void> _close() async {
    final b = widget.book;
    final old = b.currentPage;
    b.rating = _rating;
    b.status = _status;
    if (b.pageCount == 0) b.pageCount = int.tryParse(_total.text) ?? 0;
    b.currentPage = int.tryParse(_page.text) ?? b.currentPage;
    b.note = _note.text;
    if (b.pageCount > 0 &&
        b.currentPage >= b.pageCount &&
        b.status != ReadStatus.read) {
      b.status = ReadStatus.read;
    }
    await Store.instance.save(b, oldPage: old);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kitap silinsin mi?'),
        content: const Text('Bu kitap, notların ve puanınla birlikte silinir.'),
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
    if (ok != true) return;
    await Store.instance.delete(widget.book);
    if (mounted) Navigator.pop(context);
  }

  InputDecoration _box(AppColors c, {String? hint}) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: c.card,
        contentPadding: const EdgeInsets.all(16),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: c.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: c.primary, width: 1.5)),
        counterText: '',
      );

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final b = widget.book;
    Widget label(String t) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 8),
          child: Text(t,
              style: TextStyle(
                  color: c.sub,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  letterSpacing: 0.6)),
        );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            IconButton(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Color(0xFFE5484D), size: 30)),
            TextButton(
                onPressed: _close,
                child: Text('Kapat',
                    style: TextStyle(
                        color: c.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 19))),
          ]),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            BookCover(
                url: b.coverUrl, title: b.title, width: 100, height: 150),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    Text(b.title,
                        style: TextStyle(
                            color: c.text,
                            fontSize: 24,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(b.author, style: TextStyle(color: c.sub, fontSize: 17)),
                    const SizedBox(height: 4),
                    Text(b.category,
                        style: TextStyle(
                            color: c.primary,
                            fontSize: 17,
                            fontWeight: FontWeight.w700)),
                  ]),
            ),
          ]),
          label('DURUM'),
          Row(children: [
            for (final s in [
              ReadStatus.reading,
              ReadStatus.read,
              ReadStatus.toRead
            ])
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: s == ReadStatus.toRead ? 0 : 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _status = s),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: _status == s ? statusColor(s) : c.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: _status == s ? statusColor(s) : c.border),
                      ),
                      child: Text(
                          s == ReadStatus.toRead ? 'Okunacak' : s.label,
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: _status == s ? Colors.white : c.text)),
                    ),
                  ),
                ),
              ),
          ]),
          label('PUANIN'),
          StarRating(
              value: _rating,
              size: 46,
              onChanged: (v) => setState(() => _rating = v)),
          label('KALDIĞIN SAYFA'),
          Row(children: [
            SizedBox(
              width: 110,
              child: TextField(
                controller: _page,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, color: c.text),
                decoration: _box(c),
              ),
            ),
            const SizedBox(width: 12),
            if (b.pageCount > 0)
              Text('/ ${b.pageCount}',
                  style: TextStyle(color: c.sub, fontSize: 20))
            else
              SizedBox(
                width: 130,
                child: TextField(
                  controller: _total,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontSize: 18, color: c.text),
                  decoration: _box(c, hint: 'Toplam sayfa'),
                ),
              ),
          ]),
          label('NOTLARIM (${_note.text.length}/2000)'),
          TextField(
            controller: _note,
            maxLength: 2000,
            minLines: 6,
            maxLines: 10,
            onChanged: (_) => setState(() {}),
            style: TextStyle(fontSize: 18, color: c.text),
            decoration: _box(c, hint: 'Bu kitap hakkında notların...'),
          ),
        ],
      ),
    );
  }
}
