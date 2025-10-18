import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../router/app_router.dart';

// Importación de pantallas
import 'theaters_screen.dart';
import 'my_tickets_screen.dart';
import 'profile_screen.dart';
import 'admin_screen.dart';

/// Pantalla principal del sistema (HomeScreen)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final User? user = FirebaseAuth.instance.currentUser; // Obtiene el usuario actual
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isAdmin = false;
  int _currentIndex = 0;
  String selectedTheater = "CineLibre";

  @override
  void initState() {
    super.initState();
    _checkAdmin();
  }

  /// Verifica si el usuario actual tiene rol de administrador
  Future<void> _checkAdmin() async {
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user!.uid).get();
      if (doc.exists) {
        setState(() {
          isAdmin = doc['role'] == 'admin';
        });
      }
    }
  }

  /// Construye la sección de películas destacadas con datos desde Firestore
  Widget _buildFeaturedMoviesSection(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('movies')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error al cargar películas: ${snapshot.error}",
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "No hay películas en cartelera",
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        final docs = snapshot.data!.docs;
        final limitedDocs = docs.take(3).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                "Películas Destacadas",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: limitedDocs.length,
                itemBuilder: (context, index) {
                  final movie =
                      limitedDocs[index].data()! as Map<String, dynamic>;
                  final imageUrl = movie["image"] as String? ?? '';

                  final movieData = {
                    "title": movie["title"],
                    "description": movie["description"],
                    "image": imageUrl,
                    "category": movie["category"],
                  };

                  return GestureDetector(
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRouter.detail,
                      arguments: movieData,
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 16.0,
                        right:
                            index == limitedDocs.length - 1 ? 16.0 : 0.0,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: imageUrl.isNotEmpty
                            ? Image.network(
                                imageUrl,
                                width: 120,
                                height: 180,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return Container(
                                    width: 120,
                                    height: 180,
                                    color: Colors.grey.shade800,
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      width: 120,
                                      height: 180,
                                      color: Colors.grey.shade800,
                                      child: const Icon(
                                        Icons.broken_image,
                                        color: Colors.white,
                                      ),
                                    ),
                              )
                            : Container(
                                width: 120,
                                height: 180,
                                color: Colors.grey.shade800,
                                child: const Icon(
                                  Icons.movie,
                                  color: Colors.white,
                                  size: 40,
                                ),
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  /// Construye la pantalla principal del home (cartelera del cine)
  Widget _buildHomeContent() {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: Text(
          "Cartelera en $selectedTheater",
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              _buildFeaturedMoviesSection(context),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args["theater"] != null) {
      selectedTheater = args["theater"];
    }

    // *** INICIO DE LA LÓGICA DINÁMICA DE PANTALLAS ***
    final List<Widget> screens = [
      _buildHomeContent(), // Índice 0: Inicio
    ];

    if (user != null) {
      // Si hay usuario, añade Teatro (1), Ticket/Admin (2)
      screens.add(const TheatersScreen()); // Índice 1 (Teatro)
      screens.add(isAdmin ? const AdminScreen() : const MyTicketsScreen()); // Índice 2 (Ticket/Admin)
    }

    // El perfil/Login siempre será el último elemento de la lista.
    screens.add(const ProfileScreen()); // Último Índice (Perfil/Login)
    
    // Si el índice actual apunta a un elemento que ya no existe (por ejemplo,
    // si la pestaña Tickets fue removida al desloguearse), lo reseteamos a Inicio.
    if (_currentIndex >= screens.length) {
      _currentIndex = 0; 
    }
    // *** FIN DE LA LÓGICA DINÁMICA DE PANTALLAS ***

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  /// Construye la barra inferior de navegación principal
  Widget _buildBottomNavBar() {
    // Determina la etiqueta para el botón de perfil/login
    final profileLabel = user != null ? "Perfil" : "Login";

    List<Map<String, dynamic>> items = [];

    // *** INICIO DE LA LÓGICA DINÁMICA DE ÍTEMS ***
    if (user == null) {
      // Si NO hay usuario, solo mostramos Inicio y Login
      items = [
        {"icon": 'assets/images/icon1.png', "label": "Inicio"}, // Índice 0
        {"icon": 'assets/images/icon4.png', "label": profileLabel}, // Índice 1 (Login)
      ];
    } else {
      // Si SÍ hay usuario, mostramos la lista completa
      items = [
        {"icon": 'assets/images/icon1.png', "label": "Inicio"}, // Índice 0
        {"icon": 'assets/images/icon2.png', "label": "Teatro"}, // Índice 1
        if (isAdmin)
          {"icon": 'assets/images/icon4.png', "label": "Admin"} // Índice 2
        else
          {"icon": 'assets/images/icon6.png', "label": "Ticket"}, // Índice 2
        {"icon": 'assets/images/icon4.png', "label": profileLabel}, // Índice 3 (Perfil)
      ];
    }
    // *** FIN DE LA LÓGICA DINÁMICA DE ÍTEMS ***

    return Container(
      height: 70,
      color: const Color(0xFF006FFF),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isSelected = _currentIndex == index;
          final color = isSelected ? Colors.white : Colors.white70;
          final fontWeight =
              isSelected ? FontWeight.bold : FontWeight.normal;

          return GestureDetector(
            onTap: () {
              setState(() {
                _currentIndex = index;
              });
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  item["icon"],
                  color: color,
                  width: 24,
                  height: 24,
                ),
                Text(
                  item["label"],
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: fontWeight,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}