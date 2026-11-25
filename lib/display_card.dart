import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'l10n/generated/app_localizations.dart';
import 'tarot_card_face.dart';

enum DisplayCard {
  fool('00-the-fool'),
  magician('01-the-magician'),
  highPriestess('02-the-high-priestess'),
  empress('03-the-empress'),
  emperor('04-the-emperor'),
  hierophant('05-the-hierophant'),
  lovers('06-the-lovers'),
  chariot('07-the-chariot'),
  justice('08-justice'),
  hermit('09-the-hermit'),
  wheelOfFortune('10-wheel-of-fortune'),
  strength('11-strength'),
  hangedMan('12-the-hanged-man'),
  thirteen('13-death'),
  temperance('14-temperance'),
  devil('15-the-devil'),
  tower('16-the-tower'),
  star('17-the-star'),
  moon('18-the-moon'),
  sun('19-the-sun'),
  judgement('20-judgement'),
  world('21-the-world');

  const DisplayCard(this.file);

  final String file;

  String title(AppLocalizations strings) => switch (this) {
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
    thirteen => 'XIII',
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
  Widget build(BuildContext context) => TarotCardFace(
    title: card.title(AppLocalizations.of(context)!),
    illustration: ColoredBox(
      color: const Color(0xFFF2DCAF),
      child: Image.asset(
        'assets/marseille/${card.file}.webp',
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    ),
  );
}
