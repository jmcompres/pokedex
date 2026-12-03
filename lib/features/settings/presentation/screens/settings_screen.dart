import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/core/database/debug_table_counts.dart';
import 'package:pokedex/core/database/debug_tamper_data.dart';
import 'package:pokedex/core/network/api_outage_simulator.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/presentation/pokedex_scaffold.dart';
import 'package:pokedex/features/settings/domain/entities/app_settings.dart';
import 'package:pokedex/features/settings/presentation/providers/language_provider.dart';
import 'package:pokedex/features/settings/presentation/providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.debugModeOverride});

  @visibleForTesting
  final bool? debugModeOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showDebugTools = debugModeOverride ?? kDebugMode;
    final l10n = AppLocalizations.of(context);
    final selectedTheme = ref.watch(appThemeModeProvider);
    final selectedLanguage = ref.watch(appLanguageProvider);
    final isSimulated = showDebugTools
        ? ref.watch(simulateApiOutageProvider)
        : false;
    final sectionHeaderStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return PokedexScaffold(
      title: l10n?.navSettings ?? 'Ajustes',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              l10n?.settingsThemeSection ?? 'Tema',
              style: sectionHeaderStyle,
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SegmentedButton<AppThemeMode>(
                key: const Key('settings_theme_selector'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment<AppThemeMode>(
                    value: AppThemeMode.system,
                    label: Text(l10n?.settingsThemeSystem ?? 'Sistema'),
                  ),
                  ButtonSegment<AppThemeMode>(
                    value: AppThemeMode.light,
                    label: Text(l10n?.settingsThemeLight ?? 'Claro'),
                  ),
                  ButtonSegment<AppThemeMode>(
                    value: AppThemeMode.dark,
                    label: Text(l10n?.settingsThemeDark ?? 'Oscuro'),
                  ),
                ],
                selected: {selectedTheme},
                onSelectionChanged: (selection) {
                  if (selection.isEmpty) return;
                  unawaited(setAppThemeMode(ref, selection.first));
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              l10n?.settingsLanguageSection ?? 'Idioma',
              style: sectionHeaderStyle,
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SegmentedButton<AppLanguage>(
                key: const Key('settings_language_selector'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment<AppLanguage>(
                    value: AppLanguage.system,
                    label: Text(l10n?.settingsLanguageSystem ?? 'Sistema'),
                  ),
                  ButtonSegment<AppLanguage>(
                    value: AppLanguage.es,
                    label: Text(l10n?.settingsLanguageSpanish ?? 'Español'),
                  ),
                  ButtonSegment<AppLanguage>(
                    value: AppLanguage.en,
                    label: Text(l10n?.settingsLanguageEnglish ?? 'Inglés'),
                  ),
                ],
                selected: {selectedLanguage},
                onSelectionChanged: (selection) {
                  if (selection.isEmpty) return;
                  unawaited(setAppLanguage(ref, selection.first));
                },
              ),
            ),
          ),
          if (showDebugTools) ...[
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                l10n?.settingsDebugSection ?? 'Herramientas de depuración',
                style: sectionHeaderStyle,
              ),
            ),
            Card(
              child: SwitchListTile(
                key: const Key('simulate_api_outage_switch'),
                title: Text(
                  l10n?.settingsSimulateOutageTitle ?? 'Simular API caída',
                ),
                subtitle: Text(
                  l10n?.settingsSimulateOutageSubtitle ?? 'Mantiene la red activa, pero bloquea consultas GraphQL y health checks',
                ),
                value: isSimulated,
                onChanged: (value) {
                  ref
                      .read(simulateApiOutageProvider.notifier)
                      .setSimulated(value);
                  unawaited(
                    ref.read(serviceAvailabilityMonitorProvider).recheck(),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            const _DebugTableCountsCard(),
            const SizedBox(height: 12),
            const _DebugTamperDataCard(),
          ],
        ],
      ),
    );
  }
}

class _DebugTableCountsCard extends ConsumerStatefulWidget {
  const _DebugTableCountsCard();

  @override
  ConsumerState<_DebugTableCountsCard> createState() =>
      _DebugTableCountsCardState();
}

class _DebugTableCountsCardState extends ConsumerState<_DebugTableCountsCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      key: const Key('debug_table_counts_card'),
      child: ExpansionTile(
        key: const Key('debug_table_counts_tile'),
        title: Text(
          l10n?.settingsDebugTableCountsTitle ??
              'Conteo de tablas SQLite (PA-13)',
        ),
        subtitle: Text(
          l10n?.settingsDebugTableCountsSubtitle ??
              'Verifica que las sincronizaciones repetidas no dupliquen filas',
          style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
        ),
        onExpansionChanged: (expanded) {
          setState(() => _expanded = expanded);
          if (expanded) {
            ref.invalidate(debugTableCountsProvider);
          }
        },
        children: [
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Consumer(
                builder: (context, ref, _) {
                  final countsAsync = ref.watch(debugTableCountsProvider);
                  return countsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    error: (error, _) => Text(
                      l10n?.settingsDebugTableCountsError('$error') ??
                          'Error al leer tablas: $error',
                      style: TextStyle(color: colorScheme.error, fontSize: 12),
                    ),
                    data: (counts) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final entry in counts.entries)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12.5,
                                  ),
                                ),
                                Text(
                                  '${entry.value}',
                                  key: Key('debug_count_${entry.key}'),
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            key: const Key('debug_refresh_counts_button'),
                            onPressed: () =>
                                ref.invalidate(debugTableCountsProvider),
                            icon: const Icon(Icons.refresh, size: 16),
                            label: Text(
                              l10n?.settingsDebugTableCountsRefresh ??
                                  'Actualizar conteos',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _DebugTamperDataCard extends ConsumerStatefulWidget {
  const _DebugTamperDataCard();

  @override
  ConsumerState<_DebugTamperDataCard> createState() =>
      _DebugTamperDataCardState();
}

class _DebugTamperDataCardState extends ConsumerState<_DebugTamperDataCard> {
  bool _running = false;

  Future<void> _onTap() async {
    if (_running) return;
    setState(() => _running = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      final updated = await ref.read(debugTamperDataActionProvider)();
      if (!mounted) return;
      final message = updated > 0
          ? (l10n?.settingsDebugTamperSuccess(updated) ??
                'Datos de prueba alterados ($updated registros). Sincroniza para restaurarlos.')
          : (l10n?.settingsDebugTamperEmpty ??
                'No se encontraron los registros de prueba. Sincroniza el catálogo primero.');
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              l10n?.settingsDebugTamperError('$error') ??
                  'Error al alterar datos: $error',
            ),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _running = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      key: const Key('debug_tamper_data_card'),
      child: ListTile(
        key: const Key('debug_tamper_data_tile'),
        leading: Icon(Icons.science_outlined, color: colorScheme.primary),
        title: Text(
          l10n?.settingsDebugTamperTitle ?? 'Alterar datos de prueba (PA-16)',
        ),
        subtitle: Text(
          l10n?.settingsDebugTamperSubtitle ?? 'Modifica Bulbasaur, PS de Charmander, un tipo y Pikachu en SQLite para verificar que la sincronización los restaura',
          style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
        ),
        trailing: _running
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.chevron_right),
        onTap: _running ? null : _onTap,
      ),
    );
  }
}
