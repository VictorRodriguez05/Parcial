import 'package:flutter/material.dart';

class SeatGrid extends StatefulWidget {
  final Set<String> occupied;
  final ValueChanged<Set<String>> onChanged;

  const SeatGrid({
    Key? key,
    required this.occupied,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<SeatGrid> createState() => _SeatGridState();
}

class _SeatGridState extends State<SeatGrid> {
  final _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    const rows = ['A','B','C','D','E','F','G','H'];
    const cols = 12;
    final seats = <String>[];
    for (final r in rows) {
      for (int c = 1; c <= cols; c++) {
        seats.add('$r$c');
      }
    }

    Color colorFor(String id) {
      if (widget.occupied.contains(id)) return Colors.grey; // ocupado
      if (_selected.contains(id)) return Theme.of(context).colorScheme.primary; // seleccionado
      return Colors.white; // disponible
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 12,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: seats.length,
      itemBuilder: (context, i) {
        final id = seats[i];
        final isBlocked = widget.occupied.contains(id);
        return InkWell(
          onTap: isBlocked
              ? null
              : () {
            setState(() {
              if (_selected.contains(id)) {
                _selected.remove(id);
              } else {
                _selected.add(id);
              }
            });
            widget.onChanged(_selected);
          },
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colorFor(id),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              id,
              style: const TextStyle(color: Colors.black),
            ),
          ),
        );
      },
    );
  }
}
