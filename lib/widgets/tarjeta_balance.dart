import 'package:flutter/material.dart';

class TarjetaBalance extends StatelessWidget {
  final double prestado;
  final double pagado;
  final double restante;
  final VoidCallback? onTapPrestado;
  final VoidCallback? onTapPagado;
  final VoidCallback? onTapRestante;

  const TarjetaBalance({
    super.key,
    required this.prestado,
    required this.pagado,
    required this.restante,
    this.onTapPrestado,
    this.onTapPagado,
    this.onTapRestante,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: _columnaIndicador(
                  icono: Icons.volunteer_activism_outlined,
                  etiqueta: 'Prestado',
                  monto: prestado,
                  color: const Color(0xFF1E437A),
                  onTap: onTapPrestado,
                ),
              ),
              Container(height: 40, width: 1, color: Colors.grey.shade300),
              Expanded(
                child: _columnaIndicador(
                  icono: Icons.savings_outlined,
                  etiqueta: 'Pagado',
                  monto: pagado,
                  color: Colors.teal.shade700,
                  onTap: onTapPagado,
                ),
              ),
              Container(height: 40, width: 1, color: Colors.grey.shade300),
              Expanded(
                child: _columnaIndicador(
                  icono: Icons.account_balance_wallet_outlined,
                  etiqueta: 'Restante',
                  monto: restante,
                  color: restante > 0 ? Colors.red.shade700 : Colors.green.shade700,
                  onTap: onTapRestante,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _columnaIndicador({
    required IconData icono,
    required String etiqueta,
    required double monto,
    required Color color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              etiqueta,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 2),
            Text(
              'S/ ${monto.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
