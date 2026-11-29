class FirestorePaths {
  const FirestorePaths._();

  // Colecciones principales
  static const String collectionUsuarios = 'usuarios';
  static const String collectionProductos = 'productos';
  static const String collectionPedidos = 'pedidos';

  // Campos comunes de Producto
  static const String fieldIdProducto = 'idProducto';
  static const String fieldNombre = 'nombre';
  static const String fieldPrecio = 'precio';
  static const String fieldStock = 'stock';
  static const String fieldDisponible = 'disponible';

  // Campos comunes de Pedido
  static const String fieldUsuarioId = 'usuarioId';
  static const String fieldItems = 'items';
  static const String fieldTotal = 'total';
  static const String fieldEstado = 'estado';
  static const String fieldFechaCreacion = 'fechaCreacion';
  static const String fieldMetodoPago = 'metodoPago';

  // Estados permitidos de Pedido
  static const String estadoRecibido = 'recibido';
  static const String estadoEnPreparacion = 'en_preparacion';
  static const String estadoListo = 'listo';
  static const String estadoEntregado = 'entregado';
  static const String estadoCancelado = 'cancelado';
}