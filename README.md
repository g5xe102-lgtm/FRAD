# FRAD

تطبيق Android عربي RTL لجمع النقاط واستبدالها برصيد الهاتف.

## التقنيات
Flutter + Firebase Authentication + Cloud Firestore + Cloud Functions.

## الميزات
- تسجيل وإنشاء حساب بالبريد وكلمة المرور.
- لوحة رصيد وسجل طلبات.
- مكافأة يومية 300 نقطة من الخادم.
- استبدال 10,000 نقطة ببطاقة 5$ أو 20,000 نقطة ببطاقة 10$.
- الطلب يراجع يدوياً وتحدد شركة التعبئة عند المراجعة: زين العراق أو آسياسيل أو كورك.
- خصم النقاط وإرجاعها عند رفض الطلب يتمان خادمياً.
- قواعد Firestore تمنع تعديل الأرصدة والطلبات من الهاتف.

## الإعداد
1. أنشئ مشروع Firebase وأضف تطبيق Android بمعرّف الحزمة com.frad.frad.
2. فعّل Email/Password وأنشئ Firestore.
3. ثبّت FlutterFire CLI وشغّل flutterfire configure لاستبدال lib/firebase_options.dart.
4. شغّل flutter pub get.
5. انشر: firebase deploy --only firestore:rules,functions
6. شغّل: flutter run
7. للبناء: flutter build apk --release

## APK عبر GitHub Actions
سير العمل android-apk.yml يحتاج secret باسم FIREBASE_OPTIONS_DART_B64. أنشئ الملف بواسطة flutterfire configure، ثم حوّله إلى Base64 وأضفه في إعدادات Secrets للمستودع. بعدها شغّل workflow من تبويب Actions.

مهم: لم يتم إنشاء APK جاهز في هذه الدفعة؛ يلزم إعداد مشروع Firebase الحقيقي وبيئة بناء Android. نقاط الإعلانات والألعاب غير مفعلة حتى ربط مزود موثوق والتحقق من المكافآت خادمياً. لا تضع service-account أو مفاتيح خاصة في التطبيق أو المستودع.
