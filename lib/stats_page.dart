import 'package:flutter/material.dart';

import 'store.dart';
import 'widgets.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = colorsOf(context);
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: Store.instance,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              const PageTitle('İstatistik'),
              for (final s in statSections()) ...[
                AppCard(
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
                const SizedBox(height: 16),
              ],
            ],
          );
        },
      ),
    );
  }
}
