import 'package:material_ui/material_ui.dart';

import 'dialogs.dart';
import 'display_card.dart';
import 'illustrated_chrome.dart';
import 'l10n/generated/app_localizations.dart';
import 'visuals.dart';

class CardEditionPage extends StatefulWidget {
  const CardEditionPage({
    this.initialEdition,
    required this.onSelected,
    super.key,
  });

  final CardEdition? initialEdition;
  final ValueChanged<CardEdition> onSelected;

  @override
  State<CardEditionPage> createState() => _CardEditionPageState();
}

class _CardEditionPageState extends State<CardEditionPage> {
  late CardEdition? _selected = widget.initialEdition;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final selected = _selected;
    return Scaffold(
      key: const Key('card-edition-page'),
      backgroundColor: ricePaper,
      body: SafeArea(
        minimum: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 510),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 18,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: widget.initialEdition == null ? 0 : 48,
                        ),
                        child: StoryPlaque(
                          title: strings.chooseCardTheme,
                          titleSize: 30,
                        ),
                      ),
                      if (widget.initialEdition != null)
                        const PositionedDirectional(
                          end: 0,
                          child: DialogCloseButton(),
                        ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 7,
                    children: [
                      for (final edition in CardEdition.values)
                        Expanded(
                          child: _EditionChoice(
                            edition: edition,
                            selected: edition == selected,
                            onPressed: () =>
                                setState(() => _selected = edition),
                          ),
                        ),
                    ],
                  ),
                  DialogAction(
                    label: widget.initialEdition == null
                        ? strings.continueFromTheme
                        : strings.useDeck,
                    onPressed: selected == null
                        ? null
                        : () => widget.onSelected(selected),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditionChoice extends StatelessWidget {
  const _EditionChoice({
    required this.edition,
    required this.selected,
    required this.onPressed,
  });

  final CardEdition edition;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final label = edition.label(strings);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? celadonWash : ricePaper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: selected ? washIndigo : rule,
            width: selected ? 1.5 : .7,
          ),
        ),
        child: InkWell(
          key: ValueKey('card-edition-${edition.id}'),
          borderRadius: BorderRadius.circular(8),
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStateProperty.resolveWith(
            (states) => !selected && states.contains(WidgetState.focused)
                ? const Color(0x18765137)
                : Colors.transparent,
          ),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              spacing: 10,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 142),
                  child: ExcludeSemantics(
                    child: DisplayCardFace(
                      key: ValueKey('theme-preview-${edition.id}'),
                      card: DisplayCard.fool,
                      edition: edition,
                    ),
                  ),
                ),
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(19),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label, maxLines: 1, style: boardValueType(16)),
                  ),
                ),
                SizedBox.square(
                  dimension: 17,
                  child: selected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          size: 17,
                          color: washIndigo,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
