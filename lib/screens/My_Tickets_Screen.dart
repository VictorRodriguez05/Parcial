import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../router/app_router.dart';

class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  // Variable para determinar si el usuario actual es administrador
  bool isAdmin = false;

  // Instancia de Firestore (base de datos en la nube)
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Obtiene el usuario actual que ha iniciado sesión con Firebase Authentication
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    // Cuando se carga la pantalla por primera vez, se ejecuta esta función
    _checkAdmin();
  }


  Future<void> _checkAdmin() async {
    // Verifica si hay un usuario autenticado
    if (user != null) {
      // Obtiene el documento del usuario en la colección "users"
      final doc = await _firestore.collection('users').doc(user!.uid).get();

      // Si el documento existe, verificamos el campo "role"
      if (doc.exists) {
        if (mounted) {
          setState(() {
            // Si el campo "role" es "admin", se asigna true
            isAdmin = doc['role'] == 'admin';
          });
        }
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    // Si no hay un usuario logueado, se muestra un mensaje
    if (user == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF1E1E1E),
        body: Center(
          child: Text(
            "Debes iniciar sesión para ver tus tiquetes.",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    // Si el usuario está logueado, se muestra la lista de tiquetes
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text(
          "Mis Tiquetes",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        // Botón para volver a la pantalla anterior o al home
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacementNamed(context, AppRouter.home);
          },
        ),
      ),


      body: StreamBuilder<QuerySnapshot>(
        // Escucha los cambios en la colección "tickets" donde userId = usuario actual
        stream: FirebaseFirestore.instance
            .collection('tickets')
            .where('userId', isEqualTo: user!.uid)
            .orderBy('date', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          // Si los datos aún están cargando, muestra un indicador de carga
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Si ocurre un error al leer de Firestore
          if (snapshot.hasError) {
            print('Error de Firestore: ${snapshot.error}');
            return Center(
              child: Text(
                'Error al cargar los datos: ${snapshot.error}\n\nPor favor, verifica el estado del índice en Firebase.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            );
          }

          // Si el usuario no tiene tiquetes registrados
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No tienes tiquetes comprados.",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          // Si hay datos, se construye una lista dinámica con todos los tiquetes
          return ListView.builder(
            padding: const EdgeInsets.all(10.0),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              // Se obtiene cada documento (tiquete)
              final ticketData =
              snapshot.data!.docs[index].data() as Map<String, dynamic>;

              // Conversión del campo "showTime" (timestamp de Firestore) a DateTime
              final Timestamp showTimeTimestamp =
              ticketData['showTime'] as Timestamp;
              final DateTime showTime = showTimeTimestamp.toDate();

              // Formateo de la fecha a formato legible (ej: Lun, 5 Feb, 7:30 PM)
              final String formattedDate =
              DateFormat('EEE, d MMM, h:mm a', 'es').format(showTime);

              // Llama a la función que construye cada tarjeta de tiquete
              return _buildTicketListItem(
                context,
                ticketData['movieTitle'] ?? 'N/A',
                formattedDate,
                ticketData['seats']?.length.toString() ?? '0',
                ticketData,
              );
            },
          );
        },
      ),
    );
  }


  Widget _buildTicketListItem(
      BuildContext context,
      String title,
      String date,
      String count,
      Map<String, dynamic> ticketData) {

    // Imagen del póster de la película o un placeholder si no hay URL válida
    final String imageUrl =
        ticketData['movieImageUrl'] ?? 'assets/images/placeholder.png';

    return Card(
      color: const Color(0xFF2C2C2C),
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        // Muestra la imagen de la película (desde red o desde los assets locales)
        leading: SizedBox(
          width: 40,
          height: 60,
          child: imageUrl.startsWith('http')
              ? Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.movie, color: Colors.blue),
          )
              : Image.asset(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.movie, color: Colors.blue),
          ),
        ),

        // Título de la película
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        // Fecha y cantidad de asientos comprados
        subtitle: Text(
          'Función: $date\nAsientos: $count',
          style: const TextStyle(color: Colors.white70),
        ),

        // Flecha al lado derecho para indicar que se puede ver más detalles
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white70,
          size: 16,
        ),

        // Cuando se toca un tiquete, se navega a la pantalla de detalle del tiquete
        onTap: () {
          final Map<String, dynamic> detailArguments = {
            'movie': {
              'title': title,
              'image': imageUrl,
            },
            'seats': (ticketData['seats'] as List<dynamic>?)?.cast<String>() ??
                [],
            'price': (ticketData['price'] as num?)?.toDouble() ?? 0.0,
            'showTime': (ticketData['showTime'] as Timestamp).toDate(),
            'format': ticketData['format'] ?? 'N/A',
          };

          // Redirige a la pantalla de detalle del tiquete
          Navigator.pushNamed(
            context,
            AppRouter.ticket,
            arguments: detailArguments,
          );
        },
      ),
    );
  }


  Widget _buildNavBarItem(BuildContext context, String iconPath, String label,
      String routeName) {
    // Determina si el ítem actual está seleccionado
    final isSelected = ModalRoute.of(context)?.settings.name == routeName;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          // Solo navega si no está ya en esa ruta
          if (!isSelected && routeName.isNotEmpty) {
            Navigator.pushReplacementNamed(context, routeName);
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ícono del ítem
            Image.asset(
              iconPath,
              color: isSelected ? Colors.yellow : Colors.white,
              width: 24,
              height: 24,
            ),
            // Texto descriptivo del ítem
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.yellow : Colors.white,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
