import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../router/app_router.dart';

/// Pantalla del panel de administración, donde los administradores pueden
/// agregar, editar o eliminar películas en Firestore.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  // Instancia de Firestore para acceder a la base de datos
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Usuario actual autenticado con Firebase Auth
  final User? user = FirebaseAuth.instance.currentUser;

  // Indica si el usuario tiene permisos de administrador
  bool isAdmin = false;

  // Co
  // ntroladores para los campos de texto del formulario
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkAdmin(); // Verifica si el usuario es administrador al iniciar
  }

  /// Comprueba si el usuario actual tiene rol de administrador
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

  /// agregar o editar una película.
  /// Si recibe un [doc], se cargan los datos existentes.
  void _showMovieDialog({DocumentSnapshot? doc}) {
    //editar, llenamos los campos con los datos del documento
    if (doc != null) {
      _titleController.text = doc['title'];
      _descriptionController.text = doc['description'];
      _imageController.text = doc['image'];
      _categoryController.text = doc['category'];
    } else {
      //agregar una nueva película
      _titleController.clear();
      _descriptionController.clear();
      _imageController.clear();
      _categoryController.clear();
    }

    // Mostramos el diálogo con los campos de texto
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          doc != null ? "Editar Película" : "Agregar Película",
          style: const TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              // Campo para el título
              TextField(
                controller: _titleController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "Título",
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 10),
              // Campo para la descripción
              TextField(
                controller: _descriptionController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "Descripción",
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 10),
              // Campo para la URL de la imagen
              TextField(
                controller: _imageController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "URL Imagen",
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 10),
              // Campo para la categoría
              TextField(
                controller: _categoryController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "Categoría",
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
        actions: [
          // Botón para cerrar el diálogo
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar", style: TextStyle(color: Colors.white)),
          ),

          // Botón para guardar los cambios
          TextButton(
            onPressed: () async {
              // Validación: todos los campos deben estar llenos
              if (_titleController.text.isEmpty ||
                  _descriptionController.text.isEmpty ||
                  _imageController.text.isEmpty ||
                  _categoryController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Todos los campos son obligatorios")),
                );
                return;
              }

              try {
                // Si el documento existe, se actualiza
                if (doc != null) {
                  await _firestore.collection('movies').doc(doc.id).update({
                    'title': _titleController.text.trim(),
                    'description': _descriptionController.text.trim(),
                    'image': _imageController.text.trim(),
                    'category': _categoryController.text.trim(),
                  });
                } else {
                  // Si no existe, se agrega una nueva película
                  await _firestore.collection('movies').add({
                    'title': _titleController.text.trim(),
                    'description': _descriptionController.text.trim(),
                    'image': _imageController.text.trim(),
                    'category': _categoryController.text.trim(),
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                }

                // Cierra el diálogo y muestra un mensaje
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(doc != null ? "Película actualizada" : "Película agregada")),
                );
              } catch (e) {
                // Si ocurre un error, lo mostramos en pantalla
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

  ///confirmación antes de eliminar una película
  void _confirmDeleteMovie(String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Confirmar eliminación", style: TextStyle(color: Colors.white)),
        content: const Text("¿Seguro que quieres eliminar esta película?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar", style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () {
              _deleteMovie(docId);
              Navigator.pop(context);
            },
            child: const Text("Eliminar", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  /// Eliminar una película de Firestore
  Future<void> _deleteMovie(String docId) async {
    try {
      await _firestore.collection('movies').doc(docId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Película eliminada")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  ///ítem de la barra de navegación inferior
  Widget _buildNavBarItem(BuildContext context, String iconPath, String label, String routeName) {
    final isSelected = ModalRoute.of(context)?.settings.name == routeName;
    return GestureDetector(
      onTap: () {
        // Navega a otra pantalla si no está ya seleccionada
        if (!isSelected && routeName.isNotEmpty) {
          Navigator.pushReplacementNamed(context, routeName);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(iconPath, color: Colors.white, width: 24, height: 24),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
        ],
      ),
    );
  }

  /// panel de administración
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text("Admin Panel", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        centerTitle: true,
      ),

      //cambios en la colección 'movies' en tiempo real
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('movies').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("No hay películas disponibles", style: TextStyle(color: Colors.white70)),
            );
          }

          //  lista de películas
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final movie = docs[index];
              return Card(
                color: const Color(0xFF2C2C2C),
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: movie['image'].toString().isNotEmpty
                      ? Image.network(movie['image'], width: 50, height: 50, fit: BoxFit.cover)
                      : const Icon(Icons.movie, color: Colors.white),
                  title: Text(movie['title'], style: const TextStyle(color: Colors.white)),
                  subtitle: Text(movie['category'], style: const TextStyle(color: Colors.white70)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Botón para editar
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white),
                        onPressed: () => _showMovieDialog(doc: movie),
                      ),
                      // Botón para eliminar
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () => _confirmDeleteMovie(movie.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      // Botón para agregar una nueva película
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF006FFF),
        child: const Icon(Icons.add),
        onPressed: () => _showMovieDialog(),
      ),
    );
  }
}
