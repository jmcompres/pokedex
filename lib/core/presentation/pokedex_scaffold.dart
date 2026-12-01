import 'package:material_ui/material_ui.dart';
import 'package:pokedex/core/presentation/connectivity/connectivity_banner.dart';

class PokedexScaffold extends StatelessWidget {
  const PokedexScaffold({
    super.key,
    this.title,
    this.titleWidget,
    this.appBar,
    this.actions,
    required this.body,
  }) : assert(title != null || titleWidget != null || appBar != null);

  final String? title;
  final Widget? titleWidget;
  final PreferredSizeWidget? appBar;
  final List<Widget>? actions;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final hasCustomAppBar = appBar != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FC),
      appBar:
          appBar ??
          AppBar(
            backgroundColor: const Color(0xFF1F2B42),
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            title: titleWidget ?? Text(title!),
            actions: [
              if (actions != null) ...actions!,
              const Padding(
                padding: EdgeInsets.only(right: 12),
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
