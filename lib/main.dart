import 'package:chat_app/core/services/database_service.dart';
import 'package:chat_app/core/utils/route_utils.dart';
import 'package:chat_app/ui/screens/other/user_provider.dart';
import 'package:chat_app/ui/screens/splash/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'; // Web check ke liye zaroori
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Code check karega: Web hai ya Mobile?
  if (kIsWeb) {
    // === WEB WALI KEYS (Chrome ke liye) ===
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBcVlOcjFxZZn70sSFs-By9Sw2UFMVToww",
        appId: "1:416523497791:web:a49077bcba31172bc0a38a",
        messagingSenderId: "416523497791",
        projectId: "chatapp-606b8",
        storageBucket: "chatapp-606b8.firebasestorage.app",
        authDomain: "chatapp-606b8.firebaseapp.com",
      ),
    );
  } else {
    // === MOBILE WALI KEYS (Android ke liye) ===
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBlBVhXKxfIFrgxFe5hEjDbSj-SocyC1Cg",
        appId: "1:416523497791:android:ddfba31825623114c0a38a",
        messagingSenderId: "416523497791",
        projectId: "chatapp-606b8",
        storageBucket: "chatapp-606b8.firebasestorage.app",
      ),
    );
  }

  runApp(const ChatApp());
}

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => ChangeNotifierProvider(
        create: (context) => UserProvider(DatabaseService()),
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateRoute: RouteUtils.onGenerateRoute,
          home: SplashScreen(),
        ),
      ),
    );
  }
}
