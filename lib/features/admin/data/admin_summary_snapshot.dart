import '../../../core/models/order_status.dart';
import '../../../core/models/pedido.dart';
import '../../../core/models/producto.dart';

class AdminSummarySnapshot {
  final int totalProductos;
  final int productosDisponibles;
  final int productosAgotados;
  final Map<OrderStatus, int> pedidosPorEstado;
  final double montoTotalEntregado;

  const AdminSummarySnapshot({
    required this.totalProductos,
    required this.productosDisponibles,
    required this.productosAgotados,
    required this.pedidosPorEstado,
    required this.montoTotalEntregado,
  });

  factory AdminSummarySnapshot.fromState({
    required List<Producto> productos,
    required List<Pedido> pedidos,
  }) {
    final counts = <OrderStatus, int>{
      for (final state in OrderStatus.values) state: 0,
    };

    var deliveredAmount = 0.0;
    for (final pedido in pedidos) {
      counts[pedido.estado] = (counts[pedido.estado] ?? 0) + 1;
      if (pedido.estado == OrderStatus.entregado) {
        deliveredAmount += pedido.total;
      }
    }

    var availableCount = 0;
    var outOfStockCount = 0;
    for (final producto in productos) {
      if (producto.stock <= 0 || !producto.disponible) {
        outOfStockCount++;
      }
      if (producto.disponible && producto.stock > 0) {
        availableCount++;
      }
    }

    return AdminSummarySnapshot(
      totalProductos: productos.length,
      productosDisponibles: availableCount,
      productosAgotados: outOfStockCount,
      pedidosPorEstado: Map.unmodifiable(counts),
      montoTotalEntregado: deliveredAmount,
    );
  }
}