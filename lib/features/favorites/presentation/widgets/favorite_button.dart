import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/core/presentation/motion.dart';
import 'package:pokedex/features/favorites/presentation/controllers/favorites_controller.dart';

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    super.key,
    required this.pokemonId,
    this.inactiveColor = const Color(0xFF818A9A),
  });

  final int pokemonId;
  final Color inactiveColor;
  static const _activeColor = Color(0xFFE5484D);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isFavorite = ref.watch(isFavoriteProvider(pokemonId));
    final label = isFavorite
        ? (l10n?.favoriteRemoveLabel ?? 'Quitar de favoritos')
        : (l10n?.favoriteAddLabel ?? 'Agregar a favoritos');
    void onToggle() => unawaited(toggleFavorite(ref, pokemonId));

    return Semantics(
      button: true,
      label: label,
      onTap: onToggle,
      excludeSemantics: true,
      child: IconButton(
        tooltip: label,
        onPressed: onToggle,
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        icon: AnimatedSwitcher(
          duration: motionDuration(context, const Duration(milliseconds: 250)),
          switchInCurve: Curves.easeOutBack,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            key: ValueKey(isFavorite),
            color: isFavorite ? _activeColor : inactiveColor,
          ),
        ),
      ),
    );
  }
}
