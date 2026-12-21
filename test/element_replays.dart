import 'archivist_replays.dart';
import 'bridge_replays.dart';
import 'foundry_replays.dart';
import 'lovers_replays.dart';
import 'magician_replays.dart';
import 'orchard_replays.dart';

const elementReplays = <String, Map<String, String>>{
  '001': {
    'clear':
        'A4 B4;A2 C2 C4 A4 A2;A2 F2 F4 A4 A2;D3 E3 E6 D6 D3;C1 B1;B5 C5 C6 B6 B5;'
        'B2 D2 D3 B3 B2;C1 E1 E2 C2 C1',
    'alternate':
        'A4 B4;A2 C2 C4 A4 A2;A2 F2 F4 A4 A2;B4 C4 C5 B5 B4;D3 F3 F5 D5 D3;'
        'A5 C5 C6 A6 A5;A1 D1 D6 A6 A1;A3 D3 D5 A5 A3;B1 D1 D3 B3 B1',
    'recovery':
        'A4 B4;A2 C2 C4 A4 A2;A2 F2 F4 A4 A2;B4 C4 C5 B5 B4;D3 F3 F5 D5 D3;'
        'A5 C5 C6 A6 A5;A1 D1 D6 A6 A1;A3 D3 D5 A5 A3;B1 D1 D3 B3 B1',
    'loss':
        'A4 B4;A2 C2 C4 A4 A2;A2 F2 F4 A4 A2;B5 C5;C5 B5;D3 E3;B5 B4;D3 E3;C3 C4;'
        'E6 D6;D5 D4;C5 D5;C4 D4;A6 A5;A3 A4;B3 A3;B2 B3;C2 C1;D4 C4;'
        'D2 F2 F6 D6 D2;D6 E6;B6 A6;B4 C4;D2 C2',
  },
  '002': {
    'clear':
        'B2 D2 D4 B4 B2;D5 E5 E6 D6;A5 C5 C6 A6 A5;A2 D2 D4 A4 A2;B4 E4 E5 B5 B4;'
        'B1 D1 D4 B4 B1',
    'alternate':
        'B2 D2 D4 B4 B2;A5 C5 C6 A6 A5;A3 B3 B6 A6 A3;A1 E1 E2 A2 A1;D6 E6 E5 E4;'
        'D1 E1 E2 D2 D1',
    'recovery':
        'B2 D2 D4 B4 B2;A5 C5 C6 A6 A5;A3 B3 B6 A6 A3;A1 E1 E2 A2 A1;D6 E6 E5 E4;'
        'D1 E1 E2 D2 D1',
    'loss':
        'B2 D2 D4 B4 B2;D4 C4 C5;E4 E3;D5 E5 E6 D6;B1 B2;A3 B3;A3 A4;A5 A6;B4 B5;'
        'C6 C5;B6 A6;A4 A3;D5 D4;C4 B4;E2 D2;B5 C5;D4 E4;D4 E4;D2 C2;D2 E2;D1 D2;'
        'B6 C6;B4 B3;B3 B2;B3 A3',
  },
  '003': {
    'clear':
        'C6 C7 D7;B4 C4 C6 B6 B4;B2 C2 C4 B4 B2;A5 E5 E7 A7 A5;C6 E6 E7 C7 C6;'
        'B1 C1 C2 B2 B1',
    'alternate':
        'E7 D7 C7 C6;C5 D5 D6 C6 C5;B1 F1 F2 B2 B1;B3 B2 B1 C1;A5 D5 D6 A6 A5;'
        'E1 F1 F3 E3 E1',
    'recovery':
        'E7 D7 C7 C6;C5 D5 D6 C6 C5;B1 F1 F2 B2 B1;B3 B2 B1 C1;A5 D5 D6 A6 A5;'
        'E1 F1 F3 E3 E1',
    'loss':
        'B7 B6 B5 B4;C3 C4;E4 F4;D4 C4;E4 D4 C4;F3 E3;E4 E5;F7 F6;D5 D6;A6 A5;'
        'B1 B2;D5 D6;E7 D7;B3 A3;B2 A2;C6 D6;E2 D2;F6 F5;A5 A4;B2 A2;C2 B2;F4 F5;'
        'B1 B2;D5 C5',
  },
  '004': {
    'clear':
        'E5 E4 D4 D5;D3 F3 F5 D5 D3;C1 D1 D2 C2 C1;C4 E4 E5 C5 C4;C4 E4 E6 C6 C4;'
        'C5 F5 F6 C6 C5',
    'alternate':
        'B2 C2;D4 E4 E5 D5 D4;E2 F2 F4 E4 E2;C5 D5 D6 C6 C5;B4 D4 D6 B6 B4;'
        'D1 F1 F4 D4 D1',
    'recovery':
        'B2 C2;D4 E4 E5 D5 D4;E2 F2 F4 E4 E2;C5 D5 D6 C6 C5;B4 D4 D6 B6 B4;'
        'D1 F1 F4 D4 D1',
    'loss':
        'E4 E5;C6 B6;C6 B6 A6;E4 E3;D3 E3 F3;D6 C6;C6 D6;E5 D5;D4 D5;D6 D5;D5 E5;'
        'B1 A1;A2 A1;D3 D2;E5 D5;E5 F5;C3 C2;B6 B5;F1 E1;F4 F3;C4 C3;F6 E6;E5 D5;'
        'D5 C5',
  },
  '005': {
    'clear':
        'A4 B4 B3;B4;E1 E2 E3;F1 F2 F3 F4;F4;A3 B3 B2;A1 C1 C3 A3 A1;'
        'A5 F5 F8 A8 A5;A2 C2 C6 A6 A2;A3 C3 C8 A8 A3;A7 B7 B8 A8 A7;'
        'A1 B1 B2 A2 A1;F2',
    'alternate':
        'A4 B4 B3;B4;E1 E2 E3;F1 F2 F3 F4;F4;A3 B3 B2;A1 C1 C3 A3 A1;'
        'A5 F5 F8 A8 A5;A2 C2 C6 A6 A2;A5 D5 D7 A7 A5;C5 G5 G6 C6 C5;'
        'F6 G6 G7 F7 F6;D6 F6 F7 D7 D6',
    'recovery':
        'A4 B4 B3;B4;E1 E2 E3;F1 F2 F3 F4;F4;A3 B3 B2;A1 C1 C3 A3 A1;'
        'A5 F5 F8 A8 A5;A2 C2 C6 A6 A2;A3 C3 C8 A8 A3;A7 B7 B8 A8 A7;'
        'A1 B1 B2 A2 A1;F2',
    'loss':
        'A4 B4 B3;B4;E1 E2 E3;F1 F2 F3 F4;F4;A3 B3 B2;A1 C1 C3 A3 A1;'
        'A5 F5 F8 A8 A5;B2 B1;C5 C4;F1 G1;B4 A4;D6 D5;B7 A7;B4 B5;D7 C7;G2 G3;'
        'H4 H5;E6 E7;G3;F4 F5;D4 D5;E3 E2;C3 B3;C3 C4;C6 C7;B3 C3;B5 B4;B2 C2;'
        'E4 F4;C6 C5',
  },
  '006': {
    'clear':
        'B2 C2 C3 B3 B2;A4 C4 C5 A5 A4;E3 G3 G5 E5 E3;A1 B1 B2 A2 A1;'
        'E3 H3 H4 E4 E3;A1 B1 B6 A6 A1;H2 H3;B6 A6',
    'alternate':
        'C3 B3 B2;E1 H1 H4 E4 E1;A5 C5 C6 A6 A5;B4 E4 E6 B6 B4;A3 E3 E6 A6 A3;'
        'F3 F4 F5;C3 F3 F4 C4 C3;E1 G1 G5 E5 E1',
    'recovery':
        'C3 B3 B2;E1 H1 H4 E4 E1;A5 C5 C6 A6 A5;B4 E4 E6 B6 B4;A3 E3 E6 A6 A3;'
        'F3 F4 F5;C3 F3 F4 C4 C3;E1 G1 G5 E5 E1',
    'loss':
        'E2 F2;E4 D4;H4 G4;A4 A3;A1 B1;A4 B4;C4 C5;H3 H4;D3 C3;F1 F2;C1;F4;C2 C3;'
        'B2 C2;H3 H2;B2 C2;D3 D2;E4 E3;E1;E2 D2;C2 D2;E3 F3;C2 B2;C3 C4;C2 D2;'
        'C1 C2;G2 G1;G1 G2;H1 G1;B3 B4;B1 B2',
  },
  '007': {
    'clear':
        'E3;E3 D3 D2 D1;E2 G2 G6 E6 E2;D4 D3 D2 E2;F5 E5 E6;C4 D4 D5 C5 C4;'
        'D1 G1 G2 D2 D1;E2 F2;B5 C5 C6 B6 B5;E2 F2 F3 E3 E2',
    'alternate':
        'D1 D2;E2 G2 G6 E6 E2;B4 D4 D6 B6 B4;D3 E3 E4 D4 D3;C3 G3 G5 C5 C3;'
        'C2 D2 D4 C4 C2;D3 D4 C4;C1;D2 C2;C4;C4 E4 E6 C6 C4',
    'recovery':
        'D1 D2;E2 G2 G6 E6 E2;B4 D4 D6 B6 B4;D3 E3 E4 D4 D3;C3 G3 G5 C5 C3;'
        'C2 D2 D4 C4 C2;D3 D4 C4;C1;D2 C2;C4;C4 E4 E6 C6 C4',
    'loss':
        'C6 C5 C4;G4 G5;C6 C5;C3 D3;D6 E6;F3 E3;E2 F2;F2 F3;E4;E3 D3;D4 D3;C4 C3;'
        'F3 F2;C2 C3;E2 E1;E3 E4;D4 D3;E1 D1;D1 D2;D1 E1;C1 D1;C4 D4;B4 C4;D1 D2;'
        'B3 B4;D3;D2 C2;C4 C3;B5 B4;A4 B4;F1 G1',
  },
  '008': {
    'clear':
        'B3 E3 E6 B6 B3;A4 D4 D7 A7 A4;A2 C2 C3 A3 A2;B1 A1;C2 D2 D5 C5 C2;D2',
    'alternate':
        'C3 C4;C6 D6;B3 B4;A7 B7;F7 F6;D4 D3;B5 B4;A1 B1;B7 C7;E3 F3;C4 D4;D5;'
        'F6 E6;E1 D1;F2 F3;C5 B5;E3 D3;F1 E1;D4 D3;D6 D5;C1 C2;C2 C1;C5 D5;'
        'F6 F5',
    'recovery':
        'C3 C4;C6 D6;B3 B4;A7 B7;F7 F6;D4 D3;B5 B4;A1 B1;B7 C7;E3 F3;C4 D4;D5;'
        'F6 E6;E1 D1;F2 F3;C5 B5;E3 D3;F1 E1;D4 D3;D6 D5;C1 C2;C2 C1;C5 D5;'
        'F6 F5',
    'loss':
        'C6 D6;B3 B2;F7 F6;D4 D3 E3;B3 B4;C5 C4 D4;A7 B7;E3 F3;B7 C7;D5;E6 F6;'
        'D1 E1;D6 D5;C4 C3;E4 D4;E4 E3;C3 D3;D5 D4;D5 D4;C4 B4;B3 A3;F1 E1;C5 B5;'
        'C2 C3',
    'lastMove':
        'C3 C4;C6 D6;B3 B4;A7 B7;F7 F6;D4 D3;B5 B4;A1 B1;B7 C7;E3 F3;C4 D4;D5;'
        'F6 E6;E1 D1;F2 F3;C5 B5;E3 D3;F1 E1;D4 D3;D6 D5;C1 C2;C2 C1;C5 D5;F6 F5',
  },
  '009': {
    'clear':
        'D1 H1 H2 D2 D1;E5 G5 G7 E7 E5;C1 E1 E3 C3 C1;D4 E4 E5 D5 D4;'
        'C7 G7 G8 C8 C7;B4 C4 C6 B6 B4',
    'alternate':
        'D1 H1 H2 D2 D1;B3 C3 C6 B6 B3;B2 E2 E3 B3 B2;F3 F4 F5;E4 H4 H5 E5 E4;'
        'B1 G1 G2 B2 B1',
    'recovery':
        'D1 H1 H2 D2 D1;B3 C3 C6 B6 B3;B2 E2 E3 B3 B2;F3 F4 F5;E4 H4 H5 E5 E4;'
        'B1 G1 G2 B2 B1',
    'loss':
        'B5 B6;D5 E5;G7 H7;C7 C8;B7 B6;G4 G3;F1 F2;E2 E1;E4 E5 E6;G6 G5;E7 E6;'
        'E6 D6;C6 D6;B5 A5;G4 H4;D3 E3;H4 G4;F1 G1;E3 F3;C2 C3;C3 D3;E1 E2;E5 E4;'
        'G1 G2;C8 B8;D8 C8;C4 D4;G2 F2;D5 D4;D4 C4;C1 B1',
  },
  '010': {
    'clear': 'B2 C2 C4 B4 B2;B4 H4 H5 B5 B4;B2 C2 C8 B8 B2;A1 B1 B3 A3 A1',
    'alternate': 'B2 C2 C4 B4 B2;E5 H5 H7 E7 E5;D5 D4 C4;D4 E4 E6 D6 D4',
    'recovery': 'B2 C2 C4 B4 B2;E5 H5 H7 E7 E5;D5 D4 C4;D4 E4 E6 D6 D4',
    'loss':
        'F5 G5;G3 G4;D5 E5;H5 H4;B8 B7 B6;H7 G7;F4 G4;A1 A2;G6;H7 G7;'
        'B4 F4 F6 B6 B4;E2 F2;E6 D6;C3 B3;A3;A1;A1 B1;B4 B5;C1 C2;H7 G7;B7 B8;'
        'B5 B4;F3 F2;F2 G2',
  },
  '011': {
    'clear':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;G5 F5 E5;G5 H5;G5 G6;'
        'G3 G4;E5;E4 E5 F5;C2 H2 H6 C6 C2;C3 H3 H6 C6 C3',
    'alternate':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;C5 D5 E5;E5;E5 E4 F4;'
        'E5 E4 E3 E2;E5;F5 G5 G6 F6 F5;D3 E3 E4 E5;E5',
    'recovery':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;G5 F5 E5;E3 F3;E5;'
        'E4 E5 F5;G5 H5;H5 G5 G6;F5',
    'loss':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;A6 A5;A5 A6;D5 C5;A3 A2;'
        'C4 C3;A6 A5;A5 A6;A6 A5 B5;H1 G1;G1 G2;A6 A5;G3 G2;A2 A3;A3 A2;A3 A4;'
        'F5 G5;E2 E1;A2 B2;B1 B2 C2;G2 G3;B1 C1;A4 A5;A6 A5;A4 A3;A3 B3;A3 A4;'
        'A3 A4',
    'lastMove':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;F2 F1;G5 F5 E5;H4 G4 F4;'
        'F2 G2 G1;E2 E1 F1;E5;F5;G2;G2;A4 A3 A2;A2 E2 E3 A3 A2;E2 F2 G2 G1;'
        'E5 E4 E3 F3;F3;G3;D1 E1 E2 E3;C3 C2 B2 B1;B1 B2 C2;A3 E3 E5 A5 A3;'
        'G1 F1 E1 D1;D1 D2 C2 C1;F1 G1 G3 F3 F1;A2 D2 D3 A3 A2;C1 C2;'
        'F1 H1 H5 F5 F1;G5 H5 H6 G6 G5;G5 H5 H6 G6 G5',
    'withoutDiamond':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;G5 F5 E5;E3 F3;E5;'
        'E4 E5 F5;G5 H5;H5 G5 G6;F5',
    'goalOrder':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;G5 F5 E5;G5 H5;G5 G6;'
        'G3 G4;E5;E4 E5 F5;C2 H2 H6 C6 C2;C3 H3 H6 C6 C3',
    'reverseGoalOrder':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;C5 D5 E5;E5;E5 E4 F4;'
        'E5 E4 E3 E2;E5;F5 G5 G6 F6 F5;D3 E3 E4 E5;E5',
  },
  '012': {
    'clear': 'D2 C2;D3 D4 C4;B4;C3 C4;A4 A5;D3 D2 C2;C2;A3 B3 B2;B3',
    'alternate':
        'A3 A4;C2 D2;C1 D1;D1 C1;B4;A5 A4 A3 B3;A3;C2 B2;D4 D3;A3 D3 D5 A5 A3;'
        'B1 C1 C4 B4 B1;C5 B5 B4;B2 E2 E4 B4 B2;B3 B4 B5;E4 E5 F5;F3 E3 E2;E3;'
        'D5 D4 E4;C1 D1 D2;A1 B1 C1;E4',
    'recovery': 'D2 C2;D3 D4 C4;B4;C3 C4;A4 A5;D3 D2 C2;C2;A3 B3 B2;B3',
    'loss':
        'B4;D4 D3;E3 F3;D2 D1;B2 C2;B1 B2;D1 D2;E1 D1;A4 A3;A3 A4 A5;A4 A5;'
        'D2 C2;D1 D2;D2 D1;A3 E3 E5 A5 A3;A3 A4;E5 E4;D2 E2;B3 B2;A1 B1;B2 B1;'
        'F3 F2;E2 D2;F3 F2;B1 A1;F1 E1;A4 A5;A4 A5;A4 A3;F1 E1;D1 D2',
    'lastMove':
        'B3 C3;B4;A5 B5 B4;B5;A1 B1 C1;C1;D2 C2;A1;B3 A3 A4;A5 A4 A3;'
        'A3 D3 D4 A4 A3;E1;C3 B3 A3 A4;D1 F1 F3 D3 D1;E4 E5 F5;D2 D1 E1;'
        'C1 C2 D2;D1 C1 C2;B2 B1 C1;E3 F3 F2;F2 F3;B3 C3;C1 D1;D4 E4;E1 E2 F2;'
        'D1 E1 E2 D2;E1 E2 F2;D1 E1;D1 D2 E2;C3;F1 E1',
    'withoutDiamond':
        'B4;D4 D3;E3 F3;B1 F1 F3 B3 B1;E4 E5 F5;F1 E1 E2;B1 C1 C2 B2 B1;D4 C4;'
        'B1 B2 C2;D2 D1 C1;B2',
    'goalOrder':
        'B3 C3;B4;A5 B5 B4;B5;A1 B1 C1;C1;D2 C2;A1;B3 A3 A4;A5 A4 A3;'
        'A3 D3 D4 A4 A3;E1;C3 B3 A3 A4;D1 F1 F3 D3 D1;E4 E5 F5;D2 D1 E1;'
        'C1 C2 D2;D1 C1 C2;B2 B1 C1;E3 F3 F2;F2 F3;B3 C3;C1 D1;D4 E4;E1 E2 F2;'
        'D1 E1 E2 D2;E1 E2 F2;D1 E1;D1 D2 E2;C3;F1 E1',
    'reverseGoalOrder':
        'A3 A4;C2 D2;C1 D1;D1 C1;B4;A5 A4 A3 B3;A3;C2 B2;D4 D3;A3 D3 D5 A5 A3;'
        'B1 C1 C4 B4 B1;C5 B5 B4;B2 E2 E4 B4 B2;B3 B4 B5;E4 E5 F5;F3 E3 E2;E3;'
        'D5 D4 E4;C1 D1 D2;A1 B1 C1;E4',
  },
  '013': {
    'clear': 'E5 E4;B1 C1;C1 B1;D4;B4 B3 C3 D3;D3;C5',
    'alternate':
        'E5 E4;B1 C1;C1 B1;D4;B4 B3 C3 D3;C5;D4 C4 C5 B5;B5',
    'recovery':
        'E5 E4;B1 C1;C1 B1;D4;B4 B3 C3 D3;D3;C5',
    'loss':
        'E4 E5;C3 C2;E4 E5;F3 F4;C1 C2 D2;B5 B4;B2 C2;E6 E5;D6 E6;C6 B6 B5;B2 A2;'
        'E5 E4;E2 E3;E2 E3;E1 F1;E2 E1;E6 D6;F5 E5;E1 F1;F2 F3;C1 D1;B1 B2;C1 D1;'
        'A2 B2;A2 A1;A2 A1;A1 A2;D1 C1;E1 E2;D1 C1 B1;B1;D2',
    'lastMove':
        'C6 B6;B5 B4;E5 E4;D6 D5;B1 C1;C4 C3 D3 D2;D2 D1 C1;B1 A1;A1 A2 B2;'
        'D1 D2 E2;C1 D1;C1 C2;A1 A2;D1 D2 D3;A1 A2;C2 D2 D3 D4;A1 A2;'
        'C1 D1 E1 F1;A1 D1 D2 A2 A1;D1 E1 F1 F2;E1 D1;D1 E1;B3;D3 C3;D4;'
        'C1 F1 F3 C3 C1;D6;E3 D3 C3;D3 D4 C4 C5;C1 D1 D3 C3 C1;C6;B6 C6',
    'withoutDiamond': 'E5 E4;B1 C1;C1 B1;D4;B4 B3 C3 D3;D3;C5',
    'goalOrder':
        'E5 E4;B1 C1;C1 B1;D4;B4 B3 C3 D3;D3;C5',
    'reverseGoalOrder':
        'C6 B6;B5 B4;E5 E4;D6 D5;B1 C1;C4 C3 D3 D2;D2 D1 C1;B1 A1;A1 A2 B2;'
        'D1 D2 E2;C1 D1;C1 C2;A1 A2;D1 D2 D3;A1 A2;C2 D2 D3 D4;A1 A2;'
        'C1 D1 E1 F1;A1 D1 D2 A2 A1;D1 E1 F1 F2;E1 D1;D1 E1;B3;D3 C3;D4;'
        'C1 F1 F3 C3 C1;D6;E3 D3 C3;D3 D4 C4 C5;C1 D1 D3 C3 C1;C6;B6 C6',
  },
  '014': {
    'clear': 'F5 E5 D5;E5;C1 B1;B2 B1',
    'alternate': 'F3 F2;B1 B2;B1 B2;B1 B2;C5 C4 C3;C4 D4 D5;E4',
    'recovery':
        'F5 E5;E5;D4 D3 C3;E3 D3 D2;D3;B3 B2 B1;B1 B2 B3',
    'loss':
        'B3 B4;A4 A3;D2 D3;D1 C1;D3 D4;C1 D1;C2 C1;A1 A2;C1 C2;E5 F5;D2 D1;'
        'C4 C5;A2 A1;C2 C1;E3 D3;C2 B2;A2 B2;C2 B2;C2 D2;D2 D1;E2 E3;B2 A2;'
        'E2 E3;E2 E3;C1 C2;B1 B2;A1 A2;D2 E2;D4 D3;D2 C2;D2 C2 C1;E2 E3;E2 E3;'
        'C3 C2;C1 B1',
    'lastMove':
        'A2 A3;D2 D3;B1 B2;C1 D1;C1 C2;F5 E5;C5 C4 C3;A1 C1 C4 A4 A1;D3 D4 C4;'
        'C1 D1 D2;C1 D1;A2 A3;C1 C2;A2 A1;A1 A2 A3;B3 B2;B2 B3;A2 A3;B5 B4;'
        'B2 B1;B1 B2 B3;A1;C1 B1;A2 A1;C1 C2;A2 A1;A4 A5;A1 A2;A2 A1 B1;B4 B5;'
        'C5;A1 C1 C4 A4 A1;E5;A1 D1 D2 A2 A1;F3 E3',
    'withoutDiamond':
        'B2 B1;F3 F2;F2 F1;F2 F1;E3;B4 B3 C3;A4 A3;E4 E5 D5;F2 F3 E3;B2',
    'goalOrder': 'F5 E5 D5;D5;C3 B3 B4;B3 B4;B4 B3',
    'reverseGoalOrder':
        'B2 B1;F2 F3;B4 B3 C3;F2 F1;F1 F2;A3 A2 B2;F5 E5 D5;D3 D2 E2;E2;D5',
  },
  '015': {
    'clear': 'C5 C4;A4 B4;E2;F2 F3;F2 F1;F2 F1;B4;D2 D1 C1 B1;D4 C4 C3 B3;B3',
    'alternate':
        'C5 C4;A4 B4;E2;F3 F2;F1 F2;F2 F1;B4;D2 D1 C1 B1;D4 C4 C3 B3;B3',
    'recovery':
        'C5 C4;A4 B4;E2;F2 F3;F2 F1;F2 F1;B4;D2 D1 C1 B1;D4 C4 C3 B3;B3',
    'loss':
        'D1 D2;F4 F3;A2 A1;C5 C4;D2 C2;C5 D5;C4 D4;C4 C3;C2 C3;C4 D4;G1 G2;C2 C1;'
        'G2 F2;E3 D3;G2 F2;B2 C2;F1 G1;G3 G4;D4 D3;D4 D3;A1 B1 B2;C1 C2;A2 A1;'
        'E4 E5;D2 E2;E1 E2;D3 E3;A1 A2;E3 E2 E1;C1 D1;E2 D2;E2 D2',
    'lastMove':
        'G4 G5;B3;C5 C4 B4 B3;D2 D1 C1 B1;B1;E2;F2 F3;F3 F2;F1 F2;B4;D3;F1 F2;'
        'E1 G1 G2 E2 E1;A1 G1 G2 A2 A1;A1 G1 G4 A4 A1;E1;D1 G1 G2 D2 D1;E4;'
        'C1 D1 D2 C2 C1;D4 E4 E3;A2 D2 D4 A4 A2;A1;F1 E1 E2;A1 G1 G2 A2 A1;'
        'E3 G3 G4 E4 E3;A2 B2 B3 A3 A2;C2 C3 D3;D1 C1 B1;G1 G2 G3;F4 F3;'
        'D4 D5 C5;A1 G1 G2 A2 A1',
    'withoutDiamond':
        'C5 C4;A4 B4;E2;F3 F2;F1 F2;F2 F1;B4;D2 D1 C1 B1;D4 C4 C3 B3;B3',
    'goalOrder':
        'F2 F1;A4 B4;C3 F3 F4 C4 C3;D1 D2;G5 G4 F4 F3;F4;E4 D4 C4 C5;B4',
    'reverseGoalOrder':
        'G4 G5;B3;C5 C4 B4 B3;D2 D1 C1 B1;B1;E2;F2 F3;F3 F2;F1 F2;B4;D3;F1 F2;'
        'E1 G1 G2 E2 E1;A1 G1 G2 A2 A1;A1 G1 G4 A4 A1;E1;D1 G1 G2 D2 D1;E4;'
        'C1 D1 D2 C2 C1;D4 E4 E3;A2 D2 D4 A4 A2;A1;F1 E1 E2;A1 G1 G2 A2 A1;'
        'E3 G3 G4 E4 E3;A2 B2 B3 A3 A2;C2 C3 D3;D1 C1 B1;G1 G2 G3;F4 F3;'
        'D4 D5 C5;A1 G1 G2 A2 A1',
  },
  '016': {
    'clear':
        'C1 D2 C3 B2 C1;E5 D5 D6;B5 C6 B7 A6 B5;A3;E4 F4 F7 E7 E4;E7;G2 G1 F1;'
        'A2 D2 D4 A4 A2',
    'alternate':
        'C1 D2 C3 B2 C1;C4 D5 C6 B5 C4;D1 F3 D5 B3 D1;E5 F5 F7 E7 E5;C6 B6 B7;'
        'B1 C1 C5 B5 B1;E5 E6 E7;F1 G2 F3 E2 F1;F5',
    'recovery':
        'C1 D2 C3 B2 C1;E5 D5 D6;B5 C6 B7 A6 B5;A3;E4 F4 F7 E7 E4;E7;G2 G1 F1;'
        'A2 D2 D4 A4 A2',
    'loss':
        'C1 D2 C3 B2 C1;C7 B7;G3 G2;A2 A1;A2 B2;A5 A4;B1 A1;A1 B1 C1;E7 E6 D6;'
        'B1 A1;A1 B1;A1 B1;A1 A2;A1 B1;A1 A2 B2;A4 A5;B4 C4;C7 B7 B6 A6;'
        'A1 A2 A3;A1 A2;A1 B1;A2 B2 B1 C1;A1 A2;E1 E2 D2;E2;D7 C7;E7 F7;'
        'D2 E2 E1;D1 D2;E1 F1;E2 E1;E2 E1;C2;A1 A2;A1 A2;C5 C6',
    'fourRemaining':
        'C1 D2 C3 B2 C1;A6 B6 B7;A1 A2 A3 A4;A1 A2;B1;G2 G3;D1 C1;A3 A4;'
        'A1 D1 D5 A5 A1;G3 F3;G7 F7;E7 E6 E5;D7 C7;A7 B7;A2 D2 D3 A3 A2;C7 C6;'
        'A2 A3 A4;C3 D4 C5 B4 C3;G6 F6 E6 E5;E6 E5 E4 D4;G1 G2;F7;C7 C6;C7 C6;'
        'E1 F1;G6 F6 E6 D6;D3 C3;A3 B3;C7 B7;A2 D2 D5 A5 A2;B2 C3 B4 A3 B2;D5',
    'lastMove':
        'C1 D2 C3 B2 C1;A5 B5 B6 A6 A5;A1;A2 D2 D3 A3 A2;G7 F7 E7;D2 E2 E1;'
        'E7 E6 E5;E1 F1 F2 E2 E1;C3 B3 B4 C4;C7 C6 B6;F7;F2 F1;C7 C6 B6;'
        'B2 B3 C3 C4;F1 F2;F1 F2;B2 B1 C1;B7 A7;E6 E5 E4 F4;E6 E5;D6 E6;E5 E4;'
        'E5 D5;E5 D5;E5 D5 D4 D3;E6;F1 E1 E2 D2;A5 B5;B2 A2 A1;A5 A6;'
        'A2 D2 D4 A4 A2;A4 A5 A6 B6;A2 D2 D6 A6 A2;A2 D2 D3 A3 A2;'
        'A1 C1 C3 A3 A1;E2 G4 E6 C4 E2',
    'withoutDiamond':
        'C1 D2 C3 B2 C1;A5 B5 B6 A6 A5;A1;A2 D2 D3 A3 A2;G7 F7 E7;D2 E2 E1;'
        'E7 E6 E5;E1 F1 F2 E2 E1;C3 B3 B4 C4;C7 C6 B6;F7;F2 F1;C7 C6 B6;'
        'B2 B3 C3 C4;F1 F2;F1 F2;B2 B1 C1;B7 A7;E6 E5 E4 F4;E6 E5;D6 E6;E5 E4;'
        'E5 D5;E5 D5;E5 D5 D4 D3;E6;F1 E1 E2 D2;A5 B5;A2 D2 D4 A4 A2;'
        'A4 D4 D7 A7 A4;C1 F1 F4 C4 C1;B2 B1;G3;F1 F2',
    'goalOrder':
        'C1 D2 C3 B2 C1;A6 B6 B7;A1 A2 A3 A4;A1 A2;B1;G2 G3;D1 C1;A3 A4;'
        'A1 D1 D5 A5 A1;G3 F3;G7 F7;E7 E6 E5;D7 C7;A7 B7;A2 D2 D3 A3 A2;C7 C6;'
        'A2 A3 A4;C3 D4 C5 B4 C3;G6 F6 E6 E5;E6 E5 E4 D4;G1 G2;F7;C7 C6;C7 C6;'
        'E1 F1;G6 F6 E6 D6;D3 C3;A3 B3;C7 B7;A2 D2 D5 A5 A2;B2 C3 B4 A3 B2;D5',
    'reverseGoalOrder':
        'C1 D2 C3 B2 C1;E5 D5 D6;B5 C6 B7 A6 B5;A3;E4 F4 F7 E7 E4;E7;G2 G1 F1;'
        'A2 D2 D4 A4 A2',
  },
  '017': {
    'clear':
        'A2 G2 G4 A4 A2;B3 F3 F4 B4 B3;E5 D5 D4;C2 C3 B3;F4 F3 F2;D5;G5 G6 F6;'
        'F4 G4 G3;E2 F2 F1;C1 D1 E1;C2 D2 D3 C3 C2;F2;B1 C1 C6 B6 B1',
    'alternate':
        'A2 D2 D5 A5 A2;B3 F3 F4 B4 B3;E5 D5 D4;F4 F3 F2;A5 C5 C6 A6 A5;'
        'A3 A4 B4;B1 B2 C2;A1 A2 B2;C2;A2 B2 B3;B2 A2 A1;C2 C1 B1;A2;D3;E2 F2',
    'recovery':
        'A2 G2 G4 A4 A2;B3 F3 F4 B4 B3;E5 D5 D4;C2 C3 B3;F4 F3 F2;D5;G5 G6 F6;'
        'F4 G4 G3;E2 F2 F1;C1 D1 E1;C2 D2 D3 C3 C2;F2;B1 C1 C6 B6 B1',
    'loss':
        'D3 D2 E2;B5 C5 C6;B4 B5;F3 F2;A5 A4;C4 C3;D2 D1;A1 A2;A5 A6;A3 A4;'
        'D4 C4;A1 B1;C4 C5;B1 A1;E2 D2;E1 D1;D1 C1;A1 B1;C1 B1;D2 E2;C6 B6;'
        'C2 D2;D1 C1;C4 C5;C2 C1 D1 E1;E3 E2;C2 C1 D1;B2 C2 C1;B1 B2;B2 B1;'
        'B1 C1',
    'lastMove':
        'A2 G2 G4 A4 A2;B3 F3 F4 B4 B3;A2 B2 B3;D2 D3 D4;F4 F3 F2;'
        'A5 C5 C6 A6 A5;G5 G4 G3;G5;B4;B3 B2 B1;B3;D5;B1 D1 D5 B5 B1;'
        'A1 C1 C2 A2 A1;B1 D1 D2 B2 B1;D1 G1 G2 D2 D1;E2 D2;C4 C5 B5 A5;'
        'D1 E1 E4 D4 D1;F5 E5;B1 C1 C2 B2 B1;A2 D2 D3 A3 A2;B2 B1 A1 A2;'
        'C1 D2 C3 B2 C1;B4 D4 D5 B5 B4;A1 C1 C3 A3 A1;A2 E2 E5 A5 A2;'
        'B1 D1 D3 B3 B1;C1 E1 E5 C5 C1;D1 E2 D3 C2 D1;F2 G3 F4 E3 F2',
    'goalOrder':
        'A2 D2 D5 A5 A2;B3 F3 F4 B4 B3;E5 D5 D4;F4 F3 F2;A5 C5 C6 A6 A5;'
        'A3 A4 B4;B1 B2 C2;A1 A2 B2;C2;A2 B2 B3;B2 A2 A1;C2 C1 B1;A2;D3;E2 F2',
    'reverseGoalOrder':
        'B3 B4;F2 F3;D3 D2 D1;A2 G2 G4 A4 A2;B2 C2 C5 B5 B2;E3 E4 F4 F3;'
        'C3 D3 D2 E2;B1 E1 E6 B6 B1;E5 F5 F4 G4;G4;C2 E4 C6 A4 C2;F5;B2 B3 A3;'
        'A3',
    'withoutDiamond':
        'A2 G2 G4 A4 A2;B3 F3 F4 B4 B3;E5 D5 D4;C2 C3 B3;F4 F3 F2;D5;G5 G6 F6;'
        'F4 G4 G3;E2 F2 F1;C1 D1 E1;C2 D2 D3 C3 C2;F2;B1 C1 C6 B6 B1',
  },
  '018': {
    'clear':
        'A3 A2 B2 B1;D2 F4 D6 B4 D2;A2 G2 G4 A4 A2',
    'alternate':
        'E5 F5 F6 E6 E5;H5;E6 D6 D5 D4;C4 B4 B3 C3;A3 A4 A5 B5;G5 F5 F4 G4;'
        'E4 E3 E2 F2;D5 D4 D3 E3;D6;G5;B5;A1 D1 D5 A5 A1;C4 H4 H7 C7 C4;E6;'
        'E7 F7;F7 E7',
    'recovery':
        'A3 A2 B2 B1;D2 F4 D6 B4 D2;A2 G2 G4 A4 A2',
    'loss':
        'B5 C5 C4;A3 B3;G5 G6;F6 E6;F6 F5;G5 F5;D4 D5;G5 G4;D2 E2;D6 D5;C3 C2;'
        'D2 C2;E2 E1;F1 F2;F3 F4;F2 E2;F4 G4;C6 C7;C5 C6;C2 C3;D1 C1;D6 C6;'
        'E6 E7;E5 E6;C4 D4;D3 E3;H6 H7;D3 E3;F4 E4;B5 C5 D5;E3 E2;H3 H2;'
        'H2 G2 F2;C1 C2',
    'lastMove':
        'G7 G6 G5;E7 E6 E5 F5;D5 E6 D7 C6 D5;D2 D3 C3;D7 D6 D5;H3 H2;F3 F2 F1;'
        'F6 F5;D6 D5 D4;G5 F5;H5 G5 G4;E5 E4 D4;E5 E4;F1 E1 E2 D2;B2 A2 A3;'
        'C5 C4;D1 E1 E2 D2;C1 C2 D2;D5 C5;E1 E2;D3 H3 H4 D4 D3;C7 C6;'
        'A2 E2 E3 A3 A2;E1 G3 E5 C3 E1;D4 D5 D6 C6;A1 D1 D3 A3 A1;F7 E7;F7 E7;'
        'E7 F7;C3 E3 E6 C6 C3;G7 G6 F6 F7;D2 G2 G3 D3 D2;D5 E6 D7 C6 D5;G6',
    'withoutDiamond':
        'E5 F5 F6 E6 E5;H5;E6 D6 D5 D4;C4 B4 B3 C3;A3 A4 A5 B5;G5 F5 F4 G4;'
        'E4 E3 E2 F2;D5 D4 D3 E3;D6;G5;B5;A1 D1 D5 A5 A1;C4 H4 H7 C7 C4;E6;'
        'E7 F7;F7 E7',
    'goalOrder':
        'E5 F5 F6 E6 E5;H5;E6 D6 D5 D4;C4 B4 B3 C3;A3 A4 A5 B5;G5 F5 F4 G4;'
        'E4 E3 E2 F2;D5 D4 D3 E3;D6;G5;B5;A1 D1 D5 A5 A1;C4 H4 H7 C7 C4;E6;'
        'E7 F7;F7 E7',
    'reverseGoalOrder':
        'A3 A2 B2 B1;D2 F4 D6 B4 D2;A2 G2 G4 A4 A2',
  },
  '019': {
    'clear':
        'C5;D4 E5 D6 C5 D4;G2 G3;G1 G2;A3 B3 B4 B5;B5;D2 E3 D4 C3 D2;'
        'B6 B7 C7 C6;C7;G2 G3 G4 G5;G5',
    'alternate':
        'B3 G3 G4 B4 B3;D2 E2 E5 D5 D2;B7 B6 B5 B4;B2 D2 D5 B5 B2;'
        'C2 F2 F7 C7 C2;E4 E3 E2 F2;F3 G3 G7 F7 F3;A2 A3 A4 B4;A5 D5 D6 A6 A5;'
        'E1 E2 E3;A2 A3 B3;C5;D1 E1 F1;B1 A1;C6 C5;A2 C2 C6 A6 A2;D2 D3 C3 C4;'
        'A2 D2 D6 A6 A2;E1 F1 F3 E3 E1;C1 F1 F7 C7 C1;B2 C3 B4 A3 B2;'
        'E1 G3 E5 C3 E1;C1 C2',
    'recovery':
        'C5;D4 E5 D6 C5 D4;G2 G3;G1 G2;A3 B3 B4 B5;B5;D2 E3 D4 C3 D2;'
        'B6 B7 C7 C6;C7;G2 G3 G4 G5;G5',
    'loss':
        'B3 G3 G4 B4 B3;D2 E2 E5 D5 D2;B7 B6 B5 B4;B2 D2 D5 B5 B2;'
        'C2 F2 F7 C7 C2;E4 E3 E2 F2;F3 G3 G7 F7 F3;A2 A3 A4 B4;A5 D5 D6 A6 A5;'
        'E1 E2 E3;A2 A3 B3;C5;D1 E1 F1;B1 A1;C6 C5;A2 C2 C6 A6 A2;D2 D3 C3 C4;'
        'A2 D2 D6 A6 A2;E1 F1 F3 E3 E1;C1 F1 F5 C5 C1;A2 B2 B4 A4 A2;A3 A2;'
        'E1 G3 E5 C3 E1;A1 D1 D5 A5 A1;A1 D1 D5 A5 A1;A1 E1 E3 A3 A1;'
        'A2 D2 D3 A3 A2;A1 E1 E2 A2 A1;A2 D2 D3 A3 A2;B1;A6 D6 D7 A7 A6;'
        'B3 B4 A4 A5;A2 A3;A3 D3 D5 A5 A3;C1 E1 E3 C3 C1;C2 F2 F4 C4 C2',
    'withoutDiamond':
        'B3 G3 G4 B4 B3;D2 E2 E5 D5 D2;B7 B6 B5 B4;B2 D2 D5 B5 B2;'
        'C2 F2 F7 C7 C2;E4 E3 E2 F2;F3 G3 G7 F7 F3;A2 A3 A4 B4;A5 D5 D6 A6 A5;'
        'E1 E2 E3;A2 A3 B3;C5;D1 E1 F1;C4 C3 D3;C2 D2 D3 D4;F1;A5 A6;C6 C5;'
        'D5 D6 C6;E1 G1 G4 E4 E1;D1 C1 B1;G2 G3 G4;G5 G6;F6 F7 G7;C3 C4;B3;'
        'A2 B2 B3;D2 D1 C1 B1 B2 A2 A3;G7;B1 D1 D6 B6 B1;E1 F1',
    'goalOrder':
        'B3 G3 G4 B4 B3;D2 E2 E5 D5 D2;B7 B6 B5 B4;B2 D2 D5 B5 B2;'
        'C2 F2 F7 C7 C2;E4 E3 E2 F2;F3 G3 G7 F7 F3;A2 A3 A4 B4;A5 D5 D6 A6 A5;'
        'E1 E2 E3;A2 A3 B3;C5;D1 E1 F1;B1 A1;C6 C5;A2 C2 C6 A6 A2;D2 D3 C3 C4;'
        'A2 D2 D6 A6 A2;E1 F1 F3 E3 E1;C1 F1 F7 C7 C1;B2 C3 B4 A3 B2;'
        'E1 G3 E5 C3 E1;C1 C2',
    'reverseGoalOrder':
        'C5;D4 E5 D6 C5 D4;G2 G3;G1 G2;A3 B3 B4 B5;B5;D2 E3 D4 C3 D2;'
        'B6 B7 C7 C6;C7;G2 G3 G4 G5;G5',
  },
  '020': {
    'clear':
        'D2 F4 D6 B4 D2;G1 H1 H5 G5 G1;D7 C7 C6 D6;D2 F2 F3 D3 D2',
    'alternate':
        'G2 G1;C4 C5 B5;A3 B3 B5 A5 A3;D3 D4 C4 B4;F5;E3 G3 G4 E4 E3;'
        'D3 E4 D5 C4 D3;A5 A4 A3 B3;A1 H1 H5 A5 A1;D4 G4 G6 D6 D4;'
        'E1 H1 H5 E5 E1;A1 C1 C5 A5 A1;F5 G5 G6 F6 F5;E3 E2 D2 C2;'
        'E2 H2 H4 E4 E2',
    'recovery':
        'C4 C5 B5;C3;B4 F4 F5 B5 B4;D5 C5 C4 C3;C5;E3;D2;A1 E1 E2 A2 A1;'
        'C1 E1 E2 C2 C1;F7 G7;G7 F7;G7 F7',
    'loss':
        'D5 D4;D4 D5;D6 E6;G2 G1;F2 G2;F1 F2;D1 D2 D3;A2 A3;H2 G2;F4 F5;F2 E2;'
        'E2 E1;A2 B2;F3 E3;E3 F3;D4 D5;E1 E2;G5 G6;A3 A4;G2 G1;D4 D5;D1 D2;H1 G1;'
        'C3 D3;G4 H4;A2 A3;E3 D3;A3 A2;D1 C1;H1 G1 F1;G1 H1;D1 E1;D1 E1;C6 C7',
    'withoutDiamond':
        'C4 C5 B5;C3;B4 F4 F5 B5 B4;D5 C5 C4 C3;C5;E3;D2;A1 E1 E2 A2 A1;'
        'C1 E1 E2 C2 C1;F7 G7;G7 F7;G7 F7',
    'goalOrder':
        'C4 C5 B5;C3;B4 F4 F5 B5 B4;D5 C5 C4 C3;C5;E3;D2;A1 E1 E2 A2 A1;'
        'C1 E1 E2 C2 C1;F7 G7;G7 F7;G7 F7',
    'reverseGoalOrder':
        'D2 F4 D6 B4 D2;G1 H1 H5 G5 G1;D7 C7 C6 D6;D2 F2 F3 D3 D2',
    'refill':
        'C4 C5 B5;C3;B4 F4 F5 B5 B4;D5 C5 C4 C3;C5;E3;D2;A1 E1 E2 A2 A1;'
        'C1 E1 E2 C2 C1;F7 G7;G7 F7;G7 F7',
  },
  '021': {
    'clear':
        'A2;E2 G4 E6 C4 E2;E2 F2;G6 G5 H5;C3 C2 D2;B1 B2 C2;D2;E3 D3 C3;'
        'C2 D2 D1;D1 H1 H6 D6 D1',
    'alternate':
        'A2;A4 B4 B5 A5 A4;C3 C2 B2;G6 G5 H5;D3 D4 D5;C1 D1 D2;A1 B1 C1;A3 A2 A1;'
        'D5;D5;E3 F3 F5 E5 E3;E1 F1;F1 E1;B2',
    'recovery':
        'A2;A4 B4 B5 A5 A4;C3 C2 B2;G6 G5 H5;D3 D4 D5;C1 D1 D2;A1 B1 C1;'
        'A3 A2 A1;D5;D5;E3 F3 F5 E5 E3;E1 F1;F1 E1;B2',
    'loss':
        'A2;A5 B5 B4 A4;B4 B5 B6 A6;G6 F6;C6 B6 A6;H5 G5;D6 C6;H5 G5;E5 D5 D4 D3;'
        'E6 F6;E6 E5;A2 A3;B4 A4;F1 F2 G2;C5 B5;C5 C4 C3;F1 F2 E2 E1;A5 A4;C1 C2;'
        'F1 G1;D2;D1 E1 E2;D1 E1 E2 D2 D1;A5 A4 A3;B1 C1;D4 D3 D2 C2;C2;C2 D2 D1;'
        'D2 E2;E1 E2;C1 D1 E1;D4 D3;C2 C1;E4 D4 D3;F2 F3;F2 G2',
    'lastMove':
        'A2;F6 G6 G5;G6 F6;B1 B2;B1 C1 D1;D4 E5 D6 C5 D4;A1 A2 A3;D1 D2;G1 H1;'
        'D1 E1;D1 H1 H2 D2 D1;D2;D1 D2;H6 G6;G6 H6;A6 B6 B5;G1 G2;'
        'A1 G1 G4 A4 A1;C1 E1 E4 C4 C1;G6 H6;H6 G6;E2 F2;F2 G2 G1 F1;G6 H6;'
        'A6 A5 A4;A1 B1;H6 G6 F6;E3 E2;G5 F5;H6 G6;A5 A4;H4 H3 G3;H6 G6 F6 E6;'
        'D2 D3;D2 F4 D6 B4 D2;E1 H1 H2 E2 E1',
    'withoutDiamond':
        'A2;A4 B4 B5 A5 A4;C3 C2 B2;G6 G5 H5;D3 D4 D5;C1 D1 D2;A1 B1 C1;'
        'A3 A2 A1;D5;D5;E3 F3 F5 E5 E3;E1 F1;F1 E1;B2',
    'goalOrder':
        'A2;A4 B4 B5 A5 A4;C3 C2 B2;G6 G5 H5;D3 D4 D5;C1 D1 D2;A1 B1 C1;A3 A2 A1;'
        'D5;D5;E3 F3 F5 E5 E3;E1 F1;F1 E1;B2',
    'reverseGoalOrder':
        'A2;E2 G4 E6 C4 E2;E2 F2;G6 G5 H5;C3 C2 D2;B1 B2 C2;D2;E3 D3 C3;C2 D2 D1;'
        'D1 H1 H6 D6 D1',
    'saveSecondFool':
        'A2;E2 G4 E6 C4 E2;F2 E2;G6 G5 H5;C3 C2 D2;A2 B2 C2;D2;A2 E2 E4 A4 A2',
  },
  '022': {
    'clear':
        'C2 G2 G4 C4 C2;A2 D2 D3 A3 A2;B2 B1;D3 D4 D5 E5;A2 F2 F5 A5 A2;'
        'D6 E6 F6 G6;G6',
    'alternate':
        'C2 G2 G4 C4 C2;D3 D2 E2 E1;A3 C3 C4 A4 A3;D4 D5 C5 C4;F1 F2 F3 G3;C5;'
        'C5;B5 B4;B4 B5;B4 B5',
    'recovery':
        'C2 G2 G4 C4 C2;D3 D2 E2 E1;A3 C3 C4 A4 A3;C5 D5 D4 C4;F1 F2 F3 G3;C5;'
        'B4 B3;B3 B4;B3 B4',
    'loss':
        'B4 C5 B6 A5 B4;A6 A5 A4 A3;B1 B2;D3 D4 C4;A1 B1;B2 F2 F3 B3 B2;B1 A1;'
        'B4 E4 E6 B6 B4;E6 E5 F5 G5;C6 D6 E6;A6 A5 A4;A6 A5;E5 E4 D4;D2 D3;'
        'A3 A2;E5 E4;B1 C1;A1 A2;A1 A2;A1 D1 D4 A4 A1;A6;D5 E5 E4;E5 F5;C5 B5;'
        'A1 D1 D5 A5 A1;A2 A1;C6 C5;D5 D4 E4 F4',
    'lastMove':
        'D3 D2 E2 E1;D1 D2;B4 C5 B6 A5 B4;F2 F3 E3;A1 B1;B1 A1;A1 B1;C1 D1 D2;'
        'E6 F6;A6 A5;A6 A5;D4 D3 D2 D1;D1 D2;D1 E1 E2;C1 C2;D1 D2;D1 E1;C1 B1;'
        'D1 E1 F1;D1 D2;B1 A1;B1 A1;C2 D3 C4 B3 C2;B5 F5 F6 B6 B5;F1;F1 F2;'
        'B2 C2 C1 B1;B2',
    'withoutDiamond':
        'C2 G2 G4 C4 C2;D3 D2 E2 E1;A3 C3 C4 A4 A3;C5 D5 D4 C4;F1 F2 F3 G3;C5;'
        'B4 B3;B3 B4;B3 B4',
    'goalOrder':
        'C2 G2 G4 C4 C2;D3 D2 E2 E1;A3 C3 C4 A4 A3;D4 D5 C5 C4;F1 F2 F3 G3;C5;'
        'C5;B5 B4;B4 B5;B4 B5',
    'reverseGoalOrder':
        'C2 G2 G4 C4 C2;A2 D2 D3 A3 A2;B2 B1;D3 D4 D5 E5;A2 F2 F5 A5 A2;'
        'D6 E6 F6 G6;G6',
  },
  '023': {
    'clear': 'A5 B5 C5 D5 E5;E5;B4 C4;C1 C2;E2 E3 E4 E5 F5;F5;G2;H5',
    'alternate':
        'A5 B5 C5 D5 E5;E5;E3 E4 E5;F3 E3;G1;H4;G4;E2 H2 H5 E5 E2;'
        'B3 A3 A2 A1 B1;B2',
    'recovery':
        'A5 B5 C5 D5 E5;E5;E3 E4 E5;F3 E3;G1;H4;G4;E2 H2 H5 E5 E2;'
        'B3 A3 A2 A1 B1;B2',
    'loss':
        'A5 B5 C5 D5 E5;E5;H5 G5 G4;D5 D4 D3;E1 E2;A6 B6;E5 E4 D4;E5 D5;B1 A1;'
        'A1 A2;E1 E2;F4 G4;C5 D5;E2 E3;C4 C5;A1 A2 B2;E3 E2;E2 E1;D3 D4;D3 D4;'
        'D5 D4;D4 D3;E2 E3;F3 E3;E1 E2;E3 D3;E3 E2;A5 A6;A2 A3;A3 A2;A3 A4',
    'lastMove':
        'A5 B5 C5 D5 E5;E5;H5 G5 G4;E2 E1;E4 E5 F5;C5 D5;A5 A4;B3 A3 A2 A1 B1;'
        'B2;H5;C1 B1;B3 A3 A2;A2 A3;D3 D4;A3 A2 B2;A1 A2;G2 G1;A1 A2;D3 D4;'
        'A3 D3 D4 A4 A3;E1;F1 H1 H3 F3 F1;D3 H3 H4 D4 D3;D5 D4 C4;H3 H2;'
        'D4 H4 H5 D5 D4;A4 D4 D5 A5 A4;G4 H4 H6 G6 G4;A3 D3 D4 A4 A3;'
        'A3 D3 D5 A5 A3;E6 F6',
    'withoutDiamond':
        'A5 B5 C5 D5 E5;E5;G5 H5;A4 E4 E5 A5 A4;B6 A6;A4 A3;H5;B4 A4 A3 A2 B2;'
        'B3;G2;F2 G2;G2 F2;G1 F1',
    'goalOrder': 'A5 B5 C5 D5 E5;E5;A4 E4 E5 A5 A4;B2 C2;B3 A3 A2 A1 B1;B2;H4',
    'reverseGoalOrder':
        'A5 B5 C5 D5 E5;E5;D5 D4 D3;H5 G5 F5;F4 G4 G3;H5;E5 E4 E3 E2 F2;F2;G4',
  },
  '024': {
    'clear':
        'F3 G3 G6 F6 F3;F6 F7 G7 G6 G5;E2;C1 B1;G7;E3 F3 F2 F1 E1;E2',
    'alternate':
        'F3 G3 G6 F6 F3;E2;F1 F2;F7 G7 G8 F8 E8;A2 D2 D5 A5 A2;E6 E7 F7 G7 G6;'
        'C2 H2 H7 C7 C2',
    'recovery': 'F3 G3 G6 F6 F3;F6 F7 G7 G6 G5;E2;C1 B1;G7;E3 F3 F2 F1 E1;E2',
    'loss':
        'F8 F7 G7 G8;G8 F8;F8 G8;A1 B1;F5 G5;E4 F4;E1 F1;F2 E2;F4 G4;C1 B1;'
        'G2 H2;G2 H2;A1 B1;H7 H6;G3 G4;A6 B6;B1 B2;G3 H4 G5 F4 G3;'
        'F5 H5 H6 F6 F5;H7 H8 G8;D2 D3 E3 F3;A2 D2 D3 A3 A2;A2 D2 D3 A3 A2',
    'lastMove':
        'E6 H6 H7 E7 E6;F7 G7 G8 F8 E8;A2 B2 B6 A6 A2;F4 H4 H5 F5 F4;H7;'
        'H3 H4 G4;F3 F2;C4 B4;D4 E4 F4 F3;H4 H5;A2 H2 H3 A3 A2;D5 D4 D3 D2 C2;'
        'C4 D4 D6 C6 C4;A5 C5 C6 A6 A5;B4 A4 A5 A6;D4 D5;C1 E3 C5 A3 C1;'
        'A2 D2 D4 A4 A2;H8 H7 H6;D6 E7 D8 C7 D6;D1 G4 D7 A4 D1;G4 F4 F5 F6 F7;'
        'F7',
    'goalOrder':
        'F5 G5 G7 F7 F5;F6 G6 G8 F8 F6;G6 H6 H7 G7 G6;F4 H4 H5 F5 F4;'
        'A1 A2 A3 B3 B4;A4 A3;A5 B5 B6 A6 A5;H5 H6 H7 H8 G8;G8',
    'reverseGoalOrder':
        'C3 C4;G7 G8 F8 E8;E6 H6 H7 E7 E6;C2 H2 H4 C4 C2;H6;H3 H4 H5 H6 G6;'
        'E2 H2 H3 E3 E2;A3 A2 A1 B1 C1;B4 D4 D6 B6 B4;D1 E1 E2 F2;D6 D5 C5;'
        'H8 G8;C6 F6 F8 C8 C6;B2 G2 G4 B4 B2;H8 G8;H7 H8;C2 H2 H6 C6 C2;'
        'A1 C1 C2 A2 A1;A1 F1 F6 A6 A1;E2 H2 H3 E3 E2;A6 A5 A4 B4 B5;C5',
  },
  ...magicianReplays,
  ...archivistReplays,
  ...orchardReplays,
  ...bridgeReplays,
  ...foundryReplays,
  ...loversReplays,
};
