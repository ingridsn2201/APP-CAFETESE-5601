import '../../core/models/pedido.dart';
import '../../core/models/producto.dart';
import '../../core/security/access_policy.dart';
import 'data/firestore_admin_repository.dart';
import 'data/in_memory_admin_repository.dart';
import 'domain/admin_operations_service.dart';
import 'presentation/admin_panel_controller.dart';

class AdminModuleFactory {
  const AdminModuleFactory._();

  /// Crea el controlador conectado a almacenamiento en memoria (ideal para demos/pruebas).
  static AdminPanelController createInMemoryController({
    required UserRole? actorRole,
    List<Producto>? initialProducts,
    List<Pedido>? initialOrders,
  }) {
    final repo = InMemoryAdminRepository(
      initialProducts: initialProducts,
      initialOrders: initialOrders,
    );
    final service = AdminOperationsService(
      productRepository: repo,
      orderRepository: repo,
    );
    return AdminPanelController(
      service: service,
      actorRole: actorRole,
    );
  }

  /// Crea el controlador conectado al adaptador documental compatible con FirestorePaths.
  static AdminPanelController createDocumentStoreController({
    required UserRole? actorRole,
    AdminDocumentStore? store,
  }) {
    final targetStore = store ?? MapAdminDocumentStore();
    final repo = FirestoreAdminRepository(store: targetStore);
    final service = AdminOperationsService(
      productRepository: repo,
      orderRepository: repo,
    );
    return AdminPanelController(
      service: service,
      actorRole: actorRole,
    );
  }
}