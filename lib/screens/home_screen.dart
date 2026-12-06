import 'package:flutter/material.dart';

import '../models/miembro.dart';
import '../services/database_helper.dart';
import '../services/divisas_api_service.dart';
import 'detalle_grupo_screen.dart';
import 'editar_contacto_screen.dart';
import 'eliminar_contacto_screen.dart';
import 'lista_detalles_screen.dart';
import 'nuevo_contacto_screen.dart';
import 'visualizar_contacto_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Miembro> _miembros = [];
  bool _cargando = true;
  double? _tasaUsd;
  bool _cargandoApi = true;

  @override
  void initState() {
    super.initState();
    _cargarDatosIniciales();
  }

  Future<void> _cargarDatosIniciales() async {
    final lista = await DatabaseHelper.instance.obtenerMiembrosConBalance();
    final tasas = await DivisasApiService().obtenerTasasCambio();
    if (!mounted) return;
    setState(() {
      _miembros = lista;
      _tasaUsd = tasas['USD'];
      _cargando = false;
      _cargandoApi = false;
    });
  }

  Future<void> _irANuevoContacto() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NuevoContactoScreen()),
    );
    _cargarDatosIniciales(); // <-- Recarga SIEMPRE al volver
  }

  // 2. Navigator.push -> DetalleGrupoScreen
  Future<void> _irADetalle(Miembro miembro) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetalleGrupoScreen(miembro: miembro),
      ),
    );
    _cargarDatosIniciales();
  }

  // 3. Navigator.push -> VisualizarContactoScreen
  Future<void> _irAVisualizar(Miembro miembro) async {
    final actualizado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => VisualizarContactoScreen(miembro: miembro),
      ),
    );
    if (actualizado == true) _cargarDatosIniciales();
  }

  // 4. Navigator.push -> EditarContactoScreen
  Future<void> _irAEditar(Miembro miembro) async {
    final actualizado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditarContactoScreen(miembro: miembro),
      ),
    );
    if (actualizado == true) _cargarDatosIniciales();
  }

  // 5. Navigator.push -> EliminarContactoScreen
  Future<void> _irAEliminar(Miembro miembro) async {
    final eliminado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EliminarContactoScreen(miembro: miembro),
      ),
    );
    if (eliminado == true) {
      _cargarDatosIniciales();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${miembro.nombre} fue eliminado correctamente'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color azulPrimario = Color(0xFF1E437A);
    const Color azulSecundario = Color(0xFF2D5F9E);

    final totalPorCobrar = _miembros.fold<double>(
      0,
      (suma, item) => suma + item.restante,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            const SizedBox(
              height: 42,
              width: 42,
              child: CustomPaint(painter: _LogoCuentasClarasPainter()),
            ),
            const SizedBox(width: 10),
            const Text(
              'CuentasClaras',
              style: TextStyle(
                color: azulPrimario,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tarjeta superior en Soles (Mollendo, Perú)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [azulPrimario, azulSecundario],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: azulPrimario.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            totalPorCobrar >= 0
                                ? 'Total por cobrar al grupo'
                                : 'Saldo a favor del grupo',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Moneda: S/ (PEN)',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'S/ ${totalPorCobrar.abs().toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _cargandoApi
                            ? 'Consultando tipo de cambio...'
                            : _tasaUsd != null
                            ? '≈ \$ ${(totalPorCobrar.abs() * _tasaUsd!).toStringAsFixed(2)} USD (Tasa: $_tasaUsd)'
                            : 'Tipo de cambio no disponible',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Divider(color: Colors.white24, height: 1),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Contactos activos: ${_miembros.length}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const Text(
                            'Mollendo, Perú • S/',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Botones principales de navegación
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _irANuevoContacto,
                          style: FilledButton.styleFrom(
                            backgroundColor: azulPrimario,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.person_add_alt_1, size: 20),
                          label: const Text(
                            'Nuevo Amigo',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ListaDetallesScreen(),
                              ),
                            );
                            _cargarDatosIniciales();
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: azulPrimario,
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                              color: azulPrimario,
                              width: 1.5,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(
                            Icons.receipt_long_rounded,
                            size: 20,
                          ),
                          label: const Text(
                            'Ver Detalles',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(18, 18, 16, 10),
                  child: Text(
                    'Tus cuentas compartidas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                // Lista de contactos con Visualizar, Editar y Eliminar por usuario
                Expanded(
                  child: _miembros.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: azulPrimario.withValues(alpha: 0.08),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.people_outline_rounded,
                                    size: 48,
                                    color: azulPrimario,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'No tienes contactos aún',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Toca el botón "Nuevo Amigo" arriba para abrir el formulario de registro.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemCount: _miembros.length,
                          itemBuilder: (context, index) {
                            final miembro = _miembros[index];
                            return Card(
                              elevation: 0,
                              color: Colors.white,
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color: Colors.grey.withValues(alpha: 0.15),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  10,
                                  6,
                                  10,
                                ),
                                child: Row(
                                  children: [
                                    // Tocar el nombre/saldo abre DetalleGrupoScreen
                                    Expanded(
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(12),
                                        onTap: () => _irADetalle(miembro),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 20,
                                              backgroundColor: azulPrimario
                                                  .withValues(alpha: 0.12),
                                              child: Text(
                                                miembro.inicial,
                                                style: const TextStyle(
                                                  color: azulPrimario,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    miembro.nombre,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 14,
                                                      color: Color(0xFF1E293B),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    miembro.grupo,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color:
                                                          Colors.grey.shade600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  miembro.restante > 0
                                                      ? 'Por cobrar'
                                                      : miembro.restante < 0
                                                      ? 'A favor'
                                                      : 'Al día',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w500,
                                                    color: miembro.restante > 0
                                                        ? Colors.red.shade600
                                                        : Colors.green.shade600,
                                                  ),
                                                ),
                                                Text(
                                                  'S/ ${miembro.restante.abs().toStringAsFixed(2)}',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                    color: miembro.restante > 0
                                                        ? Colors.red.shade700
                                                        : Colors.green.shade700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Container(
                                      height: 26,
                                      width: 1,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      color: Colors.grey.withValues(alpha: 0.2),
                                    ),
                                    // Ícono Visualizar
                                    IconButton(
                                      icon: const Icon(
                                        Icons.visibility_outlined,
                                        color: azulPrimario,
                                        size: 19,
                                      ),
                                      tooltip: 'Visualizar usuario',
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                      padding: EdgeInsets.zero,
                                      onPressed: () => _irAVisualizar(miembro),
                                    ),
                                    // Ícono Editar
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit_outlined,
                                        color: Colors.amber.shade800,
                                        size: 19,
                                      ),
                                      tooltip: 'Editar usuario',
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                      padding: EdgeInsets.zero,
                                      onPressed: () => _irAEditar(miembro),
                                    ),
                                    // Ícono Eliminar
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        color: Colors.red.shade600,
                                        size: 19,
                                      ),
                                      tooltip: 'Eliminar usuario',
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                      padding: EdgeInsets.zero,
                                      onPressed: () => _irAEliminar(miembro),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _LogoCuentasClarasPainter extends CustomPainter {
  const _LogoCuentasClarasPainter();
  @override
  void paint(Canvas canvas, Size size) {
    const Color azulLogo = Color(0xFF15386B);
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w / 2, h / 2);
    // 1. Anillo exterior
    final Paint ringPaint = Paint()
      ..color = azulLogo
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055;
    canvas.drawCircle(center, w * 0.45, ringPaint);
    // Recortamos dentro del círculo para las figuras centrales
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: w * 0.42)),
    );
    final Paint fillPaint = Paint()
      ..color = azulLogo
      ..style = PaintingStyle.fill;
    // 2. Media luna pequeña izquierda (lado izquierdo del isotipo)
    final Path leftCrescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(
        Rect.fromCenter(
          center: Offset(w * 0.42, h * 0.5),
          width: w * 0.25,
          height: h * 0.30,
        ),
      ),
      Path()..addOval(
        Rect.fromCenter(
          center: Offset(w * 0.49, h * 0.5),
          width: w * 0.21,
          height: h * 0.29,
        ),
      ),
    );
    canvas.drawPath(leftCrescent, fillPaint);
    // 3. Creciente grande derecha con apertura central
    final Path rightCrescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(
        Rect.fromCenter(
          center: Offset(w * 0.48, h * 0.5),
          width: w * 0.48,
          height: h * 0.50,
        ),
      ),
      Path()..addOval(
        Rect.fromCenter(
          center: Offset(w * 0.40, h * 0.5),
          width: w * 0.44,
          height: h * 0.48,
        ),
      ),
    );
    // Corte horizontal en el lado derecho para replicar la apertura de la "C"
    final Path cutGap = Path()
      ..addRect(Rect.fromLTWH(w * 0.52, h * 0.445, w * 0.30, h * 0.11));
    final Path finalRightShape = Path.combine(
      PathOperation.difference,
      rightCrescent,
      cutGap,
    );
    canvas.drawPath(finalRightShape, fillPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
