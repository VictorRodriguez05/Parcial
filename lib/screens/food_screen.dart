import 'package:flutter/material.dart';
import '../router/app_router.dart';

/// Pantalla que muestra las comidas y combos disponibles en el cine.
class FoodScreen extends StatelessWidget {
  const FoodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text(
          "Comidas",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sección de crispetas
            _buildFoodSection(context, "Crispetas", [
              _buildFoodItem('assets/images/cris1.png', 'Crispeta Grande', '150 g'),
              _buildFoodItem('assets/images/cris2.png', 'Crispeta Pequeña', '100 g'),
            ]),

            // Sección de combos
            _buildFoodSection(context, "Combos", [
              _buildFoodItem('assets/images/combo1.png', 'Combo N°1', '1 Crispeta grande, 2 gaseosas...'),
              _buildFoodItem('assets/images/combo2.png', 'Combo N°2', '1 Crispeta grande, 2 gaseosas...'),
              _buildFoodItem('assets/images/combo3.png', 'Combo N°3', '1 Crispeta grande, 1 perro...'),
            ]),

            // Sección de bebidas
            _buildFoodSection(context, "Bebidas", [
              _buildFoodItem('assets/images/gas1.png', 'Gaseosa Pequeña', '640 ml'),
              _buildFoodItem('assets/images/gas2.png', 'Gaseosa Mediana', '960 ml'),
              _buildFoodItem('assets/images/agua.png', 'Agua', '600 ml'),
            ]),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  /// Construye una sección de comida con un título y una lista de elementos.
  Widget _buildFoodSection(BuildContext context, String title, List<Widget> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título de la sección
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Lista horizontal de elementos
          SizedBox(
            height: 250,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (context, index) {
                return items[index];
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Construye una tarjeta para un ítem de comida o bebida.
  Widget _buildFoodItem(String imagePath, String title, String description) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(left: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen del producto
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Título del producto
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          // Descripción del producto
          Text(
            description,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Construye la barra de navegación inferior.
  Widget _buildBottomNavBar(BuildContext context) {
    return Container(
      height: 70,
      color: const Color(0xFF006FFF),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavBarItem(context, 'assets/images/icon1.png', "Inicio", AppRouter.home),
          _buildNavBarItem(context, 'assets/images/icon2.png', "Teatro", AppRouter.theaters),
          _buildNavBarItem(context, 'assets/images/icon6.png', "Cinecam", "", isCentral: true),
          _buildNavBarItem(context, 'assets/images/icon3.png', "Menú", AppRouter.food),
          _buildNavBarItem(context, 'assets/images/icon4.png', "Perfil", AppRouter.profile),
        ],
      ),
    );
  }

  /// Construye un botón de la barra de navegación.
  Widget _buildNavBarItem(
      BuildContext context,
      String iconPath,
      String label,
      String routeName, {
        bool isCentral = false,
      }) {
    // Botón central con estilo circular elevado
    if (isCentral) {
      return Transform.translate(
        offset: const Offset(0, -20),
        child: Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: Color(0xFF002B64),
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Image.asset(
              iconPath,
              color: Colors.white,
            ),
          ),
        ),
      );
    }

    // Verifica si la ruta actual está seleccionada
    final isSelected = ModalRoute.of(context)?.settings.name == routeName;

    // Botón normal
    return GestureDetector(
      onTap: () {
        if (!isSelected && routeName.isNotEmpty) {
          Navigator.pushReplacementNamed(context, routeName);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            iconPath,
            color: isSelected ? Colors.white : Colors.white,
            width: 24,
            height: 24,
          ),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
