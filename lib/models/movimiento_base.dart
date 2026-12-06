// MIXIN: Agrega la capacidad de formatear montos a cualquier clase que lo use
mixin FormateadorMoneda {
  String formatearSoles(double monto) {
    return 'S/ ${monto.toStringAsFixed(2)}';
  }
}

// CLASE BASE (Padre): Aplica abstracción y encapsulamiento
abstract class MovimientoBase with FormateadorMoneda {
  final int? id;
  final int miembroId;
  final String _descripcion; // Atributo privado (Encapsulamiento)
  final double _monto; // Atributo privado (Encapsulamiento)
  final String fecha;

  MovimientoBase({
    this.id,
    required this.miembroId,
    required this._descripcion,
    required this._monto,
    required this.fecha,
  });

  // Getters públicos para acceder a los datos privados
  String get descripcion => _descripcion;
  double get monto => _monto;

  // Método polimórfico que cada clase hija implementará a su manera
  String obtenerTipo();

  // Convierte el objeto a Mapa para guardarlo en SQLite
  Map<String, dynamic> toMap();
}
