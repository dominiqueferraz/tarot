import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'l10n/generated/app_localizations.dart';
import 'tarot_card_face.dart';
import 'visuals.dart';

enum DisplayCard {
  fool('00-the-fool'),
  magician('01-the-magician', 'I'),
  highPriestess('02-the-high-priestess', 'II'),
  empress('03-the-empress', 'III'),
  emperor('04-the-emperor', 'IV'),
  hierophant('05-the-hierophant', 'V'),
  lovers('06-the-lovers', 'VI'),
  chariot('07-the-chariot', 'VII'),
  justice('08-justice', 'VIII'),
  hermit('09-the-hermit', 'IX'),
  wheelOfFortune('10-wheel-of-fortune', 'X'),
  strength('11-strength', 'XI'),
  hangedMan('12-the-hanged-man', 'XII'),
  thirteen('13-death', 'XIII'),
  temperance('14-temperance', 'XIV'),
  devil('15-the-devil', 'XV'),
  tower('16-the-tower', 'XVI'),
  star('17-the-star', 'XVII'),
  moon('18-the-moon', 'XVIII'),
  sun('19-the-sun', 'XIX'),
  judgement('20-judgement', 'XX'),
  world('21-the-world', 'XXI');

  const DisplayCard(this.file, [this.numeral = '']);

  final String file;
  final String numeral;

  String? title(AppLocalizations strings) => switch (this) {
    fool => strings.foolChapter,
    magician => strings.magicianCard,
    highPriestess => strings.highPriestessCard,
    empress => strings.empressCard,
    emperor => strings.emperorCard,
    hierophant => strings.hierophantCard,
    lovers => strings.loversCard,
    chariot => strings.chariotCard,
    justice => strings.justiceCard,
    hermit => strings.hermitCard,
    wheelOfFortune => strings.wheelOfFortuneCard,
    strength => strings.strengthCard,
    hangedMan => strings.hangedManCard,
    thirteen => null,
    temperance => strings.temperanceCard,
    devil => strings.devilCard,
    tower => strings.towerCard,
    star => strings.starCard,
    moon => strings.moon,
    sun => strings.sunCard,
    judgement => strings.judgementCard,
    world => strings.worldCard,
  };

  static List<DisplayCard> shuffled({DisplayCard? previousFirst}) {
    final random = Random();
    final cards = values.toList()..shuffle(random);
    final first = cards.first;
    if (first == previousFirst) {
      final swap = 1 + random.nextInt(cards.length - 1);
      cards[0] = cards[swap];
      cards[swap] = first;
    }
    return cards;
  }
}

class DisplayCardFace extends StatelessWidget {
  const DisplayCardFace({required this.card, super.key});

  final DisplayCard card;

  @override
  Widget build(BuildContext context) {
    final title = card.title(AppLocalizations.of(context)!);
    final moon = card == DisplayCard.moon;
    final deck = moon ? 'marseille' : 'marseille-lossless';
    final image = Image.asset(
      'assets/$deck/${card.file}.webp',
      fit: BoxFit.fill,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    );
    final artwork = moon
        ? image
        : Transform.scale(scaleX: 1.08, scaleY: 1.03, child: image);
    final artworkPaper = moon
        ? const Color(0xFFF2DCAF)
        : const Color(0xFFF7E2BB);
    return TarotCardFace(
      title: title,
      illustration: card.numeral.isEmpty
          ? artwork
          : LayoutBuilder(
              builder: (context, box) => Stack(
                fit: StackFit.expand,
                children: [
                  artwork,
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          artworkPaper,
                          artworkPaper,
                          artworkPaper.withValues(alpha: 0),
                        ],
                        stops: const [0, .075, .10],
                      ),
                    ),
                  ),
                  Positioned(
                    top: box.maxWidth * .055,
                    left: 0,
                    right: 0,
                    child: ExcludeSemantics(
                      excluding: title != null,
                      child: Text(
                        card.numeral,
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        style: displayType(box.maxWidth * .085)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
