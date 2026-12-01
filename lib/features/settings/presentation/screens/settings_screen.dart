import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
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
          ],
        ],
      ),
    );
  }
}
