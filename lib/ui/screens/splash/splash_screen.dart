import 'dart:async';
import 'package:chat_app/core/constants/string.dart';
import 'package:chat_app/core/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Ye line zaroori hai
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  
  @override
  void initState() {
    super.initState();
    _checkUserLogin();
  }

  // Ye naya function hai jo check karega ke user login hai ya nahi
  void _checkUserLogin() async {
    // 1. Logo dikhane ke liye 3 second wait karo
    await Future.delayed(const Duration(seconds: 3));

    // 2. Check karo current user kon hai
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      // === AGAR LOGIN HAI TO SEEDHA HOME JAO ===
      // Note: Agar tumhara Home route ka naam kuch aur hai to 'wrapper' ki jagah wo likh dena
      // Filhal main wrapper use kar raha hun, umeed hai wo handle kar lega
      Navigator.pushReplacementNamed(context, wrapper); 
    } else {
      // === AGAR LOGIN NAHI HAI TO LOGIN SCREEN JAO ===
      Navigator.pushReplacementNamed(context, wrapper);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Image.asset(
            frame, // Make sure ye image asset folder mein ho
            height: 1.sh,
            width: 1.sw,
            fit: BoxFit.cover,
          ),
          Center(
            child: InkWell(
              onTap: () {
                // Testing ke liye logout button (Isay baad mein hata dena)
                AuthService().logout();
              },
              child: Image.asset(
                logo, // Make sure ye logo asset folder mein ho
                height: 170,
                width: 170,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }
}