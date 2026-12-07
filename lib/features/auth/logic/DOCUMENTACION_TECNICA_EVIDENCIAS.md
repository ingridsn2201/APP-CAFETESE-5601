# DOCUMENTACIÓN TÉCNICA Y RECOPILACIÓN DE EVIDENCIAS (ACTIVIDAD L)

**Proyecto:** Sistema Móvil para la Gestión y Consulta de Pedidos de la Cafetería Principal del TESE (`APP-CAFETESE-5601`)  
**Desarrollador:** Aracely Cayetano Modesto  
**Rama de desarrollo:** `Aracely`  
**Repositorio GitHub:** `https://github.com/ingridsn2201/APP-CAFETESE-5601`  
**Fecha de Entrega:** 6 de diciembre de 2026  

---

## 1. Resumen de Ejecución y Pruebas
- **Pruebas Funcionales (Actividad J):** Ejecución exitosa de la suite automatizada (`flutter test test/auth_controller_test.dart`) alcanzando el 100% de aserciones aprobadas (`3/3 tests passed`).
- **Análisis Estático (Actividad K):** Verificación de calidad de código mediante CLI (`flutter analyze`), obteniendo el estado `No issues found!`.
- **Integración Firestore:** Modelo `AppUser` adaptado para serialización y deserialización NoSQL segura ante valores nulos.

## 2. Estructura de Archivos del Entregable
- `lib/core/models/app_user.dart`: Modelo de dominio de usuarios.
- `lib/features/auth/logic/auth_controller.dart`: Controlador del estado de autenticación.
- `test/auth_controller_test.dart`: Suite automatizada de pruebas unitarias.
- `BITACORA_CORRECCION_ERRORES_CRITERIOS.md`: Registro formal de resolución de bugs y criterios de aceptación.