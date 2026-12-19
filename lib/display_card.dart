import 'package:material_ui/material_ui.dart';

import 'artwork.dart';
import 'l10n/generated/app_localizations.dart';
import 'tarot_card_face.dart';

enum CardEdition {
  engraved;

  Art get journeyArt => Art.engravedFoolCard;

  String get _illustrations => 'assets/decks/engraved/illustrations';

  String majorArt(DisplayCard card) => '$_illustrations/${card.file}.webp';
}

enum DeckTradition {
  marseille,
  riderWaiteSmith;

  static DeckTradition of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<CardEditionScope>()
          ?.tradition ??
      marseille;

  int position(DisplayCard card) => switch (card) {
    DisplayCard.justice when this == riderWaiteSmith => 11,
    DisplayCard.strength when this == riderWaiteSmith => 8,
    _ => card.index,
  };

  String numeral(DisplayCard card) {
    if (this == riderWaiteSmith && card == DisplayCard.fool) return '0';
    return DisplayCard.values[position(card)].numeral;
  }

  String popess(AppLocalizations s) =>
      this == marseille ? s.popessCard : s.highPriestessCard;
  String pope(AppLocalizations s) =>
      this == marseille ? s.popeCard : s.hierophantCard;
  String shortPopess(AppLocalizations s) =>
      this == marseille ? s.popessName : s.highPriestessName;
}

class CardEditionScope extends InheritedWidget {
  const CardEditionScope({
    required this.edition,
    this.tradition = DeckTradition.marseille,
    required super.child,
    super.key,
  });

  final CardEdition edition;
  final DeckTradition tradition;

  static CardEdition of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CardEditionScope>()?.edition ??
      CardEdition.engraved;

  @override
  bool updateShouldNotify(CardEditionScope oldWidget) =>
      edition != oldWidget.edition || tradition != oldWidget.tradition;
}

enum DisplayCard {
  fool('00-the-fool', ''),
  magician('01-the-magician', 'I'),
  popess('02-the-high-priestess', 'II'),
  empress('03-the-empress', 'III'),
  emperor('04-the-emperor', 'IV'),
  pope('05-the-hierophant', 'V'),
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

  const DisplayCard(this.file, this.numeral);

  final String file;
  final String numeral;

  String? localizedTitle(BuildContext context) =>
      title(AppLocalizations.of(context)!, DeckTradition.of(context));

  String? title(
    AppLocalizations strings, [
    DeckTradition tradition = DeckTradition.marseille,
  ]) => switch (this) {
    fool => strings.foolChapter,
    magician => strings.magicianCard,
    popess => tradition.popess(strings),
    empress => strings.empressCard,
    emperor => strings.emperorCard,
    pope => tradition.pope(strings),
    lovers =>
      tradition == DeckTradition.marseille
          ? strings.loversCard
          : strings.riderLoversCard,
    chariot => strings.chariotCard,
    justice => strings.justiceCard,
    hermit => strings.hermitCard,
    wheelOfFortune => strings.wheelOfFortuneCard,
    strength => strings.strengthCard,
    hangedMan => strings.hangedManCard,
    thirteen => tradition == DeckTradition.marseille ? null : strings.deathCard,
    temperance => strings.temperanceCard,
    devil => strings.devilCard,
    tower =>
      tradition == DeckTradition.marseille
          ? strings.towerCard
          : strings.riderTowerCard,
    star => strings.starCard,
    moon => strings.moon,
    sun => strings.sunCard,
    judgement => strings.judgementCard,
    world => strings.worldCard,
  };
}

class DisplayCardFace extends StatelessWidget {
  const DisplayCardFace({required this.card, this.edition, super.key});

  final DisplayCard card;
  final CardEdition? edition;

  @override
  Widget build(BuildContext context) {
    final style = edition ?? CardEditionScope.of(context);
    return TarotCardFace(
      title: card.localizedTitle(context),
      numeral: DeckTradition.of(context).numeral(card),
      illustration: CardArtwork(asset: style.majorArt(card)),
    );
  }
}

class DisplayCardArt extends StatelessWidget {
  const DisplayCardArt({required this.card, this.edition, super.key});

  final DisplayCard card;
  final CardEdition? edition;

  @override
  Widget build(BuildContext context) => CardArtwork(
    asset: (edition ?? CardEditionScope.of(context)).majorArt(card),
  );
}

class CardArtwork extends StatelessWidget {
  const CardArtwork({required this.asset, super.key});

  final String asset;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final pixelWidth = (box.maxWidth * MediaQuery.devicePixelRatioOf(context))
          .ceil();
      return Image.asset(
        asset,
        cacheWidth: pixelWidth > 0 ? pixelWidth : null,
        filterQuality: FilterQuality.high,
        fit: BoxFit.fill,
        excludeFromSemantics: true,
      );
    },
  );
}
