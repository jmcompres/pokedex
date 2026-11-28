import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/core/presentation/placeholder_view.dart';
import 'package:pokedex/core/presentation/pokedex_scaffold.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/usecases/calculate_type_matchups.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/pokemon_detail_controller.dart';

class PokemonDetailScreen extends ConsumerWidget {
  const PokemonDetailScreen({super.key, required this.pokemonId});

  final int pokemonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pokemonDetailStateProvider(pokemonId));

    final title = switch (state) {
      DetailLoaded(:final detail) => _displayName(detail.pokemon.name),
      _ => 'Pokémon #${pokemonId.toString().padLeft(4, '0')}',
    };

    return PokedexScaffold(
      title: title,
      body: switch (state) {
        DetailLoading() => const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Cargando Pokémon'),
        ),
        DetailLoaded(:final detail, :final matchups) => _DetailContent(
          detail: detail,
          matchups: matchups,
          onRefresh: () async => refreshPokemonDetail(ref, pokemonId),
        ),
        DetailUnavailable(offline: true) => const PlaceholderView(
          icon: Icons.wifi_off_outlined,
          title: 'Sin datos offline',
          message: 'Este Pokémon todavía no está guardado en el dispositivo. Conéctate a internet para descargarlo.',
        ),
        DetailUnavailable() => const PlaceholderView(
          icon: Icons.search_off_outlined,
          title: 'Pokémon no disponible',
          message: 'Este Pokémon todavía no está en el catálogo local.',
        ),
        DetailError() => const PlaceholderView(
          icon: Icons.error_outline,
          title: 'No se pudo cargar el detalle',
          message: 'Ocurrió un error al leer los datos guardados.',
        ),
      },
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.detail,
    required this.matchups,
    required this.onRefresh,
  });

  final PokemonDetail detail;
  final TypeMatchups? matchups;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [Text('#${detail.pokemon.nationalDexNumber}')],
      ),
    );
  }
}

String _displayName(String raw) => raw
    .split('-')
    .map((p) => p.isEmpty ? p : '${p[0].toUpperCase()}${p.substring(1)}')
    .join(' ');
