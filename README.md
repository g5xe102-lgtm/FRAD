# FRAD

تطبيق Android عربي بالكامل (RTL) لجمع النقاط واستبدالها برصيد الهاتف.

## التقنيات
- Flutter / Dart
- Firebase Authentication (Email & Password)
- Cloud Firestore
- Cloud Functions for Firebase (Node.js 20)

## الميزات الحالية
- إنشاء حساب وتسجيل الدخول بالبريد وكلمة المرور.
- عرض رصيد النقاط مباشرة من Firestore.
- مكافأة يومية مقدارها 300 نقطة، ويُحسب اليوم حسب توقيت العراق (Asia/Baghdad).
- استبدال 10,000 نقطة ببطاقة 5$ أو 20,000 نقطة ببطاقة 10$.
- إدخال رقم الهاتف وإرسال طلب استبدال للمراجعة.
- حالات الطلب: pending / approved / fulfilled / rejected.
- عند رفض الطلب، تُعاد النقاط خادمياً.
- قواعد Firestore تمنع تعديل الأرصدة والطلبات من تطبيق الهاتف.
- فهرس Firestore لسجل الطلبات.

## إعداد Firebase (مطلوب قبل تشغيل التطبيق)
1. أنشئ مشروعاً في Firebase Console.
2. أضف تطبيق Android بمعرّف الحزمة `com.frad.frad`.
3. فعّل Authentication ثم Email/Password.
4. أنشئ قاعدة Cloud Firestore.
5. ثبّت Flutter وFlutterFire CLI، ثم نفّذ `flutterfire configure` واختر مشروعك ومنصة Android.
6. تأكد أن الملف الناتج هو `lib/firebase_options.dart` ولا تستبدله بالملف الوهمي الموجود في المستودع.
7. من مجلد المشروع نفّذ `flutter pub get`.
8. ثبّت Firebase CLI وسجّل الدخول، ثم نفّذ `firebase deploy --only firestore,functions`.
9. شغّل التطبيق باستخدام `flutter run`.

## بناء APK عبر GitHub Actions
1. أنشئ `lib/firebase_options.dart` الحقيقي عبر `flutterfire configure`.
2. حوّل محتوى الملف إلى Base64:
   - Linux/macOS: `base64 -w 0 lib/firebase_options.dart` (على macOS استخدم `base64 < lib/firebase_options.dart | tr -d '\\n'`).
3. في GitHub افتح Settings → Secrets and variables → Actions → New repository secret.
4. أنشئ secret باسم `FIREBASE_OPTIONS_DART_B64` وضع قيمة Base64.
5. افتح تبويب Actions وشغّل workflow باسم **Android APK**.
6. بعد نجاح البناء، افتح نتيجة التشغيل ونزّل artifact باسم `FRAD-release-apk`.

الـ workflow ينشئ ملفات منصة Android عند البناء ثم ينتج APK إصدار Release.

## ملاحظات مهمة
- لا يمكن بناء نسخة تشغيلية مرتبطة بمشروع Firebase قبل إضافة إعداد Firebase الحقيقي إلى Secret المذكور أعلاه.
- لا ترفع مفاتيح service account أو كلمات المرور أو ملفات الأسرار إلى GitHub.
- نقاط الإعلانات والألعاب غير مفعلة حالياً؛ لا تُمنح نقاط عليها قبل ربط مزود موثوق والتحقق من المكافآت خادمياً.
- اعتماد الطلبات إدارياً يتطلب حساباً موثوقاً يحمل Firebase custom claim باسم `admin: true`. لا تمنح هذه الصلاحية من تطبيق الهاتف.
- تحديد شركة التعبئة وتسليم الرصيد يتمان يدوياً خارج التطبيق حالياً.
