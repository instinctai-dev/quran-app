import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

class SurahPage extends StatefulWidget {
  final Surah surah;
  final SurahMeta meta;
  final int initialAyah; // 0-based index into ayahs

  const SurahPage({super.key, required this.surah, required this.meta, this.initialAyah = 0});

  @override
  State<SurahPage> createState() => _SurahPageState();
}

class _SurahPageState extends State<SurahPage> {
  final AudioPlayer _player = AudioPlayer();
  final ItemScrollController _scrollController = ItemScrollController();

  Reciter _reciter = kReciters.first;
  int _currentIndex = -1;
  bool _loadingAudio = false;
  String? _audioError;

  @override
  void initState() {
    super.initState();
    _loadSavedReciter();
    _player.currentIndexStream.listen((i) {
      if (mounted && i != null) setState(() => _currentIndex = i);
    });
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed && mounted) {
        setState(() => _currentIndex = -1);
      }
    });
  }

  Future<void> _loadSavedReciter() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('reciter_edition');
    if (saved != null && mounted) {
      final match = kReciters.where((r) => r.edition == saved);
      if (match.isNotEmpty) setState(() => _reciter = match.first);
    }
  }

  Future<void> _changeReciter(Reciter r) async {
    final wasPlaying = _player.playing;
    await _player.stop();
    setState(() {
      _reciter = r;
      _currentIndex = -1;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('reciter_edition', r.edition);
    if (wasPlaying) _play();
  }

  Future<void> _play({int startAt = 0}) async {
    setState(() {
      _loadingAudio = true;
      _audioError = null;
    });
    try {
      final sources = widget.surah.ayahs
          .map((a) => AudioSource.uri(Uri.parse(_reciter.audioUrl(a.n))))
          .toList();
      await _player.setAudioSource(
        ConcatenatingAudioSource(children: sources),
        initialIndex: startAt,
      );
      await _player.play();
    } catch (e) {
      if (mounted) {
        setState(() => _audioError = 'تعذر تشغيل التلاوة. تأكد من اتصال الإنترنت.');
      }
    } finally {
      if (mounted) setState(() => _loadingAudio = false);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surah = widget.surah;
    final showBismillah = surah.n != 1 && surah.n != 9;
    return Scaffold(
      appBar: AppBar(
        title: Text(surah.name),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Center(
              child: Text('${widget.meta.type} • ${toArabicDigits(widget.meta.count)} آية',
                  style: const TextStyle(fontSize: 13)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ScrollablePositionedList.builder(
              itemScrollController: _scrollController,
              initialScrollIndex: widget.initialAyah.clamp(0, surah.ayahs.length - 1),
              padding: const EdgeInsets.all(16),
              itemCount: surah.ayahs.length + (showBismillah ? 1 : 0),
              itemBuilder: (context, index) {
                if (showBismillah && index == 0) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text(
                      'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 26),
                    ),
                  );
                }
                final ayahIndex = showBismillah ? index - 1 : index;
                final ayah = surah.ayahs[ayahIndex];
                final playing = ayahIndex == _currentIndex;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: playing
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: playing
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).dividerColor,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${ayah.t} ﴿${toArabicDigits(ayah.ns)}﴾',
                        textAlign: TextAlign.justify,
                        style: const TextStyle(
                          fontFamily: 'AmiriQuran',
                          fontSize: 24,
                          height: 1.9,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text('الجزء ${toArabicDigits(ayah.juz)} • صفحة ${toArabicDigits(ayah.page)}',
                              style: Theme.of(context).textTheme.bodySmall),
                          const Spacer(),
                          IconButton(
                            tooltip: 'تشغيل من هذه الآية',
                            icon: const Icon(Icons.play_circle_outline),
                            onPressed: () => _play(startAt: ayahIndex),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          _buildPlayerBar(context),
        ],
      ),
    );
  }

  Widget _buildPlayerBar(BuildContext context) {
    return Material(
      elevation: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_audioError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(_audioError!, style: const TextStyle(color: Colors.red, fontSize: 13)),
              ),
            Row(
              children: [
                Expanded(
                  child: DropdownButton<Reciter>(
                    value: _reciter,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    items: kReciters
                        .map((r) => DropdownMenuItem(value: r, child: Text(r.name, overflow: TextOverflow.ellipsis)))
                        .toList(),
                    onChanged: (r) {
                      if (r != null) _changeReciter(r);
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.skip_previous),
                  tooltip: 'الآية السابقة',
                  onPressed: () => _player.seekToPrevious(),
                ),
                if (_loadingAudio)
                  const Padding(
                    padding: EdgeInsets.all(10),
                    child: SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3)),
                  )
                else
                  StreamBuilder<bool>(
                    stream: _player.playingStream,
                    builder: (context, snap) {
                      final playing = snap.data ?? false;
                      return IconButton(
                        iconSize: 40,
                        icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_fill),
                        tooltip: playing ? 'إيقاف مؤقت' : 'تشغيل السورة',
                        onPressed: () {
                          if (playing) {
                            _player.pause();
                          } else if (_player.audioSource != null) {
                            _player.play();
                          } else {
                            _play(startAt: widget.initialAyah);
                          }
                        },
                      );
                    },
                  ),
                IconButton(
                  icon: const Icon(Icons.skip_next),
                  tooltip: 'الآية التالية',
                  onPressed: () => _player.seekToNext(),
                ),
                IconButton(
                  icon: const Icon(Icons.stop),
                  tooltip: 'إيقاف',
                  onPressed: () async {
                    await _player.stop();
                    if (mounted) setState(() => _currentIndex = -1);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
