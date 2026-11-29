import 'package:app_cafetese_5601/core/models/order_status.dart';
import 'package:app_cafetese_5601/core/models/pedido.dart';
import 'package:app_cafetese_5601/core/models/producto.dart';
import 'package:app_cafetese_5601/core/security/access_policy.dart';
import 'package:app_cafetese_5601/features/admin/data/in_memory_admin_repository.dart';
import 'package:app_cafetese_5601/features/admin/domain/admin_operations_service.dart';
import 'package:app_cafetese_5601/features/admin/domain/admin_order_filter.dart';

Future<void> main() async {
  final repo = InMemoryAdminRepository(
    initialProducts: const [
      Producto(
        idProducto: 'prod-01',
        nombre: 'Quesadilla de chicharron',
        precio: 28.0,
        stock: 6,
        disponible: true,
      ),
      Producto(
        idProducto: 'prod-02',
        nombre: 'Cafe americano',
        precio: 18.0,
        stock: 0,
        disponible: false,
      ),
    ],
    initialOrders: [
      Pedido(
        idPedido: 'ord-101',
        usuarioId: '202312001',
        items: const [
          PedidoItem(
            idProducto: 'prod-01',
            nombre: 'Quesadilla de chicharron',
            precioUnitario: 28.0,
            cantidad: 2,
          ),
        ],
        total: 56.0,
        estado: OrderStatus.listo,
        fechaCreacion: DateTime(2026, 11, 28, 9, 30),
      ),
      Pedido(
        idPedido: 'ord-102',
        usuarioId: '202312045',
        items: const [
          PedidoItem(
            idProducto: 'prod-01',
            nombre: 'Quesadilla de chicharron',
            precioUnitario: 28.0,
            cantidad: 1,
          ),
        ],
        total: 28.0,
        estado: OrderStatus.entregado,
        fechaCreacion: DateTime(2026, 11, 28, 11, 15),
      ),
    ],
  );

  final service = AdminOperationsService(
    productRepository: repo,
    orderRepository: repo,
  );

  // 1. Filtrado combinado por estado y usuarioId
  final filtered = await service.searchOrders(
    actorRole: UserRole.admin,
    filter: const AdminOrderFilter(
      status: OrderStatus.entregado,
      usuarioId: '202312045',
    ),
  );
  assert(filtered.length == 1 && filtered.first.idPedido == 'ord-102');

  // 2. Resumen administrativo de productos y pedidos
  final summary = await service.loadSummary(actorRole: UserRole.admin);
  assert(summary.totalProductos == 2);
  assert(summary.productosDisponibles == 1);
  assert(summary.productosAgotados == 1);
  assert(summary.pedidosPorEstado[OrderStatus.listo] == 1);
  assert(summary.pedidosPorEstado[OrderStatus.entregado] == 1);
  assert(summary.montoTotalEntregado == 28.0);

  print('OK: Verificacion del 28 de noviembre completada.');
}