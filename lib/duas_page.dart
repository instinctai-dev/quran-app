import 'package:flutter/material.dart';

import 'data.dart';

class DuasPage extends StatelessWidget {
  final List<Dua> duas;

  const DuasPage({super.key, required this.duas});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: duas.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final d = duas[i];
        return Card(
          child: ExpansionTile(
            leading: Icon(Icons.volunteer_activism, color: Theme.of(context).colorScheme.primary),
            title: Text(d.title, style: const TextStyle(fontSize: 17)),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(d.text, style: const TextStyle(fontSize: 19, height: 1.8)),
                    if (d.source != null) ...[
                      const SizedBox(height: 8),
                      Text(d.source!, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
