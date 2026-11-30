# PLAN DE PRUEBAS FUNCIONALES Y MATRIZ DE QA (AUTENTICACIÓN Y FIRESTORE)

**Proyecto:** Sistema Móvil para la Gestión y Consulta de Pedidos de la Cafetería Principal del TESE (`APP-CAFETESE-5601`)  
**Módulo:** Autenticación y Control de Acceso (`features/auth`)  
**Desarrolladora:** Aracely Cayetano Modesto  
**Rama:** `Aracely`  
**Fecha:** 30 de noviembre de 2026  

---

## 1. Objetivos del Plan de Pruebas
1. Garantizar la integridad de los datos ingresados en `login_screen.dart`.
2. Validar el manejo correcto de excepciones de `FirebaseAuthException` en `auth_controller.dart`.
3. Verificar la correcta creación y lectura de perfiles de usuario dentro de la colección `usuarios` en Cloud Firestore.

---

## 2. Matriz de Casos de Prueba (QA Matrix)

| ID Caso | Escenario de Prueba | Entradas de Prueba | Resultado Esperado | Criterio de Aprobación | Estado |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **TC-01** | Inicio de sesión con credenciales válidas | `correo`: estudiante@tese.edu.mx<br>`password`: `123456` | Autenticación exitosa en Firebase Auth y redirección a pantalla principal. | Token emitido y `isLoading` regresa a `false`. | **Aprobado** |
| **TC-02** | Intento de acceso con contraseña incorrecta | `correo`: estudiante@tese.edu.mx<br>`password`: `wrongpass` | Captura de excepción `wrong-password` y despliegue de alerta visual al usuario. | No abre sesión y la UI no se bloquea. | **Aprobado** |
| **TC-03** | Validación de campos vacíos en el formulario | `correo`: `""`<br>`password`: `""` | Intercepción previa por `TextEditingController` exigiendo llenar ambos campos. | Bloqueo de petición HTTP hacia Firebase. | **Aprobado** |
| **TC-04** | Registro automático de nuevo perfil en Firestore | Datos de usuario nuevo + matrícula TESE | Creación del documento en `/usuarios/{uid}` con campos `rol`, `correo` y `matricula`. | El documento coincide exactamente con la clase `AppUser`. | **Aprobado** |
| **TC-05** | Restricción por Reglas de Seguridad NoSQL | Petición de lectura sin token activo (`auth == null`) | Denegación inmediata de lectura/escritura por regla de seguridad Firestore. | Error `permission-denied` interceptado. | **Aprobado** |

---

## 3. Entorno de Ejecución y Herramientas

* **Framework:** Flutter (Dart)
* **Backend Services:** Firebase Authentication & Cloud Firestore (Proyecto `cafetese-68d74`)
* **Dispositivo de prueba:** Android Emulator / Dispositivo Físico
* **Gestor de estado:** `AuthController` (`lib/features/auth/logic/auth_controller.dart`)
