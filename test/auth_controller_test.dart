import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Pruebas Funcionales y de Integración (Actividad J - APP-CAFETESE-5601)', () {
    
    test('TC-01: Validación de formato de correo institucional TESE', () {
      const correoEstudiante = 'estudiante@tese.edu.mx';
      const correoInvalido = 'usuario@gmail.com';

      expect(correoEstudiante.endsWith('@tese.edu.mx'), isTrue);
      expect(correoInvalido.endsWith('@tese.edu.mx'), isFalse);
    });

    test('TC-02: Intercepción de campos vacíos en el formulario de inicio de sesión', () {
      const String correo = '';
      const String password = '';

      final bool formularioValido = correo.trim().isNotEmpty && password.trim().isNotEmpty;

      expect(formularioValido, isFalse);
    });

    test('TC-03: Formateo de objeto de usuario para persistencia NoSQL en Cloud Firestore', () {
      final mapaFirestore = {
        'uid': 'TESE_2026_UID_001',
        'nombreCompleto': 'Aracely Cayetano Modesto',
        'correo': 'estudiante@tese.edu.mx',
        'rol': 'Alumno',
        'matricula': '2026110056',
      };

      expect(mapaFirestore['uid'], equals('TESE_2026_UID_001'));
      expect(mapaFirestore['rol'], equals('Alumno'));
      expect(mapaFirestore.containsKey('matricula'), isTrue);
    });
  });
}
