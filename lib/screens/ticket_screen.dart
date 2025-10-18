import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Para formatear fechas y horas
import '../router/app_router.dart'; // Importación de las rutas definidas

/// Pantalla que muestra la confirmación del tiquete comprado
class TicketScreen extends StatelessWidget {

  // Recibe los argumentos desde la pantalla anterior (película, asientos, precio, etc.)
  final Map<String, dynamic> arguments;

  const TicketScreen({super.key, required this.arguments});

  @override
  Widget build(BuildContext context) {
    // Se extrae el mapa de la película recibido en los argumentos
    final Map<String, dynamic> movie = arguments['movie'] as Map<String, dynamic>;

    // Se obtienen los demás datos desde los argumentos
    final List<String> seats = arguments['seats'] as List<String>;
    final double totalPrice = arguments['price'] as double;
    final DateTime showTime = arguments['showTime'] as DateTime;
    final String format = arguments['format'] as String;

    // Formateo del precio según la localización de Colombia (COP)
    final String formattedPrice = NumberFormat.currency(
      locale: 'es_CO',
      symbol: 'COP',
      decimalDigits: 0,
    ).format(totalPrice);

    // Formato de hora y fecha para mostrar de forma legible
    final String formattedTime = DateFormat('h:mm a').format(showTime);
    final String formattedDate = DateFormat('EEE, d MMM', 'es').format(showTime);

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text("Tu Tiquete", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false, // Evita mostrar el botón de retroceso
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Tarjeta principal que muestra el tiquete
            _buildTicketCard(movie, seats, formattedTime, formattedDate, format, formattedPrice),
            const SizedBox(height: 30),

            // Botón para volver a la pantalla de inicio
            ElevatedButton.icon(
              onPressed: () {
                // Limpia todas las rutas anteriores y navega al inicio
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRouter.home,
                      (route) => false,
                );
              },
              icon: const Icon(Icons.home, color: Colors.black),
              label: const Text("Volver a Inicio", style: TextStyle(color: Colors.black)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            )
          ],
        ),
      ),
    );
  }

  /// Construye la tarjeta del tiquete con todos los detalles visuales
  Widget _buildTicketCard(
      Map<String, dynamic> movie,
      List<String> seats,
      String time,
      String date,
      String format,
      String price) {

    // Verifica si la imagen es una URL o un asset local
    final String imagePath = movie["image"]?.toString() ?? 'assets/images/placeholder.png';
    final bool isNetworkImage = imagePath.startsWith('http') || imagePath.startsWith('https');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          // Parte superior del tiquete (información de la película)
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Imagen de la película
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: isNetworkImage
                      ? Image.network(
                    imagePath,
                    height: 120,
                    width: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                        height: 120, width: 80, color: Colors.grey,
                        child: const Icon(Icons.error, color: Colors.white)),
                  )
                      : Image.asset(
                    imagePath,
                    height: 120,
                    width: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                        height: 120, width: 80, color: Colors.grey,
                        child: const Icon(Icons.error, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 15),

                // Información textual de la película
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie["title"] ?? "Película Desconocida",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                      const SizedBox(height: 5),
                      Text("Cineplus+: Sala 8", style: TextStyle(color: Colors.grey[700])),
                      Text(format, style: TextStyle(color: Colors.grey[700])),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Línea divisoria tipo boleto
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Divider(color: Colors.grey, height: 1, thickness: 1),
          ),

          // Sección central con los detalles de la reserva
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                _buildTicketRow("Fecha", date, Icons.calendar_today),
                _buildTicketRow("Hora", time, Icons.access_time),
                _buildTicketRow("Asientos", seats.join(', '), Icons.event_seat),
                _buildTicketRow("Cantidad", "${seats.length} Tiquetes", Icons.people),
                _buildTicketRow("Precio Total", price, Icons.attach_money, isFinal: true),
              ],
            ),
          ),

          // Parte inferior del tiquete (código QR simulado)
          Container(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                Image.network(
                  'https://upload.wikimedia.org/wikipedia/commons/thumb/d/d0/QR_code_for_mobile_English_Wikipedia.svg/1200px-QR_code_for_mobile_English_Wikipedia.svg.png',
                  width: 100,
                  height: 100,
                ),
                const SizedBox(height: 5),
                const Text("Código de Entrada", style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }

  /// Método auxiliar para construir una fila de información dentro del tiquete
  Widget _buildTicketRow(String label, String value, IconData icon, {bool isFinal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: isFinal ? Colors.green[800] : Colors.blueGrey),
              const SizedBox(width: 10),
              Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 15)),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isFinal ? FontWeight.bold : FontWeight.normal,
              fontSize: isFinal ? 17 : 15,
              color: isFinal ? Colors.green[800] : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
