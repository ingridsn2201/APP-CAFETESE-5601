import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String nombreCompleto;
  final String correo;
  final String rol;
  final String matricula;
  final DateTime? fechaRegistro;

  AppUser({
    required this.uid,
    String? nombreCompleto,
    String? nombre,
    required this.correo,
    required this.rol,
    String? matricula,
    this.fechaRegistro,
  })  : nombreCompleto = nombreCompleto ?? nombre ?? '',
        matricula = matricula ?? '';

  String get nombre => nombreCompleto;

  factory AppUser.fromMap(Map<String, dynamic> map, String id) {
    return AppUser(
      uid: id,
      nombreCompleto: map['nombreCompleto'] ?? map['nombre'] ?? '',
      correo: map['correo'] ?? '',
      rol: map['rol'] ?? 'Alumno',
      matricula: map['matricula'] ?? '',
      fechaRegistro: map['fechaRegistro'] is Timestamp
          ? (map['fechaRegistro'] as Timestamp).toDate()
          : null,
    );
  }

  factory AppUser.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AppUser.fromMap(data, doc.id);
  }

  factory AppUser.fromFirestore(DocumentSnapshot doc, [SnapshotOptions? options]) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AppUser.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nombreCompleto': nombreCompleto,
      'nombre': nombreCompleto,
      'correo': correo,
      'rol': rol,
      'matricula': matricula,
      if (fechaRegistro != null) 'fechaRegistro': Timestamp.fromDate(fechaRegistro!),
    };
  }

  Map<String, dynamic> toFirestore([SetOptions? options]) {
    return toMap();
  }
}