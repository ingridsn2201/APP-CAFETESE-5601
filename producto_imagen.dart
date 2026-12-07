import 'package:flutter/material.dart';

import '../models/producto.dart';
import '../utils/iconos_producto.dart';

/// Mapa de URLs directas por ID exacto del producto (`p001` a `p030`).
/// Si falta una URL o falla la carga en red, se muestra `fichaVisualProducto`.
const Map<String, String> _urlsPorId = {
  'p001': // Torta de huevo
      'https://sazondelcorazon.wordpress.com/wp-content/uploads/2011/01/pb100008.jpg',
  'p002': // Chilaquiles verdes
      'https://s3.amazonaws.com/static.realcaliforniamilk.com/media/recipes_2/Chilaquiles500x500.jpg',
  'p003': // Chilaquiles rojos
      'https://cdn.blog.paulinacocina.net/wp-content/uploads/2024/01/chilaquiles-rojos-con-queso-Paulina-Cocina-Recetas-1722251875.jpg',
  'p004': // Molletes con queso
      'https://lechedecalifornia.com/static.lechedecalifornia.com/media/recipes_2/molletes-frijol-y-queso.jpg',
  'p005': // Molletes dulces
      'https://inmamamaggieskitchen.com/wp-content/uploads/2022/06/Sweet-Molletes-Dulces-1024x960.jpg',
  'p006': // Huevos a la mexicana
      'https://editorialtelevisa.brightspotcdn.com/wp-content/uploads/2021/03/como-hacer-huevo-a-la-mexicana.jpg',
  'p007': // Enchiladas verdes
      'https://cdn7.kiwilimon.com/recetaimagen/26245/640x640/38984.jpg.jpg',
  'p008': // Torta de milanesa
      'https://www.casademexico.es/wpcontent/uploads/2024/04/Torta-de-milanesa-listado.jpg',
  'p009': // Torta de jamón (rescatada de tu lista anterior)
      'https://cdn.blog.paulinacocina.net/wp-content/uploads/2023/06/el-chavo-torta-de-jamon.jpg',
  'p010': // Sincronizadas
      'https://olorahierbabuena.com/wp-content/uploads/2018/04/Sincronizadas-o-tortitas-de-jamon-dulce-y-queso-sarten-.jpg',
  'p011': // Quesadilla de queso
      'https://cdn7.kiwilimon.com/recetaimagen/37320/640x426/47004.jpg.webp',
  'p012': // Quesadilla de tinga
      'https://tortaslosglobos.com/wp-content/uploads/2020/09/Quesadilla.jpg',
  'p013': // Tacos dorados de pollo
      'https://cdn7.kiwilimon.com/brightcove/7059/7059.jpg',
  'p014': // Hamburguesa sencilla
      'https://img.hogar.mapfre.es/wp-content/uploads/2018/09/hamburguesa-sencilla.jpg',
  'p015': // Sandwich integral
      'https://www.unileverfoodsolutions.com.mx/dam/global-ufs/mcos/NOLA/calcmenu/recipes/MX-recipes/general/club-sandwich/main-header.jpg',
  'p016': // Papas a la francesa
      'https://hamburguesasgarfields.com/wp-content/uploads/2018/01/French-Fries-french-fries-1-1-862x582.jpg',
  'p017': // Nachos con queso
      'https://okdiario.com/img/2018/02/27/nachos-con-queso.jpg',
  'p018': // Hot dog clásico
      'https://www.sabor.eluniverso.com/wp-content/uploads/2024/04/shutterstock_1922473676.jpg',
  'p019': // Vaso de fruta picada
      'https://t3.ftcdn.net/jpg/02/70/96/28/240_F_270962851_BKcCYuvvJ3rThqArGhZ9FXIfQlvAAYoB.jpg',
  'p020': // Palomitas naturales
      'https://media.cocinavital.mx/2017/10/palomitas-naturales-1.jpg',
  'p021': // Café americano
      'https://i.blogs.es/139e0f/cafe-americano2/1366_2000.jpeg',
  'p022': // Capuchino
      'https://cdn7.kiwilimon.com/recetaimagen/38510/640x426/49413.jpg.webp',
  'p023': // Chocolate caliente
      'https://cocinaconcoqui.com/wp-content/uploads/2025/12/chocolate-caliente-casero-600x620.jpg',
  'p024': // Agua de jamaica
      'https://images.cookforyourlife.org/wp-content/uploads/2015/08/shutterstock_1081702016-1536x1024-1.jpg',
  'p025': // Agua de horchata
      'https://images.aws.nestle.recipes/original/8eaf50148ed521383df5d9793cba995f_whatsapp_image_2022-04-28_at_1.00.26_pm_(2).jpeg',
  'p026': // Jugo de naranja
      'https://media.glamour.mx/photos/653836ba50e780930c5400e8/16:9/w_1600,c_limit/tomar-jugo-de-naranja-beneficios.jpg',
  'p027': // Gelatina
      'https://dgari.com/wp-content/uploads/2020/09/vasitos-de-gelatina-de-fresa-con-yogurt-griego.jpg',
  'p028': // Rebanada de pastel
      'https://cafedelaflor.com/images/productos/20230323135538pag.web_-_2023-03-23t135515.640.jpg',
  'p029': // Dona glaseada
      'https://lecaroz.com/wp-content/uploads/2024/05/Dona-Chocolate-V-1.jpg',
  'p030': // Galletas con chispas
      'https://cdn7.kiwilimon.com/recetaimagen/3329/640x426/38990.jpg.webp',
};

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
    final ruta = rutaFoto ?? _urlsPorId[producto.id]?.trim();
    if (ruta == null || ruta.isEmpty) return alternativa;

    if (ruta.startsWith('http://') || ruta.startsWith('https://')) {
      return Image.network(
        ruta,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) => alternativa,
      );
    }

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




