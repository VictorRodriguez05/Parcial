import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'theme/app_theme.dart';
import 'router/app_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize date formatting for Spanish
  await initializeDateFormatting('es', null);

  runApp(const CineLibrePlusApp());
}

class CineLibrePlusApp extends StatelessWidget {
  const CineLibrePlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    // CAMBIO CLAVE: La ruta inicial SIEMPRE debe ser AppRouter.splash.
    // Asumo que tienes una constante llamada AppRouter.splash.
    const String initialRoute = AppRouter.splash;


    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CineLibre+',
      theme: AppTheme.darkTheme,
      initialRoute: initialRoute,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}