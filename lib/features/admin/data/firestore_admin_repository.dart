import '../../../core/constants/firestore_paths.dart';
import '../../../core/models/order_status.dart';
import '../../../core/models/pedido.dart';
import '../../../core/models/producto.dart';
import '../../../core/security/access_policy.dart';
import '../domain/admin_order_filter.dart';
import '../domain/admin_order_repository.dart';
import '../domain/admin_product_repository.dart';
import 'admin_summary_snapshot.dart';
import 'in_memory_admin_repository.dart';

typedef DocumentData = Map<String, dynamic>;
typedef DocumentCollectionMap = Map<String, DocumentData>;

/// Abstracción mínima de almacenamiento documental para desacoplar la
/// estructura de colecciones de FirestorePaths antes de enchufar el SDK real.
abstract class AdminDocumentStore {
  Future<DocumentCollectionMap> readCollection(String collection);

  Future<void> writeDocument({
    required String collection,
    required String docId,
    required DocumentData data,
  });
}

/// Almacén en memoria con formato de mapas de documento (compatible con Firestore).
class MapAdminDocumentStore implements AdminDocumentStore {
  final Map<String, DocumentCollectionMap> _collections = {
    FirestorePaths.collectionProductos: {},
    FirestorePaths.collectionPedidos: {},
  };

  @override
  Future<DocumentCollectionMap> readCollection(String collection) async {
    final target = _collections[collection] ?? const <String, DocumentData>{};
    return {
      for (final entry in target.entries)
        entry.key: DocumentData.from(entry.value),
    };
  }

  @override
  Future<void> writeDocument({
    required String collection,
    required String docId,
    required DocumentData data,
  }) async {
    final target = _collections.putIfAbsent(
      collection,
      () => <String, DocumentData>{},
    );
    target[docId] = DocumentData.from(data);
  }
}

class FirestoreAdminRepository
    implements AdminProductRepository, AdminOrderRepository {
  final AdminDocumentStore _store;

  const FirestoreAdminRepository({
    required AdminDocumentStore store,
  }) : _store = store;

  void _requireProductAdmin(UserRole? role, String action) {
    if (!AccessPolicy.canManageProducts(role) && role != UserRole.admin) {
      throw AdminPermissionException('Acceso denegado para: $action.');
    }
  }

  Producto _normalizeProduct(Producto producto) {
    final cleanName = producto.nombre.trim();
    if (cleanName.isEmpty) {
      throw const AdminValidationException(
        'El nombre del producto es obligatorio.',
      );
    }
    if (producto.precio < 0) {
      throw const AdminValidationException('El precio no puede ser negativo.');
    }
    final cleanStock = producto.stock < 0 ? 0 : producto.stock;
    final cleanAvailable = cleanStock <= 0 ? false : producto.disponible;

    return producto.copyWith(
      nombre: cleanName,
      stock: cleanStock,
      disponible: cleanAvailable,
    );
  }

  @override
  Future<List<Producto>> getAllProducts() async {
    final docs = await _store.readCollection(FirestorePaths.collectionProductos);
    return docs.entries
        .map((e) => Producto.fromMap(e.value, docId: e.key))
        .toList(growable: false);
  }

  @override
  Future<Producto> createProduct({
    required UserRole? actorRole,
    required Producto producto,
  }) async {
    _requireProductAdmin(actorRole, 'crear productos en Firestore');
    if (producto.idProducto.trim().isEmpty) {
      throw const AdminValidationException('El idProducto es obligatorio.');
    }
    final docs = await _store.readCollection(FirestorePaths.collectionProductos);
    if (docs.containsKey(producto.idProducto)) {
      throw AdminValidationException(
        'Ya existe un producto con id ${producto.idProducto}.',
      );
    }
    final normalized = _normalizeProduct(producto);
    await _store.writeDocument(
      collection: FirestorePaths.collectionProductos,
      docId: normalized.idProducto,
      data: normalized.toMap(),
    );
    return normalized;
  }

  @override
  Future<Producto> updateProduct({
    required UserRole? actorRole,
    required Producto producto,
  }) async {
    _requireProductAdmin(actorRole, 'actualizar productos en Firestore');
    final docs = await _store.readCollection(FirestorePaths.collectionProductos);
    if (!docs.containsKey(producto.idProducto)) {
      throw AdminValidationException(
        'No se encontró el producto ${producto.idProducto}.',
      );
    }
    final normalized = _normalizeProduct(producto);
    await _store.writeDocument(
      collection: FirestorePaths.collectionProductos,
      docId: normalized.idProducto,
      data: normalized.toMap(),
    );
    return normalized;
  }

  @override
  Future<Producto> updateStock({
    required UserRole? actorRole,
    required String idProducto,
    required int nuevoStock,
  }) async {
    _requireProductAdmin(actorRole, 'actualizar stock en Firestore');
    if (nuevoStock < 0) {
      throw const AdminValidationException('El stock no puede ser negativo.');
    }
    final docs = await _store.readCollection(FirestorePaths.collectionProductos);
    final raw = docs[idProducto];
    if (raw == null) {
      throw AdminValidationException('No se encontró el producto $idProducto.');
    }
    final current = Producto.fromMap(raw, docId: idProducto);
    final updated = current.copyWith(
      stock: nuevoStock,
      disponible: nuevoStock > 0 ? current.disponible : false,
    );
    await _store.writeDocument(
      collection: FirestorePaths.collectionProductos,
      docId: idProducto,
      data: updated.toMap(),
    );
    return updated;
  }

  @override
  Future<Producto> toggleAvailability({
    required UserRole? actorRole,
    required String idProducto,
    required bool disponible,
  }) async {
    _requireProductAdmin(actorRole, 'cambiar disponibilidad en Firestore');
    final docs = await _store.readCollection(FirestorePaths.collectionProductos);
    final raw = docs[idProducto];
    if (raw == null) {
      throw AdminValidationException('No se encontró el producto $idProducto.');
    }
    final current = Producto.fromMap(raw, docId: idProducto);
    if (disponible && current.stock <= 0) {
      throw const AdminValidationException(
        'No se puede marcar como disponible un producto sin stock.',
      );
    }
    final updated = current.copyWith(disponible: disponible);
    await _store.writeDocument(
      collection: FirestorePaths.collectionProductos,
      docId: idProducto,
      data: updated.toMap(),
    );
    return updated;
  }

  @override
  Future<List<Pedido>> getAllOrders({required UserRole? actorRole}) async {
    if (!AccessPolicy.canViewAllOrders(actorRole)) {
      throw const AdminPermissionException(
        'Solo el rol admin puede consultar todos los pedidos.',
      );
    }
    final docs = await _store.readCollection(FirestorePaths.collectionPedidos);
    return docs.entries
        .map((e) => Pedido.fromMap(e.value, docId: e.key))
        .toList(growable: false);
  }

  @override
  Future<List<Pedido>> getOrdersByStatus({
    required UserRole? actorRole,
    OrderStatus? status,
  }) async {
    final all = await getAllOrders(actorRole: actorRole);
    if (status == null) {
      return all;
    }
    return all
        .where((o) => o.estado.firestoreValue == status.firestoreValue)
        .toList(growable: false);
  }

  @override
  Future<List<Pedido>> getFilteredOrders({
    required UserRole? actorRole,
    required AdminOrderFilter filter,
  }) async {
    final all = await getAllOrders(actorRole: actorRole);
    return all.where(filter.matches).toList(growable: false);
  }

  Future<AdminSummarySnapshot> buildSummary({
    required UserRole? actorRole,
  }) async {
    if (!AccessPolicy.canViewAllOrders(actorRole) &&
        !AccessPolicy.canManageProducts(actorRole)) {
      throw const AdminPermissionException(
        'Acceso denegado para consultar el resumen administrativo.',
      );
    }
    final productos = await getAllProducts();
    final pedidos = await getAllOrders(actorRole: UserRole.admin);
    return AdminSummarySnapshot.fromState(
      productos: productos,
      pedidos: pedidos,
    );
  }

  @override
  Future<Pedido> updateOrderStatus({
    required UserRole? actorRole,
    required String idPedido,
    required OrderStatus nextStatus,
  }) async {
    if (!AccessPolicy.canUpdateOrderStatus(actorRole)) {
      throw const AdminPermissionException(
        'Solo el rol admin puede actualizar el estado de pedidos.',
      );
    }
    final docs = await _store.readCollection(FirestorePaths.collectionPedidos);
    final raw = docs[idPedido];
    if (raw == null) {
      throw AdminValidationException('No se encontró el pedido $idPedido.');
    }
    final current = Pedido.fromMap(raw, docId: idPedido);
    if (!current.estado.canTransitionTo(nextStatus)) {
      throw AdminValidationException(
        'Transición inválida de ${current.estado.firestoreValue} '
        '(${FirestorePaths.collectionPedidos}) a ${nextStatus.firestoreValue}.',
      );
    }
    final updated = current.copyWith(estado: nextStatus);
    await _store.writeDocument(
      collection: FirestorePaths.collectionPedidos,
      docId: idPedido,
      data: updated.toMap(),
    );
    return updated;
  }

  @override
  Future<Pedido> cancelOrder({
    required UserRole? actorRole,
    required String idPedido,
  }) async {
    return updateOrderStatus(
      actorRole: actorRole,
      idPedido: idPedido,
      nextStatus: OrderStatus.cancelado,
    );
  }
}