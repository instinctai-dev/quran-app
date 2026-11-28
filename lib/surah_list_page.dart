import 'package:flutter/material.dart';

import 'data.dart';
import 'surah_page.dart';

class SurahListPage extends StatelessWidget {
  final QuranData data;

  const SurahListPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final metas = data.surahMetas;
    return ListView.separated(
      itemCount: metas.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final s = metas[i];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(toArabicDigits(s.n), style: const TextStyle(fontSize: 15)),
          ),
          title: Text(s.name, style: const TextStyle(fontSize: 20, fontFamily: 'AmiriQuran')),
          subtitle: Text('${s.type} • ${toArabicDigits(s.count)} آية'),
          trailing: const Icon(Icons.arrow_back_ios_new, size: 16),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SurahPage(surah: data.surahs[s.n - 1], meta: s),
              ),
            );
          },
        );
      },
    );
  }
}
