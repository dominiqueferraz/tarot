import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
import 'chariot_replays.dart';
import 'companion_replays.dart';
import 'element_campaign_probe.dart';
import 'element_replays.dart';

typedef _OrderSwap = ({
  int turn,
  String first,
  String second,
  List<List<int>> forward,
  List<List<int>> reverse,
});

final _refillOrders = {
  '011': elementReplays['011']!['alternate']!,
  '012': 'D2 C2;B2 B3 C3 C4;B4;C5;D5 C5 C4;C2 B2 B1 C1;B2 E2 E5 B5 B2;C5;A4 A5 B5;C1 C2 C3 C4;A4 A5;A5 A4;B1 B2 C2;C4',
  '014': 'A3 A4;F3 F2;E4 D4 D5;E3;D5;B1 C1;B3 C3 C4;C1;B1 B2 B3;C4;D3 C3 C4;D2 C2 C1;C2;C4;B2 D2 D5 B5 B2;B4 B5;B5 B4',
  '015': 'C3 F3 F4 C4 C3;D1 D2;B4 A4;B4 A4;E3 F3 G3 G4 G5;G2 G3 F3 F4;E1;F3 F4;F4 F3;G3 F3;F2 F1;D4 C4 C5;F3 G3 G4 F4 F3;A2 A1 B1;D4 D3;D2 E2;D2 D3;D2 D1;D1 D2;C5;B1 C1;B2;A3 B3',
  '019': elementReplays['019']!['alternate']!,
  '022': companionReplays['022']![2],
  '023': elementReplays['023']!['alternate']!,
  '025': elementReplays['025']!['goalOrder']!,
  '026': companionReplays['026']![1],
  '027': 'D5 E5 E4;E7 E6 F6 F5 E5;F3 E3;E1 D1;F1 F2;E7;B1 C1;D2 E2;G5;A3 A4 A5 A6 B6;B6',
  '029': 'C5 C6 B6;F6 F5 F4 F3;B1 C1;C2 C3;D7 D6;D4 D3 C3 C4;D4 F4 F6 D6 D4;C6 D6;B6;A2 A3;C6 B6;C3 C2 C1 D1;D4 E5 D6 C5 D4;B4 E4 E6 B6 B4',
  '030': 'F5 E5 E4;E5;F3 E3 E4;D4;E3;B1 C1;E5;C1 D1;F2 E2;C4 D4 D3;D4;D2;C3 D3;E2 D2 D3;E1 D1;D2 D1 C1;C1;D2;D4;F2 E2;E3 E2 E1 D1 C1;E3 E4 F4;C1;C3 C4;C1;D1 D2 C2;C2',
  '031': elementReplays['031']!['alternate']!,
  '032': 'C2 D3 C4 B3 C2;F2 G2 G5 F5 F2;D1 G4 D7 A4 D1;E3 G5 E7 C5 E3;B5 B6 B7;D3;A2 D2 D6 A6 A2;F4 F3 G3 G2;A3 D3 D6 A6 A3;D7;B2 C2 C3 C4;A3 A2 B2;B6 F6 F7 B7 B6;C2 D2 E2 F2 F3;C3 C2 C1;C5',
  '033': 'E2 D2 D3 D4;D4;D2 D1 C1;E6 E5 D5 D4 D3;D3 C3 C2 B2;C3 D3;E2 D2 D1;B3 C3;F4 E4 E3;F1 E1 D1;E3 E4 D4 D3 D2;B3 C3 C2;D2 C2 B2;D2 D3 E3;E3 E2 F2 F3;F2',
  '034': 'C1 D1 E1 E2 F2;G6 F6 E6 E5 F5;G5;H5 G5 G6 F6 E6;D5 D4 D3 D2 D1;B2 B3 C3 C4 D4;C1 D1 D2 C2 B2;E1 H1 H2 E2 E1;A4;E6 F6 G6;C1 D2 C3 B2 C1',
  '037': 'D4 E5 D6 C5 D4;A3 A2 B2;A1 B1 B6 A6 A1;F5 F6;B4 B5 B6;C1 B1;B1 C1 C2;A2 D2 D4 A4 A2;C7 D7 E7 F7 F6;F7;B1 A1;B1 A1;A6 A5 B5;B1 A1;B5;A5 A4 B4;A2 A1 B1 C1 C2;C2;B1 A1 A2 B2 C2;C3 B3 B4 A4 A3;A4',
  '038': 'E4 G6 E8 C6 E4;G2 F2 F3;A6 F6 F8 A8 A6;E2 F2;F3 F2;C3 B3;D1 E1;G6 F6;C2 C3;C3 C2',
  '039': 'C5 E5 E6 C6 C5;F3 F2;B5;B1;A4 A3 A2 B2;B4 A4;B2;D1 C1;B3 B2 B1 C1;C1;C3 B3 B2 B1;A4 A3 A2 B2;B2;B3',
  '041': 'D3 D2;D3;C2 D2;C1 C2;B4 A4 A3 B3;A4 D4 D5 A5 A4;B4 C4;B2 C2 C3;C3;C2 C3;D2 D3 D4 C4 B4;F3;F4 E4 E5;E5;E4;D3 E3 F3;F3;E2 D2 D1 C1 C2;G1 F1 E1 D1 C1;C1;C2 D2 D3 C3 C2;D6;F6 E6 D6 C6 B6;A6 A5 A4;G1;F2 G2 G1 F1;F2',
  '042': 'C1;E6 D6;F4 F5;E3 F3;C4 D4 D3 E3;A1 D1 D2 A2 A1;A4 A3 B3 B2;B5;C1 E1 E2 C2 C1;D5 D6 C6 C7;B4 A4;A1 E1 E4 A4 A1;D3 E3 F3 F4;D2 E2 E6 D6 D2;E2 E1 D1 C1;F6;C1;B1 C1 C2 C3;E5 F5;E1 D1 D2 D3;C3;B1 D1 D7 B7 B1;F3',
  '043': 'C5;F4 F5;B1 A1;A1 B1;D6 E6 F6 G6 H6;D2 E2;D6 F6 F7 D7 D6;G3 F3 F4;B1 C1;H6;G6;E3 F4 E5 D4 E3;F4 H6 F8 D6 F4;F5 G5 G8 F8 F5;A5 A4 B4;A1 B1 B2 A2 A1;D4 C4 C3 C2 B2;A4 C4 C5 A5 A4',
  '044': elementReplays['044']!['withoutDiamond']!,
  '050': 'F4;B5;G7 F7 E7 D7 C7;C2 G2 G5 C5 C2;F6 F5;C3;C2 B2;B6 B5 C5 D5 D6;F8;A2 F2 F8 A8 A2;D2 D1;C1 D1 E1 E2;C1 D1 E1;C5 B5 B4;E6 F6;C1 C2 C3 B3;E2 E1 D1 C1 C2;C1 D1;D1 F1 F3 D3 D1;B6 C7 B8 A7 B6;G3 G4 F4;E1 H4 E7 B4 E1',
  '052': 'F6 E6 D6 C6;C6 B6;B6 A6;A6 A5;A5 A4 A3;F3;C2;A1 B1 C1;C3 D3 D4;E1 D1 C1 B1;F1 E1 E2;E1 D1 D2 D3;D1;B1 C1 C3 B3 B1;B4 C4 C5;C5;C3 C2 D2;D3 C3;D1 F1 F3 D3 D1;D5 C5 C4;D3;B1 A1 A2 B2;B2;C5;C3 C4 B4 A4 A3;E3 D3 D2 C2 C3;E1 F1 F4 E4 E1',
  '055': 'F3 E3 D3 C3;A3;E2 E5 B5 B2 E2;D2;D1 F3 D5 B3 D1;A3 B3 B5 A5 A3;C3 C2 B2;D5;B6 B5 A5;D6;B5 B4 B3 B2;A5;C3 B3 B4;C1 D1;B4;E2;C1',
  '057': 'G2;C6 D6 D7 C7 C6;A3 A4;B3 A3;B2 F2 F5 B5 B2;D3 C3;B2 C2 C1;A1 B1 C1;D1;D3 F3 F4 D4 D3;D3 D4;D1;B2 D2 D5 B5 B2;A5 A4 B4;C3 B3 B2;C4;D3 E3 E7 D7 D3;C2 C3 C4',
  '058': 'E1 D1;A6;C5 C6 D6 D7;D2 C2 C1;C5 D5 D6 C6 C5;D1 E1 F1 F2;A3 D3 D4 A4 A3;E8 E7;F1 G2 F3 E2 F1;F2 G2 G3;G3 G4 G5;E7;D1 G1 G4 D4 D1;C1 E1 E6 C6 C1;B4 B5 B6 C6;B2 F2 F3 B3 B2;E5 F6 E7 D6 E5;B6;D1 G1 G3 D3 D1;B4 B3 C3;F5 F6 F7;E4 E3 E2 F2;B2 E2 E6 B6 B2',
  '060': 'C3;A3 C3 C5 A5 A3;G4;D3 C4 B3 C2 D3;A1 A2;C4 D5 C6 B5 C4;B1 C1 C6 B6 B1',
  '061': 'A4 B4 B3 C3 D3 D4;D4;E3 E2;C5 D5 D4 D3 D2 E2;E3;C2 C3 C4',
  '062': 'E2;F1 F2 E2 D2;F4 F3;A2 A3 B3 C3;C1 B1;G1 F1 E1 D1 C1 B1;B1;F3;D4;E6;C4 C3 C2 B2;C2 C3 C4;B2;C1 B1;C4;E2;C2 C1',
  '063': 'D5;E3 E4;D4 E4 E3 E2 D2 C2;C4 C3 D3 D2 D1;D2 E3 D4 C3 D2;A4 A5 B5 C5 C4;C5;E3 E4 E5 D5 C5;C5',
  '064': 'A8 B8 B7;B7 B6;B6 C6 C5;C5 D5 E5;E5 F5 F4;D3 D2 E2 F2 F1 E1 D1 C1;E4 G6 E8 C6 E4;B7;B2 B3 C3 D3;D3 E3 F3 F4;D4;E6 F6 F5;A7 B7;D7;C1 D1;D4 D5 E5 E6 F6 G6;E1 D1 D2 E2 F2 G2;C4 D4 D5 D6 C6 C5;A6;G2;H6',
  '065': 'D4;A3;C6 B6 B5;B2 B1 A1;B1 B2 C2 D2 E2;E1 F1;E1 F1;B3 C4 B5 A4 B3;C4 B4;E5 D5;E4 E3;D4 F4 F5 D5 D4;F1 F2 E2;B2 C2;E5 D5 C5;C5 B5;D4 C4;B5 C5 C6 B6 B5;C2 C3 D3 E3',
  '066': 'C4;B3 C3 D3;D2 D1 C1;C5;C5 C4;E5;E1 D1;D4 D5 C5;C1 C2 D2 D3;C5;B2 E2 E5 B5 B2;B5 C5;A5 A4 B4;B4;C2 C3 B3 B2;A5 A4 A3;A5',
  '067': 'E4;D4 D5 D6 D7;C1 D1 D2 D3;F4;F3;C2;D7;E2 F2 F3;F3;B2 B3 A3 A4;A1 B1 B2 C2;C2',
  '069': 'A4 A3;A4 D4 D7 A7 A4;D6 C6 B6;F4;C5 D6 C7 B6 C5;C5 E5 E6 C6 C5;C2 C3;B4 B5 B6;C3 F3 F6 C6 C3;E2 E3;B4 B5;B5 B6;B5 B6;A2 E2 E5 A5 A2;D2 D3 D4;D3 E3 E4 D4 D3;A5 A4 A3 B3;B4 B5;A3 F3 F4 A4 A3;A2 D2 D6 A6 A2;B4 B5 B6;E7 E6;B4 B5 B6;B4 B5 B6',
  '070': 'G6 F6 F5;F5 F4;D2 D1 E1 E2;B2 B1 C1 D1;B3;F4 F3;F3 F2 F1;C4;A2 A1 B1 C1;C1 D1;D1 E1 F1;D3 D4 C4 C5;C1 C2 D2 D3;B1 C1 C2 B2 B1;C3 B3 A3 A4;G5;F6 E6 E5 E4;D1 E1 E5 D5 D1',
  '071': 'E1 D1 D2 D3 D4;C3 B3;F2;D1 E1;A3 D3 D6 A6 A3;B3 A3;A3 A2 A1 B1 C1;C1;A1;D3 E4 D5 C4 D3;E2 D2 C2 B2 B3;B3',
  '074': 'G4;F8 F7 F6;E7;G4;D6 C6;G6 F6;B4 B3;D2 D1 C1;C3 B3 B2 B1;D6 D5;B2 B1 C1 D1 E1;D3 E3 E4 D4 D3;H1 H2 G2 F2 F3;G3',
  '077': 'C2 D2 E2 E3 D3;D3 E3 E4 D4 D5;D3 E3 E2;E3 E4 F4;E3 E2;E5 E4 E3;E2;E5;F4;E1 E2 D2;E2 E1;D2;C2 D2 D3;D3 D4 D5;D4;C2 D2 D1 E1',
  '079': 'B3 G3 G5 B5 B3;A5 B5;F5;G4 G5 G6;F1;F2 F1;H4 H3;E1 F1;G2 F2 F1 E1 D1 C1;F2 F3 E3 E2 D2;G2 F2 F3;C6 C5;F3;E2',
  '082': 'E3 E2;B5 C5;E1 E2;G4 F4 E4 D4 D5;B2 C2 C4 B4 B2;C2 C1;E5;A4 C4 C6 A6 A4;B3 G3 G4 B4 B3;F3 F2;F2 E2 E3;D3 F3 F4 D4 D3;C4 B4;B1 D1 D6 B6 B1;D3 E3;C3 E3 E4 C4 C3;E5 D5 C5;D2 E3 D4 C3 D2;E3 F3 G3;D6 D5;D3 D4',
  '084': 'B8 C8 C7 D7;D7 D6 E6 F6;B8;B5;B8 B7 A7;A3 B3 B2 B1 C1 D1;B5 A5;D1;B4 B5 C5;C5 C6 D6;E2;E1 E2 F2 G2 G3 F3;G2 G3 F3 F2 E2 E3;E3;G2 G3 H3;F4;A3 A2 B2;F1 H1 H4 F4 F1;H2 H1;D1 H1 H2 D2 D1;D6 E6 F6',
  '085': elementReplays['085']!['alternate']!,
  '087': 'C5 C4 B4;A4;E1 E2;E1 D1;D3 E3 E5 D5 D3;D2 C2 B2 A2;D1 C1 B1 A1 A2 A3 A4;A3 A2;A4;E5;D3 D2 E2',
  '090': 'C3;E4;D2 E2 E3 E4 E5;E3 E2 F2 F1 E1 D1;D1;F3;D4;D4 E4 E3 E2 D2 C2;C2;E1 D1 D2 C2 C3 D3;D3;C1 D1 D2 E2 F2 G2;G3;B2 C2;B2 C2;D1 D2 C2 C3;D3',
  '091': 'B4 A4;D2 E2;B3 B4;F2 F3;E6 E5;D3 D2;B2 B3;E3 E4;D1 D2;B3 B4;D4;E5 F6 E7 D6 E5;E2 F2 F5 E5 E2;D6 C6 B6;C1 D1 D2 E2;E1 E2 D2 C2;A4;B3 B4;B2 B3;B2 C2 C3 B3;B3;E4 E3 E2 F2 F3;F3;F6;D4 E4 E3 E2 D2;C3;D6',
  '094': 'B4 A4 A3;F3;E5 E4 E3 E2 D2 D1;D2;B4;F7;G6 G5 G4 F4 F3 E3 E2;E3;E5 E4 E3 E2 D2 D1 C1;C2;G5;E4 D4 D3 E3 F3 F4 F5;D2 E2 E4 D4 D2;D7 E7;D7 E7;B1 A1;D7 E7;D1 D2 C2 B2;B2',
  '095': 'C4 D4;C3 D3;C1 D1;D1 E1 E2 E3;E2 E1;E3;F2 F3 E3 D3;F2 E2 E3 F3;C2 D2 D1 E1;D3;E4;D5;E2 E3 D3 C3;C3',
  '096': 'E7 E6 D6 D5 D4;D4;B4 C4 D4 D5 E5;B2 C2 C4 B4 B2;E5;E1 D1 C1;C6 D6;D2;D3 D2;D2;B5;A7 B7 C7;C1 E1 E3 C3 C1;C1 C2 D2;B3 B2 C2 C1 B1;D1;E4 E3 E2 F2 F1;F2;F3 E3 E2 E1 D1;D1;D3 D2 E2 E1 F1;E6;F2',
  '097': 'D4;D6 E6 E7 D7 D6;D3 C3 C2;C4 D4 D3 D2 D1 C1;D4;C3',
  '098': 'B6 A6;B2 B1;E3 E2;C5;D3 D2;E5;B1 C1 C2 D2 D3;D3;F6;F3 E3 E4 D4 C4;C4;E7;G2 G3 F3 E3 D3;D3',
  '099': 'D2;B4 C4 D4;A2;E3;E5 E4 F4;D2 E2 E3 D3 D2;A4 A3;E1 E2;D1 D2 E2 F2;B1 B2;E4;E3;E4 E3 E2 E1 D1 D2 C2;C2;D2 E2 E3 D3;C1;D3;C5 D5 D4 D3;E1 D1 D2 C2 B2 B1 C1;C1 D1 D6 C6 C1;E3 E2;D2 C2 B2 B1;D6;C3;A2 D2 D3 A3 A2;D3 D2 D1 C1 B1;F2 E2 E3 D3 D2 D1 C1;D2;E3 E2 D2;A2 D2 D3 A3 A2',
  '101': elementReplays['101']!['recovery']!,
  '102': 'D1 D2;D1 D2;B3 B4 C4;D1 C1;C3 C4 C5 C6;B1 C1 C2;B1 C1;C1 B1;D4 D5 D6 E6;E3 D3;C2 D2 D4 C4 C2;C4 B4;B4 C4',
  '103': 'A1 A2;A2 A3;A3 A4;A4 A5 A6;G3;A1 A2 A3;A3 A2;B3 A3 A4 A5 B5;C2 B2 B3 B4;B3 A3 A4;B4 B3 A3 A4;A4 A5 A6;A2 B2 B4 A4 A2;F7 F6 F5;F2;F3',
  '104': 'B2;F6;H2 G2;H3 G3;D1 E1 F1;E1 F1;E1 F1;A4 B4 B5 A5 A4;B1 B2 B3;F1 E1;D2 E2;D1 C1;H2 G2 G1;A3 B3 B4 A4 A3;A4 B4',
  '105': 'C5 B5 B6;D4 C4;D4 C4;D3 C3;C3 D3;D5 E5;E2 E3;E2 D2;D4 D5;C4 D4;C3 C4;C5 C4;D4 D5;D2 D3;C4 D4;D3 D2;E2 D2;E3 E2;C3 D3;C2 B2;A1 B1;A1 B1;D2 D3',
  '106': 'A1;G1 F1;F1 G1;B1 A1;B1 A1;D3 C3 B3;C2 D2;C6 D6;D3 D2;F5 E5;C3 E3 E4 C4 C3;B2 B1;D5 C5;B1 B2;D4 G4 G5 D5 D4;D2 C2;G5 F5;A5 C5 C6 A6 A5;C2 B2 B3',
  '109': elementReplays['109']!['alternate']!,
  '111': 'D3 E3;C2;B1 C1;B1 C1;E5;F3 F2;G1 G2 F2;F2;E3 F3 F4;E3 F3 F2;F4;G1 G2 F2;A4;E4 E3 F3;A4;A6 B6 B5;D2 F2 F3 D3 D2;B1 B2 C2;C2',
  '115': elementReplays['115']!['recovery']!,
  '119': 'B2 F2 F3 B3 B2;A3 B3 B4 C4;D4;B3 B2 C2 D2;D5;B3 B2;D2;D5;D5 B5 B3 D3 D5;B5 C5 C4 D4 D3 D2 C2;E6 E5 D5 C5 B5 A5 A6',
  '120': 'G2 F2;A3 F3 F4 A4 A3;B2;B2 C3 B4 A3 B2;C4 D5 C6 B5 C4;D2 E2 E3 D3 D2',
  '123': 'C3 F3 F5 C5 C3;A2;C3 C4;D1 D2;G5;C1;C1 B1;B2 A2;A3 B3 B7 A7 A3;G4;B2 C2;G5 F5 F6;E4 F4 F5 E5 E4;D2 D1 C1;F4 G4;F2 F3;E1;A2 B2 B6 A6 A2;F2 E2',
  '124': 'B6 C6 C5;C1 C2 C3;D2 G5 D8 A5 D2;B6 B7 A7 A6 A5;D3 F3 F6 D6 D3;F4 F5 F6 F7 F8;F8;B7 B8;G4 F4 F3 F2 G2;G3;E1 F1 F2 G2 G3;B3 D3 D6 B6 B3',
  '126': 'D4;D2 D3 D4 C4 C5;C5;A6 A5 A4 A3 B3;B6;B4 F4 F6 B6 B4;D6;B2 F2 F3 B3 B2;B6;C1 D1 E1 F1 F2;F2',
  '131': elementReplays['131']!['withoutRite']!,
  '133': 'E2;F2 F3;F3 F2 G2;C3 C2 C1 B1;D3 F5 D7 B5 D3;E1 F1;E4 E3 E2 F2 G2 G1;B5 E5 E7 B7 B5;C3 C2 C1 B1;F1;F1 F2 F3 E3 E4 F4;C2 D2 D8 C8 C2;C7',
  '134': companionReplays['134']![1],
  '137': 'B6 C6 C7 B7 B6;D4 D5 D6;C4;D1 D2 E2;B6;B7;G3 F3 F2 E2 E3 E4 D4;D4',
  '138': elementReplays['138']!['alternate']!,
  '139': 'D3 C3;E1 D1;E1 D1;C3 D3 D4 C4;C4 C5 C6;C6 C7 C8;C2 C1 D1;D1 E1;E4;E2 F2 G2;B2 A2;A4 A5 A6;A6 B6 B7;B7 C7 C8;A1 D1 D2 A2 A1;B1 E1 E5 B5 B1;D5 E6 D7 C6 D5',
  '142': 'E7 E6 D6 C6 C5;E7;C7;C7;B2 C2 C1 B1;A5;G5 F5 F4 F3;B4 A4;A3 A4 A5 B5;B6 B5;B5 B6;A5 A6 A7;B5;A4 A5;A2 B2;A2 B2;A1 B1;A7;C1 C2 B2;B2;G6;D6 D5;A1 D1 D3 A3 A1;A3;D5 D6;D7;A6 B6 B7 A7 A6;A6 B6 B7 A7 A6',
  '146': elementReplays['146']!['alternate']!,
  '147': elementReplays['147']!['alternate']!,
  '149': 'C5 D6 C7 B6 C5;D2;E2 D2;B1 A1;D1 E1 E5 D5 D1;E1 E2;E4 E3',
  '150': 'F3;G5;H7 H6 G6;C3 D3 D6 C6 C3;E5 D5 D6;C7;A1 B1;E3 F3 F6 E6 E3;D2;F2 F1;B2;D2 G2 G4 D4 D2;C1;F6 G6;H5 G5 F5;B1 B2 B3 C3 C4;C4',
  '151': elementReplays['151']!['recovery']!,
  '152': 'C1 G1 G4 C4 C1;C1 D1;C2 C1 D1 D2;D2;C2;B1 C1 C2 B2;B2;C2 C3 D3 D4;C1 D1 D2 C2 C1;B2;C4 B4 B3;C4;B1 C1 D1 D2;F7 D6;D3',
  '153': 'D3 E3 E4 D4 C4 B4;G7;C4;D4 D5 C5 C4 B4 B5;B5;F5 E5 E4 D4 D3 C3;E3 F3 F4 G4 G5 H5;C3;H5',
  '154': 'E5 E6 F6;A5 B5;E1 F1;F1 E1;E3 F3 F2 G2;F1 E1;E2 F2;E1 E2 E3;F7 F6;E4 F4 F5 E5 E4;C6 B6 B5 A5;B3 B4;C1 B1 B2;G1 F1',
  '156': 'E4 G4 G6 E6 E4;D4;E1;E2 E3 D3 D4 C4;C4;D1 C1 B1 A1 A2;A2;B5',
  '158': 'B6 B5 C5 C6 C7 D7 D6;D6 D5;C7 F4;D5 D6 E6 E5 E4;D7;E7;D5 E6 D7 C6 D5;E4 D4 D3 D2;C6;B7;C2 C3;D6 E6 E5 E4 E3 E2 E1;E6;D2 C2 C3 B3;B3 A3 A2',
  '159': 'D2 F2 F5 D5 D2;E3 E4 E5;C5 B5 B6;E3 D3;B1 B2;B1 B2;A2 E2 E3 A3 A2;A1 B1;F5 F4;A2 B2;B3 B2;A2 D2 D6 A6 A2;G2 F2 F3 E3',
  '161': elementReplays['161']!['earlySulfur']!,
  '162': 'G2 F2 E2 E1 D1;C2 C3 C4 D4 D5;B6;C1 B1;D1 D2 E2;E2 E3;E2 F3 E4 D3 E2;C2;E3 E4;E4 F4 F5',
  '163': 'G4 G5 G6;H3 H2;B2 B3;B2 B1;G6 H6;H1 H2;H2 H1;A2 A1 B1 C1;B1 A1;C2 C1;C1 B1;D4 C4;C2 C1;C3 E3 E4 C4 C3;D1 D2 D3 E3;B1 E1 E3 B3 B1',
  '164': 'G1;B6 A6 A5;C2 B2;C2 C1;A3 A4;A3 A4;C4 D4;D1 C1;D1 D2;C1 D1;D2 D1;D2 D1',
  '165': 'H5 G5;C6 C5;G1 H1;G1 H1;E5 F5 F6 E6 E5;F1 E1;F1 F2;G4 G5;F3 G4 F5 E4 F3;C1 C2;C1 C2',
  '166': 'D4;B3 F3 F7 B7 B3;C5;D7 D6 D5 C5 B5 B6;B6;A3 D3 D6 A6 A3;G2 G3;F5 F4 F3;A4;B1 E1 E6 B6 B1;A4;D3 D4 C4 C5;B4 C4 C3;F5 G5 G7 F7 F5;D1 E1 E2 D2 D1;F7;A6;E3 F3 F2;D3 G3 G7 D7 D3',
  '168': 'B3 B4;B4 C4;C4 C5 C6;H1 G1 F1;E5 E4 F4 G4;F2 F1 E1;E1 F1 F2;F2 F1 E1;G5;G5 G6 F6 F7;F3 E3;E1 F1;C4 F4 F5 C5 C4;F1 F2;F2 F3;F3 E3;E3 E4;E4 E5 E6;F5;E4 F4;G1;G7 F7 F6',
  '169': 'D7;G4 H5 G6 F5 G4;F1 G1 H1;G5 H5 H6 G6 G5;G4 F4 E4 D4;B5 B6 A6;H3 H2;H2 H1 G1;B2 B1',
  '170': 'F4;C6 E6 E7 C7 C6;E6 F6 G6;D2;B6 D6 D7 B7 B6;E4 D4;D1 E1 E2 E3 E4 E5 D5;D5;F5 G5 G4;A6 A7 B7 C7 C6;D4 C4 C5;D1 C1',
  '177': 'D5;E6 E7 D7 C7;E3 F4 E5 D4 E3;B3 E3 E6 B6 B3;B5 C6 B7 A6 B5',
  '178': companionReplays['178']![1],
  '179': 'B4 D4 D7 B7 B4;G2;C6;B7;B6;A5 B5 B4;D4 E4;F1;B3 D3 D4 B4 B3;B6;G1',
  '180': 'E3 G3 G6 E6 E3;F2 G2;E1 F1;E1 F1;D1 E1 E2 D2 D1;E2 D2;A4 A5;A4 A3;G6 F6 F7 E7;F1 E1 E2',
  '186': 'F4;D4;B2;A5 B5 B4',
  '187': 'C2 D2 E2 F2 G2 G3;F3;H3 H2;G5;E2 G2 G4 E4 E2;E1;H2 H1 G1 F1 E1 E2;E4;E1;G6;F2 F1',
  '189': 'G6 B6;F6;D6 E6 E7 D7 D6;E7;E2 F2;C5 D6 C7 B6 C5;E1;F5 G5 G4;E3 F3 F6 E6 E3;F4 F5 F6;D1;F6;F1 G1 G2;G2;G2;E2 F2 F6 E6 E2;B6 C6 D6;E2',
  '190': 'F3 E3;B3 G3 G5 B5 B3;G5 G6;B6 C6 D6 E6;B2 A2;A2 B2;A2 H2 H3 A3 A2;F7 E7;C3 D3;B2 C2;C1 D1;C6 D6 D7 E7;C7 D7 D6;D3 D2 C2;A2 B2 B3 C3;D3 C3;C7 C6;G2 F2;G3 F3;H2 G2;G2 H2',
  '191': 'E4;E3 G5 E7 C5 E3;A7 B7;D6;D2 E3 D4 C3 D2;C2 D2 D1;B2 B3',
  '198': 'G3 H2 H3 G4 F4 E4 E5 D5;E4 G4 G5 E5 E4;G7;C2 C3 D3 D2 D1 C1 B1;B3 G3 G6 B6 B3;E7;E4;C1 C2 D2 D1 E1 E2 E3;C1 C2 D2 E2 F2 F1 E1;C1 D1 D2 C2 C1;E7;E2;E4;B2 B1 C1 D1 E1 F1 G1;B5',
  '200': 'B2 C2 C3 B3 B2;A3 A4 B4;G5 G6;F2 G2;F1 E1 E2;E1 F1;A3 B3;C2 F2 F3 C3 C2;B4 B3 B2;G2 F2 F1;F3 F2;F5 F6 E6;B5 E5 E6 B6 B5;F5 E5 D5',
  '202': 'E4 D4;B3 C3 D3 E3 F3;B1 E1 E3 B3 B1;F3 F4 F5 F6 G6 G5;G2;F7 E7 D7;C6 C7 D7;B2 C3 B4 A3 B2;B6 F6 F7 B7 B6;C4 D4 E4;E6 E7 D7 C7',
  '204': 'C1 F1 F3 C3 C1;C1;B3 G3 G4 B4 B3;B4;E3;E3 E4 D4 D5;D5;E3 F3 F4;F4;H2 G2;H5;C2;D1 D2 E2;D6 E6 E5 F5;F5',
  '207': 'F5 F4;F2 F1;F7 E7 E6;E2 F2;A5 A4;A3 A4;E7 F7;F1 E1;E7 F7;F3 F2;F5 F4;E2 F2 F3;F2 E2;G4;C4 D5 C6 B5 C4;D5 E6 D7 C6 D5;C3 E5 C7 A5 C3;B5 D5 D6 B6 B5',
  '209': 'B3;C2 C3;E1 E2;H5 G5;C2 C1;C2 C1;D2 F2 F6 D6 D2;C3 D4 C5 B4 C3;E2 D2;D5 E5 F5;B3 B2;C7 C6;C2 C1 D1;B4 C5 B6 A5 B4;C4 D5 C6 B5 C4;D3 F3 F5 D5 D3',
  '211': 'E4;C7 D7 D6 C6;D4 E4 E5 D5 D4;E3 G5 E7 C5 E3;C3 B3;C5 F5 F6 C6 C5;C6 D6;D3 G3 G5 D5 D3;A4 B4;H3 H4 G4;G2 F2;B2 E2 E6 B6 B2;E6 E5 E4 E3;E1 F1 F4 E4 E1;D1 G4 D7 A4 D1',
  '215': 'D6 D7;D1 D2;F4 E4;D5 E5 F5;F1 F2;D1 D2;D2 D1;C5 D5;E1 D1;D1 F1 F2 D2 D1;E3 D3;C2 D2 D1;E1 E2;D3 D4 D5;D5 D6',
  '216': 'C2;B3 A3;B4 B3 C3 D3 D2 E2 E3;E6;B2 C2;C6;C4 B4 B3',
  '217': 'C4;F1 E1 E2 D2 D3;D3;C2;B3;D2 F4 D6 B4 D2;B4 D4 D5 B5 B4;F6;F4;D1 F1 F3 D3 D1',
};

class _MoveOrders {
  _MoveOrders(this.puzzle);
  final PuzzleDefinition puzzle;
  late final reference = _parse(
    _refillOrders[puzzle.id] ??
        chariotMoveOrders[puzzle.id] ??
        companionMoveOrders[puzzle.id] ??
        companionReplays[puzzle.id]?.first ??
        elementReplays[puzzle.id]!['clear']!,
  );
  List<List<int>> _parse(String route) => route
      .split(';')
      .map((step) => step.split(' ').map(puzzle.size.parseCell).toList())
      .toList();
  final unverifiedTurns = <int>[];
  int tested = 0;
  _OrderSwap? swap;
  late List<List<int>> fastest = reference;

  String label(List<int> path) => path.map(puzzle.size.cellLabel).join(' ');

  ElementDeal _replay(List<List<int>> prefix) {
    final deal = ElementDeal(puzzle);
    for (final path in prefix) {
      if (!deal.play(path)) {
        throw StateError('Illegal stroke in ${puzzle.id}: ${label(path)}');
      }
    }
    return deal;
  }

  bool _stillScores(ElementDeal before, ElementDeal after, ElementStroke move) {
    if (after.finished) return false;
    final replay = after.inspect(move.path);
    return replay != null &&
        replay.kind == move.kind &&
        move.path.every(
          (cell) => before.board[cell].base == after.board[cell].base,
        ) &&
        after.gains(replay) > 0;
  }

  int _progress(ElementDeal deal, ElementStroke move) {
    final gain = deal.gains(move, includeLeadTravel: true);
    if (!deal.leadsCompanion(move)) return gain;
    final home = deal.destination(move.path.first)!;
    return gain +
        (deal.distance(move.path.last, home) <
                deal.distance(move.path.first, home)
            ? 1
            : 0);
  }

  bool _setsUpScore(ElementDeal before, ElementDeal after, List<int> next) {
    final earlier = before.inspect(next);
    return _progress(after, after.inspect(next)!) >
        (earlier == null ? 0 : _progress(before, earlier));
  }

  List<List<int>>? _clear(List<List<int>> prefix, {ElementDeal? setupFrom}) {
    if (setupFrom != null) {
      final board = _replay(prefix);
      if (board.finished) return null;
      final followUps =
          board
              .options(traceDepth: 7)
              .where(
                (m) =>
                    _progress(board, m) > 0 &&
                    _setsUpScore(setupFrom, board, m.path),
              )
              .toList()
            ..sort((a, b) => board.gains(b).compareTo(board.gains(a)));
      for (final move in followUps) {
        final route = _clear([...prefix, move.path]);
        if (route != null) return route;
      }
      return null;
    }
    for (var seed = 0; seed < (puzzle.elements.hasLead ? 16 : 3); seed++) {
      final deal = _replay(prefix);
      final player = BlindPlayer(Persona.expert, seed);
      final route = [...prefix];
      while (!deal.finished) {
        final path = player.choose(
          visible(deal),
          escort: visibleEscort(deal),
          magpie: deal.animal == Companion.magpie,
          moth: deal.animal == Companion.moth,
        );
        if (path == null || deal.inspect(path) == null) break;
        if (!deal.play(path)) break;
        player.observe(remaining(deal));
        route.add(path);
      }
      if (deal.won) {
        if (route.length < fastest.length) fastest = route;
        return route;
      }
    }
    for (var seed = 0; seed < 16; seed++) {
      final deal = _replay(prefix);
      final result = probeElementLevel(
        puzzle,
        seed,
        startingDeal: deal,
        style: ElementPlayStyle.local,
      );
      if (!result.won) continue;
      final route = [...prefix, ...result.route];
      if (route.length < fastest.length) fastest = route;
      return route;
    }
    return null;
  }

  void check() {
    final prefix = <List<int>>[];
    final board = ElementDeal(puzzle);
    for (final next in reference) {
      if (board.lesson == null || board.level.optionalGuide) {
        tested++;
        final choices =
            board
                .options(
                  traceDepth: puzzle.elements.hasLead ? 7 : 4,
                  followOptionalGuide: false,
                )
                .map((move) => (move: move, gain: board.gains(move)))
                .toList()
              ..sort((a, b) => b.gain.compareTo(a.gain));
        if (!_hasWinningAlternative(prefix, board, next, choices)) {
          unverifiedTurns.add(board.moves + 1);
        }
        swap ??= _findSwap(prefix, board, choices);
      }
      if (!board.play(next)) {
        throw StateError('Invalid reference for ${puzzle.id}');
      }
      prefix.add(next);
    }
  }

  Iterable<List<List<int>>> _winningRoutes() sync* {
    if (companionReplays[puzzle.id] case final routes?) {
      yield* routes.map(_parse);
    } else {
      for (final entry in elementReplays[puzzle.id]!.entries) {
        if (entry.key != 'loss') yield _parse(entry.value);
      }
    }
    for (var seed = 0; seed < 512; seed++) {
      final attempt = probeElementLevel(
        puzzle,
        seed,
        style: ElementPlayStyle.local,
      );
      if (attempt.won) yield attempt.route;
    }
  }

  String checkGoalOrder() {
    final opening = ElementDeal(puzzle);
    while (opening.lesson != null && !opening.level.optionalGuide) {
      if (!opening.play(opening.lesson!)) {
        throw StateError('Invalid guide for ${puzzle.id}');
      }
    }
    final goals = opening.level.goals.entries
        .where((goal) => (opening.progress[goal.key] ?? 0) < goal.value)
        .toList();
    final companion = opening.animal;
    if (goals.length + (companion == null ? 0 : 1) < 2) {
      return 'Fewer than two unfinished goals';
    }

    final orders = <(Enum, Enum), List<List<int>>>{};
    for (final route in _winningRoutes()) {
      final board = ElementDeal(puzzle);
      final completed = <Enum, int>{};
      for (final stroke in route) {
        if (!board.play(stroke)) {
          throw StateError('Invalid replay for ${puzzle.id}');
        }
        if (companion != null) {
          if (board.companionHome) {
            completed.putIfAbsent(companion, () => board.moves);
          } else {
            completed.remove(companion);
          }
        }
        for (final goal in goals) {
          if ((board.progress[goal.key] ?? 0) >= goal.value) {
            completed.putIfAbsent(goal.key, () => board.moves);
          }
        }
      }
      if (!board.won) throw StateError('Replay failed to clear ${puzzle.id}');
      if (route.length < fastest.length) fastest = route;
      for (final a in completed.entries) {
        for (final b in completed.entries) {
          if (a.value >= b.value) continue;
          final reversed = orders[(b.key, a.key)];
          if (reversed != null) {
            return '${a.key.name} before ${b.key.name} · `${route.map(label).join(";")}`\n\n'
                '${b.key.name} before ${a.key.name} · `${reversed.map(label).join(";")}`';
          }
          orders.putIfAbsent((a.key, b.key), () => route);
        }
      }
    }
    throw StateError(
      '${puzzle.id} needs clears finishing two free-play goals in either order',
    );
  }

  bool _hasWinningAlternative(
    List<List<int>> prefix,
    ElementDeal board,
    List<int> path,
    List<({ElementStroke move, int gain})> choices,
  ) {
    final first = board.inspect(path)!;
    final cells = path.toSet();
    final original = _replay([...prefix, path]);
    for (final choice in choices) {
      final other = choice.move;
      if (other.kind == first.kind &&
          (other.path.every(cells.contains) ||
              cells.every(other.path.contains))) {
        continue;
      }
      final alternative = [...prefix, other.path];
      final changed = _replay(alternative);
      if (changed.animalCell == original.animalCell &&
          changed.homeCell == original.homeCell &&
          changed.board.indexed.every(
            (cell) => cell.$2 == original.board[cell.$1],
          ) &&
          board.level.goals.keys.every(
            (goal) => changed.progress[goal] == original.progress[goal],
          )) {
        continue;
      }
      if (_clear(
            alternative,
            setupFrom: _progress(board, other) == 0 ? board : null,
          ) !=
          null) {
        return true;
      }
    }
    return false;
  }

  _OrderSwap? _findSwap(
    List<List<int>> prefix,
    ElementDeal board,
    List<({ElementStroke move, int gain})> choices,
  ) {
    final scoring = choices
        .takeWhile((choice) => choice.gain > 0)
        .map((choice) => choice.move)
        .toList();
    for (final (index, a) in scoring.indexed) {
      final afterA = _replay([...prefix, a.path]);
      for (final b in scoring.skip(index + 1)) {
        if (b.path.any(a.path.contains) || !_stillScores(board, afterA, b)) {
          continue;
        }
        final afterB = _replay([...prefix, b.path]);
        if (!_stillScores(board, afterB, a)) continue;
        final ab = _clear([...prefix, a.path, b.path]);
        if (ab == null) continue;
        final ba = _clear([...prefix, b.path, a.path]);
        if (ba != null) {
          return (
            turn: board.moves + 1,
            first: label(a.path),
            second: label(b.path),
            forward: ab,
            reverse: ba,
          );
        }
      }
    }
    return null;
  }
}

void main() {
  final catalog = PuzzleCatalog.parse(
    File(PuzzleCatalog.assetPath).readAsStringSync(),
  );
  final rows = <String>[], routes = <String>[];
  for (final puzzle in catalog.puzzles) {
    test('${puzzle.id} clears with different free-play move orders', () {
      final audit = _MoveOrders(puzzle)..check();
      expect(audit.tested, greaterThan(0));
      expect(
        audit.unverifiedTurns,
        isEmpty,
        reason: '${puzzle.id} needs a winning alternative on these paid turns',
      );
      expect(
        audit.swap,
        isNotNull,
        reason:
            '${puzzle.id} needs two scoring strokes that win in either order',
      );
      final goalOrders = audit.checkGoalOrder();
      final swap = audit.swap!;
      rows.add(
        '| ${puzzle.id} | ${audit.tested} | ${swap.turn} | ${swap.first} | ${swap.second} | ${swap.forward.length} / ${swap.reverse.length} |',
      );
      routes.add(
        '### ${puzzle.id}\n\nFastest observed · ${audit.fastest.length} moves · `${audit.fastest.map(audit.label).join(";")}`\n\nA then B · `${swap.forward.map(audit.label).join(";")}`\n\nB then A · `${swap.reverse.map(audit.label).join(";")}`\n\n$goalOrders',
      );
    });
  }
  tearDownAll(() {
    final report = File('build/element-move-orders.md');
    report.parent.createSync(recursive: true);
    report.writeAsStringSync(
      [
        '# Winning move orders',
        '',
        '| Level | Free reference turns with a winning alternative | Paid turn of swap | Stroke A | Stroke B | Paid moves to clear, AB / BA |',
        '|---|---:|---:|---|---|---:|',
        ...rows,
        '',
        '## Replays from the opening board',
        '',
        routes.join('\n\n'),
        '',
      ].join('\n'),
    );
  });
}
