import 'package:flutter/material.dart';

import 'data.dart';
import 'surah_page.dart';

class _SearchHit {
  final Surah surah;
  final int ayahIndex;
  final Ayah ayah;

  _SearchHit(this.surah, this.ayahIndex, this.ayah);
}

class SearchPage extends StatefulWidget {
  final QuranData data;

  const SearchPage({super.key, required this.data});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  List<_SearchHit> _hits = [];
  bool _searched = false;

  void _search(String query) {
    final q = normalizeArabic(query);
    if (q.length < 2) {
      setState(() {
        _hits = [];
        _searched = false;
      });
      return;
    }
    final hits = <_SearchHit>[];
    for (final surah in widget.data.surahs) {
      for (var i = 0; i < surah.ayahs.length; i++) {
        final ayah = surah.ayahs[i];
        if (normalizeArabic(ayah.t).contains(q)) {
          hits.add(_SearchHit(surah, i, ayah));
          if (hits.length >= 100) break;
        }
      }
      if (hits.length >= 100) break;
    }
    setState(() {
      _hits = hits;
      _searched = true;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onChanged: _search,
            decoration: InputDecoration(
              hintText: 'ابحث في آيات القرآن الكريم...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        _search('');
                      },
                    ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        if (_searched)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                _hits.isEmpty ? 'لا توجد نتائج' : '${toArabicDigits(_hits.length)} نتيجة${_hits.length >= 100 ? ' أو أكثر' : ''}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: _hits.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final hit = _hits[i];
              final meta = widget.data.surahMetas[hit.surah.n - 1];
              return Card(
                child: ListTile(
                  title: Text(
                    hit.ayah.t,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 18, height: 1.7),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('${hit.surah.name} • الآية ${toArabicDigits(hit.ayah.ns)}'),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SurahPage(surah: hit.surah, meta: meta, initialAyah: hit.ayahIndex),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
