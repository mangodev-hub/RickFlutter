import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';

/// Imagen de red que llena el espacio que le da su padre:
/// caja gris mientras carga, aparición suave y un ícono discreto si falla.
/// El padre siempre debe fijar su tamaño (SizedBox, AspectRatio...)
/// para que el diseño no salte cuando llega la imagen.
class NetworkImageBox extends StatelessWidget {
  const NetworkImageBox({super.key, required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final broken = Center(
      child: Icon(
        Icons.broken_image_outlined,
        color: colors.onSurfaceVariant.withValues(alpha: 0.4),
      ),
    );

    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: SizedBox.expand(
        child: !url.isUsable
            ? broken
            : Image.network(
                url!,
                fit: BoxFit.cover,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded) return child;
                  return AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOut,
                    child: child,
                  );
                },
                errorBuilder: (context, error, stackTrace) => broken,
              ),
      ),
    );
  }
}
