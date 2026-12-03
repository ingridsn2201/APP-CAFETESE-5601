import '../lib/core/models/order_status.dart';
import '../lib/core/models/producto.dart';
import '../lib/core/security/access_policy.dart';
import '../lib/features/admin/admin_module_factory.dart';
import '../lib/features/admin/data/cloud_firestore_document_store.dart';
import '../lib/features/admin/data/firestore_admin_repository.dart';
import '../lib/features/orders/domain/student_order_service.dart';
import '../lib/features/orders/presentation/student_orders_controller.dart';

Future<void> main() async {
  final backingStore = MapAdminDocumentStore();
  final sharedStore = DelegatedFirestoreDocumentStore(
    reader: backingStore.readCollection,
    writer: backingStore.writeDocument,
  );

  final adminController = AdminModuleFactory.createDocumentStoreController(
    actorRole: UserRole.admin,
    store: sharedStore,
  );
  final orderService = StudentOrderService(store: sharedStore);

  final alumnoAController = StudentOrdersController(
    service: orderService,
    actorRole: UserRole.alumno,
    usuarioId: '202312011',
  );
  final alumnoBController = StudentOrdersController(
    service: orderService,
    actorRole: UserRole.alumno,
    usuarioId: '202312022',
  );

  // 1. Admin da de alta productos iniciales
  assert(
    await adminController.addProduct(
      Producto(
        idProducto: 'prod-501',
        nombre: 'Sincronizadas',
        precio: 35.0,
        stock: 4,
        disponible: true,
      ),
    ),
  );

  // 2. Alumno A carga menu y realiza un pedido
  await alumnoAController.refreshAll();
  assert(alumnoAController.state.menu.length == 1);

  final okPedido = await alumnoAController.submitOrder(
    idPedido: 'ord-501',
    quantitiesByProductId: const {'prod-501': 2},
    createdAt: DateTime(2026, 12, 2, 11, 30),
  );
  assert(okPedido);
  assert(alumnoAController.state.activeOrder?.idPedido == 'ord-501');
  assert(alumnoAController.state.activeOrder?.estado == OrderStatus.recibido);

  // 3. Aislamiento: Alumno B no ve los pedidos de Alumno A, pero ve stock actualizado (2)
  await alumnoBController.refreshAll();
  assert(alumnoBController.state.misPedidos.isEmpty);
  assert(alumnoBController.state.activeOrder == null);
  assert(alumnoBController.state.menu.first.stock == 2);

  // 4. Admin avanza el pedido hasta entregado y Alumno A sincroniza seguimiento
  await adminController.refreshAll();
  var pedidoAdmin = adminController.state.pedidos.first;
  assert(await adminController.advanceOrder(pedidoAdmin)); // en_preparacion
  pedidoAdmin = adminController.state.pedidos.first;
  assert(await adminController.advanceOrder(pedidoAdmin)); // listo
  pedidoAdmin = adminController.state.pedidos.first;
  assert(await adminController.advanceOrder(pedidoAdmin)); // entregado

  await alumnoAController.refreshAll();
  assert(alumnoAController.state.misPedidos.first.estado == OrderStatus.entregado);
  assert(alumnoAController.state.activeOrder == null);

  print('OK: Verificacion del 2 de diciembre completada.');
}