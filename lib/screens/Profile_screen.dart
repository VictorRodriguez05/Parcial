import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../router/app_router.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String firstName = '';
  String lastName = '';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    // Es importante verificar si el usuario es null antes de intentar cargarlo
    if (user != null) {
      final doc = await _firestore.collection('users').doc(user!.uid).get();
      if (doc.exists) {
        setState(() {
          firstName = doc['firstName'] ?? '';
          lastName = doc['lastName'] ?? '';
        });
      }
    }
  }

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');

    // Actualiza el estado del usuario
    setState(() {
      user = null;
      firstName = '';
      lastName = '';
    });

    // Navega al login y limpia la pila de navegación
    Navigator.pushNamedAndRemoveUntil(context, AppRouter.login, (route) => false);
  }

  void _showEditInfoDialog() {
    // Si el usuario es null, lo redirigimos preventivamente
    if (user == null) {
      Navigator.pushNamed(context, AppRouter.login);
      return;
    }

    final _firstNameController = TextEditingController(text: firstName);
    final _lastNameController = TextEditingController(text: lastName);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Editar información", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _firstNameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Nombre",
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _lastNameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Apellido",
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar", style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () async {
              try {
                if (user != null) {
                  await _firestore.collection('users').doc(user!.uid).update({
                    'firstName': _firstNameController.text.trim(),
                    'lastName': _lastNameController.text.trim(),
                  });

                  setState(() {
                    firstName = _firstNameController.text.trim();
                    lastName = _lastNameController.text.trim();
                  });
                }

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Información actualizada")),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error: $e")),
                );
              }
            },
            child: const Text("Guardar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    // Si el usuario es null, lo redirigimos preventivamente
    if (user == null) {
      Navigator.pushNamed(context, AppRouter.login);
      return;
    }

    final _currentPasswordController = TextEditingController();
    final _newPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Cambiar contraseña", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _currentPasswordController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Contraseña actual",
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _newPasswordController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Nueva contraseña",
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar", style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () async {
              try {
                if (user != null) {
                  final cred = EmailAuthProvider.credential(
                    email: user!.email!,
                    password: _currentPasswordController.text,
                  );

                  await user!.reauthenticateWithCredential(cred);
                  await user!.updatePassword(_newPasswordController.text);

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Contraseña actualizada")),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error: $e")),
                );
              }
            },
            child: const Text("Guardar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: const Color(0xFF006FFF),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 10),
                Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
              ],
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = user != null;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text("Perfil", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {

            Navigator.pushReplacementNamed(context, AppRouter.home);
          },
        ),
      ),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 40),
            const Icon(Icons.person, color: Colors.white, size: 80),
            const SizedBox(height: 10),
            Text(
              isLoggedIn
                  ? "${firstName.isNotEmpty ? firstName : 'Nombre'} ${lastName.isNotEmpty ? lastName : 'Apellido'}\nEmail: ${user?.email ?? ''}"
                  : "No has iniciado sesión",
              style: const TextStyle(color: Colors.white70, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            // Lógica condicional para mostrar botones
            if (isLoggedIn) ...[
              // Opciones para usuario autenticado
              _buildOptionButton(
                icon: Icons.edit,
                text: "Cambiar información",
                onTap: _showEditInfoDialog,
              ),
              const SizedBox(height: 15),
              _buildOptionButton(
                icon: Icons.lock,
                text: "Cambiar contraseña",
                onTap: _showChangePasswordDialog,
              ),
              const SizedBox(height: 15),
              _buildOptionButton(
                icon: Icons.logout,
                text: "Cerrar sesión",
                onTap: () => _logout(context),
              ),
            ] else
            // Opción para usuario no autenticado (Login)
              _buildOptionButton(
                icon: Icons.login,
                text: "Iniciar sesión",
                onTap: () {
                  Navigator.pushNamed(context, AppRouter.login);
                },
              ),
          ],
        ),
      ),
    );
  }
}