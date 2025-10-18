import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../router/app_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    _checkAuthStateAndNavigate();
  }

  // Verifica si el usuario está autenticado y redirige
  Future<void> _checkAuthStateAndNavigate() async {
    // 1️ Muestra el splash al menos 2 segundos
    await Future.delayed(const Duration(seconds: 2));

    // 2️ Obtiene el estado de SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

    // 3️ Verifica el estado real de Firebase (sesión persistente)
    final User? firebaseUser = FirebaseAuth.instance.currentUser;

    String nextRoute;

    // 4 Lógica: si hay usuario activo ira al Home
    if (firebaseUser != null || isLoggedIn) {
      nextRoute = AppRouter.home;
    } else {
      nextRoute = AppRouter.theaters;
    }

    // 5️ Navega (solo si el widget sigue montado)
    if (mounted) {
      Navigator.pushReplacementNamed(context, nextRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: MediaQuery.of(context).size.height / 4,
            child: Image.asset(
              'assets/images/logo2.png',
              height: 280,
              width: 290,
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height / 3.4 + 70,
            left: 100,
            child: Image.asset(
              'assets/images/logo3.png',
              height: 50,
            ),
          ),
          const Positioned(
            bottom: 50,
            child: CircularProgressIndicator(color: Color(0xFF006FFF)),
          ),
        ],
      ),
    );
  }
}
