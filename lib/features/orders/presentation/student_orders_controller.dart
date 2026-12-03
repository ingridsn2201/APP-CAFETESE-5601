import '../../../core/security/access_policy.dart';
import '../../admin/data/in_memory_admin_repository.dart';
import '../domain/student_order_service.dart';
import 'student_orders_state.dart';

class StudentOrdersController {
  final StudentOrderService _service;
  final UserRole? actorRole;
  final String usuarioId;

  StudentOrdersState _state = const StudentOrdersState();
  StudentOrdersState get state => _state;

  StudentOrdersController({
    required StudentOrderService service,
    required this.actorRole,
    required this.usuarioId,
  }) : _service = service;

  /// Carga el menú disponible y el seguimiento de pedidos propios del alumno.
  Future<void> refreshAll() async {
    _state = _state.copyWith(isLoading: true, clearError: true);
    try {
      final menu = await _service.getAvailableMenu();
      final misPedidos = await _service.getMyOrders(
        actorRole: actorRole,
        usuarioId: usuarioId,
      );
      _state = _state.copyWith(
        isLoading: false,
        menu: menu,
        misPedidos: misPedidos,
        clearError: true,
      );
    } on AdminPermissionException catch (e) {
      _state = _state.copyWith(isLoading: false, errorMessage: e.message);
    } on AdminValidationException catch (e) {
      _state = _state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Error inesperado al cargar pedidos del alumno: $e',
      );
    }
  }

  /// Crea un pedido para el alumno autenticado y sincroniza menú y seguimiento.
  Future<bool> submitOrder({
    required String idPedido,
    required Map<String, int> quantitiesByProductId,
    String metodoPago = 'efectivo',
    DateTime? createdAt,
  }) async {
    _state = _state.copyWith(isLoading: true, clearError: true);
    try {
      await _service.placeOrder(
        actorRole: actorRole,
        idPedido: idPedido,
        usuarioId: usuarioId,
        quantitiesByProductId: quantitiesByProductId,
        metodoPago: metodoPago,
        createdAt: createdAt,
      );
      await refreshAll();
      return _state.errorMessage == null;
    } on AdminPermissionException catch (e) {
      _state = _state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } on AdminValidationException catch (e) {
      _state = _state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Error al registrar pedido: $e',
      );
      return false;
    }
  }
}