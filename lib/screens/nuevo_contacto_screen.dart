import 'package:flutter/material.dart';

import '../models/miembro.dart';
import '../services/database_helper.dart';

class NuevoContactoScreen extends StatefulWidget {
  const NuevoContactoScreen({super.key});

  @override
  State<NuevoContactoScreen> createState() => _NuevoContactoScreenState();
}

class _NuevoContactoScreenState extends State<NuevoContactoScreen> {
  final _nombreController = TextEditingController();
  final _grupoController = TextEditingController(text: 'Depa / Viaje');

  @override
  void dispose() {
    _nombreController.dispose();
    _grupoController.dispose();
    super.dispose();
  }

  Future<void> _guardarYRegresar() async {
    final nombre = _nombreController.text.trim();
    final grupo = _grupoController.text.trim();

    if (nombre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingresa el nombre del amigo')),
      );
      return;
    }

    await DatabaseHelper.instance.insertarMiembro(
      Miembro(nombre: nombre, grupo: grupo.isEmpty ? 'General' : grupo),
    );

    if (!mounted) return;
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
          onPressed: () => Navigator.pop(context, false),
        ),
        title: const Text(
          'Registrar Nuevo Amigo',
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
              padding: const EdgeInsets.all(20),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Datos del integrante',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nombreController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Nombre completo',
                      hintText: 'Ej. Carlos Mendoza',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _grupoController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Grupo o motivo del gasto',
                      hintText: 'Ej. Viaje a Mejía / Alquiler',
                      prefixIcon: const Icon(Icons.group_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: _guardarYRegresar,
              style: FilledButton.styleFrom(
                backgroundColor: azulPrimario,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text(
                'Guardar Contacto',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey.shade700,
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
