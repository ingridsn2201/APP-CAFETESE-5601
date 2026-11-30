import '../../../core/models/order_status.dart';
import '../../../core/models/pedido.dart';
import '../../../core/models/producto.dart';
import '../../../core/security/access_policy.dart';
import '../data/in_memory_admin_repository.dart';
import '../domain/admin_operations_service.dart';
import '../domain/admin_order_filter.dart';
import 'admin_panel_state.dart';

class AdminPanelController {
  final AdminOperationsService _service;
  final UserRole? actorRole;

  AdminPanelState _state = const AdminPanelState();
  AdminPanelState get state => _state;

  AdminPanelController({
    required AdminOperationsService service,
    required this.actorRole,
  }) : _service = service;

  Future<void> refreshAll({AdminOrderFilter? filter}) async {
    final targetFilter = filter ?? _state.activeFilter;
    _state = _state.copyWith(
      isLoading: true,
      activeFilter: targetFilter,
      clearError: true,
    );

    try {
      final productos = await _service.loadCatalog();
      final pedidos = await _service.searchOrders(
        actorRole: actorRole,
        filter: targetFilter,
      );
      final summary = await _service.loadSummary(actorRole: actorRole);
      final alerts = await _service.loadOperationalAlerts(
        actorRole: actorRole,
      );

      _state = _state.copyWith(
        isLoading: false,
        productos: productos,
        pedidos: pedidos,
        summary: summary,
        alerts: alerts,
        clearError: true,
      );
    } on AdminPermissionException catch (e) {
      _state = _state.copyWith(isLoading: false, errorMessage: e.message);
    } on AdminValidationException catch (e) {
      _state = _state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Error inesperado en el panel administrativo: $e',
      );
    }
  }

  Future<bool> addProduct(Producto producto) async {
    return _runMutation(() async {
      await _service.registerProduct(
        actorRole: actorRole,
        producto: producto,
      );
    });
  }

  Future<bool> updateProductStock(String idProducto, int nuevoStock) async {
    return _runMutation(() async {
      await _service.setProductStock(
        actorRole: actorRole,
        idProducto: idProducto,
        nuevoStock: nuevoStock,
      );
    });
  }

  Future<bool> advanceOrder(Pedido pedido) async {
    return _runMutation(() async {
      await _service.advanceOrderStatus(
        actorRole: actorRole,
        pedido: pedido,
      );
    });
  }

  Future<bool> cancelOrder(String idPedido) async {
    return _runMutation(() async {
      await _service.cancelOrder(
        actorRole: actorRole,
        idPedido: idPedido,
      );
    });
  }

  Future<bool> applyFilter(AdminOrderFilter filter) async {
    await refreshAll(filter: filter);
    return _state.errorMessage == null;
  }

  Future<bool> _runMutation(Future<void> Function() action) async {
    _state = _state.copyWith(isLoading: true, clearError: true);
    try {
      await action();
      await refreshAll();
      return _state.errorMessage == null;
    } on AdminPermissionException catch (e) {
      _state = _state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } on AdminValidationException catch (e) {
      _state = _state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } on StateError catch (e) {
      _state = _state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }
}