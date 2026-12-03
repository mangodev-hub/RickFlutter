import 'package:material_ui/material_ui.dart';

import '../models/character.dart';
import '../theme/app_theme.dart';
import '../utils/spanish.dart';

/// Punto de color + "Vivo · Humano".
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.character});

  final Character character;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = statusColor(lifeStatusOf(character));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 6)],
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '${statusEs(character)} · ${speciesEs(character)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
