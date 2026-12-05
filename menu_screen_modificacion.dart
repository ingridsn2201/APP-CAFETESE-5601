import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/routes.dart';
import '../data/mock_productos.dart';
import '../models/producto.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/aviso_pedido.dart';
import '../widgets/catalogo_navegacion.dart';
import '../widgets/categoria_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/producto_card.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const _categoriaTodos = 'Todos';
  static const _carpetaFotos = 'assets/images/productos/';

  final _busquedaController = TextEditingController();
  String _categoriaSeleccionada = _categoriaTodos;
  AssetBundle? _bundle;
  Future<Map<String, String>>? _fotos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (!identical(bundle, _bundle)) {
      _bundle = bundle;
      _fotos = _cargarFotos(bundle);
    }
  }

  Future<Map<String, String>> _cargarFotos(AssetBundle bundle) async {
    final manifiesto = await AssetManifest.loadFromAssetBundle(bundle);
    final archivos =
        manifiesto
            .listAssets()
            .where((ruta) => ruta.startsWith(_carpetaFotos))
            .toList()
          ..sort();
    final nombreFoto = RegExp(
      r'^([^/]+)\.(webp|jpe?g|png)$',
      caseSensitive: false,
    );
    final fotos = <String, String>{};
    for (final ruta in archivos) {
      final id = nombreFoto
          .firstMatch(ruta.substring(_carpetaFotos.length))
          ?.group(1);
      if (id != null) fotos.putIfAbsent(id, () => ruta);
    }
    return fotos;
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estado = AppStateScope.of(context);
    final productos = _filtrarProductos(estado.productos);
    final sinExistencias =
        productos.isNotEmpty &&
        productos.every(
          (producto) =>
              !producto.disponible || producto.cantidadDisponible <= 0,
        );

    return LayoutBuilder(
      builder: (context, constraints) {
        final lateral = constraints.maxWidth >= 900;
        final navegacion = CatalogoNavegacion(
          cantidadCarrito: estado.totalItemsCarrito,
          hayPedidoActivo: estado.pedidoActivo != null,
          lateral: lateral,
          extendida: constraints.maxWidth >= 1200,
        );
        final catalogo = FutureBuilder<Map<String, String>>(
          future: _fotos,
          builder: (context, snapshot) => _contenido(
            context,
            estado,
            productos,
            snapshot.data ?? const {},
            sinExistencias,
          ),
        );

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 62,
            title: const _MarcaCatalogo(),
            actions: [
              PopupMenuButton<String>(
                tooltip: 'Cuenta',
                icon: const Icon(Icons.account_circle_outlined),
                onSelected: (value) {
                  if (value == 'admin') {
                    Navigator.pushNamed(context, AppRoutes.admin);
                  } else if (value == 'logout') {
                    estado.cerrarSesion();
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.bienvenida,
                      (route) => false,
                    );
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'user',
                    enabled: false,
                    child: Text(estado.usuario.nombre),
                  ),
                  if (estado.usuario.esAdministrador)
                    const PopupMenuItem(
                      value: 'admin',
                      child: Text('Panel administrativo'),
                    ),
                  const PopupMenuItem(
                    value: 'logout',
                    child: Text('Cerrar sesión'),
                  ),
                ],
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            bottom: lateral,
            child: Row(
              children: [
                if (lateral) navegacion,
                Expanded(child: catalogo),
              ],
            ),
          ),
          bottomNavigationBar: lateral ? null : navegacion,
        );
      },
    );
  }

  Widget _contenido(
    BuildContext context,
    AppState estado,
    List<Producto> productos,
    Map<String, String> fotos,
    bool sinExistencias,
  ) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        const anchoMaximo = 1160.0;
        final margenBase = constraints.maxWidth >= 720 ? 24.0 : 16.0;
        final margen = ((constraints.maxWidth - anchoMaximo) / 2)
            .clamp(margenBase, double.infinity)
            .toDouble();
        final ancho = constraints.maxWidth - margen * 2;
        final textoAmpliado = MediaQuery.textScalerOf(context).scale(16) > 20;
        final columnas = switch (ancho) {
          >= 1100 when !textoAmpliado => 4,
          >= 655 when !textoAmpliado => 3,
          >= 650 => 2,
          >= 348 when !textoAmpliado => 2,
          _ => 1,
        };
        final primerNombre = estado.usuario.nombre
            .trim()
            .split(RegExp(r'\s+'))
            .first;

        return CustomScrollView(
          key: const PageStorageKey('catalogo'),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(margen, 14, margen, 22),
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'Hola, $primerNombre',
                            style: tema.textTheme.headlineSmall,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const _BannerPedidos(),
                        const SizedBox(height: 12),
                        TextField(
                          key: const ValueKey('menu-busqueda'),
                          controller: _busquedaController,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Buscar en el menú',
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _busquedaController.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Limpiar búsqueda',
                                    onPressed: () =>
                                        setState(_busquedaController.clear),
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          key: const PageStorageKey('menu-categorias'),
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            spacing: 8,
                            children: [
                              for (final categoria in const [
                                _categoriaTodos,
                                ...categoriasMock,
                              ])
                                CategoriaChip(
                                  texto: categoria,
                                  seleccionada:
                                      categoria == _categoriaSeleccionada,
                                  onSelected: (_) => setState(
                                    () => _categoriaSeleccionada = categoria,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                _categoriaSeleccionada == _categoriaTodos
                                    ? 'Menú disponible'
                                    : _categoriaSeleccionada,
                                style: tema.textTheme.titleLarge,
                              ),
                            ),
                            Text(
                              productos.length == 1
                                  ? '1 producto'
                                  : '${productos.length} productos',
                              style: tema.textTheme.labelLarge?.copyWith(
                                color: colores.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (sinExistencias) ...[
                          const AvisoPedido(
                            texto: 'Los productos de esta selección están agotados.',
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                  if (productos.isEmpty)
                    SliverToBoxAdapter(
                      child: EmptyState(
                        icon: Icons.search_off,
                        titulo: _busquedaController.text.trim().isEmpty
                            ? 'No hay productos en esta categoría'
                            : 'No encontramos productos',
                        mensaje:
                            'Prueba con otro alimento, bebida o categoría.',
                      ),
                    )
                  else
                    _CuadriculaProductos(
                      productos: productos,
                      columnas: columnas,
                      fotos: fotos,
                      puedeAgregar: (producto) =>
                          estado.unidadesParaAgregar(producto.id) > 0,
                      onSeleccionar: (producto) => Navigator.pushNamed(
                        context,
                        AppRoutes.producto,
                        arguments: producto.id,
                      ),
                      onAgregar: (producto) {
                        if (estado.agregarAlCarrito(producto) == 0) return;
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text('${producto.nombre} agregado.'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                      },
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  List<Producto> _filtrarProductos(List<Producto> productos) {
    final categoria = _categoriaSeleccionada;
    final busqueda = _normalizar(_busquedaController.text);
    return productos.where((producto) {
      final coincideCategoria =
          categoria == _categoriaTodos || producto.categoria == categoria;
      final coincideBusqueda =
          busqueda.isEmpty ||
          _normalizar(
            '${producto.nombre} ${producto.descripcion} ${producto.categoria}',
          ).contains(busqueda);
      return coincideCategoria && coincideBusqueda;
    }).toList();
  }
}

class _MarcaCatalogo extends StatelessWidget {
  const _MarcaCatalogo();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colores.primary,
            borderRadius: BorderRadius.circular(AppTheme.radioControl),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              Icons.local_cafe_outlined,
              color: colores.onPrimary,
              size: 22,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            'CAFETESE',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tema.textTheme.titleLarge?.copyWith(
              color: colores.secondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _BannerPedidos extends StatelessWidget {
  const _BannerPedidos();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colores.secondary,
        borderRadius: BorderRadius.circular(AppTheme.radioTarjeta),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colores.tertiary,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.schedule_rounded,
                  color: colores.onTertiary,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pide con anticipación',
                    style: tema.textTheme.titleMedium?.copyWith(
                      color: colores.onSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Recoge tu pedido en la cafetería.',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: colores.onSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CuadriculaProductos extends StatelessWidget {
  const _CuadriculaProductos({
    required this.productos,
    required this.columnas,
    required this.fotos,
    required this.puedeAgregar,
    required this.onSeleccionar,
    required this.onAgregar,
  });

  final List<Producto> productos;
  final int columnas;
  final Map<String, String> fotos;
  final bool Function(Producto) puedeAgregar;
  final ValueChanged<Producto> onSeleccionar;
  final ValueChanged<Producto> onAgregar;

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemCount: (productos.length / columnas).ceil(),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, fila) {
        final inicio = fila * columnas;
        return Row(
          key: ValueKey('catalogo-fila-$fila'),
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = inicio; i < inicio + columnas; i++)
              Expanded(
                child: i < productos.length
                    ? ProductoCard(
                        key: ValueKey(productos[i].id),
                        producto: productos[i],
                        rutaFoto: fotos[productos[i].id],
                        horizontal: columnas == 1,
                        onSeleccionar: () => onSeleccionar(productos[i]),
                        onAgregar: puedeAgregar(productos[i])
                            ? () => onAgregar(productos[i])
                            : null,
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        );
      },
    );
  }
}

String _normalizar(String value) {
  return value
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ü', 'u')
      .replaceAll('ñ', 'n');
}
