import 'package:flutter/material.dart';

import '../models/miembro.dart';
import '../services/database_helper.dart';
import '../components/tarjeta_balance.dart';
import '../components/item_movimiento.dart';
import 'agregar_gasto_screen.dart';
import 'liquidar_deuda_screen.dart';

class DetalleGrupoScreen extends StatefulWidget {
  final Miembro miembro;

  const DetalleGrupoScreen({super.key, required this.miembro});

  @override
  State<DetalleGrupoScreen> createState() => _DetalleGrupoScreenState();
}

class _DetalleGrupoScreenState extends State<DetalleGrupoScreen> {
  String _filtroActual = 'PRESTAMO'; // 'PRESTAMO' o 'PAGO'
  List<Map<String, dynamic>> _movimientos = [];
  double _prestado = 0.0;
  double _pagado = 0.0;
  late Miembro _miembroActual;

  @override
  void initState() {
    super.initState();
    _miembroActual = widget.miembro;
    _prestado = widget.miembro.totalPrestado;
    _pagado = widget.miembro.totalPagado;
    _actualizarPantalla();
  }

  Future<void> _actualizarPantalla() async {
    final id = widget.miembro.id!;
    final lista = await DatabaseHelper.instance.obtenerMovimientosPorMiembro(
      id,
      _filtroActual,
    );
    final todos = await DatabaseHelper.instance.obtenerMiembrosConBalance();
    final actualizado = todos.firstWhere((m) => m.id == id);

    if (!mounted) return;
    setState(() {
      _movimientos = lista;
      _miembroActual = actualizado;
      _prestado = actualizado.totalPrestado;
      _pagado = actualizado.totalPagado;
    });
  }

  String _formatearFecha(String fechaRaw) {
    final soloFecha = fechaRaw.split('T').first.split(' ').first;
    final partes = soloFecha.split('-');
    if (partes.length == 3) {
      return '${partes[2]}/${partes[1]}/${partes[0]}'; // Ejemplo: 26/11/2026
    }
    return soloFecha;
  }

  // Ruta animada reutilizable con deslizamiento suave y desvanecimiento
    Route _crearRutaAnimada(Widget pantalla) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (context, animation, secondaryAnimation) => pantalla,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curva = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.90, end: 1.0).animate(curva),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 0.12),
                end: Offset.zero,
              ).animate(curva),
              child: child,
            ),
          ),
        );
      },
    );
  }

  // Función "Recordatorio Sin Vergüenza"
  void _enviarRecordatorioAmigable(double restante) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recordatorio "Sin Vergüenza"'),
        content: Text(
          'Mensaje listo para enviar a ${_miembroActual.nombre}:\n\n'
          '"¡Hola ${_miembroActual.nombre}! Te comparto el resumen de nuestro grupo (${_miembroActual.grupo}) en CuentasClaras: queda un saldo pendiente de S/ ${restante.toStringAsFixed(2)}. ¡Avísame cuando puedas transferirlo!"',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Recordatorio amigable generado con éxito'),
                ),
              );
            },
            child: const Text('Listo'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final restante = _prestado - _pagado;
    const Color azulInstitucional = Color(0xFF2E5984);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Volver',
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Detalles de transacción'),
        actions: [
          if (restante > 0)
            IconButton(
              icon: const Icon(Icons.notifications_active_outlined),
              tooltip: 'Recordatorio sin vergüenza',
              onPressed: () => _enviarRecordatorioAmigable(restante),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Cabecera con Avatar circular y Nombre
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: azulInstitucional,
                      child: Text(
                        _miembroActual.inicial,
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _miembroActual.nombre,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _miembroActual.grupo,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Tarjeta de indicadores interactivos con animación
                TarjetaBalance(
                  prestado: _prestado,
                  pagado: _pagado,
                  restante: restante,
                  onTapPrestado: () async {
                    await Navigator.push(
                      context,
                      _crearRutaAnimada(
                        AgregarGastoScreen(
                          miembroId: _miembroActual.id!,
                          esPago: false,
                        ),
                      ),
                    );
                    _actualizarPantalla();
                  },
                  onTapPagado: () async {
                    await Navigator.push(
                      context,
                      _crearRutaAnimada(
                        AgregarGastoScreen(
                          miembroId: _miembroActual.id!,
                          esPago: true,
                        ),
                      ),
                    );
                    _actualizarPantalla();
                  },
                  onTapRestante: () async {
                    await Navigator.push(
                      context,
                      _crearRutaAnimada(
                        LiquidarDeudaScreen(
                          miembro: _miembroActual,
                          restante: restante,
                        ),
                      ),
                    );
                    _actualizarPantalla();
                  },
                ),
                const SizedBox(height: 20),

                const Text(
                  'Detalles',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                // Filtros limpios: Préstamos | Pagos
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Préstamos'),
                      selected: _filtroActual == 'PRESTAMO',
                      onSelected: (_) {
                        setState(() => _filtroActual = 'PRESTAMO');
                        _actualizarPantalla();
                      },
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('Pagos'),
                      selected: _filtroActual == 'PAGO',
                      onSelected: (_) {
                        setState(() => _filtroActual = 'PAGO');
                        _actualizarPantalla();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Lista de movimientos desde SQLite
                if (_movimientos.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: Center(
                      child: Text(
                        _filtroActual == 'PRESTAMO'
                            ? 'No hay gastos registrados.'
                            : 'Aún no hay pagos registrados.',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  ..._movimientos.map(
                    (mov) => ItemMovimiento(
                      descripcion: mov['descripcion'],
                      monto: (mov['monto'] as num).toDouble(),
                      fecha: _formatearFecha(mov['fecha'].toString()),
                      esPrestamo: mov['tipo'] == 'PRESTAMO',
                      onEliminar: () async {
                        await DatabaseHelper.instance.eliminarMovimiento(
                          mov['id'],
                        );
                        _actualizarPantalla();
                      },
                    ),
                  ),
              ],
            ),
          ),

          // Barra inferior
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Botón Agregar gasto / préstamo
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: azulInstitucional,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        _crearRutaAnimada(
                          AgregarGastoScreen(
                            miembroId: _miembroActual.id!,
                            esPago: false,
                          ),
                        ),
                      );
                      _actualizarPantalla();
                    },
                    child: const Text(
                      'Agregar gasto / préstamo',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // 2. Botón Volver a CuentasClaras (Navigator.pop) debajo
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: azulInstitucional,
                      backgroundColor: azulInstitucional.withValues(
                        alpha: 0.06,
                      ),
                      side: const BorderSide(
                        color: azulInstitucional,
                        width: 1.5,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text(
                      'Volver a CuentasClaras',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // 3. Fila inferior: Restante + Pagar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Restante',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                        Text(
                          'S/ ${restante.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: azulInstitucional,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 36,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          _crearRutaAnimada(
                            AgregarGastoScreen(
                              miembroId: _miembroActual.id!,
                              esPago: true,
                            ),
                          ),
                        );
                        _actualizarPantalla();
                      },
                      child: const Text(
                        'Pagar',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
