import '../../../core/models/order_status.dart';
import '../../../core/models/pedido.dart';
import '../../../core/models/producto.dart';

enum AdminAlertSeverity {
  info,
  warning,
  critical,
}

class AdminDashboardAlert {
  final String code;
  final String title;
  final String detail;
  final AdminAlertSeverity severity;

  const AdminDashboardAlert({
    required this.code,
    required this.title,
    required this.detail,
    required this.severity,
  });

  static List<AdminDashboardAlert> evaluate({
    required List<Producto> productos,
    required List<Pedido> pedidos,
    int lowStockThreshold = 3,
  }) {
    final alerts = <AdminDashboardAlert>[];

    final outOfStock = productos
        .where((p) => p.stock <= 0 || !p.disponible)
        .map((p) => p.nombre)
        .toList(growable: false);
    if (outOfStock.isNotEmpty) {
      alerts.add(
        AdminDashboardAlert(
          code: 'OUT_OF_STOCK',
          title: 'Productos agotados o no disponibles (${outOfStock.length})',
          detail: outOfStock.join(', '),
          severity: AdminAlertSeverity.critical,
        ),
      );
    }

    final lowStock = productos
        .where((p) => p.stock > 0 && p.stock <= lowStockThreshold && p.disponible)
        .map((p) => '${p.nombre} (${p.stock})')
        .toList(growable: false);
    if (lowStock.isNotEmpty) {
      alerts.add(
        AdminDashboardAlert(
          code: 'LOW_STOCK',
          title: 'Productos con stock bajo (${lowStock.length})',
          detail: lowStock.join(', '),
          severity: AdminAlertSeverity.warning,
        ),
      );
    }

    final pendingOrders = pedidos
        .where(
          (o) =>
              o.estado == OrderStatus.recibido ||
              o.estado == OrderStatus.enPreparacion,
        )
        .length;
    if (pendingOrders > 0) {
      alerts.add(
        AdminDashboardAlert(
          code: 'ACTIVE_KITCHEN_QUEUE',
          title: 'Pedidos activos en cola ($pendingOrders)',
          detail: 'Incluye estados recibido y en_preparacion.',
          severity: AdminAlertSeverity.info,
        ),
      );
    }

    return List.unmodifiable(alerts);
  }
}