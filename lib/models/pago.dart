import 'movimiento_base.dart';

// HERENCIA: Pago también hereda de MovimientoBase
class Pago extends MovimientoBase {
  final String metodoPago; // Ej: Yape, Plin, Efectivo

  Pago({
    super.id,
    required super.miembroId,
    required super.descripcion,
    required super.monto,
    required super.fecha,
    this.metodoPago = 'Efectivo',
  });

  // POLIMORFISMO: Implementación propia para distinguir un pago de un préstamo
  @override
  String obtenerTipo() => 'PAGO';

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'miembroId': miembroId,
      'tipo': obtenerTipo(),
      'descripcion': '$descripcion ($metodoPago)',
      'monto': monto,
      'fecha': fecha,
      'cantidadPersonas': 1,
    };
  }
}
