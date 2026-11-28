import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data.dart';
import 'surah_list_page.dart';
import 'search_page.dart';
import 'azkar_page.dart';
import 'duas_page.dart';
import 'tasbeeh_page.dart';

void main() {
  runApp(const QuranApp());
}

class QuranApp extends StatelessWidget {
  const QuranApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seed = const Color(0xFF1565C0); // أزرق
    return MaterialApp(
      title: 'قرآن كريم',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        fontFamily: 'AmiriQuran',
        appBarTheme: AppBarTheme(
          backgroundColor: seed,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  late final Future<QuranData> _dataFuture = QuranData.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuranData>(
      future: _dataFuture,
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(
            body: Center(child: Text('حدث خطأ في تحميل البيانات: ${snap.error}')),
          );
        }
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('جاري تحميل المصحف...', style: TextStyle(fontSize: 18)),
                ],
              ),
            ),
          );
        }
        final data = snap.data!;
        final pages = [
          SurahListPage(data: data),
          SearchPage(data: data),
          AzkarPage(categories: data.azkar),
          DuasPage(duas: data.duas),
          const TasbeehPage(),
        ];
        const titles = ['المصحف', 'البحث', 'الأذكار', 'الأدعية', 'السبحة'];
        return Scaffold(
          appBar: AppBar(title: Text(titles[_tab])),
          body: IndexedStack(index: _tab, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'المصحف'),
              NavigationDestination(icon: Icon(Icons.search), label: 'البحث'),
              NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), selectedIcon: Icon(Icons.wb_sunny), label: 'الأذكار'),
              NavigationDestination(icon: Icon(Icons.volunteer_activism_outlined), selectedIcon: Icon(Icons.volunteer_activism), label: 'الأدعية'),
              NavigationDestination(icon: Icon(Icons.fingerprint), label: 'السبحة'),
            ],
          ),
        );
      },
    );
  }
}
