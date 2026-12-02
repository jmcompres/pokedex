import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/core/presentation/connectivity/connectivity_banner_state.dart';
import 'package:pokedex/core/presentation/motion.dart';
import 'package:pokedex/core/sync/domain/last_sync.dart';

class ConnectivityBanner extends ConsumerWidget {
  const ConnectivityBanner({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(connectivityBannerStateProvider);
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.maybeLocaleOf(context)?.toLanguageTag();
    final copy = _BannerCopy.fromState(
      state,
      l10n: l10n,
      localeName: localeName,
    );
    final style = _BannerVisualStyle.fromMode(
      state.mode,
      brightness: Theme.of(context).brightness,
    );

    final Widget content = compact
        ? _CompactConnectivityPill(copy: copy, style: style)
        : Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: style.backgroundColor,
              border: Border(bottom: BorderSide(color: style.borderColor)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: style.badgeBackgroundColor,
                    borderRadius: const BorderRadius.all(Radius.circular(12)),
                  ),
                  child: Icon(
                    style.icon,
                    size: 20,
                    color: style.foregroundColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        copy.title,
                        style: TextStyle(
                          color: style.foregroundColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        copy.subtitle,
                        style: TextStyle(
                          color: style.subtitleColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );

    return AnimatedSwitcher(
      duration: motionDuration(context, const Duration(milliseconds: 250)),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: Semantics(
        key: ValueKey<ConnectivityBannerMode>(state.mode),
        container: true,
        liveRegion: true,
        label: copy.semanticsLabel,
        excludeSemantics: true,
        child: content,
      ),
    );
  }
}

class _CompactConnectivityPill extends StatelessWidget {
  const _CompactConnectivityPill({required this.copy, required this.style});

  final _BannerCopy copy;
  final _BannerVisualStyle style;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${copy.title} · ${copy.subtitle}',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 152),
        child: Container(
          key: const Key('connectivity_compact_pill'),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          decoration: BoxDecoration(
            color: style.backgroundColor,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(color: style.borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(style.icon, size: 13, color: style.foregroundColor),
              const SizedBox(width: 5),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      copy.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: style.foregroundColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      copy.compactSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: style.subtitleColor,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerVisualStyle {
  const _BannerVisualStyle({
    required this.icon,
    required this.backgroundColor,
    required this.badgeBackgroundColor,
    required this.borderColor,
    required this.foregroundColor,
    required this.subtitleColor,
  });

  factory _BannerVisualStyle.fromMode(
    ConnectivityBannerMode mode, {
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;
    switch (mode) {
      case ConnectivityBannerMode.online:
        return isDark
            ? const _BannerVisualStyle(
                icon: Icons.wifi,
                backgroundColor: Color(0xFF0F291E),
                badgeBackgroundColor: Color(0xFF163D2C),
                borderColor: Color(0xFF1E523B),
                foregroundColor: Color(0xFF6EE7B7),
                subtitleColor: Color(0xFFA7F3D0),
              )
            : const _BannerVisualStyle(
                icon: Icons.wifi,
                backgroundColor: Color(0xFFEDF8F1),
                badgeBackgroundColor: Color(0xFFD5EFE0),
                borderColor: Color(0xFFD5E9DC),
                foregroundColor: Color(0xFF0E4F31),
                subtitleColor: Color(0xFF1F5C3F),
              );
      case ConnectivityBannerMode.offline:
        return isDark
            ? const _BannerVisualStyle(
                icon: Icons.wifi_off,
                backgroundColor: Color(0xFF1E293B),
                badgeBackgroundColor: Color(0xFF2B394F),
                borderColor: Color(0xFF3B4B64),
                foregroundColor: Color(0xFFE2E8F0),
                subtitleColor: Color(0xFFCBD5E1),
              )
            : const _BannerVisualStyle(
                icon: Icons.wifi_off,
                backgroundColor: Color(0xFFF3F4F7),
                badgeBackgroundColor: Color(0xFFE4E6EC),
                borderColor: Color(0xFFE2E4E9),
                foregroundColor: Color(0xFF424A59),
                subtitleColor: Color(0xFF555E6D),
              );
      case ConnectivityBannerMode.serviceUnavailable:
        return isDark
            ? const _BannerVisualStyle(
                icon: Icons.cloud_off_outlined,
                backgroundColor: Color(0xFF2E220D),
                badgeBackgroundColor: Color(0xFF453314),
                borderColor: Color(0xFF664B1C),
                foregroundColor: Color(0xFFFCD34D),
                subtitleColor: Color(0xFFFDE68A),
              )
            : const _BannerVisualStyle(
                icon: Icons.cloud_off_outlined,
                backgroundColor: Color(0xFFFFF8E7),
                badgeBackgroundColor: Color(0xFFFCE8BD),
                borderColor: Color(0xFFF3DFB3),
                foregroundColor: Color(0xFF7A4100),
                subtitleColor: Color(0xFF8A4F0D),
              );
      case ConnectivityBannerMode.syncing:
        return isDark
            ? const _BannerVisualStyle(
                icon: Icons.sync,
                backgroundColor: Color(0xFF13243B),
                badgeBackgroundColor: Color(0xFF1D3557),
                borderColor: Color(0xFF2B4C7E),
                foregroundColor: Color(0xFF93C5FD),
                subtitleColor: Color(0xFFBFDBFE),
              )
            : const _BannerVisualStyle(
                icon: Icons.sync,
                backgroundColor: Color(0xFFF1F6FF),
                badgeBackgroundColor: Color(0xFFDCE8FA),
                borderColor: Color(0xFFD5E1F5),
                foregroundColor: Color(0xFF1E3F6E),
                subtitleColor: Color(0xFF274C7F),
              );
    }
  }

  final IconData icon;
  final Color backgroundColor;
  final Color badgeBackgroundColor;
  final Color borderColor;
  final Color foregroundColor;
  final Color subtitleColor;
}

class _BannerCopy {
  const _BannerCopy({
    required this.title,
    required this.subtitle,
    required this.compactSubtitle,
    required this.semanticsLabel,
  });

  factory _BannerCopy.fromState(
    ConnectivityBannerViewState state, {
    AppLocalizations? l10n,
    String? localeName,
  }) {
    final formattedTime = state.lastSyncAt != null
        ? _formatSyncTime(state.lastSyncAt!, localeName)
        : null;
    final isEnglish =
        l10n != null && localeName != null && localeName.startsWith('en');

    String semantics(String title, String subtitle) =>
        l10n?.connectivitySemanticsStatus(title, subtitle) ??
        'Estado de conexión: $title. $subtitle';

    switch (state.mode) {
      case ConnectivityBannerMode.online:
        final title = l10n?.connectivityOnline ?? 'Online';
        final String subtitle;
        final String compactSubtitle;
        if (formattedTime == null) {
          subtitle =
              l10n?.connectivityLocalDataNoSync ??
              'Datos locales · sin sincronización previa';
          compactSubtitle = isEnglish ? 'Local · no sync' : 'Local · sin sync';
        } else if (state.dataOrigin == DataOrigin.remote) {
          subtitle =
              l10n?.connectivityRemoteDataUpdated(formattedTime) ??
              'Datos remotos · actualizado $formattedTime';
          compactSubtitle = isEnglish
              ? 'Remote · $formattedTime'
              : 'Remoto · $formattedTime';
        } else {
          subtitle =
              l10n?.connectivityLocalDataLastSync(formattedTime) ??
              'Datos locales · última sincronización $formattedTime';
          compactSubtitle = 'Local · $formattedTime';
        }
        return _BannerCopy(
          title: title,
          subtitle: subtitle,
          compactSubtitle: compactSubtitle,
          semanticsLabel: semantics(title, subtitle),
        );

      case ConnectivityBannerMode.offline:
        final title = l10n?.connectivityOffline ?? 'Offline';
        final subtitle = formattedTime != null
            ? (l10n?.connectivityLocalDataLastSync(formattedTime) ??
                  'Datos locales · última sincronización $formattedTime')
            : (l10n?.connectivityNoLocalData ?? 'Sin datos locales');
        final compactSubtitle = formattedTime != null
            ? 'Local · $formattedTime'
            : (isEnglish ? 'No local data' : 'Sin datos');
        return _BannerCopy(
          title: title,
          subtitle: subtitle,
          compactSubtitle: compactSubtitle,
          semanticsLabel: semantics(title, subtitle),
        );

      case ConnectivityBannerMode.serviceUnavailable:
        final title =
            l10n?.connectivityServiceUnavailable ?? 'Servicio no disponible';
        final retrySeconds = state.retryInSeconds;
        final String subtitle;
        final String compactSubtitle;
        if (retrySeconds != null && retrySeconds > 0) {
          subtitle =
              l10n?.connectivityApiNoResponseRetry(retrySeconds) ??
              'Internet disponible · API sin respuesta · reintento $retrySeconds s';
          compactSubtitle = isEnglish
              ? 'Retry ${retrySeconds}s'
              : 'Reintento $retrySeconds s';
        } else if (formattedTime != null) {
          subtitle =
              l10n?.connectivityApiNoResponseLastSync(formattedTime) ??
              'Internet disponible · API sin respuesta · última sincronización $formattedTime';
          compactSubtitle = 'Local · $formattedTime';
        } else {
          subtitle =
              l10n?.connectivityApiNoResponse ??
              'Internet disponible · API sin respuesta';
          compactSubtitle = isEnglish ? 'API offline' : 'API sin respuesta';
        }
        return _BannerCopy(
          title: title,
          subtitle: subtitle,
          compactSubtitle: compactSubtitle,
          semanticsLabel: semantics(title, subtitle),
        );

      case ConnectivityBannerMode.syncing:
        final title = l10n?.connectivitySyncing ?? 'Sincronizando...';
        final subtitle = _buildSyncingSubtitle(
          state: state,
          formattedTime: formattedTime,
          l10n: l10n,
        );
        final total = state.totalCount;
        final synced = state.syncedCount;
        final String compactSubtitle;
        if (!state.isVerifying &&
            total != null &&
            total > 0 &&
            synced != null &&
            synced > 0) {
          compactSubtitle = '$synced / $total';
        } else if (formattedTime != null) {
          compactSubtitle = 'Local · $formattedTime';
        } else {
          compactSubtitle = isEnglish ? 'Checking...' : 'Verificando...';
        }
        return _BannerCopy(
          title: title,
          subtitle: subtitle,
          compactSubtitle: compactSubtitle,
          semanticsLabel: semantics(title, subtitle),
        );
    }
  }

  final String title;
  final String subtitle;
  final String compactSubtitle;
  final String semanticsLabel;

  static String _buildSyncingSubtitle({
    required ConnectivityBannerViewState state,
    required String? formattedTime,
    AppLocalizations? l10n,
  }) {
    if (state.isVerifying) {
      return formattedTime != null
          ? (l10n?.connectivityLocalDataLastSync(formattedTime) ??
                'Datos locales · última sincronización $formattedTime')
          : (l10n?.connectivityVerifying ??
                'Verificando disponibilidad del servicio');
    }
    final total = state.totalCount;
    final synced = state.syncedCount;
    if (total != null && total > 0 && synced != null && synced > 0) {
      return l10n?.connectivityUpdatingCatalog(synced, total) ??
          'Actualizando catálogo ($synced de $total) · puedes seguir navegando';
    }
    if (formattedTime != null) {
      return l10n?.connectivityLocalDataLastSync(formattedTime) ??
          'Datos locales · última sincronización $formattedTime';
    }
    return l10n?.connectivityUpdatingLocalData ??
        'Actualizando datos locales · puedes seguir navegando';
  }

  static String _formatSyncTime(DateTime dateTime, String? localeName) {
    final local = dateTime.toLocal();
    return DateFormat.Hm(localeName).format(local);
  }
}
