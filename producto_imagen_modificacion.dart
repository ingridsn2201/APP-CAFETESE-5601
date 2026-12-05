import 'package:flutter/material.dart';

import '../models/producto.dart';
import '../utils/iconos_producto.dart';

class ProductoImagen extends StatelessWidget {
  const ProductoImagen({
    required this.producto,
    this.rutaFoto,
    this.indice = 0,
    super.key,
  });

  final Producto producto;
  final String? rutaFoto;
  final int indice;

  @override
  Widget build(BuildContext context) {
    final alternativa = _ImagenAlternativa(
      producto: producto,
      indice: indice,
    );
    final ruta = rutaFoto;
    if (ruta == null) return alternativa;

    return Image.asset(
      ruta,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) => alternativa,
    );
  }
}

class _ImagenAlternativa extends StatelessWidget {
  const _ImagenAlternativa({
    required this.producto,
    required this.indice,
  });

  final Producto producto;
  final int indice;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final (fondo, tinta) = switch (producto.categoria) {
      'Desayunos' => (colores.tertiaryContainer, colores.onTertiaryContainer),
      'Bebidas' => (colores.primaryContainer, colores.onPrimaryContainer),
      'Postres' => (const Color(0xFFF2E4DD), const Color(0xFF70493C)),
      'Comidas' => (const Color(0xFFEAEADF), colores.onSecondaryContainer),
      _ => (colores.surfaceContainerHigh, colores.onSurfaceVariant),
    };

    return ExcludeSemantics(
      child: ColoredBox(
        color: fondo,
        child: Center(
          child: fichaVisualProducto(producto.nombre, indice),
        ),
      ),
    );
  }
}
