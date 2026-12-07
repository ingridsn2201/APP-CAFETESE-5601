import 'package:flutter/material.dart';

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
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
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

  Future<void> _showAddProductDialog() async {
    final idCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '10');

    final created = await showDialog<bool>(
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
        disponible: (int.tryParse(stockCtrl.text.trim()) ?? 0) > 0,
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

  Widget _buildProductsTab(List<Producto> productos) {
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
              '\$${item.precio.toStringAsFixed(2)} · Stock: ${item.stock}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: item.stock > 0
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

  Widget _buildOrdersTab(List<Pedido> pedidos) {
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
            title: Text('Pedido #${pedido.idPedido} · ${pedido.estado.value}'),
            subtitle: Text(
              'Alumno: ${pedido.usuarioId} · Total: \$${pedido.total.toStringAsFixed(2)}',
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
