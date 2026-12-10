import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';

const mint = Color(0xFF19C6A2);
const background = Color(0xFF101A22);
const panel = Color(0xFF1A2933);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FradApp());
}

class FradApp extends StatelessWidget {
  const FradApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'FRAD',
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(seedColor: mint, brightness: Brightness.dark),
      useMaterial3: true,
    ),
    home: const Directionality(textDirection: TextDirection.rtl, child: AuthGate()),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, s) {
      if (s.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      return s.data == null ? const LoginPage() : const MainPage();
    },
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = false, busy = false;
  String? error;
  String authError(FirebaseAuthException e) {
    switch (e.code) {
      case 'configuration-not-found':
      case 'internal-error':
        return 'إعداد تسجيل الدخول في Firebase غير مكتمل. تأكد من تفعيل Email/Password في Authentication بمشروع frad-507df. (' + e.code + ')';
      case 'operation-not-allowed':
        return 'تسجيل الدخول بالبريد وكلمة المرور غير مفعّل في Firebase. (' + e.code + ')';
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صحيحة.';
      case 'email-already-in-use':
        return 'هذا البريد مسجل مسبقاً. جرّب تسجيل الدخول.';
      case 'weak-password':
        return 'كلمة المرور ضعيفة. استخدم 6 أحرف على الأقل.';
      case 'invalid-credential':
      case 'invalid-login-credentials':
      case 'user-not-found':
      case 'wrong-password':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
      case 'network-request-failed':
        return 'تعذر الاتصال بالإنترنت. تحقق من الاتصال وحاول مجدداً.';
      case 'too-many-requests':
        return 'محاولات كثيرة. انتظر قليلاً ثم حاول مجدداً.';
      default:
        return 'تعذر إكمال العملية (' + e.code + '). ' + (e.message ?? '');
    }
  }

  Future<void> submit() async {
    final mail = email.text.trim();
    if (mail.isEmpty || password.text.isEmpty) {
      setState(() => error = 'أدخل البريد الإلكتروني وكلمة المرور أولاً.');
      return;
    }
    if (register && password.text.length < 6) {
      setState(() => error = 'كلمة المرور يجب أن تكون 6 أحرف على الأقل.');
      return;
    }
    setState(() { busy = true; error = null; });
    try {
      if (register) {
        final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: mail,
          password: password.text,
        );
        final user = credential.user;
        if (user != null) {
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'email': user.email,
            'points': 0,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: mail, password: password.text);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => error = authError(e));
    } on FirebaseException catch (e) {
      if (mounted) setState(() => error = 'تم إنشاء الحساب، لكن تعذر تجهيز ملف المستخدم في قاعدة البيانات (' + e.code + ').');
    } catch (_) {
      if (mounted) setState(() => error = 'حدث خطأ غير متوقع. تحقق من الإنترنت وحاول مجدداً.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
  @override
  void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 430), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.stars_rounded, color: mint, size: 76),
          const Text('FRAD', textAlign: TextAlign.center, style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
          const Text('اجمع النقاط واستبدلها برصيد هاتفك', textAlign: TextAlign.center),
          const SizedBox(height: 30),
          TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'البريد الإلكتروني')),
          const SizedBox(height: 12),
          TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور')),
          if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: const TextStyle(color: Colors.redAccent))),
          const SizedBox(height: 18),
          FilledButton(onPressed: busy ? null : submit, child: Text(busy ? 'يرجى الانتظار...' : register ? 'إنشاء حساب' : 'تسجيل الدخول')),
          TextButton(onPressed: busy ? null : () => setState(() { register = !register; error = null; }),
            child: Text(register ? 'لديك حساب؟ سجّل الدخول' : 'مستخدم جديد؟ أنشئ حساباً')),
        ],
      )),
    )),
  );
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}
class _MainPageState extends State<MainPage> {
  int index = 0;
  bool busy = false;
  String? notice;
  Future<void> daily() async {
    setState(() { busy = true; notice = null; });
    try {
      final result = await FirebaseFunctions.instance.httpsCallable('claimDailyBonus').call();
      setState(() => notice = 'تمت إضافة ${result.data['awarded']} نقطة إلى رصيدك.');
    } on FirebaseFunctionsException catch (e) {
      setState(() => notice = e.message ?? 'تعذر استلام المكافأة.');
    } finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final pages = [
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
        builder: (context, s) {
          final points = (s.data?.data()?['points'] as num?)?.toInt() ?? 0;
          return ListView(padding: const EdgeInsets.all(18), children: [
            Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF087F70), mint]), borderRadius: BorderRadius.circular(22)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('رصيد نقاطك'), const SizedBox(height: 8),
                Text('$points نقطة', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                const Text('اجمع المزيد لتحصل على رصيد هاتفك'),
              ]),
            ),
            const SizedBox(height: 18),
            Card(color: panel, child: Padding(padding: const EdgeInsets.all(18), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('مكافأة الدخول اليومي', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const Text('احصل على 300 نقطة مرة واحدة يومياً.'),
                const SizedBox(height: 10),
                FilledButton.icon(onPressed: busy ? null : daily, icon: const Icon(Icons.calendar_today),
                  label: Text(busy ? 'جارٍ التحقق...' : 'استلام 300 نقطة')),
                if (notice != null) Text(notice!, style: const TextStyle(color: mint)),
              ],
            ))),
            const SizedBox(height: 12),
            const Feature(icon: Icons.ondemand_video, title: 'الإعلانات', detail: 'ستتاح النقاط بعد ربط مزود إعلانات والتحقق الخادمي من المكافأة.'),
            const Feature(icon: Icons.sports_esports, title: 'الألعاب', detail: 'سيتم تفعيل الألعاب بعد إعداد آلية تحقق موثوقة.'),
          ]);
        },
      ),
      const RedeemPage(),
      const OrdersPage(),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('FRAD'), actions: [
        IconButton(tooltip: 'تسجيل الخروج', onPressed: () => FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout)),
      ]),
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: NavigationBar(selectedIndex: index, onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.card_giftcard), label: 'الاستبدال'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'طلباتي'),
        ]),
    );
  }
}

class Feature extends StatelessWidget {
  final IconData icon; final String title, detail;
  const Feature({super.key, required this.icon, required this.title, required this.detail});
  @override
  Widget build(BuildContext context) => Card(color: panel, child: ListTile(
    leading: Icon(icon, color: mint), title: Text(title), subtitle: Text(detail)));
}

class RedeemPage extends StatefulWidget {
  const RedeemPage({super.key});
  @override
  State<RedeemPage> createState() => _RedeemPageState();
}
class _RedeemPageState extends State<RedeemPage> {
  final phone = TextEditingController();
  int points = 10000;
  bool busy = false;
  String? status;
  Future<void> send() async {
    setState(() { busy = true; status = null; });
    try {
      final r = await FirebaseFunctions.instance.httpsCallable('createRedemption').call({'points': points, 'phone': phone.text.trim()});
      setState(() => status = 'تم إنشاء الطلب رقم ${r.data['requestId']} وهو قيد المراجعة.');
    } on FirebaseFunctionsException catch (e) {
      setState(() => status = e.message ?? 'تعذر إنشاء الطلب.');
    } finally { if (mounted) setState(() => busy = false); }
  }
  @override
  void dispose() { phone.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('استبدال النقاط', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    const Text('تُحدد شركة التعبئة عند مراجعة الطلب.'),
    RadioListTile<int>(value: 10000, groupValue: points, onChanged: (v) => setState(() => points = v!), title: const Text('بطاقة 5 دولار'), subtitle: const Text('10,000 نقطة')),
    RadioListTile<int>(value: 20000, groupValue: points, onChanged: (v) => setState(() => points = v!), title: const Text('بطاقة 10 دولارات'), subtitle: const Text('20,000 نقطة')),
    TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
    const SizedBox(height: 16),
    FilledButton(onPressed: busy ? null : send, child: Text(busy ? 'جارٍ الإرسال...' : 'تأكيد الطلب')),
    if (status != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(status!, style: const TextStyle(color: mint))),
  ]);
}

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('redemptions').where('uid', isEqualTo: uid).orderBy('createdAt', descending: true).snapshots(),
      builder: (context, s) {
        if (s.hasError) return const Center(child: Text('تعذر تحميل الطلبات'));
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        if (s.data!.docs.isEmpty) return const Center(child: Text('لا توجد طلبات حتى الآن'));
        return ListView(children: s.data!.docs.map((d) {
          final v = d.data();
          return Card(color: panel, child: ListTile(
            leading: const Icon(Icons.receipt_long, color: mint),
            title: Text('${v['points']} نقطة'),
            subtitle: Text('الحالة: ${v['status']}  •  الشركة: ${v['carrier'] ?? 'قيد التحديد'}'),
          ));
        }).toList());
      },
    );
  }
}
