import 'dart:io';

void main() {
  final lt = String.fromCharCode(60);
  final gt = String.fromCharCode(62);

  final connectorCode = '''import '../../../core/security/access_policy.dart';
import '../../cafetese/cafetese_module_factory.dart';
import 'firestore_admin_repository.dart';
import 'firestore_sdk_bridge.dart';

/// Adaptador listo para conectar FirebaseFirestore.instance en Flutter:
/// ```dart
/// final db = FirebaseFirestore.instance;
/// final bundle = FirebaseFirestoreConnector.createBundle(
///   getCollectionDocs: (col) async {
///     final snap = await db.collection(col).get();
///     return {for (final d in snap.docs) d.id: d.data()};
///   },
///   setDoc: ({required collection, required docId, required data}) =>
///       db.collection(collection).doc(docId).set(data),
///   watchCollectionDocs: (col) => db.collection(col).snapshots().map(
///     (snap) => {for (final d in snap.docs) d.id: d.data()},
///   ),
///   adminRole: UserRole.admin,
///   studentRole: UserRole.alumno,
///   studentUserId: uid,
/// );
/// ```
class FirebaseFirestoreConnector {
  const FirebaseFirestoreConnector._();

  static FirestoreSdkBridge createBridge({
    required RawSnapshotFetcher getCollectionDocs,
    required RawDocumentWriter setDoc,
    required RawCollectionStream watchCollectionDocs,
  }) {
    return FirestoreSdkBridge(
      fetchCollection: getCollectionDocs,
      writeDocument: setDoc,
      streamCollection: watchCollectionDocs,
    );
  }

  static CafeteseSessionBundle createBundle({
    required RawSnapshotFetcher getCollectionDocs,
    required RawDocumentWriter setDoc,
    required RawCollectionStream watchCollectionDocs,
    required UserRole? adminRole,
    required UserRole? studentRole,
    required String studentUserId,
  }) {
    final bridge = createBridge(
      getCollectionDocs: getCollectionDocs,
      setDoc: setDoc,
      watchCollectionDocs: watchCollectionDocs,
    );

    return CafeteseModuleFactory.createFromSdkBridge(
      bridge: bridge,
      adminRole: adminRole,
      studentRole: studentRole,
      studentUserId: studentUserId,
    );
  }
}
''';

  File('lib/features/admin/data/firebase_firestore_connector.dart')
      .writeAsStringSync(connectorCode);

  final screenCode = '''import 'package:flutter/material.dart';

import '../../../core/models/order_status.dart';
import '../../../core/models/pedido.dart';
import '../../../core/models/producto.dart';
import 'admin_panel_controller.dart';

class AdminPanelScreen extends StatefulWidget {
  final AdminPanelController controller;

  const AdminPanelScreen({
    super.key,
    required this.controller,
  });

  @override
  State${lt}AdminPanelScreen${gt} createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State${lt}AdminPanelScreen${gt} {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerUpdated);
    widget.controller.refreshAll();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdated);
    super.dispose();
  }

  void _onControllerUpdated() {
    if (mounted) setState(() {});
  }

  Future${lt}void${gt} _showAddProductDialog() async {
    final idCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '10');

    final created = await showDialog${lt}bool${gt}(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: idCtrl,
                decoration: const InputDecoration(labelText: 'ID (ej. prod-101)'),
              ),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Precio'),
              ),
              TextField(
                controller: stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stock inicial'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (created == true) {
      final producto = Producto(
        idProducto: idCtrl.text.trim(),
        nombre: nameCtrl.text.trim(),
        precio: double.tryParse(priceCtrl.text.trim()) ?? 0.0,
        stock: int.tryParse(stockCtrl.text.trim()) ?? 0,
        disponible: (int.tryParse(stockCtrl.text.trim()) ?? 0) ${gt} 0,
      );
      await widget.controller.addProduct(producto);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.controller.state;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('CAFETESE · Panel Admin'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: widget.controller.refreshAll,
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.restaurant_menu), text: 'Menú y Stock'),
              Tab(icon: Icon(Icons.receipt_long), text: 'Pedidos'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showAddProductDialog,
          child: const Icon(Icons.add),
        ),
        body: Column(
          children: [
            if (state.errorMessage != null)
              MaterialBanner(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red.shade100,
                actions: [
                  TextButton(
                    onPressed: widget.controller.clearFeedback,
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
            if (state.isLoading) const LinearProgressIndicator(),
            Expanded(
              child: TabBarView(
                children: [
                  _buildProductsTab(state.productos),
                  _buildOrdersTab(state.pedidos),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductsTab(List${lt}Producto${gt} productos) {
    if (productos.isEmpty) {
      return const Center(child: Text('No hay productos registrados.'));
    }
    return ListView.builder(
      itemCount: productos.length,
      itemBuilder: (context, index) {
        final item = productos[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(item.nombre),
            subtitle: Text(
              '\\\$\${item.precio.toStringAsFixed(2)} · Stock: \${item.stock}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: item.stock ${gt} 0
                      ? () => widget.controller
                          .setStock(item.idProducto, item.stock - 1)
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => widget.controller
                      .setStock(item.idProducto, item.stock + 1),
                ),
                Switch(
                  value: item.disponible,
                  onChanged: (val) => widget.controller
                      .toggleAvailability(item.idProducto, val),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrdersTab(List${lt}Pedido${gt} pedidos) {
    if (pedidos.isEmpty) {
      return const Center(child: Text('No hay pedidos activos.'));
    }
    return ListView.builder(
      itemCount: pedidos.length,
      itemBuilder: (context, index) {
        final pedido = pedidos[index];
        final isTerminal = pedido.estado == OrderStatus.entregado ||
            pedido.estado == OrderStatus.cancelado;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text('Pedido #\${pedido.idPedido} · \${pedido.estado.value}'),
            subtitle: Text(
              'Alumno: \${pedido.usuarioId} · Total: \\\$\${pedido.total.toStringAsFixed(2)}',
            ),
            trailing: isTerminal
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => widget.controller.advanceOrder(pedido),
                        child: const Text('Avanzar'),
                      ),
                      TextButton(
                        onPressed: () => widget.controller.cancelOrder(pedido),
                        child: const Text('Cancelar'),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
''';

  File('lib/features/admin/presentation/admin_panel_screen.dart')
      .writeAsStringSync(screenCode);

  final verifyCode = '''import 'dart:async';

import '../lib/core/models/order_status.dart';
import '../lib/core/models/producto.dart';
import '../lib/core/security/access_policy.dart';
import '../lib/features/admin/data/firebase_firestore_connector.dart';
import '../lib/features/admin/data/realtime_document_store.dart';

Future${lt}void${gt} main() async {
  final backing = ReactiveMapDocumentStore();

  final bundle = FirebaseFirestoreConnector.createBundle(
    getCollectionDocs: backing.readCollection,
    setDoc: backing.writeDocument,
    watchCollectionDocs: backing.watchCollection,
    adminRole: UserRole.admin,
    studentRole: UserRole.alumno,
    studentUserId: '202312106',
  );

  final seenStates = ${lt}OrderStatus${gt}[];
  final sub = bundle.orderTracker
      .watchMyOrders(actorRole: UserRole.alumno, usuarioId: '202312106')
      .listen((orders) {
    if (orders.isNotEmpty) {
      seenStates.add(orders.first.estado);
    }
  });
  await Future${lt}void${gt}.delayed(const Duration(milliseconds: 20));

  assert(
    await bundle.adminController.addProduct(
      Producto(
        idProducto: 'prod-901',
        nombre: 'Torta de milanesa',
        precio: 45.0,
        stock: 4,
        disponible: true,
      ),
    ),
  );

  assert(
    await bundle.studentController.submitOrder(
      idPedido: 'ord-901',
      quantitiesByProductId: const {'prod-901': 1},
      createdAt: DateTime(2026, 12, 6, 11, 0),
    ),
  );
  await Future${lt}void${gt}.delayed(const Duration(milliseconds: 20));

  await bundle.adminController.refreshAll();
  final pedido = bundle.adminController.state.pedidos.first;
  assert(await bundle.adminController.advanceOrder(pedido));
  await Future${lt}void${gt}.delayed(const Duration(milliseconds: 20));

  assert(
    seenStates.length == 2 &&
        seenStates[0] == OrderStatus.recibido &&
        seenStates[1] == OrderStatus.enPreparacion,
  );

  await sub.cancel();
  await backing.dispose();

  print('OK: Verificacion del 6 de diciembre completada.');
}
''';

  File('tool/verify_dec06.dart').writeAsStringSync(verifyCode);
}