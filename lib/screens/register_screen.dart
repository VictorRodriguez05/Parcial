import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../router/app_router.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Controladores para los campos de texto
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Variables de estado para controlar carga y visibilidad de la contraseña
  bool _isLoading = false;
  bool _obscurePassword = true;

  // Función principal de registro de usuario
  Future<void> _register() async {
    setState(() => _isLoading = true); // Activa el indicador de carga

    try {
      // 1. Crear usuario en Firebase Authentication con correo y contraseña
      UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Obtiene el UID del usuario recién creado
      final uid = userCredential.user?.uid;

      // 2. Guarda la información adicional en la colección 'users' de Firestore
      if (uid != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'firstName': _nameController.text.trim(),
          'lastName': _lastNameController.text.trim(),
          'identification': _idController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'city': _cityController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });

        // 3. Guarda en SharedPreferences que el usuario está autenticado
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
      }

      // 4. Si el widget sigue montado, muestra mensaje de éxito y navega
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Usuario registrado exitosamente")),
        );

        // 5. Redirige al usuario a la pantalla de teatros y elimina rutas previas
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRouter.theaters,
                (Route<dynamic> route) => false,
          );
        });
      }
    } on FirebaseAuthException catch (e) {
      // Manejo de errores específicos de Firebase Authentication
      String error = "Error de registro";
      if (e.code == "email-already-in-use") {
        error = "Este correo ya está en uso.";
      } else if (e.code == "invalid-email") {
        error = "Dirección de correo inválida.";
      } else if (e.code == "weak-password") {
        error = "Contraseña demasiado débil (mínimo 6 caracteres).";
      }

      // Muestra el mensaje de error en un SnackBar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      }
    } catch (e) {
      // Captura cualquier otro error que pueda ocurrir
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    } finally {
      // Desactiva el indicador de carga al finalizar
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo en la parte superior
                Image.asset('assets/images/logo1.png', height: 60),
                const SizedBox(height: 10),

                // Título de la pantalla
                const Text(
                  "Registrarse:",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 40),

                // Campos de entrada del formulario
                _buildTextField("Nombre", _nameController),
                _buildTextField("Apellido", _lastNameController),
                _buildTextField("Identificación", _idController,
                    keyboardType: TextInputType.number),
                _buildTextField("Correo Electrónico", _emailController,
                    keyboardType: TextInputType.emailAddress),
                _buildTextField("Teléfono", _phoneController,
                    keyboardType: TextInputType.phone),
                _buildTextField("Ciudad", _cityController),
                _buildPasswordField("Contraseña", _passwordController),

                const SizedBox(height: 50),

                // Botón principal de registro
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF006FFF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                      "Registrarse",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Botón para ir al login si ya tiene cuenta
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "¿Ya tienes una cuenta? Inicia Sesión",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Método reutilizable para construir campos de texto normales
  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text}) {
    return Column(
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelText: label,
            labelStyle: const TextStyle(color: Colors.white70, fontSize: 18),
            hintText: '',
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF006FFF), width: 1.5),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white, width: 2.0),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // Método para construir el campo de contraseña con alternador de visibilidad
  Widget _buildPasswordField(String label, TextEditingController controller) {
    return Column(
      children: [
        TextField(
          controller: controller,
          obscureText: _obscurePassword, // Controla la visibilidad del texto
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            floatingLabelBehavior: FloatingLabelBehavior.always,
            labelText: label,
            labelStyle: const TextStyle(color: Colors.white70, fontSize: 18),
            hintText: '',
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility : Icons.visibility_off,
                color: Colors.white70,
              ),
              // Alterna entre mostrar y ocultar la contraseña
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF006FFF), width: 1.5),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white, width: 2.0),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
