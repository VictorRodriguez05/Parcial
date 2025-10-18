import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../router/app_router.dart';

// Clase para formatear automáticamente el campo de expiración MM/AA
class CardExpirationFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    // Elimina cualquier barra existente para trabajar solo con dígitos
    var text = newValue.text.replaceAll('/', '');

    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }

    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      // Inserta '/' después del segundo dígito si no es el final de la cadena
      if (i == 1 && i != text.length - 1) {
        buffer.write('/');
      }
    }

    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      // Mueve el cursor al final del texto
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

// Pantalla principal de pago (Checkout)
class CheckoutScreen extends StatefulWidget {
  final Map<String, dynamic> arguments;

  const CheckoutScreen({super.key, required this.arguments});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // Llave global para el formulario
  final _formKey = GlobalKey<FormState>();

  // Controladores de texto
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryDateController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  // Función para procesar el pago y navegar al ticket
  void _processPayment(Map<String, dynamic> arguments) {
    if (_formKey.currentState!.validate()) {
      // Si los campos son válidos, realiza la navegación
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRouter.ticket,
            (Route<dynamic> route) => route.isFirst,
        arguments: arguments,
      );
    } else {
      // Muestra un mensaje si faltan datos
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
          Text('Por favor, completa todos los datos de pago para continuar.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // Liberar los controladores al cerrar la pantalla
  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  // Construye un campo de texto validado
  Widget _buildValidatedTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required TextInputType keyboardType,
    required String? Function(String?) validator,
    List<TextInputFormatter>? inputFormatters,
    bool obscureText = false,
    int? maxLength,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        obscureText: obscureText,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          counterText: "",
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 12),
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
          prefixIcon: Icon(icon, color: Colors.white70, size: 20),
        ),
        validator: validator,
      ),
    );
  }

  // Construye una fila del resumen de compra
  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isTotal ? Colors.yellow : Colors.white70,
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Construye la tarjeta de resumen de compra
  Widget _buildSummaryCard(Map<String, dynamic> movie, String seatsList,
      int seatsCount, String formattedPrice, DateTime showTime) {
    final String formattedTime = DateFormat('h:mm a').format(showTime);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryRow("Película:", movie['title'] ?? "N/A"),
          _buildSummaryRow("Hora Función:", formattedTime),
          const Divider(color: Colors.white10, height: 20),
          _buildSummaryRow("Asientos:", seatsList),
          _buildSummaryRow("Cantidad:", "$seatsCount Tiquetes"),
          const Divider(color: Colors.white10, height: 20),
          _buildSummaryRow("Total a Pagar:", "${formattedPrice} COP",
              isTotal: true),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Extrae los argumentos recibidos
    final Map<String, dynamic> movie =
    widget.arguments['movie'] as Map<String, dynamic>;
    final List<String> seats = widget.arguments['seats'] as List<String>;
    final double totalPrice = widget.arguments['price'] as double;
    final DateTime showTime = widget.arguments['showTime'] as DateTime;

    final String formattedPrice = totalPrice.toStringAsFixed(0);
    final String seatsList = seats.join(', ');

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text(
          "Finalizar Pago",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Muestra el resumen de la compra
            _buildSummaryCard(
                movie, seatsList, seats.length, formattedPrice, showTime),
            const SizedBox(height: 30),

            // Sección de información de pago
            const Text(
              "Información de Pago",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            // Formulario de pago
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Campo para el número de tarjeta
                  _buildValidatedTextField(
                    controller: _cardNumberController,
                    hint: "Número de tarjeta",
                    icon: Icons.credit_card,
                    keyboardType: TextInputType.number,
                    maxLength: 16,
                    validator: (value) {
                      if (value == null || value.isEmpty || value.length < 16) {
                        return 'Ingresa 16 dígitos.';
                      }
                      return null;
                    },
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      // Campo para la fecha de expiración
                      Expanded(
                        child: _buildValidatedTextField(
                          controller: _expiryDateController,
                          hint: "MM/AA",
                          icon: Icons.calendar_today,
                          keyboardType: TextInputType.datetime,
                          maxLength: 5,
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty ||
                                value.length < 5 ||
                                !value.contains('/')) {
                              return 'Formato MM/AA.';
                            }
                            try {
                              final month = int.parse(value.substring(0, 2));
                              if (month < 1 || month > 12) {
                                return 'Mes inválido.';
                              }
                            } catch (e) {
                              return 'Mes inválido.';
                            }
                            return null;
                          },
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                            CardExpirationFormatter(),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Campo para el código CVV
                      Expanded(
                        child: _buildValidatedTextField(
                          controller: _cvvController,
                          hint: "CVV",
                          icon: Icons.lock,
                          keyboardType: TextInputType.number,
                          obscureText: true,
                          maxLength: 4,
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty ||
                                value.length < 3) {
                              return '3 o 4 dígitos.';
                            }
                            return null;
                          },
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Botón para confirmar el pago
            ElevatedButton(
              onPressed: () => _processPayment(widget.arguments),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF006FFF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 5,
              ),
              child: Text(
                "PAGAR ${formattedPrice} COP",
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
