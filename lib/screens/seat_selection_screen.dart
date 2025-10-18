import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../router/app_router.dart';

// Enum que define los estados posibles de un asiento
enum SeatStatus { available, occupied, selected }

/// Pantalla que permite al usuario seleccionar los asientos disponibles.
class SeatSelectionScreen extends StatefulWidget {
  final Map<String, dynamic> movie; // Información de la película seleccionada
  const SeatSelectionScreen({super.key, required this.movie});

  @override
  State<SeatSelectionScreen> createState() => _SeatsSelectionScreenState();
}

class _SeatsSelectionScreenState extends State<SeatSelectionScreen> {

  // Conjunto de asientos ocupados que se obtienen desde Firestore
  Set<String> _occupiedSeatsFromDB = {};

  // Lista temporal de asientos seleccionados por el usuario actual
  final List<String> _selectedSeats = [];
  int _selectedSeatCount = 0;

  // Precio fijo de cada boleto
  static const double _ticketPrice = 25000.0;


  // Obtiene el ID de la película (usa "id" o "title" como respaldo)
  late final String _movieId =
      widget.movie["id"]?.toString() ?? widget.movie["title"]!.toString();

  // Obtiene el horario de la función como Timestamp, manejando diferentes tipos de datos
  late final Timestamp? _showTimeTimestamp = _initializeShowTimeTimestamp();

  // Crea un DateTime a partir del Timestamp para mostrarlo en la interfaz
  late final DateTime _currentShowTime = _showTimeTimestamp?.toDate() ?? DateTime.now().add(const Duration(hours: 3));

  // Convierte el valor del horario a Timestamp si es DateTime o null si no existe
  Timestamp? _initializeShowTimeTimestamp() {
    final showTimeValue = widget.movie["showTime"];
    if (showTimeValue is Timestamp) {
      return showTimeValue;
    } else if (showTimeValue is DateTime) {
      return Timestamp.fromDate(showTimeValue);
    } else {
      return null;
    }
  }

  // ====================================================================
  // CONSULTA DE FIREBASE PARA OBTENER ASIENTOS OCUPADOS
  // ====================================================================

  Stream<List<String>> _getOccupiedSeatsStream() {
    // Si no hay showTime definido, retorna lista vacía
    if (_showTimeTimestamp == null) {
      return Stream.value([]);
    }

    // Consulta todos los tickets que coincidan con el movieId y showTime exactos
    return FirebaseFirestore.instance
        .collection('tickets')
        .where('movieId', isEqualTo: _movieId)
        .where('showTime', isEqualTo: _showTimeTimestamp)
        .snapshots()
        .map((snapshot) {
      final Set<String> occupied = {};
      for (var doc in snapshot.docs) {
        final data = doc.data();
        if (data.containsKey('seats')) {
          final seatsValue = data['seats'];

          // Se asegura que el campo 'seats' sea una lista antes de convertirlo
          if (seatsValue is List) {
            final List<dynamic> seatsList = seatsValue;
            occupied.addAll(seatsList.map((s) => s.toString()));
          }
        }
      }
      return occupied.toList();
    });
  }

  // ====================================================================
  // GUARDAR EL TICKET EN FIRESTORE Y NAVEGAR AL CHECKOUT
  // ====================================================================

  Future<void> _saveTicketAndNavigate() async {
    final User? user = FirebaseAuth.instance.currentUser;

    // Validación para evitar guardar datos incompletos
    if (user == null || _selectedSeatCount == 0 || _showTimeTimestamp == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Información de función incompleta.')),
        );
      }
      return;
    }

    final totalAmount = _selectedSeatCount * _ticketPrice;
    final String movieTitle = widget.movie["title"]!.toString();
    const String format = '2D Español';

    try {
      // Guarda el ticket en la colección 'tickets'
      await FirebaseFirestore.instance.collection('tickets').add({
        'userId': user.uid,
        'movieId': _movieId,
        'movieTitle': movieTitle,
        'date': Timestamp.fromDate(DateTime.now()),
        'showTime': _showTimeTimestamp,
        'format': format,
        'seats': _selectedSeats, // Guarda lista de asientos seleccionados
        'price': totalAmount,
        'movieImageUrl': widget.movie["image"] ?? '',
      });

      // Prepara los datos para enviarlos a la pantalla de pago
      final Map<String, dynamic> purchaseArguments = {
        'movie': widget.movie,
        'seats': _selectedSeats,
        'price': totalAmount,
        'format': format,
        'showTime': _currentShowTime,
      };

      if (mounted) {
        // Navega a la pantalla de checkout
        Navigator.pushNamed(
          context,
          AppRouter.checkout,
          arguments: purchaseArguments,
        );
      }
    } catch (e) {
      print('Error al guardar el ticket: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al procesar la compra. Revisa permisos de Firestore.')),
        );
      }
    }
  }

  // ====================================================================
  // LÓGICA DE ASIENTOS
  // ====================================================================

  // Devuelve el nombre del asiento en formato "Fila-X Asiento-Y"
  String _getSeatName(int index) {
    const int seatsPerRow = 9;
    final row = (index ~/ seatsPerRow) + 1;
    final seat = (index % seatsPerRow) + 1;
    return 'Fila-$row Asiento-$seat';
  }

  // Determina el estado actual de un asiento
  SeatStatus _getSeatStatus(int index) {
    final seatName = _getSeatName(index);
    if (_occupiedSeatsFromDB.contains(seatName)) {
      return SeatStatus.occupied;
    }
    if (_selectedSeats.contains(seatName)) {
      return SeatStatus.selected;
    }
    return SeatStatus.available;
  }

  // Cambia el estado del asiento al seleccionarlo o deseleccionarlo
  void _toggleSeatStatus(int index) {
    setState(() {
      final currentStatus = _getSeatStatus(index);
      final seatName = _getSeatName(index);

      if (currentStatus == SeatStatus.available) {
        _selectedSeats.add(seatName);
        _selectedSeatCount++;
      } else if (currentStatus == SeatStatus.selected) {
        _selectedSeats.remove(seatName);
        _selectedSeatCount--;
      }
    });
  }

  // Retorna el color correspondiente al estado del asiento
  Color _getSeatColor(SeatStatus status) {
    switch (status) {
      case SeatStatus.available:
        return Colors.white;
      case SeatStatus.occupied:
        return Colors.red;
      case SeatStatus.selected:
        return Colors.green;
    }
  }

  // ====================================================================
  // INTERFAZ DE USUARIO (UI)
  // ====================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text('Elija sus asientos', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildMovieHeader(),
            const SizedBox(height: 20),
            _buildSeatLegend(),
            const SizedBox(height: 20),

            // StreamBuilder para escuchar cambios en tiempo real de Firestore
            StreamBuilder<List<String>>(
              stream: _getOccupiedSeatsStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  print('Firebase Error: ${snapshot.error}');
                  return const Text('Error al cargar asientos.', style: TextStyle(color: Colors.red));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  if (_showTimeTimestamp != null) {
                    return const Center(child: CircularProgressIndicator(color: Colors.blue));
                  }
                  return const Text('Información de función incompleta.', style: TextStyle(color: Colors.yellow));
                }

                _occupiedSeatsFromDB = (snapshot.data ?? []).toSet();
                return _buildSeatsGrid();
              },
            ),

            const SizedBox(height: 40),
            _buildPaymentButton(),
          ],
        ),
      ),
    );
  }

  // ====================================================================
  // WIDGETS DE INTERFAZ AUXILIARES
  // ====================================================================

  // Muestra la información principal de la película
  Widget _buildMovieHeader() {
    final String? imageUrl = widget.movie["image"] as String?;
    final String formattedShowTime = DateFormat('EEE, d MMM yyyy HH:mm').format(_currentShowTime);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8.0),
          child: imageUrl != null && imageUrl.startsWith('http')
              ? Image.network(imageUrl, height: 150, width: 100, fit: BoxFit.cover)
              : Image.asset(widget.movie["image"] ?? 'assets/images/placeholder.png', height: 150, width: 100, fit: BoxFit.cover),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.movie["title"]?.toString() ?? "", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _buildMovieInfoRow(Icons.theaters, widget.movie["description"]?.toString() ?? "en busca de aventuras"),
              _buildMovieInfoRow(Icons.place, 'Cineplus+: Sala 8'),
              _buildMovieInfoRow(Icons.calendar_today, formattedShowTime),
              _buildMovieInfoRow(Icons.videocam, 'Subtitulada'),
              const SizedBox(height: 10),
              _buildQuantitySelector(),
            ],
          ),
        ),
      ],
    );
  }

  // Crea una fila informativa con ícono y texto
  Widget _buildMovieInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white70, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 14))),
        ],
      ),
    );
  }

  // Muestra el contador de asientos seleccionados
  Widget _buildQuantitySelector() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildQuantityButton(Icons.remove, Colors.red, _selectedSeatCount > 0),
          const SizedBox(width: 10),
          Text('$_selectedSeatCount', style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(width: 10),
          _buildQuantityButton(Icons.add, Colors.green, true),
        ],
      ),
    );
  }

  // Crea los botones de + y - del selector
  Widget _buildQuantityButton(IconData icon, Color color, bool isEnabled) {
    return GestureDetector(
      onTap: isEnabled ? () {} : null,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isEnabled ? color : Colors.grey[700],
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }

  // Muestra los indicadores de colores de los asientos
  Widget _buildSeatLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem(Colors.white, 'Disponible', const Icon(Icons.radio_button_unchecked, color: Colors.white, size: 12)),
        _buildLegendItem(Colors.red, 'Ocupado', const Icon(Icons.radio_button_unchecked, color: Colors.red, size: 12)),
        _buildLegendItem(Colors.green, 'Seleccionado', const Icon(Icons.radio_button_checked, color: Colors.green, size: 12)),
      ],
    );
  }

  // Crea un ítem de leyenda de asiento
  Widget _buildLegendItem(Color color, String text, Widget icon) {
    return Row(
      children: [
        icon,
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.white)),
      ],
    );
  }

  // Genera la cuadrícula de asientos del cine
  Widget _buildSeatsGrid() {
    return Column(
      children: [
        _buildScreenIndicator(),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 9,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.8,
          ),
          itemCount: 50,
          itemBuilder: (context, index) {
            final seatStatus = _getSeatStatus(index);
            final seatColor = _getSeatColor(seatStatus);
            return GestureDetector(
              onTap: seatStatus != SeatStatus.occupied ? () => _toggleSeatStatus(index) : null,
              child: Image.asset('assets/images/silla.png', color: seatColor),
            );
          },
        ),
      ],
    );
  }

  // Muestra el indicador de pantalla del cine
  Widget _buildScreenIndicator() {
    return Container(
      width: double.infinity,
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0xFF006FFF),
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      alignment: Alignment.center,
      child: const Text('Pantalla', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }

  // Botón final de pago con el total calculado
  Widget _buildPaymentButton() {
    return ElevatedButton(
      onPressed: _selectedSeatCount > 0 ? () => _saveTicketAndNavigate() : null,
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: _selectedSeatCount > 0 ? const Color(0xFF006FFF) : Colors.grey,
        padding: const EdgeInsets.symmetric(vertical: 15),
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        "PAGAR ${(_selectedSeatCount * _ticketPrice).toStringAsFixed(0)} COP",
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}
