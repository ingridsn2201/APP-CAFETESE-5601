import '../../../core/constants/firestore_paths.dart';
import '../../../core/models/pedido.dart';
import '../../../core/security/access_policy.dart';
import '../../admin/data/in_memory_admin_repository.dart';
import '../../admin/data/realtime_document_store.dart';

/// Expone el flujo en tiempo real de los pedidos pertenecientes a un alumno específico.
class RealtimeStudentOrderTracker {
  final RealtimeAdminDocumentStore _store;

  const RealtimeStudentOrderTracker({
    required RealtimeAdminDocumentStore store,
  }) : _store = store;

  Stream<List<Pedido>> watchMyOrders({
    required UserRole? actorRole,
    required String usuarioId,
  }) {
    final cleanUserId = usuarioId.trim();
    if (actorRole == null || cleanUserId.isEmpty) {
      return Stream<List<Pedido>>.error(
        const AdminPermissionException(
          'Sesión inválida para escuchar seguimiento en tiempo real.',
        ),
      );
    }

    return _store.watchCollection(FirestorePaths.collectionPedidos).map((docs) {
      final orders = docs.entries
          .map((e) => Pedido.fromMap(e.value, docId: e.key))
          .where((p) => p.usuarioId == cleanUserId)
          .toList(growable: false);
      orders.sort((a, b) => a.fechaCreacion.compareTo(b.fechaCreacion));
      return orders;
    });
  }
}