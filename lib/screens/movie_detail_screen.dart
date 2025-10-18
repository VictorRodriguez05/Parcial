import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../router/app_router.dart';

// Pantalla de detalle de película convertida en StatefulWidget
class MovieDetailScreen extends StatefulWidget {
  final Map<String, dynamic> movie;
  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  // Maneja el flujo de autenticación y navegación
  void _handleContinue(BuildContext context) async {
    // Verifica si hay un usuario autenticado
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // Si no hay usuario, redirige al login y espera el resultado
      final result = await Navigator.pushNamed(context, AppRouter.login);

      // Verifica nuevamente si el usuario se autenticó correctamente
      if (FirebaseAuth.instance.currentUser != null) {
        _navigateToNextScreen(context, widget.movie);
      }
    } else {
      // Si el usuario ya está autenticado, continúa el flujo normal
      _navigateToNextScreen(context, widget.movie);
    }
  }

  // Función que navega a la siguiente pantalla
  void _navigateToNextScreen(BuildContext context, Map<String, dynamic> movieData) {
    Navigator.pushNamed(
      context,
      AppRouter.showtimes,
      arguments: movieData,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Obtiene los datos de la película o usa valores por defecto
    final String imageUrl = widget.movie["image"] as String? ?? '';
    final String movieTitle = widget.movie["title"] ?? "Película";
    final String movieDescription =
        widget.movie["description"] ?? "Sinopsis no disponible";

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: Stack(
        children: [
          // Imagen de fondo o contenedor por defecto
          Positioned.fill(
            child: imageUrl.isNotEmpty
                ? Image.network(
              imageUrl,
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.5),
              colorBlendMode: BlendMode.darken,
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.black,
                child: const Center(
                  child: Icon(Icons.error, color: Colors.red, size: 50),
                ),
              ),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: Colors.black,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF006FFF),
                    ),
                  ),
                );
              },
            )
                : Container(
              color: Colors.black,
              child: Center(
                child: Text(
                  movieTitle,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 24),
                ),
              ),
            ),
          ),

          // Botón de retroceso
          Positioned(
            top: 40,
            left: 10,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // Contenido inferior (detalles de la película y botón de continuar)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Título de la película
                  Text(
                    movieTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Descripción o sinopsis
                  Text(
                    movieDescription,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  ),
                  const SizedBox(height: 24),

                  // Botón para continuar al proceso de compra
                  ElevatedButton(
                    onPressed: () => _handleContinue(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF006FFF),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Continuar",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Crea un botón de fecha (no utilizado actualmente)
  Widget _buildDateButton(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF006FFF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
    );
  }
}
