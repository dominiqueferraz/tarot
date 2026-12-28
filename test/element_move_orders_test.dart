import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tarot_squared/fool/element_deal.dart';
import 'package:tarot_squared/fool/element_level.dart';
import 'package:tarot_squared/fool/puzzle_definition.dart';

import 'blind_calibration.dart';
import 'blind_player.dart';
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

final _alternateReferences = {
  '231': elementReplays['231']!['recovery']!,
  '013': 'C2 E2 E3 C3 C2;D2 C2 C3 C4;E1 E2 E3 E4 E5;F6 F5 E5;B4 B3 B2;C5;B4 E4 E5 B5 B4;D2 C2 B2 B1;E5 E4;E1 E2;D5;E1 D1;E3',
  '015': 'C3 F3 F4 C4 C3;B4;E3 F3 F2;F1 G1;B1 A1 A2;G5 G4 F4;G3 G2;E5 E4 F4;E5 D5 C5;E4 E5 D5 C5;E2 E3 E4 F4;E1 E2 D2 C2;B1 E1 E2 B2 B1;A1;G4 F4;G4 F4;D1 E1 E2 F2 F1;F4;D4 E4 E5 D5 C5;D1 E1;E5 D5 C5;C2',
  '016': 'C1 D2 C3 B2 C1;D7 C7 B7 B6;A5 A6 B6 B7;D4 E5 D6 C5 D4;C1 D2 C3 B2 C1',
  '017': 'G1 F1 E1 E2 D2;F2 F3;F1 F2;D2 D3 C3;C3 C4;C4 C5 C6;E4;E5 E4 F4;C1 C2 C3 B3;C5 C4 C3 B3;B4 B3;A2 F2 F5 A5 A2;D4 C4 C5 D5',
  '018': 'C5 D5 D7 C7 C5;F6 F5 E5 E6 D6;B2 B1;B2 B1;A2 E2 E3 A3 A2;A2 B2 B3;A3 A2 A1 B1 B2;A1 B1 B5 A5 A1;F2 H4 F6 D4 F2;E4 F5 E6 D5 E4;F6 G7 F8 E7 F6;G3 G2;C2 F2 F3 C3 C2;E8 E7 D7 D8;C6 C7 D7 D8',
  '019': 'A2;E1 D1 D2 C2 B2;C3 D4 C5 B4 C3;C3 D4 C5 B4 C3',
  '020': 'A2 B2 B3;D3 D2 D1;G1 G2;E5;A2 A3 B3;C3 D3 D4 C4;D1;E3 E4 D4 C4;D2 D3 D4 C4;C4 C5 B5;C1 C2 B2 B1;C6 E6 E7 C7 C6;A2 A3 B3;D1 C1 B1;A3 F3 F4 A4 A3;D4 D3 D2 C2;E6 D6 C6;E5 E4 F4;E1 F1 F8 E8 E1;D4 C4 C3;A1 B1 C1 C2;A2 A1 B1;F5 G5 G4;C1 F1 F2 C2 C1;H5 H4 G4 F4;A1 H1 H3 A3 A1;D7 C7 C8;E2 D2 C2 C1',
  '045': 'D3;G4 F4 E4 D4 C4;E4 D4 C4;E5 D5 D4 C4 B4;C2 B2 B1;A4 B4 B5;B1 C1;B5;C2 B2 A2 A3;E2 G4 E6 C4 E2;C1 B1 B2;A3 A4 B4;A3 A2',
  '048': 'C6 G6 G7 C7 C6;C7;C2 E4 C6 A4 C2;G1 F1 F2;B5 E5 E6 B6 B5;E6 F6 F7 E7;A4 A3 A2 A1;G3 F3 F2;G1 F1 F2;F5 G5 H5 H6;B5 C5 C6 C7;A1 C1 C4 A4 A1;G5 F5 F4;D2 E2 F2;E3 G3 G5 E5 E3;E7 F7 G7;E7;G7 F7 F8;F7;G2 F2 F1;G5 G6 F6;H2 G2;E4 G4 G5 E5 E4;E5 F5 G5',
  '052': 'A1 A2;B6 C6 D6 E6;D7 D6 D5 C5;A5 C5 C7 A7 A5;C3 C4 B4;C1 B1;A1 B1 B7 A7 A1;D2 D1 C1 B1;D2 D3 D4 C4;D2 D1 C1;D1 E1 E2 E3;F8 F7 E7 D7;F6',
  '053': 'B6 G6 G8 B8 B6;E4 E5 E6 E7;D6 E6 E7;D4 F6 D8 B6 D4;E4;E2;C1 F1 F2 C2 C1;G1;D7 D6 D5 C5;D7 F7 F8 D8 D7;E7 G7 G8 E8 E7;C6 C5 D5 D6;D2 E2 E8 D8 D2;B6 B7 C7 C8',
  '063': 'E5;E7;E4 E5 D5 C5;C4 B4 B3;D2 E2 E3 D3 D2;A3 B3 B4;B4;C5;A3 E3 E4 A4 A3;D6 D5 C5;B2 B3 B4;A5;D1 E1 E2 D2 D1;A4 D4 D6 A6 A4;C4;A3 A2 B2;B5 C5 C6;E1 E2 E3 F3;D2 D3 E3',
  '068': 'F2;H1 H2 G2;D3;B2 C3 B4 A3 B2;E6 E7 F7;F8 E8 E7 F7;D3;C3;E1 D1;F3 E3 E4 E5 F5',
  '071': 'C2;F4 F3 F2 E2;A5 B5 B8 A8 A5;D5;D4 D3 C3;B1;C1;B2;D7 E7 F7 G7 G6;D1 F1 F4 D4 D1;F3 F2 G2 G1;F3 G4 F5 E4 F3;F5 G5 G7 F7 F5',
  '078': 'D5;A3 A4 B4 C4;B5 A5 A4;C5 C6 D6 E6;B3;B1 B2 A2;C1 C2;F4 E4;B1 C1;E4 D4;F2 E2 E1;B2;E2;B2 D2 D6 B6 B2;C5 C6 D6;C3 D3 D5 C5 C3',
  '086': 'F1;D3 D6 C6 C3 D3;B5;A3 D3 D6 A6 A3;C5 C4 D4 D3;B1 F1 F2 B2 B1;E6 F6 G6;E6 F6 G6;D1 E1 F1 F2',
  '087': 'D2;A4;E4;C7 D7 D6;D2 H2 H6 D6 D2;C3 D3 E3;B7 B6 A6;A4 A3;G2 G3 G4 G5;G5;F2 F3;G4;H3 G3 G2;G6 F6 F5 F4;F3 F4;F3 G3 G2 H2;D3 C3 C4;A2 H2 H6 A6 A2;B2 A2 A3;C3 F3 F8 C8 C3;D7 D6 E6;E8 D8 D7 D6 E6;D5 H5 H6 D6 D5;G6 F6 F7 E7',
  '088': 'F6 G6 G5;E6 F6 G6;E5 F5 F6 E6 E5;E7;E2 F2;E3 E2 D2;E3 E2 D2;D2 E2;E1 E2 E3;E2 E3',
  '092': 'B6 B5 B4;B4 E4 E6 B6 B4;E5;D1 D2 D3;B4 C4 C3;G6 H7 G8 F7 G6;C2 E4 C6 A4 C2;D6 D5 C5;C4;C8 D8 E8;G7',
  '093': 'E4 E5 E6;A6 A5 A4;F8;D2 E3 D4 C3 D2;A6 B6 C6 D6 E6;F1 H3 F5 D3 F1;H6 H5 H4;B6 C6',
  '094': 'A3 A4 B4;F7;B2 C2 C3;G5;F4 E4 E3 D3 D2;G5;E4 D4 D5 C5 C6;D5;C1 D2 C3 B2 C1;E7 D7;F3 E3 E4 E5 F5;F5;F3 F4;E5;D2 E2;F4 F5 G5 G6;E6 E5 E4 F4',
  '095': 'E3 E2 D2 C2;C5;B5 E5 E6 B6 B5;A4 B4 B5 B6;E6;B2 C2 D2;E4 E3 E2 E1 D1;C2;C3;D4;D1;B2 C2 C3;C3 C2 B2',
  '106': 'D6 D5;D2 D3;D4 D3 D2;D3 D4;B1 B2 C2 D2;C2 B2;A1 B1 B2 A2 A1;A2 A3;A3 A2 A1;D6 C6 C7;C5 B5 B6 C6 C7;B6 B7 C7 D7;E2 G4 E6 C4 E2;E6 D6 D7',
  '108': 'F3 E3 E2;H4 H3 G3 F3 E3;C3 D3 D2;E4 D4 D3 D2 D1;E3 E2 E1;F2 E2;E2 D2 C2;C2 B2;B2 B3 A3;E1 D1 C1;C4 D4 D7 C7 C4',
  '112': 'E4 D4 C4;G1 H1 H2 G2 G1;D3 D4 D5;E3;G3 G4 F4 E4;E5 E4 F4;C4;D4 E4 E5 D5 D4;F4;G5;G7 G6 G5',
  '119': 'G2 F2 E2;B2 B3 C3 D3 D2;F6;H6 H7 G7;B7 B6 A6;H8;H3 G3 G2;G3 F3 E3;B5 E5 E7 B7 B5;E7;F7 F8;D2;C5 C4 C3;B2',
  '120': 'D6 C6 C7;B2;A3 F3 F4 A4 A3;H4 H3 H2 H1;F1 G2 F3 E2 F1;G5 H6 G7 F6 G5;E5 E6;A8 B8;C1 D2 C3 B2 C1;F3 F2 G2;F7 G7 G8 F8 F7;H3 H2;H3 H2;B1 C1 C2;G4 G5 G6 G7;E4 E3 D3;D3 E3 E6 D6 D3;B3 C4 B5 A4 B3;A3 E3 E6 A6 A3',
  '124': 'A5 D5 D8 A8 A5;C6;D4 F4 F8 D8 D4;B1;A5 A6 A7 A8;C7 D7 E7 E8 F8;E3 H3 H4 E4 E3;F5 E5 E6 E7 E8;E1 D1 C1;D8 E8 F8',
  '135': 'C4;A3 B3 B4;E4;F6 F7 E7;C3;C6 D6 D7;D4 D5 D6 C6 C7;E2 E3 F3 G3;B4;C3 C2 B2;F4 F5 E5 D5;D2;B4;D7',
  '141': 'C5 B5 B6 C6 D6 E6 E7;D3 E3 F3;F4;G6 G7;A1 A2 A3 B3;B5 B4 B3;B2 A2 A1 B1;A3 A2 A1;B2;A2 A1 B1;A2;A2 B2',
  '146': 'B2 B1 A1;D1 C1 B1 A1;E3 E2 E1 D1;E5 F5 F6;G4 H5 G6 F5 G4;G7;E8 E7 D7;D3;E4 F4 F8 E8 E4;F3;F5 H5 H7 F7 F5;F4 F5;F2',
  '148': 'D5;B7 C7 D7;H3;A5 B5 B4 C4;C4 C3 C2 C1;G2 G1;F1 H3 F5 D3 F1;F5 G5 G7 F7 F5;E4 E3 E2 E1;E1 D1 C1;G3 F3 F4 F5',
  '150': 'C1 G1 G4 C4 C1;D4;A3 A4 B4;F1 F2 F3 G3;C4;D4;C2 C3;C2;D6 D5 D4;D3 D4 E4;A4 A5 A6;A3 A2;C4;D4 C4 B4;C1 D1',
  '155': 'F3;E5 B2;C4 D5 C6 B5 C4;D4;D6',
  '158': 'B6 C6 C5 C4;C4 D4 E4;F4;G5 G6 F6 F5 F4 F3;B7 C7 D7;E4 D4;D4 D5;D5 C5;C5 C6;C6 C5;C5 C6;C6 B6;B6 C6;C3 D3 D4 C4 C3;C6 C7 D7;F6 F5;A4;F5 E5 E6 F6;F2 F1',
  '166': 'G6;H2 H3 G3;H1 G1 G2;F1 F2 G2;F2 F1;F1 F2;B2 D2 D6 B6 B2;F2;D3 D2 C2 B2;F5 F6;D1 G1 G2 D2 D1;E1 D1 C1;D1 D2;G4 H4 H5;G3 H3 H4 H5;H6 H5;D3 E3 E6 D6 D3;A1 A2 B2',
  '168': 'B3 A3 A4 B4;B4 B5;B5 C5 C6;F2 F3 E3;E3 E4 E5 E6;C3 C4 D4 E4 F4 G4;G4;F4;G3 H3;G7;B4 A4',
  '170': 'D4 G3;B5 B4 B3 C3 C4;C2;D3 D4 E4 F4 F5;E3;D1 D2 E2;C2 E2 E6 C6 C2;B7 A7;F6 G6;H7 H6 G6;C1 D1;D1 C1;D5 F5 F6 D6 D5;D2 D3 E3 E4 F4;F4;F5;H1 H2 H3;G6',
  '175': 'D4;D3 D2 C2 B2;F5;E6;E2 F3 E4 D3 E2;C5;E2',
  '182': 'D4;G4;B5 D5 D6 B6 B5;F7 F6 G6 G7;G4 G3 G2 F2;E1 F1 F2;F3 F2;F3 H3 H6 F6 F3;C5 D5 D4 E4 F4;C1 E1 E5 C5 C1',
  '185': 'F5 F4 F3 G3 G2;C6 C5 D5 E5 E6;B1 B2 C2;G2 H2 H3;B1 B2 C2;C3 C2 D2;C1 C2 D2;D4 C4 C3;D8 D7;C4 D4 D8 C8 C4;E6 F6 F5 G5;G5 F5 F6 E6;G5 F5 F6 E6;C4 E6 C8 A6 C4;D5 G5 G7 D7 D5;E5 D5 D4;G8 F8',
  '198': 'G7;D6 E6 E7 F7 F6;G6 G5 F5;F3 E4 E5 D5;B4 A4;H4 H3;B7 B8;E2 E1 D1;D7;B3 A3;E2 G2 G8 E8 E2;C6 B6 B7;F2 F1',
  '200': 'E1 E2 D2;B2 B3 A3 A4;E1 E2 D2;H5 G5;E3 E2 E1;D1 G4 D7 A4 D1;D7 D8 E8;D3 C3 B3 A3;F7 E7 E6 E5 D5;E2 E3 F3 F4;B5 C5 D5',
  '208': 'F6 E6 E5 E4;G4 F4 E4 D4;B4 C4 C3 D3 E3 F3 G3 H3 H4 G4 G5 G6;E8 D8 C8 C7;B5 B4 A4;G3 G2 H2;C6 B6;D3 H3 H4 D4 D3;E5 F5 G5 G4;D4 F4 F7 D7 D4;G3 H4 G5 F4 G3;E3 G5 E7 C5 E3;D6 D7 E7 F7 F8 E8;B5 C6 B7 A6 B5;A8 B8 B7;C7 B7 B8 C8;A3 F3 F5 A5 A3;C4 B4',
  '209': 'C2 C3 D3;D3 D4 E4 F4 F5;D3 E3 F3 F2;H5 G5 G4;D4 E4;D4 E4;E4 E5 D5 D4 C4;E2 E3;G2 G3 G4;G4 G3 F3 E3;G4 G3 F3;E2 F2 G2;E2 G4 E6 C4 E2;B3 B2;D3 D4 D5 E5;F5 F6 E6 D6;G2 H3 G4 F3 G2;E2 F2 F3 E3 E2',
  '220': 'B4 B3 B2;E4;C1 E1 E8 C8 C1;F8 F7 F6;E3 F4 E5 D4 E3;B8 C8 D8 E8;C4 F4 F7 C7 C4;E3 G5 E7 C5 E3;C8 B8;B5 C5 C6 D6;F7 E7;F7 F6;F2 E2 E1 F1;B6 C6 C7 C8 D8 E8 E7',
  '224': 'C4;E5 D5 D6;F6 E6;D4;D3;D5;D5;B8 C8 C7;C3 C2 D2;F7;F2 E2 E3',
  '225': 'E4;E2;B2 B3 C3;D8 E8;B5;B3 B4;E6;E5 E4;F2 E2 E1;E1 E2;F2 F1 E1;H4 H3 G3;C3 H3 H4 C4 C3;C2;D8 D7 E7;E2;C5 C4 B4 A4;D5 D6 D7 C7;E2;C3 C2 D2;D1 C1 C2',
  '226': 'D6 C6 C5;G6 H7 G8 F7 G6;F5;C8 D8 D7 D6 D5 C5;H6 G6 G5 F5',
  '234': 'F5 E5 E4;E8 D8 C8 C7 C6 B6 B5 C5 D5 E5;B3 B4;C8 D8 D7;B4 C4;C4 D4;C8 C7 D7 D6;E8 E7 D7;D4 E4 F4;F7 E7 D7;C6 D6 D7;C4 D5 C6 B5 C4;E5 E6',
  '235': 'B2 B2;E5;D5 D4 D3;F5 F4 E4;G2 F2 F3 E3;D8 C8 B8;D2 E2 E3;D1 D2 C2;G2 G3;G3 G2;G2 G3;G4 H4 H5 G5 G4;D6 D7 D8;E6 D6 D5 D4 E4;E6;D4;A2 A3 B3;E3 G5 E7 C5 E3;B4 C4 C3;D3 C3 B3',
  '236': 'D4 D4;C6;E7 E6 D6;D3 D4 C4 C5;E6;F4;F2 E2 E1;D5 C5;G3 F3 F2 E2;C6 C5;E2;A3 H3 H6 A6 A3;E3 E4 F4;E5;E4 E3;D1 D2 D3 E3 E4;E7',
  '238': 'F3;D4;B3 C3;D6 D5 C5;E2;C3 C4;C4 D4;E2 E1 F1;D4 D5;D5 E5',
  '239': 'B4 B4;C5 D6 C7 B6 C5;G4 H5 G6 F5 G4;F1;H3 G3 F3;C4 C3 D3;C3 C2 D2;E8;G2 F2 F3;C6;C7 D7',
  '244': 'E5 E6 E7 D7 D6;E6 F6 F8 E8 E6;E5 E6 E7 D7;D5;D4 D5 C5 B5;E4 E3;D3 F3 F4 D4 D3;D4;E3;E2 D2 D1 C1',
  '254': 'F3 H3 H4 F4 F3;F2 F3 F4 F5 F6;F6 E6 D6 C6 B6;D3;B4;G3 H4 G5 F4 G3;D5 D4 E4;D5 E6 D7 C6 D5;F3;C4 D4 E4;E3;B4 B5 C5;E4;D2 C2 C3;C5 D5 D6;D1 E1 F1;D6 D5',
  '258': 'B2 C2 D2 E2;E5 D5 D4;E2 E3 E4 E5 E6;F7;F6;B3 C3 D3 E3;E3 E4 E5 E6;C6;F1 E1 E2;C4 C3 D3;C4 C3;F1;B4 C4 C3;D2 F4 D6 B4 D2;C7 C6;F6 G6;D2 D1 C1;A3',
  '260': 'D4 F6 D8 B6 D4;D5 E6 D7 C6 D5;B5 C5 C4 C3 C2 C1 D1 E1 F1 F2 F3;E8 E7 D7;E6 E7 D7;E2 H5 E8 B5 E2',
};

const _goalOrders = {
  '024': [
    'E2;E1 F1 F2 F3;G3 F3;H2 H3 G3;H2 G2;G3 G2 H2;G3;G3 G2;G7 F7 F8 G8;G2 F2;F1 F2 G2;F5 F4 F3 F2',
    'F6 G6;C7 D7;F3 F2 G2;F3 F2;C2 H2 H6 C6 C2;D1 C1;D4 D3 D2 D1;D4 D3;F7 F6 F5;F5 F6 F7',
  ],
  '041': [
    'E3 E2 F2;C5 E5 E6 C6 C5;A4 A3 B3;E2 E3 D3;B3;B4 B5;C2 C1 B1;A3 D3 D6 A6 A3;D1 D2 C2;C1 D2 C3 B2 C1;A4 B4 B3;C1 B1;B2 B1 C1;B2 B1;C2 C1 B1;B2 B1 C1;B3 B2 B1 C1;D1',
    'E1;F1 F2;E2 E1 F1;E2 E1;C5 E5 E6 C6 C5;B2 B3;E3 E2 E1 F1;F1 E1;E4;C1 B1;D1 D2 C2;D1 D2;B5;D2 F4 D6 B4 D2;E6 E5 E4 E3 D3 C3;C1 D1;B2 B3 B4;D3 D4 C4 B4',
  ],
  '137': [
    'C1;E7 D7;D1 E1 F1;F5 F4 F3 F2 F1;C3 C4 D4;F3 F2 F1;F7 E7 E6 E5 D5 C5;D3 E3;B7 B6;C5 C6 B6 B5;C1 C2 B2;C5 B5 A5;B1 C1 D1 E1;F6 F5;F6 F7 E7;G1 G2;G2 F2 E2;C2 C1 B1;C1 B1 A1;C1 B1 A1;E1 E2 F2 F1 G1;D1 D2 E2 E3;F5 E5 E4 D4',
    'F3 E3 D3;F7 F6;E6 E7;E6 E5;F1 E1 E2;E6 F6 F7;E3 E4;C6 B6 A6 A7;D3 E3;B4 C4;A2 A1;G2 G1;D5 E5;F1 E1;F1 G1;A7;A5 A6;E1 F1;A2 A1;A1 A2;E2;C1 D1 D7 C7 C1',
  ],
};

class _MoveOrders {
  _MoveOrders(this.puzzle);
  final PuzzleDefinition puzzle;
  late final reference = _parse(
    _alternateReferences[puzzle.id] ??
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
          squirrel: deal.animal == Companion.squirrel,
          lion: deal.animal == Companion.lion,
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
    if (_goalOrders[puzzle.id] case final orders?) yield* orders.map(_parse);
    if (companionReplays[puzzle.id] case final routes?) {
      yield* routes.map(_parse);
    } else {
      for (final entry in elementReplays[puzzle.id]!.entries) {
        if (entry.key != 'loss') yield _parse(entry.value);
      }
    }
    for (var seed = 0; seed < 64; seed++) {
      final route = <List<int>>[];
      final run = playBlind(
        puzzle,
        BlindPlayer(Persona.expert, seed),
        onTurn: (_, stroke, _, _) => route.add(stroke.path),
      );
      if (run.stars > 0) yield route;
    }
    for (var seed = 0; seed < 512; seed++) {
      for (final includeElementEnds in [true, false]) {
        final attempt = probeElementLevel(
          puzzle,
          seed,
          style: ElementPlayStyle.local,
          includeElementEnds: includeElementEnds,
        );
        if (attempt.won) yield attempt.route;
      }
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
