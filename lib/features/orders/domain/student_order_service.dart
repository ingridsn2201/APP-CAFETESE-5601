import '../../../core/constants/firestore_paths.dart';
import '../../../core/models/order_status.dart';
import '../../../core/models/pedido.dart';
import '../../../core/models/producto.dart';
import '../../../core/security/access_policy.dart';
import '../../admin/data/firestore_admin_repository.dart';
import '../../admin/data/in_memory_admin_repository.dart';

class StudentOrderService {
  final AdminDocumentStore _store;

  const StudentOrderService({
    required AdminDocumentStore store,
  }) : _store = store;

  /// Consulta únicamente los productos disponibles con stock positivo para el catálogo del alumno.
  Future<List<Producto>> getAvailableMenu() async {
    final docs = await _store.readCollection(FirestorePaths.collectionProductos);
    return docs.entries
        .map((e) => Producto.fromMap(e.value, docId: e.key))
        .where((p) => p.disponible && p.stock > 0)
        .toList(growable: false);
  }

  /// Crea un pedido de alumno validando rol, existencias y descontando stock en el almacén.
  Future<Pedido> placeOrder({
    required UserRole? actorRole,
    required String idPedido,
    required String usuarioId,
    required Map<String, int> quantitiesByProductId,
    String metodoPago = 'efectivo',
    DateTime? createdAt,
  }) async {
    if (actorRole != UserRole.alumno && actorRole != UserRole.admin) {
      throw const AdminPermissionException(
        'Se requiere sesión válida para realizar pedidos.',
      );
    }
    if (idPedido.trim().isEmpty || usuarioId.trim().isEmpty) {
      throw const AdminValidationException(
        'El idPedido y usuarioId son obligatorios.',
      );
    }
    if (quantitiesByProductId.isEmpty) {
      throw const AdminValidationException(
        'El pedido debe incluir al menos un producto.',
      );
    }

    final existingOrders = await _store.readCollection(
      FirestorePaths.collectionPedidos,
    );
    if (existingOrders.containsKey(idPedido)) {
      throw AdminValidationException('Ya existe el pedido $idPedido.');
    }

    final productDocs = await _store.readCollection(
      FirestorePaths.collectionProductos,
    );
    final items = <PedidoItem>[];
    final updatedProducts = <Producto>[];
    var total = 0.0;

    for (final entry in quantitiesByProductId.entries) {
      final qty = entry.value;
      if (qty <= 0) {
        throw const AdminValidationException(
          'La cantidad por producto debe ser mayor a cero.',
        );
      }
      final rawProduct = productDocs[entry.key];
      if (rawProduct == null) {
        throw AdminValidationException(
          'Producto no encontrado: ${entry.key}.',
        );
      }
      final producto = Producto.fromMap(rawProduct, docId: entry.key);
      if (!producto.disponible || producto.stock < qty) {
        throw AdminValidationException(
          'Stock insuficiente para ${producto.nombre} (disponible: ${producto.stock}).',
        );
      }

      final nextStock = producto.stock - qty;
      updatedProducts.add(
        producto.copyWith(
          stock: nextStock,
          disponible: nextStock > 0 ? producto.disponible : false,
        ),
      );
      items.add(
        PedidoItem(
          idProducto: producto.idProducto,
          nombre: producto.nombre,
          precioUnitario: producto.precio,
          cantidad: qty,
        ),
      );
      total += producto.precio * qty;
    }

    for (final updated in updatedProducts) {
      await _store.writeDocument(
        collection: FirestorePaths.collectionProductos,
        docId: updated.idProducto,
        data: updated.toMap(),
      );
    }

    final pedido = Pedido(
      idPedido: idPedido.trim(),
      usuarioId: usuarioId.trim(),
      items: List.unmodifiable(items),
      total: total,
      estado: OrderStatus.recibido,
      fechaCreacion: createdAt ?? DateTime.now(),
      metodoPago: metodoPago,
    );

    await _store.writeDocument(
      collection: FirestorePaths.collectionPedidos,
      docId: pedido.idPedido,
      data: pedido.toMap(),
    );

    return pedido;
  }

  /// Obtiene únicamente los pedidos pertenecientes al usuario indicado (aislamiento de datos).
  Future<List<Pedido>> getMyOrders({
    required UserRole? actorRole,
    required String usuarioId,
  }) async {
    if (actorRole == null || usuarioId.trim().isEmpty) {
      throw const AdminPermissionException(
        'Sesión inválida para consultar seguimiento de pedidos.',
      );
    }
    final docs = await _store.readCollection(FirestorePaths.collectionPedidos);
    return docs.entries
        .map((e) => Pedido.fromMap(e.value, docId: e.key))
        .where((p) => p.usuarioId == usuarioId.trim())
        .toList(growable: false);
  }
}