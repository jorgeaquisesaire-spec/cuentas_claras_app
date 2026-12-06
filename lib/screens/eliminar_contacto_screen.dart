import 'package:flutter/material.dart';

import '../models/miembro.dart';
import '../services/database_helper.dart';

class EliminarContactoScreen extends StatelessWidget {
  final Miembro miembro;

  const EliminarContactoScreen({super.key, required this.miembro});

  Future<void> _eliminarDeBaseDeDatos(BuildContext context) async {
    await DatabaseHelper.instance.eliminarMiembro(miembro.id!);

    if (!context.mounted) return;
    // NAVEGACIÓN POP devolviendo 'true' para actualizar la lista
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    const Color azulPrimario = Color(0xFF1E437A);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: azulPrimario),
          tooltip: 'Volver',
          onPressed: () => Navigator.pop(context, false),
        ),
        title: const Text(
          'Eliminar Usuario',
          style: TextStyle(
            color: azulPrimario,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.delete_forever_rounded,
                      color: Colors.red.shade600,
                      size: 44,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '¿Eliminar a ${miembro.nombre}?',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Grupo: ${miembro.grupo}\nEsta acción borrará al contacto y todo su historial de préstamos y pagos en S/.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),

            // Botón Confirmar -> Navigator.pop(true)
            FilledButton.icon(
              onPressed: () => _eliminarDeBaseDeDatos(context),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.delete_outline),
              label: const Text(
                'Sí, Eliminar Usuario',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),

            // Botón Cancelar -> Navigator.pop(false)
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: azulPrimario,
                side: const BorderSide(color: azulPrimario, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.arrow_back),
              label: const Text(
                'Cancelar y Volver',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
