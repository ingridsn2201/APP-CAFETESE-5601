import '../lib/core/models/order_status.dart';
import '../lib/core/models/pedido.dart';
import '../lib/core/models/producto.dart';
import '../lib/core/security/access_policy.dart';
import '../lib/features/admin/data/firestore_admin_repository.dart';
import '../lib/features/admin/domain/admin_dashboard_alert.dart';
import '../lib/features/admin/domain/admin_operations_service.dart';

Future<void> main() async {
  final store = MapAdminDocumentStore();
  final repo = FirestoreAdminRepository(store: store);
  final service = AdminOperationsService(
    productRepository: repo,
    orderRepository: repo,
  );

  // 1. Registrar productos con serializacion compatible con FirestorePaths
  await service.registerProduct(
    actorRole: UserRole.admin,
    producto: Producto(
      idProducto: 'prod-201',
      nombre: 'Chilaquiles verdes',
      precio: 42.0,
      stock: 2,
      disponible: true,
    ),
  );
  await service.registerProduct(
    actorRole: UserRole.admin,
    producto: Producto(
      idProducto: 'prod-202',
      nombre: 'Jugo de naranja',
      precio: 22.0,
      stock: 0,
      disponible: false,
    ),
  );

  // 2. Guardar pedido en el almacen documental
  final pedidoInicial = Pedido(
    idPedido: 'ord-201',
    usuarioId: '202312099',
    items: const [
      PedidoItem(
        idProducto: 'prod-201',
        nombre: 'Chilaquiles verdes',
        precioUnitario: 42.0,
        cantidad: 1,
      ),
    ],
    total: 42.0,
    estado: OrderStatus.recibido,
    fechaCreacion: DateTime(2026, 11, 29, 10, 15),
  );
  await store.writeDocument(
    collection: 'pedidos',
    docId: pedidoInicial.idPedido,
    data: pedidoInicial.toMap(),
  );

  // 3. Evaluar alertas operativas (agotados, stock bajo <= 3, cola activa)
  final alerts = await service.loadOperationalAlerts(
    actorRole: UserRole.admin,
    lowStockThreshold: 3,
  );
  assert(alerts.any((a) => a.code == 'OUT_OF_STOCK'));
  assert(alerts.any((a) => a.code == 'LOW_STOCK'));
  assert(alerts.any((a) => a.code == 'ACTIVE_KITCHEN_QUEUE'));

  // 4. Avanzar estado del pedido persistido en el almacen
  final actualizado = await service.advanceOrderStatus(
    actorRole: UserRole.admin,
    pedido: pedidoInicial,
  );
  assert(actualizado.estado == OrderStatus.enPreparacion);

  // 5. Resumen consistente desde el repositorio documental
  final summary = await service.loadSummary(actorRole: UserRole.admin);
  assert(summary.totalProductos == 2);
  assert(summary.pedidosPorEstado[OrderStatus.enPreparacion] == 1);

  print('OK: Verificacion del 29 de noviembre completada.');
}