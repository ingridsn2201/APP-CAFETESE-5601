import 'dart:async';

import '../lib/core/constants/firestore_paths.dart';
import '../lib/core/models/order_status.dart';
import '../lib/core/models/producto.dart';
import '../lib/core/security/access_policy.dart';
import '../lib/features/admin/admin_module_factory.dart';
import '../lib/features/admin/data/firestore_sdk_bridge.dart';
import '../lib/features/admin/data/realtime_document_store.dart';
import '../lib/features/orders/orders_module_factory.dart';

Future<void> main() async {
  final backingStore = ReactiveMapDocumentStore();

  // Sembrar un documento con timestamp tipo Firestore para validar normalización
  await backingStore.writeDocument(
    collection: FirestorePaths.collectionProductos,
    docId: 'prod-701',
    data: {
      FirestorePaths.fieldIdProducto: 'prod-701',
      FirestorePaths.fieldNombre: 'Enchiladas suizas',
      FirestorePaths.fieldPrecio: 48.0,
      FirestorePaths.fieldStock: 3,
      FirestorePaths.fieldDisponible: true,
      'updatedAt': firestoreTimestampForTest(DateTime(2026, 12, 4, 8, 30)),
    },
  );

  final bridge = FirestoreSdkBridge(
    fetchCollection: backingStore.readCollection,
    writeDocument: backingStore.writeDocument,
    streamCollection: backingStore.watchCollection,
  );
  final store = bridge.asRealtimeStore();

  final adminController = AdminModuleFactory.createDocumentStoreController(
    actorRole: UserRole.admin,
    store: store,
  );
  final studentController = OrdersModuleFactory.createDocumentStoreController(
    actorRole: UserRole.alumno,
    usuarioId: '202312104',
    store: store,
  );
  final tracker = OrdersModuleFactory.createRealtimeTracker(store: store);

  final seenStates = <OrderStatus>[];
  final sub = tracker
      .watchMyOrders(actorRole: UserRole.alumno, usuarioId: '202312104')
      .listen((orders) {
    if (orders.isNotEmpty) {
      seenStates.add(orders.first.estado);
    }
  });
  await Future<void>.delayed(const Duration(milliseconds: 20));

  await studentController.refreshAll();
  assert(studentController.state.menu.length == 1);
  assert(studentController.state.menu.first.nombre == 'Enchiladas suizas');

  assert(
    await studentController.submitOrder(
      idPedido: 'ord-701',
      quantitiesByProductId: const {'prod-701': 1},
      createdAt: DateTime(2026, 12, 4, 9, 0),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 20));

  await adminController.refreshAll();
  final pedido = adminController.state.pedidos.first;
  assert(await adminController.advanceOrder(pedido)); // en_preparacion
  await Future<void>.delayed(const Duration(milliseconds: 20));

  assert(
    seenStates.length == 2 &&
        seenStates[0] == OrderStatus.recibido &&
        seenStates[1] == OrderStatus.enPreparacion,
  );

  await sub.cancel();
  await backingStore.dispose();

  print('OK: Verificacion del 4 de diciembre completada.');
}