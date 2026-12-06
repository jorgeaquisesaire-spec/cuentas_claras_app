import 'package:flutter/material.dart';

import '../models/gasto.dart';
import '../models/pago.dart';
import '../services/backend_api_service.dart';
import '../services/database_helper.dart';

class AgregarGastoScreen extends StatefulWidget {
  final int miembroId;
  final bool esPago;

  const AgregarGastoScreen({
    super.key,
    required this.miembroId,
    required this.esPago,
  });

  @override
  State<AgregarGastoScreen> createState() => _AgregarGastoScreenState();
}

class _AgregarGastoScreenState extends State<AgregarGastoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _montoController = TextEditingController();
  int _personas = 2;
  bool _dividirEnPartesIguales = true;
  String _metodoPago = 'Yape';

  @override
  void dispose() {
    _descripcionController.dispose();
    _montoController.dispose();
    super.dispose();
  }

  String _obtenerFechaHoy() {
    final ahora = DateTime.now();
    final dia = ahora.day.toString().padLeft(2, '0');
    final mes = ahora.month.toString().padLeft(2, '0');
    return '$dia/$mes/${ahora.year}';
  }

  Future<void> _guardarRegistro() async {
    if (!_formKey.currentState!.validate()) return;

    final descripcion = _descripcionController.text.trim();
    final montoTotal = double.parse(_montoController.text.replaceAll(',', '.'));
    final fecha = _obtenerFechaHoy();

    if (widget.esPago) {
      final nuevoPago = Pago(
        miembroId: widget.miembroId,
        descripcion: descripcion.isEmpty ? 'Abono de deuda' : descripcion,
        monto: montoTotal,
        fecha: fecha,
        metodoPago: _metodoPago,
      );
      await DatabaseHelper.instance.insertarMovimiento(nuevoPago);

      try {
        await BackendApiService.registrarGasto({
          'grupo_id': widget.miembroId,
          'descripcion': nuevoPago.descripcion,
          'monto': nuevoPago.monto,
          'pagado_por': 'Pago ($_metodoPago)',
          'fecha': fecha,
        });
      } catch (e) {
        debugPrint('Sin conexión al backend (Pago guardado localmente): $e');
      }
    } else {
      final gastoTemporal = Gasto(
        miembroId: widget.miembroId,
        descripcion: descripcion,
        monto: montoTotal,
        fecha: fecha,
        cantidadPersonas: _dividirEnPartesIguales ? _personas : 1,
      );

      final montoFinal = gastoTemporal.calcularParteIndividual();
      final detalleTexto = _dividirEnPartesIguales
          ? '$descripcion (1/$_personas de S/ ${montoTotal.toStringAsFixed(2)})'
          : descripcion;

      final gastoGuardar = Gasto(
        miembroId: widget.miembroId,
        descripcion: detalleTexto,
        monto: montoFinal,
        fecha: fecha,
        cantidadPersonas: _personas,
      );
      await DatabaseHelper.instance.insertarMovimiento(gastoGuardar);

      try {
        await BackendApiService.registrarGasto({
          'grupo_id': widget.miembroId,
          'descripcion': detalleTexto,
          'monto': montoFinal,
          'pagado_por': 'Miembro ${widget.miembroId}',
          'fecha': fecha,
        });
      } catch (e) {
        debugPrint('Sin conexión al backend (Gasto guardado localmente): $e');
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.esPago
              ? 'Pago registrado correctamente'
              : 'Gasto dividido y guardado',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final montoIngresado =
        double.tryParse(_montoController.text.replaceAll(',', '.')) ?? 0.0;
    final partePorPersona = _dividirEnPartesIguales && _personas > 0
        ? montoIngresado / _personas
        : montoIngresado;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.esPago ? 'Registrar Pago' : 'Nuevo Gasto Compartido',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _descripcionController,
              decoration: InputDecoration(
                labelText: widget.esPago
                    ? 'Nota del pago (opcional)'
                    : 'Concepto del gasto',
                hintText: widget.esPago
                    ? 'Ej. Pago de luz y cena'
                    : 'Ej. Recibo de luz, Menú, Pasajes',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.description_outlined),
              ),
              validator: (valor) {
                if (!widget.esPago && (valor == null || valor.trim().isEmpty)) {
                  return 'Ingresa el concepto del gasto';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _montoController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: widget.esPago
                    ? 'Monto pagado (S/)'
                    : 'Monto total del ticket (S/)',
                hintText: '0.00',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.payments_outlined),
              ),
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return 'Ingresa un monto';
                }
                final numero = double.tryParse(valor.replaceAll(',', '.'));
                if (numero == null || numero <= 0) {
                  return 'Ingresa un monto válido mayor a 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            if (!widget.esPago) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dividir gasto en partes iguales'),
                subtitle: const Text(
                  'Calcula automáticamente lo que le toca pagar',
                ),
                value: _dividirEnPartesIguales,
                onChanged: (val) =>
                    setState(() => _dividirEnPartesIguales = val),
              ),
              if (_dividirEnPartesIguales)
                Card(
                  color: const Color(0xFFF0EEF5),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('¿Entre cuántas personas?'),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: _personas > 2
                                      ? () => setState(() => _personas--)
                                      : null,
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text(
                                  '$_personas',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => setState(() => _personas++),
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Le corresponde pagar:'),
                            Text(
                              'S/ ${partePorPersona.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E437A),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ] else ...[
              const Text(
                'Método de pago utilizado:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['Yape', 'Plin', 'Efectivo', 'Transferencia']
                    .map(
                      (metodo) => ChoiceChip(
                        label: Text(metodo),
                        selected: _metodoPago == metodo,
                        onSelected: (_) => setState(() => _metodoPago = metodo),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1E437A),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: _guardarRegistro,
                icon: const Icon(Icons.save_outlined, size: 18),
                label: Text(
                  widget.esPago ? 'Confirmar Pago' : 'Guardar Gasto',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1E437A),
                  backgroundColor: const Color(0xFF1E437A)
                      .withValues(alpha: 0.06),
                  side: const BorderSide(color: Color(0xFF1E437A), width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text(
                  'Volver a Detalles',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
