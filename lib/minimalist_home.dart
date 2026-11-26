part of 'main.dart';

class _MinimalistHomePage extends StatefulWidget {
  const _MinimalistHomePage({
    required this.routes,
    required this.onSettings,
    required this.onPlay,
  });

  final RouteObserver<PageRoute<dynamic>> routes;
  final Future<void> Function(BuildContext) onSettings;
  final void Function(BuildContext) onPlay;

  @override
  State<_MinimalistHomePage> createState() => _MinimalistHomePageState();
}

class _MinimalistHomePageState extends State<_MinimalistHomePage>
    with RouteAware {
  late final AppLifecycleListener _lifecycle;
  var _coverCards = DisplayCard.shuffled();
  late var _coverCard = _coverCards.removeAt(0);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (ModalRoute.isCurrentOf(context) == true) _drawCover();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic>) widget.routes.subscribe(this, route);
  }

  @override
  void didPopNext() => _drawCover();

  @override
  void dispose() {
    _lifecycle.dispose();
    widget.routes.unsubscribe(this);
    super.dispose();
  }

  void _drawCover() {
    setState(() {
      if (_coverCards.isEmpty) {
        _coverCards = DisplayCard.shuffled(previousFirst: _coverCard);
      }
      _coverCard = _coverCards.removeAt(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      body: PaperSurface(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 480,
                      minHeight: box.maxHeight,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const ExcludeSemantics(child: _DeckMark()),
                            const SizedBox(width: 12),
                            const Expanded(child: Divider(color: rule)),
                            const SizedBox(width: 12),
                            IconButton.outlined(
                              tooltip: strings.settings,
                              style: IconButton.styleFrom(
                                shape: const RoundedRectangleBorder(),
                              ),
                              onPressed: () => widget.onSettings(context),
                              icon: const Icon(
                                Icons.settings_outlined,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 26),
                          child: _HomeCover(
                            title: strings.appTitle,
                            card: _coverCard,
                            maxHeight: (box.maxHeight * .57).clamp(230, 420),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 22),
                          child: PlayAction(
                            label: strings.play,
                            onPressed: () => widget.onPlay(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DeckMark extends StatelessWidget {
  const _DeckMark();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 38,
    child: DecoratedBox(
      decoration: const BoxDecoration(color: ink),
      child: Center(
        child: Transform.rotate(
          angle: .785398163,
          child: Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              border: Border.all(color: paleGold, width: 1.5),
            ),
          ),
        ),
      ),
    ),
  );
}

class _HomeCover extends StatelessWidget {
  const _HomeCover({
    required this.title,
    required this.card,
    required this.maxHeight,
  });

  final String title;
  final DisplayCard card;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: maxHeight,
      child: LayoutBuilder(
        builder: (context, box) {
          final cardWidth = (box.maxHeight * TarotCardFace.aspectRatio).clamp(
            0.0,
            box.maxWidth * .52,
          );
          final remaining = box.maxWidth - cardWidth - 4;
          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              Positioned(
                right: 0,
                width: cardWidth,
                child: DisplayCardFace(
                  key: const Key('home-cover-card'),
                  card: card,
                ),
              ),
              SizedBox(
                width: remaining,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 34, height: 3, color: rust),
                    const SizedBox(height: 16),
                    Semantics(
                      header: true,
                      label: title,
                      excludeSemantics: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          title.replaceFirst(' ', '\n'),
                          style: displayType((remaining * .30).clamp(29, 74)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Icon(Icons.auto_awesome, size: 21, color: rust),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
