import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import 'models.dart';
import 'store.dart';

// ------------------------------------------------------------ Renkler
class AppColors {
  final Color bg, card, text, sub, primary, soft, border;
  const AppColors({
    required this.bg,
    required this.card,
    required this.text,
    required this.sub,
    required this.primary,
    required this.soft,
    required this.border,
  });

  static const light = AppColors(
    bg: Color(0xFFF4F1FC),
    card: Colors.white,
    text: Color(0xFF1B1633),
    sub: Color(0xFF7A7690),
    primary: Color(0xFF6B4DB8),
    soft: Color(0xFFEAE5F7),
    border: Color(0xFFE4DFF2),
  );
  static const dark = AppColors(
    bg: Color(0xFF14111F),
    card: Color(0xFF211C32),
    text: Color(0xFFF2EFFA),
    sub: Color(0xFFA29DB8),
    primary: Color(0xFF9D86E6),
    soft: Color(0xFF2E2745),
    border: Color(0xFF362F50),
  );
}

AppColors colorsOf(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark ? AppColors.dark : AppColors.light;

const starColor = Color(0xFFF5B301);

Color statusColor(ReadStatus s) => switch (s) {
      ReadStatus.reading => const Color(0xFFF59E0B),
      ReadStatus.toRead => const Color(0xFF6366F1),
      ReadStatus.read => const Color(0xFF10B981),
    };

const genrePalette = [
  Color(0xFF6B4DB8), Color(0xFF10B981), Color(0xFFF59E0B), Color(0xFF6366F1),
  Color(0xFFEC4899), Color(0xFF06B6D4), Color(0xFFEF4444), Color(0xFF84CC16),
];

const _months = [
  'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz',
  'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'
];

// ------------------------------------------------------------ Temel parçalar
class PageTitle extends StatelessWidget {
  final String text;
  const PageTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 16),
        child: Text(text,
            style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: colorsOf(context).text)),
      );
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const AppCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(18)});
  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
              color: Color(0x146B4DB8), blurRadius: 18, offset: Offset(0, 6))
        ],
      ),
      child: child,
    );
  }
}

class SectionHeader extends StatelessWidget {
  final IconData icon;
  final String text;
  const SectionHeader(this.icon, this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Row(children: [
      Icon(icon, color: c.primary, size: 22),
      const SizedBox(width: 8),
      Text(text.toUpperCase(),
          style: TextStyle(
              color: c.primary,
              fontWeight: FontWeight.w800,
              fontSize: 15,
              letterSpacing: 1.1)),
    ]);
  }
}

class AppSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
              color: Color(0x106B4DB8), blurRadius: 12, offset: Offset(0, 4))
        ],
      ),
      child: Row(children: [
        Icon(Icons.search_rounded, color: c.sub, size: 26),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            textInputAction: TextInputAction.search,
            style: TextStyle(fontSize: 18, color: c.text),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: c.sub),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
            ),
          ),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (_, v, __) => v.text.isEmpty
              ? const SizedBox.shrink()
              : GestureDetector(
                  onTap: () {
                    controller.clear();
                    onChanged('');
                  },
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                        color: c.sub.withValues(alpha: 0.8),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.close_rounded,
                        color: Colors.white, size: 18),
                  ),
                ),
        ),
      ]),
    );
  }
}

class PillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const PillChip(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: selected ? c.primary : c.card,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: selected ? c.primary : c.border),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? (Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF14111F)
                          : Colors.white)
                      : c.text)),
        ),
      ),
    );
  }
}

class BookCover extends StatelessWidget {
  final String url;
  final String title;
  final double? width;
  final double? height;
  final double radius;
  const BookCover({
    super.key,
    required this.url,
    required this.title,
    this.width,
    this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final placeholder = Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      color: c.soft,
      child: Text(title,
          textAlign: TextAlign.center,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              color: c.primary, fontWeight: FontWeight.w800, fontSize: 15)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url.isEmpty
          ? placeholder
          : Image.network(url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => placeholder,
              loadingBuilder: (ctx, child, p) => p == null ? child : placeholder),
    );
  }
}

class StarRating extends StatelessWidget {
  final int value;
  final double size;
  final ValueChanged<int>? onChanged;
  const StarRating(
      {super.key, required this.value, this.size = 20, this.onChanged});
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            GestureDetector(
              onTap: onChanged == null
                  ? null
                  : () => onChanged!(i == value ? 0 : i),
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(
                  i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: size,
                  color: starColor,
                ),
              ),
            ),
        ],
      );
}

// ------------------------------------------------------------ İstatistik parçaları
class SummaryNumbers extends StatelessWidget {
  const SummaryNumbers({super.key});
  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final s = Store.instance;
    final avg = s.averageRating;
    final items = [
      ('${s.books.length}', 'Toplam kitap'),
      ('${s.byStatus(ReadStatus.read).length}', 'Okunan'),
      ('${s.totalPagesRead}', 'Okunan sayfa'),
      (avg == null ? '–' : avg.toStringAsFixed(1), 'Ort. puan'),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (final it in items)
          Column(children: [
            Text(it.$1,
                style: TextStyle(
                    color: c.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 30)),
            const SizedBox(height: 4),
            Text(it.$2, style: TextStyle(color: c.sub, fontSize: 13)),
          ]),
      ],
    );
  }
}

class DonutWithLegend extends StatelessWidget {
  final List<({String label, Color color, int count})> items;
  final String centerLabel;
  final String emptyText;
  const DonutWithLegend({
    super.key,
    required this.items,
    required this.centerLabel,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final total = items.fold(0, (s, e) => s + e.count);
    if (total == 0) {
      return SizedBox(
        height: 120,
        child: Center(
            child: Text(emptyText,
                textAlign: TextAlign.center, style: TextStyle(color: c.sub))),
      );
    }
    return Row(children: [
      SizedBox(
        width: 140,
        height: 140,
        child: Stack(alignment: Alignment.center, children: [
          PieChart(PieChartData(
            centerSpaceRadius: 46,
            sectionsSpace: 0,
            startDegreeOffset: -90,
            sections: [
              for (final e in items)
                if (e.count > 0)
                  PieChartSectionData(
                      value: e.count.toDouble(),
                      color: e.color,
                      radius: 24,
                      showTitle: false),
            ],
          )),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text('$total',
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w800, color: c.text)),
            Text(centerLabel, style: TextStyle(color: c.sub, fontSize: 13)),
          ]),
        ]),
      ),
      const SizedBox(width: 22),
      Expanded(
        child: Column(children: [
          for (final e in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                Container(
                    width: 12,
                    height: 12,
                    decoration:
                        BoxDecoration(color: e.color, shape: BoxShape.circle)),
                const SizedBox(width: 10),
                // Uzun tür adları kesilmesin: gerekirse 2 satıra sarılır.
                Expanded(
                    child: Text(e.label,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 16, color: c.text))),
                const SizedBox(width: 8),
                Text('${e.count} · %${(e.count * 100 / total).round()}',
                    style: TextStyle(color: c.sub, fontSize: 14)),
              ]),
            ),
        ]),
      ),
    ]);
  }
}

class StatusDonut extends StatelessWidget {
  const StatusDonut({super.key});
  @override
  Widget build(BuildContext context) {
    final s = Store.instance;
    return DonutWithLegend(
      centerLabel: 'kitap',
      emptyText: 'Henüz kitap eklemedin.',
      items: [
        (
          label: 'Okundu',
          color: statusColor(ReadStatus.read),
          count: s.byStatus(ReadStatus.read).length
        ),
        (
          label: 'Okunuyor',
          color: statusColor(ReadStatus.reading),
          count: s.byStatus(ReadStatus.reading).length
        ),
        (
          label: 'Okunacak',
          color: statusColor(ReadStatus.toRead),
          count: s.byStatus(ReadStatus.toRead).length
        ),
      ],
    );
  }
}

class GenreDonut extends StatelessWidget {
  const GenreDonut({super.key});
  @override
  Widget build(BuildContext context) {
    final e = Store.instance.genreCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return DonutWithLegend(
      centerLabel: 'okundu',
      emptyText: 'Okuduğun kitap olunca türler burada görünür.',
      items: [
        for (var i = 0; i < e.length; i++)
          (
            label: e[i].key,
            color: genrePalette[i % genrePalette.length],
            count: e[i].value
          ),
      ],
    );
  }
}

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});
  @override
  Widget build(BuildContext context) {
    final s = Store.instance;
    final a = s.favoriteAuthor;
    final g = s.favoriteGenre;
    return Column(children: [
      _FavRow(
          icon: Icons.person_rounded,
          label: 'En sevdiğin yazar',
          value: a ?? '—',
          trailing: a == null ? null : '${s.authorCounts[a]} kitap'),
      const SizedBox(height: 12),
      _FavRow(
          icon: Icons.bookmark_rounded,
          label: 'En sevdiğin tür',
          value: g ?? '—',
          trailing: g == null ? null : '${s.genreCounts[g]} kitap'),
    ]);
  }
}

class _FavRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final String? trailing;
  const _FavRow(
      {required this.icon,
      required this.label,
      required this.value,
      this.trailing});
  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return Row(children: [
      Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(color: c.soft, shape: BoxShape.circle),
        child: Icon(icon, color: c.primary, size: 26),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: c.sub, fontSize: 14)),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: c.text, fontSize: 20, fontWeight: FontWeight.w800)),
        ]),
      ),
      if (trailing != null)
        Text(trailing!, style: TextStyle(color: c.sub, fontSize: 15)),
    ]);
  }
}

class MiniBars extends StatelessWidget {
  final List<int> values;
  final List<String> labels;
  final Color color;
  final double height;
  final double barWidth;
  const MiniBars({
    super.key,
    required this.values,
    required this.labels,
    required this.color,
    this.height = 170,
    this.barWidth = 38,
  });

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    final maxV = values.fold(1, (m, v) => v > m ? v : m);
    final area = height - 50;
    return SizedBox(
      height: height,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var i = 0; i < values.length; i++)
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              Text('${values[i]}', style: TextStyle(color: c.sub, fontSize: 15)),
              const SizedBox(height: 4),
              Container(
                width: barWidth,
                height: values[i] == 0 ? 5 : (values[i] / maxV * area).clamp(10, area),
                decoration: BoxDecoration(
                  color: values[i] == 0 ? c.soft : color,
                  borderRadius: BorderRadius.circular(values[i] == 0 ? 3 : 10),
                ),
              ),
              const SizedBox(height: 8),
              Text(labels[i], style: TextStyle(color: c.sub, fontSize: 15)),
            ]),
          ),
      ]),
    );
  }
}

class MonthlyBarsView extends StatelessWidget {
  const MonthlyBarsView({super.key});
  @override
  Widget build(BuildContext context) {
    final d = Store.instance.monthlyRead();
    return MiniBars(
      values: [for (final e in d) e.value],
      labels: [for (final e in d) _months[e.key.month - 1]],
      color: colorsOf(context).primary,
    );
  }
}

class RatingBarsView extends StatelessWidget {
  const RatingBarsView({super.key});
  @override
  Widget build(BuildContext context) => MiniBars(
        values: Store.instance.ratingCounts,
        labels: [for (var i = 1; i <= 5; i++) '$i★'],
        color: starColor,
        barWidth: 44,
      );
}

/// Ana menüdeki kaydırmalı özet ve İstatistik sekmesi aynı bölümleri kullanır.
///
/// Not: bileşenler bilerek `const` DEĞİL. `const` olsaydı Flutter bunları
/// yeniden çizmez ve veri değişse bile ekran eski (boş) halinde kalırdı.
List<(String, Widget)> statSections() => [
      ('Genel özet', SummaryNumbers()),
      ('Okuma durumu dağılımı', StatusDonut()),
      ('Okunan kitapların türleri', GenreDonut()),
      ('Favorilerin', FavoritesView()),
      ('Aylık bitirilen kitap (son 6 ay)', MonthlyBarsView()),
      ('Puan dağılımı', RatingBarsView()),
    ];
