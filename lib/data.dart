import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// ---------- Quran models ----------

class Ayah {
  final int n; // global ayah number (1..6236) used for audio URLs
  final int ns; // number within surah
  final int juz;
  final int page;
  final String t; // uthmani text

  Ayah({required this.n, required this.ns, required this.juz, required this.page, required this.t});

  factory Ayah.fromJson(Map<String, dynamic> j) =>
      Ayah(n: j['n'] as int, ns: j['ns'] as int, juz: j['juz'] as int, page: j['page'] as int, t: j['t'] as String);
}

class Surah {
  final int n;
  final String name;
  final List<Ayah> ayahs;

  Surah({required this.n, required this.name, required this.ayahs});

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
        n: j['n'] as int,
        name: j['name'] as String,
        ayahs: (j['ayahs'] as List).map((a) => Ayah.fromJson(a as Map<String, dynamic>)).toList(),
      );
}

class SurahMeta {
  final int n;
  final String name; // arabic name
  final String en;
  final String tr;
  final int count;
  final String type; // مكية / مدنية

  SurahMeta({required this.n, required this.name, required this.en, required this.tr, required this.count, required this.type});

  factory SurahMeta.fromJson(Map<String, dynamic> j) => SurahMeta(
        n: j['n'] as int,
        name: j['name'] as String,
        en: j['en'] as String,
        tr: j['tr'] as String,
        count: j['count'] as int,
        type: j['type'] as String,
      );
}

/// ---------- Azkar & Duas models ----------

class Zekr {
  final String text;
  final int count;
  final String? source;

  Zekr({required this.text, required this.count, this.source});

  factory Zekr.fromJson(Map<String, dynamic> j) =>
      Zekr(text: j['text'] as String, count: (j['count'] as num).toInt(), source: j['source'] as String?);
}

class AzkarCategory {
  final String title;
  final List<Zekr> azkar;

  AzkarCategory({required this.title, required this.azkar});

  factory AzkarCategory.fromJson(Map<String, dynamic> j) => AzkarCategory(
        title: j['title'] as String,
        azkar: (j['items'] as List).map((e) => Zekr.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class Dua {
  final String title;
  final String text;
  final String? source;

  Dua({required this.title, required this.text, this.source});

  factory Dua.fromJson(Map<String, dynamic> j) =>
      Dua(title: j['title'] as String, text: j['text'] as String, source: j['source'] as String?);
}

/// ---------- Reciters ----------

class Reciter {
  final String edition;
  final String name;

  const Reciter(this.edition, this.name);

  String audioUrl(int globalAyahNumber) =>
      'https://cdn.islamic.network/quran/audio/128/$edition/$globalAyahNumber.mp3';
}

const List<Reciter> kReciters = [
  Reciter('ar.alafasy', 'مشاري راشد العفاسي'),
  Reciter('ar.abdulbasitmurattal', 'عبد الباسط عبد الصمد'),
  Reciter('ar.husary', 'محمود خليل الحصري'),
  Reciter('ar.minshawi', 'محمد صديق المنشاوي'),
  Reciter('ar.mahermuaiqly', 'ماهر المعيقلي'),
  Reciter('ar.abdullahbasfar', 'عبد الله بصفر'),
];

/// ---------- Repository ----------

class QuranData {
  final List<SurahMeta> surahMetas;
  final List<Surah> surahs;
  final List<AzkarCategory> azkar;
  final List<Dua> duas;

  QuranData({required this.surahMetas, required this.surahs, required this.azkar, required this.duas});

  static Future<QuranData> load() async {
    final results = await Future.wait([
      rootBundle.loadString('assets/data/surahs.json'),
      rootBundle.loadString('assets/data/quran.json'),
      rootBundle.loadString('assets/data/azkar.json'),
      rootBundle.loadString('assets/data/duas.json'),
    ]);
    final metas = (jsonDecode(results[0]) as List).map((e) => SurahMeta.fromJson(e as Map<String, dynamic>)).toList();
    final surahs = (jsonDecode(results[1]) as List).map((e) => Surah.fromJson(e as Map<String, dynamic>)).toList();
    final azkar = (jsonDecode(results[2]) as List).map((e) => AzkarCategory.fromJson(e as Map<String, dynamic>)).toList();
    final duas = (jsonDecode(results[3]) as List).map((e) => Dua.fromJson(e as Map<String, dynamic>)).toList();
    return QuranData(surahMetas: metas, surahs: surahs, azkar: azkar, duas: duas);
  }
}

/// ---------- Arabic helpers ----------

final RegExp _arabicDiacritics = RegExp(r'[ؐ-ًؚ-ٰٟۖ-ۭـ]');

String normalizeArabic(String input) {
  var s = input.replaceAll(_arabicDiacritics, '');
  s = s.replaceAll(RegExp('[أإآٱﺎ]'), 'ا');
  s = s.replaceAll('ى', 'ي');
  s = s.replaceAll('ئ', 'ي');
  s = s.replaceAll('ؤ', 'و');
  s = s.replaceAll('ة', 'ه');
  return s.trim();
}

const _arabicIndicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

String toArabicDigits(int number) {
  return number.toString().split('').map((c) {
    final d = int.tryParse(c);
    return d == null ? c : _arabicIndicDigits[d];
  }).join();
}
