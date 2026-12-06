import 'package:flutter/material.dart';

import '../models/miembro.dart';
import '../services/database_helper.dart';
import 'editar_contacto_screen.dart';

class VisualizarContactoScreen extends StatefulWidget {
  final Miembro miembro;

  const VisualizarContactoScreen({super.key, required this.miembro});

  @override
  State<VisualizarContactoScreen> createState() =>
      _VisualizarContactoScreenState();
}

class _VisualizarContactoScreenState extends State<VisualizarContactoScreen> {
  late Miembro _miembroActual;
  bool _huboCambios = false;

  @override
  void initState() {
    super.initState();
    _miembroActual = widget.miembro;
  }

  Future<void> _recargarContacto() async {
    final lista = await DatabaseHelper.instance.obtenerMiembrosConBalance();
    final encontrado = lista.where((m) => m.id == _miembroActual.id).toList();
    if (encontrado.isNotEmpty && mounted) {
      setState(() {
        _miembroActual = encontrado.first;
        _huboCambios = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color azulPrimario = Color(0xFF1E437A);

    final estadoTexto = _miembroActual.restante > 0
        ? 'Por cobrar'
        : _miembroActual.restante < 0
        ? 'Saldo a favor'
        : 'Al día';

    final estadoColor = _miembroActual.restante > 0
        ? Colors.red.shade700
        : Colors.green.shade700;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: azulPrimario),
          tooltip: 'Volver',
          onPressed: () => Navigator.pop(context, _huboCambios),
        ),
        title: const Text(
          'Visualizar Usuario',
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
              padding: const EdgeInsets.all(22),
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
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: azulPrimario.withValues(alpha: 0.12),
                    child: Text(
                      _miembroActual.inicial,
                      style: const TextStyle(
                        color: azulPrimario,
                        fontWeight: FontWeight.bold,
                        fontSize: 28,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _miembroActual.nombre,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.folder_outlined,
                        size: 16,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _miembroActual.grupo,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _columnaDato(
                        'Prestado',
                        'S/ ${_miembroActual.totalPrestado.toStringAsFixed(2)}',
                        Colors.green.shade700,
                      ),
                      _columnaDato(
                        'Pagado',
                        'S/ ${_miembroActual.totalPagado.toStringAsFixed(2)}',
                        Colors.green.shade700,
                      ),
                      _columnaDato(
                        estadoTexto,
                        'S/ ${_miembroActual.restante.abs().toStringAsFixed(2)}',
                        estadoColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),

            // Botón para ir a Editar (Navigator.push) y refrescar al volver
            FilledButton.icon(
              onPressed: () async {
                final actualizado = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        EditarContactoScreen(miembro: _miembroActual),
                  ),
                );
                if (actualizado == true) {
                  await _recargarContacto();
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: azulPrimario,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.edit_outlined),
              label: const Text(
                'Editar Datos',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),

            // Botón explícito de Navigator.pop
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, _huboCambios),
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
                'Volver al Inicio',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _columnaDato(String etiqueta, String valor, Color colorValor) {
    return Column(
      children: [
        Text(
          etiqueta,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Text(
          valor,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: colorValor,
          ),
        ),
      ],
    );
  }
}
