import 'package:flutter/material.dart';

import '../models/miembro.dart';
import '../services/database_helper.dart';
import 'detalle_grupo_screen.dart';

class ListaDetallesScreen extends StatefulWidget {
  const ListaDetallesScreen({super.key});

  @override
  State<ListaDetallesScreen> createState() => _ListaDetallesScreenState();
}

class _ListaDetallesScreenState extends State<ListaDetallesScreen> {
  List<Miembro> _miembros = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarMiembros();
  }

  Future<void> _cargarMiembros() async {
    final lista = await DatabaseHelper.instance.obtenerMiembrosConBalance();
    if (!mounted) return;
    setState(() {
      _miembros = lista;
      _cargando = false;
    });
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
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Selecciona un Contacto',
          style: TextStyle(
            color: azulPrimario,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Flexible(
                  child: _miembros.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                            'No hay personas registradas aún.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          itemCount: _miembros.length,
                          itemBuilder: (context, index) {
                            final miembro = _miembros[index];
                            final double restante = miembro.restante;
                            final bool porCobrar = restante > 0.009;
                            final bool aFavor = restante < -0.009;

                            final String etiquetaSaldo = porCobrar
                                ? 'Por cobrar: S/ ${restante.toStringAsFixed(2)}'
                                : aFavor
                                    ? 'A favor: S/ ${restante.abs().toStringAsFixed(2)}'
                                    : 'Al día: S/ 0.00';

                            final Color colorSaldo = porCobrar
                                ? Colors.red.shade700
                                : Colors.green.shade700;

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
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: azulPrimario.withValues(
                                    alpha: 0.12,
                                  ),
                                  child: Text(
                                    miembro.inicial,
                                    style: const TextStyle(
                                      color: azulPrimario,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  miembro.nombre,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                subtitle: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${miembro.grupo} • ',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      TextSpan(
                                        text: etiquetaSaldo,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: colorSaldo,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                  color: azulPrimario,
                                ),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          DetalleGrupoScreen(miembro: miembro),
                                    ),
                                  );
                                  _cargarMiembros();
                                },
                              ),
                            );
                          },
                        ),
                ),

                // Botón ubicado inmediatamente debajo de la lista
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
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
                        'Volver a CuentasClaras',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
