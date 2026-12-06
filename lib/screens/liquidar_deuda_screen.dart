import 'package:flutter/material.dart';

import '../models/miembro.dart';
import '../models/pago.dart';
import '../services/database_helper.dart';

class LiquidarDeudaScreen extends StatefulWidget {
  final Miembro miembro;
  final double restante;

  const LiquidarDeudaScreen({
    super.key,
    required this.miembro,
    required this.restante,
  });

  @override
  State<LiquidarDeudaScreen> createState() => _LiquidarDeudaScreenState();
}

class _LiquidarDeudaScreenState extends State<LiquidarDeudaScreen> {
  int _cuotas = 1;

  Future<void> _registrarCuota(double montoCuota) async {
    final fechaLimpia = DateTime.now().toString().split(' ').first;
    await DatabaseHelper.instance.insertarMovimiento(
      Pago(
        miembroId: widget.miembro.id!,
        descripcion: _cuotas == 1
            ? 'Liquidación total de saldo'
            : 'Pago cuota (1/$_cuotas)',
        monto: montoCuota,
        fecha: fechaLimpia,
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    const Color azulInstitucional = Color(0xFF1E437A);
    final bool tieneDeuda = widget.restante > 0.009;
    final bool tieneSaldoAFavor = widget.restante < -0.009;
    final double montoAbsoluto = widget.restante.abs();
    final double montoPorCuota = montoAbsoluto / _cuotas;

    final String tituloEstado = tieneDeuda
        ? 'SALDO PENDIENTE POR COBRAR'
        : tieneSaldoAFavor
            ? 'SALDO A FAVOR DEL CONTACTO'
            : 'CUENTA AL DÍA';

    final Color colorEstado =
        tieneDeuda ? Colors.red.shade700 : Colors.green.shade700;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: azulInstitucional),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: const Text(
          'Estado de Saldo Restante',
          style: TextStyle(
            color: azulInstitucional,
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
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: tieneDeuda
                        ? Colors.red.shade50
                        : Colors.green.shade50,
                    child: Icon(
                      tieneDeuda
                          ? Icons.account_balance_wallet_rounded
                          : Icons.verified_rounded,
                      size: 32,
                      color: colorEstado,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.miembro.nombre,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.miembro.grupo,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const Divider(height: 32),
                  Text(
                    tituloEstado,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'S/ ${montoAbsoluto.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: colorEstado,
                    ),
                  ),
                  if (montoAbsoluto > 0.009) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'Calculadora de división rápida:',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [1, 2, 3, 4].map((n) {
                        final seleccionado = _cuotas == n;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Text('${n}x'),
                            selected: seleccionado,
                            onSelected: (_) => setState(() => _cuotas = n),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _cuotas == 1
                          ? 'Monto total: S/ ${montoAbsoluto.toStringAsFixed(2)}'
                          : '$_cuotas partes de S/ ${montoPorCuota.toStringAsFixed(2)} cada una',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: azulInstitucional,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Spacer(),
            if (montoAbsoluto > 0.009)
              FilledButton.icon(
                onPressed: () => _registrarCuota(montoPorCuota),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                  _cuotas == 1
                      ? 'Saldar S/ ${montoAbsoluto.toStringAsFixed(2)} ahora'
                      : 'Registrar 1 cuota de S/ ${montoPorCuota.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}
