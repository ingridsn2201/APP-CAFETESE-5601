import 'dart:async';

import '../lib/core/models/order_status.dart';
import '../lib/core/models/producto.dart';
import '../lib/core/security/access_policy.dart';
import '../lib/features/admin/data/firebase_firestore_connector.dart';
import '../lib/features/admin/data/realtime_document_store.dart';

Future<void> main() async {
  final backing = ReactiveMapDocumentStore();

  final bundle = FirebaseFirestoreConnector.createBundle(
    getCollectionDocs: backing.readCollection,
    setDoc: backing.writeDocument,
    watchCollectionDocs: backing.watchCollection,
    adminRole: UserRole.admin,
    studentRole: UserRole.alumno,
    studentUserId: '202312106',
  );

  final seenStates = <OrderStatus>[];
  final sub = bundle.orderTracker
      .watchMyOrders(actorRole: UserRole.alumno, usuarioId: '202312106')
      .listen((orders) {
    if (orders.isNotEmpty) {
      seenStates.add(orders.first.estado);
    }
  });
  await Future<void>.delayed(const Duration(milliseconds: 20));

  assert(
    await bundle.adminController.addProduct(
      Producto(
        idProducto: 'prod-901',
        nombre: 'Torta de milanesa',
        precio: 45.0,
        stock: 4,
        disponible: true,
      ),
    ),
  );

  assert(
    await bundle.studentController.submitOrder(
      idPedido: 'ord-901',
      quantitiesByProductId: const {'prod-901': 1},
      createdAt: DateTime(2026, 12, 6, 11, 0),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 20));

  await bundle.adminController.refreshAll();
  final pedido = bundle.adminController.state.pedidos.first;
  assert(await bundle.adminController.advanceOrder(pedido));
  await Future<void>.delayed(const Duration(milliseconds: 20));

  assert(
    seenStates.length == 2 &&
        seenStates[0] == OrderStatus.recibido &&
        seenStates[1] == OrderStatus.enPreparacion,
  );

  await sub.cancel();
  await backing.dispose();

  print('OK: Verificacion del 6 de diciembre completada.');
}
