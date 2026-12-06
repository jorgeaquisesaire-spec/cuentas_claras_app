import 'movimiento_base.dart';

// HERENCIA: Gasto hereda atributos y métodos de MovimientoBase
class Gasto extends MovimientoBase {
  final int cantidadPersonas; // Para dividir el gasto entre amigos

  Gasto({
    super.id,
    required super.miembroId,
    required super.descripcion,
    required super.monto,
    required super.fecha,
    this.cantidadPersonas = 1,
  });

  // Método propio para calcular cuánto le toca pagar a cada uno
  double calcularParteIndividual() {
    if (cantidadPersonas <= 0) return monto;
    return monto / cantidadPersonas;
  }

  // POLIMORFISMO: Sobrescribe el método del padre
  @override
  String obtenerTipo() => 'PRESTAMO';

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'miembroId': miembroId,
      'tipo': obtenerTipo(),
      'descripcion': descripcion,
      'monto': monto,
      'fecha': fecha,
      'cantidadPersonas': cantidadPersonas,
    };
  }
}
