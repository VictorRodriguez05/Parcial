import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../router/app_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controladores de texto para los campos de email y contraseña
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Controla el estado de carga al iniciar sesión
  bool _loading = false;

  // Controla si la contraseña se muestra u oculta
  bool _isObscure = true;

  // Función para iniciar sesión con Firebase
  Future<void> _loginUser() async {
    setState(() => _loading = true);
    try {
      // Autenticación con Firebase
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Guarda el estado de sesión en SharedPreferences
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);

    

    } on FirebaseAuthException catch (e) {
      // Manejo de errores comunes
      String message = "Error al iniciar sesión.";
      if (e.code == "user-not-found") {
        message = "El usuario no existe.";
      } else if (e.code == "wrong-password") {
        message = "Contraseña incorrecta.";
      }

      // Muestra el mensaje de error en un SnackBar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      // Quita el estado de carga
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo superior
              Image.asset('assets/images/logo1.png', height: 60),
              const SizedBox(height: 10),

              // Texto descriptivo
              const Text(
                "Ingrese sus datos:",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 40),

              // Campo de correo electrónico
              _buildTextField(
                "Email",
                "Ingrese su correo",
                Icons.person_outline,
                _emailController,
              ),
              const SizedBox(height: 20),

              // Campo de contraseña con opción para mostrar/ocultar texto
              _buildPasswordField(
                "Contraseña",
                "Ingrese su contraseña",
                _passwordController,
              ),
              const SizedBox(height: 50),

              // Botón de inicio de sesión
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _loginUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF006FFF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "Inicio de Sesión",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Enlace para registrarse si no tiene cuenta
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "¿No tienes una cuenta?",
                    style: TextStyle(color: Colors.white70),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRouter.register),
                    child: const Text(
                      "Cree una",
                      style: TextStyle(
                        color: Color(0xFF006FFF),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Construye un campo de texto genérico
  Widget _buildTextField(
      String label,
      String hint,
      IconData icon,
      TextEditingController controller,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white54),
            prefixIcon: Icon(icon, color: Colors.white),
            filled: true,
            fillColor: Colors.black38,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }

  // Construye el campo de contraseña con opción de visibilidad
  Widget _buildPasswordField(
      String label,
      String hint,
      TextEditingController controller,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Etiqueta y enlace de recuperación de contraseña
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white)),
            GestureDetector(
              onTap: () {
                // Aquí se puede implementar la recuperación de contraseña
              },
              child: const Text(
                "¿Olvidaste tu contraseña?",
                style: TextStyle(color: Color(0xFF006FFF), fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Campo de texto con visibilidad alternable
        TextField(
          controller: controller,
          obscureText: _isObscure,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white54),
            prefixIcon: const Icon(Icons.lock_outline, color: Colors.white),
            suffixIcon: IconButton(
              icon: Icon(
                _isObscure ? Icons.visibility_off : Icons.visibility,
                color: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  _isObscure = !_isObscure;
                });
              },
            ),
            filled: true,
            fillColor: Colors.black38,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }
}
