import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/movie_detail_screen.dart';
import '../screens/choose_time_screen.dart';
import '../screens/seat_selection_screen.dart';
import '../screens/checkout_screen.dart';
import '../screens/ticket_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/theaters_screen.dart';
import '../screens/food_screen.dart';
import '../screens/admin_screen.dart';
import '../screens/my_tickets_screen.dart';

/// A class to manage the application's named routes.
class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String detail = '/detail';
  static const String showtimes = '/showtimes';
  static const String seats = '/seats';
  static const String checkout = '/checkout';
  static const String ticket = '/ticket'; // Mantenemos esta para la vista del comprobante individual
  static const String myTickets = '/myTickets'; // 👈 NUEVA RUTA para el historial
  static const String profile = '/profile';
  static const String theaters = '/theaters';
  static const String food = '/food';
  static const String admin = '/admin';

  /// Generates a route based on the provided settings (name and arguments).
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case detail:
        final movie = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder: (_) => MovieDetailScreen(movie: movie),
        );
      case showtimes:
        final movie = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder: (_) => ChooseTimeScreen(movie: movie),
        );
      case seats:
        final movie = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder: (_) => SeatSelectionScreen(movie: movie),
        );

      case checkout:
        final arguments = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder: (_) => CheckoutScreen(arguments: arguments),
        );
      case ticket:
        final arguments = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          // La pantalla TicketScreen muestra el comprobante individual post-compra
          builder: (_) => TicketScreen(arguments: arguments),
        );

    // 👈 NUEVA RUTA AÑADIDA
      case myTickets:
      // La pantalla MyTicketsScreen mostrará el historial cargado desde Firestore
        return MaterialPageRoute(builder: (_) => const MyTicketsScreen());

      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case theaters:
        return MaterialPageRoute(builder: (_) => const TheatersScreen());
      case food:
        return MaterialPageRoute(builder: (_) => const FoodScreen());
      case admin:
        return MaterialPageRoute(builder: (_) => const AdminScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text("Route not found")),
          ),
        );
    }
  }
}