import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../widgets/bienvenida_visual.dart';
import '../widgets/boton_principal.dart';
import '../widgets/contenido_adaptable.dart';

class BienvenidaScreen extends StatelessWidget {
  const BienvenidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final amplia = constraints.maxWidth >= 720;
            final espacio = amplia ? 32.0 : 20.0;
            final presentacion = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: amplia
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: amplia
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colores.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(11),
                        child: Icon(
                          Icons.local_cafe_outlined,
                          color: colores.onPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'TESE',
                      style: tema.textTheme.titleMedium?.copyWith(
                        color: colores.primary,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Cafetería TESE',
                  textAlign: amplia ? TextAlign.start : TextAlign.center,
                  style:
                      (amplia
                              ? tema.textTheme.displaySmall
                              : tema.textTheme.headlineMedium)
                          ?.copyWith(color: colores.primary),
                ),
                const SizedBox(height: 12),
                Text(
                  'Ordena con anticipación y recoge tu pedido en la cafetería.',
                  textAlign: amplia ? TextAlign.start : TextAlign.center,
                  style: tema.textTheme.bodyLarge?.copyWith(
                    color: colores.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: amplia ? 320 : double.infinity,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BotonPrincipal(
                        texto: 'Iniciar sesión',
                        icon: Icons.login,
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.login),
                      ),
                      const SizedBox(height: 10),
                      BotonPrincipal(
                        texto: 'Crear cuenta',
                        icon: Icons.person_add_alt_1,
                        secundario: true,
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.registro),
                      ),
                    ],
                  ),
                ),
              ],
            );

            return SingleChildScrollView(
              padding: EdgeInsets.all(espacio),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - espacio * 2)
                      .clamp(0.0, double.infinity)
                      .toDouble(),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: amplia
                          ? 980
                          : ContenidoAdaptable.anchoFormulario,
                    ),
                    child: amplia
                        ? Row(
                            children: [
                              Expanded(child: presentacion),
                              const SizedBox(width: 44),
                              const Expanded(child: BienvenidaVisual()),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              presentacion,
                              const SizedBox(height: 24),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 340,
                                ),
                                child: const BienvenidaVisual(),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
