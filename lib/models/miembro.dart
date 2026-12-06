import 'movimiento_base.dart';

class Miembro with FormateadorMoneda {
  final int? id;
  final String nombre;
  final String grupo; // Ej: "Viaje Fin de Semana", "Depa", "Amigos"
  final double totalPrestado;
  final double totalPagado;

  Miembro({
    this.id,
    required this.nombre,
    required this.grupo,
    this.totalPrestado = 0.0,
    this.totalPagado = 0.0,
  });

  // Cálculo automático del saldo restante (igual que en tu mockup)
  double get restante => totalPrestado - totalPagado;

  // Obtiene la inicial para el avatar circular (ej. "J" para "Juan Falso")
    String get inicial {
    final partes = nombre.trim().split(RegExp(r'\s+'));
    if (partes.isEmpty || partes.first.isEmpty) return '?';
    if (partes.length == 1) {
      return partes.first[0].toUpperCase();
    }
    return '${partes[0][0]}${partes[1][0]}'.toUpperCase();
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'grupo': grupo,
    };
  }

  factory Miembro.fromMap(Map<String, dynamic> map) {
    return Miembro(
      id: map['id'],
      nombre: map['nombre'],
      grupo: map['grupo'],
      totalPrestado: (map['totalPrestado'] ?? 0.0).toDouble(),
      totalPagado: (map['totalPagado'] ?? 0.0).toDouble(),
    );
  }
}
