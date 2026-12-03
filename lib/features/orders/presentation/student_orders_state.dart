import '../../../core/models/order_status.dart';
import '../../../core/models/pedido.dart';
import '../../../core/models/producto.dart';

class StudentOrdersState {
  final bool isLoading;
  final List<Producto> menu;
  final List<Pedido> misPedidos;
  final String? errorMessage;

  const StudentOrdersState({
    this.isLoading = false,
    this.menu = const <Producto>[],
    this.misPedidos = const <Pedido>[],
    this.errorMessage,
  });

  /// Devuelve el pedido activo más reciente que aún no llega a estado final.
  Pedido? get activeOrder {
    for (final pedido in misPedidos.reversed) {
      if (pedido.estado != OrderStatus.entregado &&
          pedido.estado != OrderStatus.cancelado) {
        return pedido;
      }
    }
    return null;
  }

  StudentOrdersState copyWith({
    bool? isLoading,
    List<Producto>? menu,
    List<Pedido>? misPedidos,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StudentOrdersState(
      isLoading: isLoading ?? this.isLoading,
      menu: menu ?? this.menu,
      misPedidos: misPedidos ?? this.misPedidos,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}