import 'package:flutter/material.dart';

IconData iconoProducto(String nombre) => switch (nombre) {
  'breakfast_dining' => Icons.breakfast_dining,
  'restaurant' => Icons.restaurant,
  'local_drink' => Icons.local_drink,
  'local_cafe' => Icons.local_cafe,
  'lunch_dining' => Icons.lunch_dining,
  'dinner_dining' => Icons.dinner_dining,
  'cake' => Icons.cake,
  _ => Icons.fastfood,
};

Widget fichaVisualProducto(String nombreProducto, int indice) {
  final colores = [
    const Color(0xFF80AEE8),
    const Color(0xFF5B0015),
    const Color(0xFF2E7D32),
    const Color(0xFFEF6C00),
    const Color(0xFF6A1B9A),
  ];

  final colorFondo = colores[indice % colores.length];
  final iniciales = nombreProducto
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
      .join();

  return Container(
    width: 68,
    height: 68,
    decoration: BoxDecoration(
      color: colorFondo,
      borderRadius: BorderRadius.circular(12),
    ),
    alignment: Alignment.center,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          iniciales,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        Text(
          '#${indice + 1}',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    ),
  );
}
