import 'package:flutter/material.dart';

class ItemMovimiento extends StatelessWidget {
  final String descripcion;
  final double monto;
  final String fecha;
  final bool esPrestamo;
  final VoidCallback onEliminar;

  const ItemMovimiento({
    super.key,
    required this.descripcion,
    required this.monto,
    required this.fecha,
    required this.esPrestamo,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final colorTema =
        esPrestamo ? const Color(0xFF5C4B7D) : Colors.teal.shade700;

    return Card(
      elevation: 0,
      color: const Color(0xFFF0EEF5),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: colorTema,
          child: Icon(
            esPrestamo ? Icons.receipt_long : Icons.check_circle_outline,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          descripcion,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Text(
          'S/ ${monto.toStringAsFixed(2)}',
          style: TextStyle(
            color: colorTema,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              fecha,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
            const SizedBox(width: 4),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
              onPressed: onEliminar,
              tooltip: 'Eliminar registro',
            ),
          ],
        ),
      ),
    );
  }
}
