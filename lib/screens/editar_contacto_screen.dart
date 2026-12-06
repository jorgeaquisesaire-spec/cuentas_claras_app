import 'package:flutter/material.dart';

import '../models/gasto.dart';
import '../models/miembro.dart';
import '../models/pago.dart';
import '../services/database_helper.dart';

class EditarContactoScreen extends StatefulWidget {
  final Miembro miembro;

  const EditarContactoScreen({super.key, required this.miembro});

  @override
  State<EditarContactoScreen> createState() => _EditarContactoScreenState();
}

class _EditarContactoScreenState extends State<EditarContactoScreen> {
  late final TextEditingController _nombreController;
  late final TextEditingController _grupoController;
  late final TextEditingController _prestadoController;
  late final TextEditingController _pagadoController;

  double _restante = 0.0;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.miembro.nombre);
    _grupoController = TextEditingController(text: widget.miembro.grupo);
    _prestadoController = TextEditingController(
      text: widget.miembro.totalPrestado.toStringAsFixed(2),
    );
    _pagadoController = TextEditingController(
      text: widget.miembro.totalPagado.toStringAsFixed(2),
    );
    _calcularRestante();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _grupoController.dispose();
    _prestadoController.dispose();
    _pagadoController.dispose();
    super.dispose();
  }

  void _calcularRestante() {
    final prestado = double.tryParse(_prestadoController.text) ?? 0.0;
    final pagado = double.tryParse(_pagadoController.text) ?? 0.0;
    setState(() {
      _restante = prestado - pagado;
    });
  }

  Future<void> _guardarCambios() async {
    final nuevoNombre = _nombreController.text.trim();
    final nuevoGrupo = _grupoController.text.trim();
    final nuevoPrestado = double.tryParse(_prestadoController.text) ?? 0.0;
    final nuevoPagado = double.tryParse(_pagadoController.text) ?? 0.0;

    if (nuevoNombre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El nombre no puede quedar vacío')),
      );
      return;
    }

    // 1. Actualiza nombre y grupo en SQLite / Web
    await DatabaseHelper.instance.actualizarMiembro(
      widget.miembro.id!,
      nuevoNombre,
      nuevoGrupo.isEmpty ? 'General' : nuevoGrupo,
    );

    final fechaLimpia = DateTime.now().toString().split(' ')[0];

    // 2. Si cambió el monto Prestado, inserta el movimiento de ajuste
    final diferenciaPrestado = nuevoPrestado - widget.miembro.totalPrestado;
    if (diferenciaPrestado.abs() > 0.001) {
      await DatabaseHelper.instance.insertarMovimiento(
        Gasto(
          miembroId: widget.miembro.id!,
          descripcion: 'Ajuste manual de préstamo',
          monto: diferenciaPrestado,
          fecha: fechaLimpia,
        ),
      );
    }

    // 3. Si cambió el monto Pagado, inserta el movimiento de ajuste
    final diferenciaPagado = nuevoPagado - widget.miembro.totalPagado;
    if (diferenciaPagado.abs() > 0.001) {
      await DatabaseHelper.instance.insertarMovimiento(
        Pago(
          miembroId: widget.miembro.id!,
          descripcion: 'Ajuste manual de pago',
          monto: diferenciaPagado,
          fecha: fechaLimpia,
        ),
      );
    }

    if (!mounted) return;
    // NAVEGACIÓN POP regresando 'true' para actualizar la pantalla anterior
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    const Color azulPrimario = Color(0xFF1E437A);

    final String estadoTexto = _restante > 0
        ? 'Pendiente'
        : _restante < 0
        ? 'Saldo a favor'
        : 'Al día';

    final Color estadoColor = _restante > 0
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
          onPressed: () => Navigator.pop(context, false),
        ),
        title: const Text(
          'Editar Usuario',
          style: TextStyle(
            color: azulPrimario,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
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
                    'Modificar datos del contacto',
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
                      labelText: 'Grupo o motivo',
                      prefixIcon: const Icon(Icons.group_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Modificar estado de cuenta (S/)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _prestadoController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => _calcularRestante(),
                          decoration: InputDecoration(
                            labelText: 'Prestado (S/)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _pagadoController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => _calcularRestante(),
                          decoration: InputDecoration(
                            labelText: 'Pagado (S/)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7FA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Estado',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              estadoTexto,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: estadoColor,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Restante',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              'S/ ${_restante.abs().toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: estadoColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Botón Guardar -> Navigator.pop(true)
            FilledButton.icon(
              onPressed: _guardarCambios,
              style: FilledButton.styleFrom(
                backgroundColor: azulPrimario,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.save_outlined),
              label: const Text(
                'Guardar Cambios',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            // Botón Cancelar -> Navigator.pop(false)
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
                'Volver sin Guardar',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
