import 'dart:math';

import 'package:flutter_svg/flutter_svg.dart';

import 'package:material_ui/material_ui.dart';

import 'artwork.dart';
import 'l10n/generated/app_localizations.dart';
import 'tarot_card_face.dart';

enum CardEdition {
  scenic('scenic', 'scenic'),
  minimal('minimal', 'illustrated'),
  abstractDeck('abstract', '');

  const CardEdition(this.id, this.prefix);

  final String id;
  final String prefix;

  bool get isAbstract => this == abstractDeck;

  static CardEdition? fromId(String? id) => switch (id) {
    'restrained' => minimal,
    'minimalist' => abstractDeck,
    _ => values.where((edition) => edition.id == id).firstOrNull,
  };

  String label(AppLocalizations strings) => switch (this) {
    scenic => strings.scenicCards,
    minimal => strings.minimalCards,
    abstractDeck => strings.abstractCards,
  };

  Art get journeyArt => switch (this) {
    scenic => Art.scenicFoolCard,
    minimal => Art.minimalFoolCard,
    abstractDeck => Art.foolJourney,
  };

  String majorArt(DisplayCard card) {
    if (isAbstract) {
      final folder = card == DisplayCard.moon
          ? 'marseille'
          : 'marseille-lossless';
      return 'assets/$folder/${card.file}.webp';
    }
    return card == DisplayCard.fool
        ? journeyArt.path
        : 'assets/marseille-illustrated/$prefix-${card.file}.webp';
  }
}

class CardEditionScope extends InheritedWidget {
  const CardEditionScope({
    required this.edition,
    required super.child,
    super.key,
  });

  final CardEdition edition;

  static CardEdition of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CardEditionScope>()?.edition ??
      CardEdition.scenic;

  @override
  bool updateShouldNotify(CardEditionScope oldWidget) =>
      edition != oldWidget.edition;
}

enum DisplayCard {
  fool('00-the-fool', ''),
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

  const DisplayCard(this.file, this.numeral);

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
  const DisplayCardFace({required this.card, this.edition, super.key});

  final DisplayCard card;
  final CardEdition? edition;

  @override
  Widget build(BuildContext context) {
    final style = edition ?? CardEditionScope.of(context);
    return TarotCardFace(
      title: card.title(AppLocalizations.of(context)!),
      numeral: card.numeral,
      minimalist: style.isAbstract,
      illustration: CardArtwork(
        asset: style.majorArt(card),
        minimalist: style.isAbstract,
      ),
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
    minimalist: (edition ?? CardEditionScope.of(context)).isAbstract,
  );
}

class CardArtwork extends StatelessWidget {
  const CardArtwork({required this.asset, this.minimalist = false, super.key});

  final String asset;
  final bool minimalist;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final margin = minimalist ? 0.0 : box.biggest.shortestSide * .032;
      final framedSource =
          minimalist && asset.startsWith('assets/marseille-lossless/');
      final pixelWidth =
          ((box.maxWidth - 2 * margin) *
                  (framedSource ? 1.055 : 1) *
                  MediaQuery.devicePixelRatioOf(context))
              .ceil();
      final artwork = asset.endsWith('.svg')
          ? SvgPicture.asset(
              asset,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            )
          : Image.asset(
              asset,
              cacheWidth: pixelWidth > 0 ? pixelWidth : null,
              filterQuality: FilterQuality.high,
              fit: minimalist ? BoxFit.fill : BoxFit.contain,
              excludeFromSemantics: true,
            );
      return ColoredBox(
        color: const Color(0xFFF3DCB2),
        child: Padding(
          padding: EdgeInsets.all(margin),
          child: framedSource
              ? ClipRect(
                  child: Transform.scale(
                    scaleX: 1.055,
                    scaleY: 1.025,
                    child: artwork,
                  ),
                )
              : artwork,
        ),
      );
    },
  );
}
