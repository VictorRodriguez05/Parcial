import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../router/app_router.dart';

/// Pantalla para que el usuario seleccione la hora de función de una película.
class ChooseTimeScreen extends StatelessWidget {
  /// Datos de la película recibidos como argumento.
  final Map<String, dynamic> movie;

  /// Constructor del widget con la información de la película.
  const ChooseTimeScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text(
          "Elija la hora",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.blue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Opción 1: Formato 2D Español
            _buildTimeOption(
                context, '2D', 'Español', ['15:30', '17:40', '18:45', '21:25']),
            const SizedBox(height: 15),
            // Opción 2: Formato 3D Subtitulada
            _buildTimeOption(
                context, '3D', 'Subtitulada', ['15:30', '17:40', '18:45', '21:25']),
          ],
        ),
      ),
    );
  }

  /// Construye un contenedor con la información de formato, idioma y horarios.
  Widget _buildTimeOption(
      BuildContext context, String format, String language, List<String> times) {
    return Container(
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        color: const Color(0xFF006FFF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          // Fila con el formato (2D/3D) y el idioma (Español/Subtitulada)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                format,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                language,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Lista de horarios disponibles
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 10.0,
                  runSpacing: 10.0,
                  children: times.map((time) {
                    return GestureDetector(
                      onTap: () {
                        // Al tocar un horario, se procesa la hora y se navega a la selección de asientos
                        _navigateToSeatSelection(context, time, format, language);
                      },
                      child: _buildTimeChip(time),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Información del tipo de entrada
          Row(
            children: const [
              Icon(Icons.print, color: Colors.white, size: 18),
              SizedBox(width: 5),
              Text(
                'General',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Procesa la hora seleccionada y navega a la pantalla de selección de asientos.
  void _navigateToSeatSelection(
      BuildContext context, String timeString, String format, String language) {
    // 1. Obtener la fecha actual (día en curso)
    final DateTime now = DateTime.now();

    // 2. Separar la hora y los minutos del string recibido
    final List<String> parts = timeString.split(':');
    final int hour = int.parse(parts[0]);
    final int minute = int.parse(parts[1]);

    // 3. Crear un objeto DateTime con la fecha y hora seleccionadas
    final DateTime showDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // 4. Convertir el DateTime a un Timestamp (usado por Firestore)
    final Timestamp showTimeTimestamp = Timestamp.fromDate(showDateTime);

    // 5. Crear un nuevo mapa con los datos de la película más la hora y formato seleccionados
    final Map<String, dynamic> arguments = Map.from(movie);
    arguments['showTime'] = showTimeTimestamp;
    arguments['format'] = format;
    arguments['language'] = language;

    // 6. Navegar a la pantalla de selección de asientos
    Navigator.pushNamed(context, AppRouter.seats, arguments: arguments);
  }

  /// Construye un chip de hora individual (botón de horario).
  Widget _buildTimeChip(String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 128, 187, 241),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        time,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
