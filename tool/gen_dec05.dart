import 'dart:io';

void main() {
  final lt = String.fromCharCode(60);
  final gt = String.fromCharCode(62);

  final factoryCode = '''import '../../core/security/access_policy.dart';
import '../admin/admin_module_factory.dart';
import '../admin/data/firestore_sdk_bridge.dart';
import '../admin/data/realtime_document_store.dart';
import '../admin/presentation/admin_panel_controller.dart';
import '../orders/orders_module_factory.dart';
import '../orders/presentation/realtime_student_order_tracker.dart';
import '../orders/presentation/student_orders_controller.dart';

class CafeteseSessionBundle {
  final ReactiveMapDocumentStore? localStore;
  final RealtimeAdminDocumentStore store;
  final AdminPanelController adminController;
  final StudentOrdersController studentController;
  final RealtimeStudentOrderTracker orderTracker;

  const CafeteseSessionBundle({
    required this.store,
    required this.adminController,
    required this.studentController,
    required this.orderTracker,
    this.localStore,
  });

  Future${lt}void${gt} dispose() async {
    final backing = localStore;
    if (backing != null) {
      await backing.dispose();
    }
  }
}

class CafeteseModuleFactory {
  const CafeteseModuleFactory._();

  static CafeteseSessionBundle createLocalReactiveBundle({
    required UserRole? adminRole,
    required UserRole? studentRole,
    required String studentUserId,
  }) {
    final backing = ReactiveMapDocumentStore();
    final bridge = FirestoreSdkBridge(
      fetchCollection: backing.readCollection,
      writeDocument: backing.writeDocument,
      streamCollection: backing.watchCollection,
    );
    final store = bridge.asRealtimeStore();

    return CafeteseSessionBundle(
      localStore: backing,
      store: store,
      adminController: AdminModuleFactory.createDocumentStoreController(
        actorRole: adminRole,
        store: store,
      ),
      studentController: OrdersModuleFactory.createDocumentStoreController(
        actorRole: studentRole,
        usuarioId: studentUserId,
        store: store,
      ),
      orderTracker: OrdersModuleFactory.createRealtimeTracker(store: store),
    );
  }

  static CafeteseSessionBundle createFromSdkBridge({
    required FirestoreSdkBridge bridge,
    required UserRole? adminRole,
    required UserRole? studentRole,
    required String studentUserId,
  }) {
    final store = bridge.asRealtimeStore();

    return CafeteseSessionBundle(
      store: store,
      adminController: AdminModuleFactory.createDocumentStoreController(
        actorRole: adminRole,
        store: store,
      ),
      studentController: OrdersModuleFactory.createDocumentStoreController(
        actorRole: studentRole,
        usuarioId: studentUserId,
        store: store,
      ),
      orderTracker: OrdersModuleFactory.createRealtimeTracker(store: store),
    );
  }
}
''';

  File('lib/features/cafetese/cafetese_module_factory.dart')
      .writeAsStringSync(factoryCode);

  final verifyCode = '''import 'dart:async';

import '../lib/core/models/order_status.dart';
import '../lib/core/models/producto.dart';
import '../lib/core/security/access_policy.dart';
import '../lib/features/cafetese/cafetese_module_factory.dart';

Future${lt}void${gt} main() async {
  final bundle = CafeteseModuleFactory.createLocalReactiveBundle(
    adminRole: UserRole.admin,
    studentRole: UserRole.alumno,
    studentUserId: '202312105',
  );

  // 1. Verificar que un controlador con rol alumno no puede operar como admin
  final blockedAdmin = CafeteseModuleFactory.createLocalReactiveBundle(
    adminRole: UserRole.alumno,
    studentRole: UserRole.alumno,
    studentUserId: '202312105',
  );
  await blockedAdmin.adminController.refreshAll();
  assert(blockedAdmin.adminController.state.errorMessage != null);
  await blockedAdmin.dispose();

  // 2. Suscribir seguimiento en tiempo real
  final states = ${lt}OrderStatus${gt}[];
  final sub = bundle.orderTracker
      .watchMyOrders(actorRole: UserRole.alumno, usuarioId: '202312105')
      .listen((orders) {
    if (orders.isNotEmpty) {
      states.add(orders.first.estado);
    }
  });
  await Future${lt}void${gt}.delayed(const Duration(milliseconds: 20));

  // 3. Registrar producto y crear pedido del alumno
  assert(
    await bundle.adminController.addProduct(
      Producto(
        idProducto: 'prod-801',
        nombre: 'Quesadillas fritas',
        precio: 38.0,
        stock: 5,
        disponible: true,
      ),
    ),
  );

  await bundle.studentController.refreshAll();
  assert(bundle.studentController.state.menu.length == 1);

  assert(
    await bundle.studentController.submitOrder(
      idPedido: 'ord-801',
      quantitiesByProductId: const {'prod-801': 2},
      createdAt: DateTime(2026, 12, 5, 10, 30),
    ),
  );
  await Future${lt}void${gt}.delayed(const Duration(milliseconds: 20));

  // 4. Avanzar estado desde admin y comprobar stream del alumno
  await bundle.adminController.refreshAll();
  final pedido = bundle.adminController.state.pedidos.first;
  assert(await bundle.adminController.advanceOrder(pedido));
  await Future${lt}void${gt}.delayed(const Duration(milliseconds: 20));

  assert(
    states.length == 2 &&
        states[0] == OrderStatus.recibido &&
        states[1] == OrderStatus.enPreparacion,
  );

  await sub.cancel();
  await bundle.dispose();

  print('OK: Verificacion del 5 de diciembre completada.');
}
''';

  File('tool/verify_dec05.dart').writeAsStringSync(verifyCode);
}