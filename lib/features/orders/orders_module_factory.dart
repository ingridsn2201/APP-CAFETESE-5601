import '../../core/security/access_policy.dart';
import '../admin/data/firestore_admin_repository.dart';
import '../admin/data/in_memory_admin_repository.dart';
import '../admin/data/realtime_document_store.dart';
import 'domain/student_order_service.dart';
import 'presentation/realtime_student_order_tracker.dart';
import 'presentation/student_orders_controller.dart';

class OrdersModuleFactory {
  const OrdersModuleFactory._();

  /// Crea un controlador de pedidos de alumno respaldado por un almacén en memoria.
  static StudentOrdersController createInMemoryController({
    required UserRole? actorRole,
    required String usuarioId,
    MapAdminDocumentStore? store,
  }) {
    final targetStore = store ?? MapAdminDocumentStore();
    final service = StudentOrderService(store: targetStore);
    return StudentOrdersController(
      service: service,
      actorRole: actorRole,
      usuarioId: usuarioId,
    );
  }

  /// Crea un controlador de pedidos de alumno conectado a cualquier AdminDocumentStore.
  static StudentOrdersController createDocumentStoreController({
    required UserRole? actorRole,
    required String usuarioId,
    required AdminDocumentStore store,
  }) {
    final service = StudentOrderService(store: store);
    return StudentOrdersController(
      service: service,
      actorRole: actorRole,
      usuarioId: usuarioId,
    );
  }

  /// Crea el tracker de seguimiento en tiempo real para el alumno.
  static RealtimeStudentOrderTracker createRealtimeTracker({
    required RealtimeAdminDocumentStore store,
  }) {
    return RealtimeStudentOrderTracker(store: store);
  }
}