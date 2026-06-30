import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart'; // تأكد من استيراد هذه المكتبة
import 'firebase_options.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'providers/cart_provider.dart';
import 'providers/favorite_provider.dart';

// متغير الويب العالمي (يفضل نقله لملف constants مستقبلاً)
final ValueNotifier<bool> webLoggedInNotifier = ValueNotifier<bool>(false);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
      ],
      child: MaterialApp(
        title: 'Scentique',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFF0F2854),
          scaffoldBackgroundColor: const Color(0xFF0F2854),
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // للويب: مراقبة المتغير المحلي
    if (kIsWeb) {
      return ValueListenableBuilder<bool>(
        valueListenable: webLoggedInNotifier,
        builder: (context, isLoggedIn, child) {
          return isLoggedIn ? const HomeScreen() : const LoginScreen();
        },
      );
    }

    // للموبايل: مراقبة Firebase الحقيقية
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // إذا كان المستخدم مسجلاً دخوله، أظهره الشاشة الرئيسية
        if (snapshot.hasData) {
          return const HomeScreen();
        }
        // إذا لم يكن مسجلاً، أظهره شاشة تسجيل الدخول
        return const LoginScreen();
      },
    );
  }
}
