import '../../../core/models/order_status.dart';
import '../../../core/models/pedido.dart';

class AdminOrderFilter {
  final OrderStatus? status;
  final String? usuarioId;
  final DateTime? fromDate;
  final DateTime? toDate;

  const AdminOrderFilter({
    this.status,
    this.usuarioId,
    this.fromDate,
    this.toDate,
  });

  bool matches(Pedido pedido) {
    if (status != null && pedido.estado != status) {
      return false;
    }

    if (usuarioId != null && usuarioId!.trim().isNotEmpty) {
      final normalizedQuery = usuarioId!.trim().toLowerCase();
      if (!pedido.usuarioId.toLowerCase().contains(normalizedQuery)) {
        return false;
      }
    }

    if (fromDate != null && pedido.fechaCreacion.isBefore(fromDate!)) {
      return false;
    }

    if (toDate != null && pedido.fechaCreacion.isAfter(toDate!)) {
      return false;
    }

    return true;
  }
}