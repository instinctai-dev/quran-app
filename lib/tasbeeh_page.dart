import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data.dart';

class TasbeehPage extends StatefulWidget {
  const TasbeehPage({super.key});

  @override
  State<TasbeehPage> createState() => _TasbeehPageState();
}

class _TasbeehPageState extends State<TasbeehPage> {
  static const _adhkar = [
    'سُبْحَانَ الله',
    'الْحَمْدُ لِلَّه',
    'اللهُ أَكْبَر',
    'لَا إِلَٰهَ إِلَّا الله',
    'أَسْتَغْفِرُ الله',
    'سُبْحَانَ اللهِ وَبِحَمْدِه',
    'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِالله',
  ];

  int _dhikrIndex = 0;
  int _count = 0;
  int _total = 0;
  int _target = 33;

  void _tap() {
    HapticFeedback.lightImpact();
    setState(() {
      _count++;
      _total++;
      if (_count >= _target) {
        HapticFeedback.mediumImpact();
        _count = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _adhkar.length; i++)
                ChoiceChip(
                  label: Text(_adhkar[i]),
                  selected: i == _dhikrIndex,
                  onSelected: (_) => setState(() {
                    _dhikrIndex = i;
                    _count = 0;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 33, label: Text('٣٣')),
              ButtonSegment(value: 100, label: Text('١٠٠')),
              ButtonSegment(value: 1000, label: Text('١٠٠٠')),
            ],
            selected: {_target},
            onSelectionChanged: (s) => setState(() {
              _target = s.first;
              _count = 0;
            }),
          ),
          const SizedBox(height: 24),
          Text(_adhkar[_dhikrIndex], style: const TextStyle(fontSize: 26, fontFamily: 'AmiriQuran')),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _tap,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primary,
                boxShadow: [
                  BoxShadow(color: scheme.primary.withValues(alpha: 0.4), blurRadius: 24, spreadRadius: 2),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      toArabicDigits(_count),
                      style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'من ${toArabicDigits(_target)}',
                      style: const TextStyle(color: Colors.white70, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('المجموع الكلي: ${toArabicDigits(_total)}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => setState(() {
              _count = 0;
              _total = 0;
            }),
            icon: const Icon(Icons.refresh),
            label: const Text('تصفير العداد'),
          ),
        ],
      ),
    );
  }
}
