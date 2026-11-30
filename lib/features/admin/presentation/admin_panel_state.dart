import '../../../core/models/pedido.dart';
import '../../../core/models/producto.dart';
import '../data/admin_summary_snapshot.dart';
import '../domain/admin_dashboard_alert.dart';
import '../domain/admin_order_filter.dart';

class AdminPanelState {
  final bool isLoading;
  final List<Producto> productos;
  final List<Pedido> pedidos;
  final AdminOrderFilter activeFilter;
  final AdminSummarySnapshot? summary;
  final List<AdminDashboardAlert> alerts;
  final String? errorMessage;

  const AdminPanelState({
    this.isLoading = false,
    this.productos = const <Producto>[],
    this.pedidos = const <Pedido>[],
    this.activeFilter = const AdminOrderFilter(),
    this.summary,
    this.alerts = const <AdminDashboardAlert>[],
    this.errorMessage,
  });

  AdminPanelState copyWith({
    bool? isLoading,
    List<Producto>? productos,
    List<Pedido>? pedidos,
    AdminOrderFilter? activeFilter,
    AdminSummarySnapshot? summary,
    List<AdminDashboardAlert>? alerts,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AdminPanelState(
      isLoading: isLoading ?? this.isLoading,
      productos: productos ?? this.productos,
      pedidos: pedidos ?? this.pedidos,
      activeFilter: activeFilter ?? this.activeFilter,
      summary: summary ?? this.summary,
      alerts: alerts ?? this.alerts,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}