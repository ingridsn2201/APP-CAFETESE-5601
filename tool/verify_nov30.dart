import '../lib/core/models/order_status.dart';
import '../lib/core/models/pedido.dart';
import '../lib/core/models/producto.dart';
import '../lib/core/security/access_policy.dart';
import '../lib/features/admin/admin_module_factory.dart';
import '../lib/features/admin/domain/admin_order_filter.dart';

Future<void> main() async {
  // 1. Verificar bloqueo de seguridad cuando el controlador inicia como alumno
  final studentController = AdminModuleFactory.createInMemoryController(
    actorRole: UserRole.alumno,
  );
  await studentController.refreshAll();
  assert(studentController.state.errorMessage != null);

  // 2. Flujo completo de administracion mediante AdminPanelController
  final adminController = AdminModuleFactory.createInMemoryController(
    actorRole: UserRole.admin,
    initialProducts: [
      Producto(
        idProducto: 'prod-301',
        nombre: 'Molletes con pico de gallo',
        precio: 32.0,
        stock: 5,
        disponible: true,
      ),
    ],
    initialOrders: [
      Pedido(
        idPedido: 'ord-301',
        usuarioId: '202312077',
        items: const [
          PedidoItem(
            idProducto: 'prod-301',
            nombre: 'Molletes con pico de gallo',
            precioUnitario: 32.0,
            cantidad: 2,
          ),
        ],
        total: 64.0,
        estado: OrderStatus.recibido,
        fechaCreacion: DateTime(2026, 11, 30, 9, 15),
      ),
    ],
  );

  await adminController.refreshAll();
  assert(adminController.state.errorMessage == null);
  assert(adminController.state.productos.length == 1);
  assert(adminController.state.pedidos.length == 1);

  // 3. Registrar producto nuevo desde el controlador
  final added = await adminController.addProduct(
    Producto(
      idProducto: 'prod-302',
      nombre: 'Agua de horchata 500ml',
      precio: 16.0,
      stock: 0,
      disponible: true, // Debe normalizarse a false por stock = 0
    ),
  );
  assert(added);
  final horchata = adminController.state.productos
      .firstWhere((p) => p.idProducto == 'prod-302');
  assert(horchata.disponible == false);

  // 4. Avanzar estado del pedido hasta entregado y verificar monto en resumen
  var pedido = adminController.state.pedidos.first;
  assert(await adminController.advanceOrder(pedido)); // en_preparacion
  pedido = adminController.state.pedidos.first;
  assert(await adminController.advanceOrder(pedido)); // listo
  pedido = adminController.state.pedidos.first;
  assert(await adminController.advanceOrder(pedido)); // entregado

  assert(adminController.state.summary?.montoTotalEntregado == 64.0);

  // 5. Filtrar por estado recibido (debe quedar vacio)
  final filteredOk = await adminController.applyFilter(
    const AdminOrderFilter(status: OrderStatus.recibido),
  );
  assert(filteredOk);
  assert(adminController.state.pedidos.isEmpty);

  print('OK: Verificacion del 30 de noviembre completada.');
}