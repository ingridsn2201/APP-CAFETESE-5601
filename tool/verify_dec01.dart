import '../lib/core/models/order_status.dart';
import '../lib/core/models/producto.dart';
import '../lib/core/security/access_policy.dart';
import '../lib/features/admin/admin_module_factory.dart';
import '../lib/features/admin/data/cloud_firestore_document_store.dart';
import '../lib/features/admin/data/firestore_admin_repository.dart';
import '../lib/features/orders/domain/student_order_service.dart';

Future<void> main() async {
  final backingStore = MapAdminDocumentStore();
  final delegatedStore = DelegatedFirestoreDocumentStore(
    reader: backingStore.readCollection,
    writer: backingStore.writeDocument,
  );

  final adminController = AdminModuleFactory.createDocumentStoreController(
    actorRole: UserRole.admin,
    store: delegatedStore,
  );
  final studentService = StudentOrderService(store: delegatedStore);

  // 1. Admin registra inventario inicial
  assert(
    await adminController.addProduct(
      Producto(
        idProducto: 'prod-401',
        nombre: 'Torta de milanesa',
        precio: 45.0,
        stock: 2,
        disponible: true,
      ),
    ),
  );

  // 2. Alumno consulta menu y realiza pedido de 2 unidades (agota stock)
  final menu = await studentService.getAvailableMenu();
  assert(menu.length == 1);

  final pedidoCreado = await studentService.placeOrder(
    actorRole: UserRole.alumno,
    idPedido: 'ord-401',
    usuarioId: '202312088',
    quantitiesByProductId: const {'prod-401': 2},
  );
  assert(pedidoCreado.total == 90.0);
  assert(pedidoCreado.estado == OrderStatus.recibido);

  // 3. Menu disponible queda vacio tras agotarse el stock
  final menuActualizado = await studentService.getAvailableMenu();
  assert(menuActualizado.isEmpty);

  // 4. Admin refresca tablero, ve alerta OUT_OF_STOCK y avanza el pedido
  await adminController.refreshAll();
  assert(adminController.state.alerts.any((a) => a.code == 'OUT_OF_STOCK'));
  assert(await adminController.advanceOrder(pedidoCreado));

  // 5. Alumno consulta seguimiento y ve el nuevo estado en_preparacion
  final misPedidos = await studentService.getMyOrders(
    actorRole: UserRole.alumno,
    usuarioId: '202312088',
  );
  assert(misPedidos.length == 1);
  assert(misPedidos.first.estado == OrderStatus.enPreparacion);

  print('OK: Verificacion del 1 de diciembre completada.');
}