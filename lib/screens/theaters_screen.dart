import 'package:flutter/material.dart';
// ¡Necesitamos estos imports para la lógica de isAdmin!
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../router/app_router.dart';

// Cambiamos a StatefulWidget
class TheatersScreen extends StatefulWidget {
  const TheatersScreen({super.key});

  @override
  State<TheatersScreen> createState() => _TheatersScreenState();
}

class _TheatersScreenState extends State<TheatersScreen> {
  // Variables de estado necesarias para verificar el rol
  final User? user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool isAdmin = false; // El estado que necesitamos

  @override
  void initState() {
    super.initState();
    _checkAdmin();
    
  }

  // Lógica para verificar el rol de administrador
  Future<void> _checkAdmin() async {
    if (user != null) {
      // Usamos runZonedGuarded o un simple try/catch si queremos ser más robustos
      try {
        final doc = await _firestore.collection('users').doc(user!.uid).get();
        if (doc.exists) {
          // Si el widget sigue montado, actualizamos el estado
          if (mounted) {
            setState(() {
              isAdmin = doc['role'] == 'admin';
            });
          }
        }
      } catch (e) {
        // Manejo de error básico (ej. no hay conexión o Firestore no está configurado)
        print("Error checking admin status: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text(
          "Teatros",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildTheaterCard(
              context,
              imagePath: 'assets/images/cine1.png',
              title: "Universidad Libre: Sede Centro",
              address: "Cra. 46 #48, Barranquilla",
              phone: "53851057",
            ),
            const SizedBox(height: 20),
            _buildTheaterCard(
              context,
              imagePath: 'assets/images/cine2.png',
              title: "Universidad Libre: Sede Principal",
              address: "Cra. 51B #135 -100, Barranquilla",
              phone: "53673800",
            ),
          ],
        ),
      ),
      // Llama a la barra de navegación que usa 'isAdmin'

    );
  }

  Widget _buildTheaterCard(
      BuildContext context, {
        required String imagePath,
        required String title,
        required String address,
        required String phone,
      }) {
    return GestureDetector(
      onTap: () {
        Navigator.pushReplacementNamed(context, AppRouter.home);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF006FFF),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                imagePath,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(Icons.place, address),
                  const SizedBox(height: 4),
                  _buildInfoRow(Icons.phone, phone),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
      ],
    );
  }



  Widget _buildNavBarItem(BuildContext context, String iconPath, String label, String routeName) {
    // Aquí no usamos la lógica isCentral
    final isSelected = ModalRoute.of(context)?.settings.name == routeName;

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
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}