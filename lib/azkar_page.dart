import 'package:flutter/material.dart';

import 'data.dart';

class AzkarPage extends StatelessWidget {
  final List<AzkarCategory> categories;

  const AzkarPage({super.key, required this.categories});

  static const _icons = [Icons.wb_sunny, Icons.nightlight_round, Icons.mosque, Icons.favorite];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: categories.length,
      itemBuilder: (context, i) {
        final c = categories[i];
        return Card(
          child: ListTile(
            leading: Icon(_icons[i % _icons.length], color: Theme.of(context).colorScheme.primary),
            title: Text(c.title, style: const TextStyle(fontSize: 18)),
            subtitle: Text('${toArabicDigits(c.azkar.length)} ذكر'),
            trailing: const Icon(Icons.arrow_back_ios_new, size: 16),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => AzkarDetailPage(category: c)),
            ),
          ),
        );
      },
    );
  }
}

class AzkarDetailPage extends StatefulWidget {
  final AzkarCategory category;

  const AzkarDetailPage({super.key, required this.category});

  @override
  State<AzkarDetailPage> createState() => _AzkarDetailPageState();
}

class _AzkarDetailPageState extends State<AzkarDetailPage> {
  late final List<int> _remaining = widget.category.azkar.map((z) => z.count).toList();

  @override
  Widget build(BuildContext context) {
    final azkar = widget.category.azkar;
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.title)),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: azkar.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final z = azkar[i];
          final remaining = _remaining[i];
          final done = remaining == 0;
          return Card(
            color: done ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4) : null,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(z.text, style: const TextStyle(fontSize: 19, height: 1.8)),
                  if (z.source != null) ...[
                    const SizedBox(height: 6),
                    Text(z.source!, style: Theme.of(context).textTheme.bodySmall),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: done
                              ? null
                              : () => setState(() {
                                    if (_remaining[i] > 0) _remaining[i]--;
                                  }),
                          icon: const Icon(Icons.touch_app),
                          label: Text(done ? 'تم' : 'التسبيح (${toArabicDigits(remaining)})'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'إعادة',
                        icon: const Icon(Icons.refresh),
                        onPressed: () => setState(() => _remaining[i] = z.count),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
