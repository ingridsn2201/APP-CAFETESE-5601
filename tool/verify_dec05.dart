import 'dart:async';

import '../lib/core/models/order_status.dart';
import '../lib/core/models/producto.dart';
import '../lib/core/security/access_policy.dart';
import '../lib/features/cafetese/cafetese_module_factory.dart';

Future<void> main() async {
  final bundle = CafeteseModuleFactory.createLocalReactiveBundle(
    adminRole: UserRole.admin,
    studentRole: UserRole.alumno,
    studentUserId: '202312105',
  );

  // 1. Verificar que un controlador con rol alumno no puede operar como admin
  final blockedAdmin = CafeteseModuleFactory.createLocalReactiveBundle(
    adminRole: UserRole.alumno,
    studentRole: UserRole.alumno,
    studentUserId: '202312105',
  );
  await blockedAdmin.adminController.refreshAll();
  assert(blockedAdmin.adminController.state.errorMessage != null);
  await blockedAdmin.dispose();

  // 2. Suscribir seguimiento en tiempo real
  final states = <OrderStatus>[];
  final sub = bundle.orderTracker
      .watchMyOrders(actorRole: UserRole.alumno, usuarioId: '202312105')
      .listen((orders) {
    if (orders.isNotEmpty) {
      states.add(orders.first.estado);
    }
  });
  await Future<void>.delayed(const Duration(milliseconds: 20));

  // 3. Registrar producto y crear pedido del alumno
  assert(
    await bundle.adminController.addProduct(
      Producto(
        idProducto: 'prod-801',
        nombre: 'Quesadillas fritas',
        precio: 38.0,
        stock: 5,
        disponible: true,
      ),
    ),
  );

  await bundle.studentController.refreshAll();
  assert(bundle.studentController.state.menu.length == 1);

  assert(
    await bundle.studentController.submitOrder(
      idPedido: 'ord-801',
      quantitiesByProductId: const {'prod-801': 2},
      createdAt: DateTime(2026, 12, 5, 10, 30),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 20));

  // 4. Avanzar estado desde admin y comprobar stream del alumno
  await bundle.adminController.refreshAll();
  final pedido = bundle.adminController.state.pedidos.first;
  assert(await bundle.adminController.advanceOrder(pedido));
  await Future<void>.delayed(const Duration(milliseconds: 20));

  assert(
    states.length == 2 &&
        states[0] == OrderStatus.recibido &&
        states[1] == OrderStatus.enPreparacion,
  );

  await sub.cancel();
  await bundle.dispose();

  print('OK: Verificacion del 5 de diciembre completada.');
}
