# قرآن كريم (Quran App)

تطبيق قرآن كريم احترافي مبني بـ Flutter، يعمل على أندرويد.

## المميزات

- **المصحف كاملًا**: ١١٤ سورة بالنص العثماني (رواية حفص)، تعمل بدون إنترنت.
- **البحث في الآيات**: بحث فوري في نص القرآن كاملًا مع تطبيع الحروف (تجاهل التشكيل وصور الألف).
- **التلاوات الصوتية**: ٦ قراء — مشاري العفاسي، عبد الباسط عبد الصمد، محمود خليل الحصري، محمد صديق المنشاوي، ماهر المعيقلي، عبد الله بصفر — مع تشغيل متتابع للسورة والتشغيل من أي آية (يتطلب إنترنت).
- **الأذكار**: أذكار الصباح والمساء وأذكار بعد الصلاة وأذكار متنوعة، مع عداد لكل ذكر.
- **الأدعية**: مجموعة أدعية مأثورة من القرآن والسنة.
- **السبحة**: عداد تسبيح بأهداف ٣٣ / ١٠٠ / ١٠٠٠ مع أذكار جاهزة.
- خط **Amiri Quran** لعرض النص القرآني بشكل صحيح وجميل.

## مصادر البيانات (مجانية ومرخصة)

- **نص القرآن**: النص العثماني من مشروع Tanzil عبر واجهة [AlQuran Cloud API](https://alquran.cloud) (مجاني، بلا مفاتيح). مخزن داخل التطبيق في `assets/data/quran.json` للعمل دون إنترنت.
- **التلاوات الصوتية**: شبكة Islamic Network CDN ‏(`cdn.islamic.network`) — ملفات MP3 لكل آية بجودة 128kbps.
- **خط Amiri**: من [aliftype/amiri](https://github.com/aliftype/amiri) برخصة SIL Open Font License (انظر `assets/fonts/OFL.txt`).

## تحميل الـ APK

كل push على فرع `main` يشغّل GitHub Actions يبني `app-release.apk` تلقائيًا:

- من تبويب **Actions**: افتح آخر تشغيل ناجح وحمّل artifact باسم `quran-app-release-apk`.
- أو من **Releases**: آخر إصدار يحمل ملف `app-release.apk` مباشرة.

> ملاحظة: الـ APK موقّع بتوقيع debug (صالح للتثبيت والاستخدام الشخصي). للنشر على متجر Google Play يجب إضافة keystore رسمي.

## البناء محليًا

```bash
flutter create --org com.mosha --project-name quran_app --platforms android .
cp ci/AndroidManifest.xml android/app/src/main/AndroidManifest.xml
cp -r assets/icon/android/mipmap-* android/app/src/main/res/
flutter pub get
flutter build apk --release
```

## بنية المشروع

```
lib/
  main.dart             # التطبيق والتنقل الرئيسي
  data.dart             # النماذج وتحميل البيانات والقراء
  surah_list_page.dart  # فهرس السور
  surah_page.dart       # صفحة السورة + مشغل التلاوة
  search_page.dart      # البحث في الآيات
  azkar_page.dart       # الأذكار مع العدادات
  duas_page.dart        # الأدعية
  tasbeeh_page.dart     # السبحة
assets/
  data/                 # نص القرآن والأذكار والأدعية (JSON)
  fonts/                # خط Amiri Quran
  icon/                 # أيقونة التطبيق بكل الكثافات
ci/
  AndroidManifest.xml   # المانيفست (اسم عربي + إذن الإنترنت)
.github/workflows/
  build-apk.yml         # workflow بناء الـ APK
```
