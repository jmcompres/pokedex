import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/presentation/connectivity/connectivity_banner.dart';

class PokedexScaffold extends StatelessWidget {
  const PokedexScaffold({
    super.key,
    this.title,
    this.titleWidget,
    this.toolbarHeight,
    this.appBar,
    this.actions,
    required this.body,
  }) : assert(title != null || titleWidget != null || appBar != null);

  final String? title;
  final Widget? titleWidget;
  final double? toolbarHeight;
  final PreferredSizeWidget? appBar;
  final List<Widget>? actions;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final hasCustomAppBar = appBar != null;
    final palette = context.pokedexPalette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar:
          appBar ??
          AppBar(
            toolbarHeight: toolbarHeight,
            titleSpacing: 12,
            backgroundColor: palette.headerBackground,
            foregroundColor: palette.headerForeground,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            shape: isDark
                ? Border(bottom: BorderSide(color: palette.cardBorder))
                : null,
            title: titleWidget ?? Text(title!),
            actions: [
              ...?actions,
              const Padding(
                padding: EdgeInsets.only(right: 10),
                child: Center(child: ConnectivityBanner(compact: true)),
              ),
            ],
          ),
      body: hasCustomAppBar
          ? Column(
              children: [
                const ConnectivityBanner(),
                Expanded(child: body),
              ],
            )
          : body,
    );
  }
}
