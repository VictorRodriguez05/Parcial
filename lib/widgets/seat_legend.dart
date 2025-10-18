import 'package:flutter/material.dart';


class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});


  Widget _dot(Color c) => Container(width: 12, height: 12, decoration: BoxDecoration(color: c, shape: BoxShape.circle));


  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _dot(cs.primary), const SizedBox(width: 6), const Text('Seleccionado'),
        const SizedBox(width: 16),
        _dot(Colors.white), const SizedBox(width: 6), const Text('Disponible'),
        const SizedBox(width: 16),
        _dot(Colors.grey), const SizedBox(width: 6), const Text('Ocupado'),
      ],
    );
  }
}