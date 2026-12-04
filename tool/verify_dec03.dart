import 'dart:async';

import '../lib/core/models/order_status.dart';
import '../lib/core/models/producto.dart';
import '../lib/core/security/access_policy.dart';
import '../lib/features/admin/admin_module_factory.dart';
import '../lib/features/admin/data/realtime_document_store.dart';
import '../lib/features/orders/domain/student_order_service.dart';
import '../lib/features/orders/presentation/realtime_student_order_tracker.dart';
import '../lib/features/orders/presentation/student_orders_controller.dart';

Future<void> main() async {
  final backingStore = ReactiveMapDocumentStore();
  final realtimeStore = DelegatedRealtimeFirestoreStore(
    reader: backingStore.readCollection,
    writer: backingStore.writeDocument,
    watcher: backingStore.watchCollection,
  );

  final adminController = AdminModuleFactory.createDocumentStoreController(
    actorRole: UserRole.admin,
    store: realtimeStore,
  );
  final orderService = StudentOrderService(store: realtimeStore);
  final studentController = StudentOrdersController(
    service: orderService,
    actorRole: UserRole.alumno,
    usuarioId: '202312099',
  );
  final tracker = RealtimeStudentOrderTracker(store: realtimeStore);

  // 1. Registrar producto inicial desde admin
  assert(
    await adminController.addProduct(
      Producto(
        idProducto: 'prod-601',
        nombre: 'Chilaquiles verdes con pollo',
        precio: 42.0,
        stock: 6,
        disponible: true,
      ),
    ),
  );

  // 2. Suscribir tracker en tiempo real antes de crear y mover el pedido
  final observedStatuses = <OrderStatus>[];
  final sub = tracker
      .watchMyOrders(actorRole: UserRole.alumno, usuarioId: '202312099')
      .listen((orders) {
    if (orders.isNotEmpty) {
      observedStatuses.add(orders.first.estado);
    }
  });

  await Future<void>.delayed(const Duration(milliseconds: 20));

  // 3. Alumno crea pedido -> stream recibe 'recibido'
  assert(
    await studentController.submitOrder(
      idPedido: 'ord-601',
      quantitiesByProductId: const {'prod-601': 1},
      createdAt: DateTime(2026, 12, 3, 10, 0),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 20));

  // 4. Admin avanza estados -> stream recibe en_preparacion, listo y entregado
  await adminController.refreshAll();
  var pedido = adminController.state.pedidos.first;
  assert(await adminController.advanceOrder(pedido));
  await Future<void>.delayed(const Duration(milliseconds: 20));

  pedido = adminController.state.pedidos.first;
  assert(await adminController.advanceOrder(pedido));
  await Future<void>.delayed(const Duration(milliseconds: 20));

  pedido = adminController.state.pedidos.first;
  assert(await adminController.advanceOrder(pedido));
  await Future<void>.delayed(const Duration(milliseconds: 20));

  assert(
    observedStatuses.length == 4 &&
        observedStatuses[0] == OrderStatus.recibido &&
        observedStatuses[1] == OrderStatus.enPreparacion &&
        observedStatuses[2] == OrderStatus.listo &&
        observedStatuses[3] == OrderStatus.entregado,
  );

  await sub.cancel();
  await backingStore.dispose();

  print('OK: Verificacion del 3 de diciembre completada.');
}