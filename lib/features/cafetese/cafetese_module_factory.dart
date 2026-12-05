import '../../core/security/access_policy.dart';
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

  Future<void> dispose() async {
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
