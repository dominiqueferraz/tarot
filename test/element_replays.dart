import 'archivist_replays.dart';
import 'bridge_replays.dart';
import 'foundry_replays.dart';
import 'lovers_replays.dart';
import 'magician_replays.dart';
import 'orchard_replays.dart';

const elementReplays = <String, Map<String, String>>{
  '001': {
    'clear':
        'A4 B4;A2 C2 C4 A4 A2;A2 F2 F4 A4 A2;D3 E3 E4 D4 D3;F1 E1;'
        'D3 F3 F5 D5 D3;A2 A1 B1;B5 C5 C6 B6 B5;D1 F1 F2 D2 D1',
    'alternate':
        'A4 B4;A2 C2 C4 A4 A2;A2 F2 F4 A4 A2;B4 D4 D6 B6 B4;E1 F1 F2;A4 B4;'
        'D3 F3 F5 D5 D3;D1 E1',
    'recovery':
        'A4 B4;A2 C2 C4 A4 A2;A2 F2 F4 A4 A2;A2 B2;C1 D1 D5 C5 C1;E2 E3;'
        'D3 F3 F5 D5 D3;B1 B2;D3 E3 E6 D6 D3;F4 E4 E5',
    'loss':
        'A4 B4;A2 C2 C4 A4 A2;A2 F2 F4 A4 A2;B2 B3 C3;F5 E5;A6 A5;A3 A4;F2 E2;'
        'C1 B1;E1 F1;E1 F1;B5 B6;B3 C3;E5 E6;F1 E1;E2 F2;E3 E2;E3 E4;C4 C3;'
        'E1 F1;D3 C3;B3 A3;C4 D4;E2 F2',
  },
  '002': {
    'clear':
        'B2 D2 D4 B4 B2;A5 C5 C6 A6 A5;D2 D3;D5 E5 E6 D6 D5;E3 E2;B4 C4;B4 A4;'
        'B4 A4;B1 B2 C2;B1 A1;D4 E4 E6 D6 D4;A2 E2 E4 A4 A2;D5 E5;B3 B2',
    'alternate':
        'B2 D2 D4 B4 B2;A4 C4 C5 A5 A4;D3 D2;B2 C2;A2 B2;D1 C1;A2 A1;'
        'B1 C1 C2 B2 B1;C1 D1 D2 C2 C1;D3 E3 E2 E1;A3 B3 B4',
    'recovery':
        'B2 D2 D4 B4 B2;B4 B5;A5 C5 C6 A6 A5;D3 D2 D1;D3 D2;C2 D2;A3 A2;'
        'A4 A3 A2;B5 E5 E6 B6 B5;B4 B5 C5 C6;B4 C4 D4;A5 B5 C5',
    'loss':
        'B2 D2 D4 B4 B2;B5 B4;E6 D6;B6 B5;D4 E4;E6 D6;E2 E1;B4 A4;A6 B6;D1 D2;'
        'C6 B6;A4 B4;A5 A4;C5 C6;C2 C1;E2 E1;D6 C6;C1 D1;A4 B4;A4 A3;C2 D2;'
        'B3 B2;C2 D2 E2;B3 A3;A5 B5',
  },
  '003': {
    'clear':
        'B4 F4 F7 B7 B4;A5 D5 D6 A6 A5;C6 F6 F7 C7 C6;E3 F3 F4;C2 D2;'
        'D2 D1 E1 F1',
    'alternate':
        'B1 E1 E4 B4 B1;C6 F6 F7 C7 C6;A5 D5 D7 A7 A5;E3 E2 E1;D3 D2 D1;B1 C1;'
        'E5 D5;F3 F4',
    'recovery':
        'B5 B6;D3 D2 D1 C1;C6 C7 D7 E7;A7 A6 A5;A6 A5;E4 D4;A4 A3;A3 A2;B4 A4;'
        'A4 A3;C2 B2 A2;C1 B1;B2 F2 F7 B7 B2;B3 D3 D4 B4 B3;B3 F3 F5 B5 B3',
    'loss':
        'B1 E1 E4 B4 B1;A5 A6 A7;C1 D1 D2;C1 D1;F3 F4;B3 B2;D7 C7;B4 C4;F7 E7;'
        'C4 E4 E6 C6 C4;C2 D2;E6 E5;E2 E3;E7 D7;C7 B7;A4 B4;F3 F2;D7 D6;B4 B5;'
        'D5 E5;E2 E3;B4 C4;C2 C3;D1 D2',
  },
  '004': {
    'clear':
        'D4 E4 E5 D5 D4;B5 B4 A4;F1 F2;E6 F6;B1 A1;C5 D5 D6 C6 C5;'
        'C1 E1 E5 C5 C1;C3 D3 D2 E2;F2 E2 E1;B1 A1',
    'alternate':
        'C4 C5;C1 E1 E5 C5 C1;A4 B4 B5;F6 E6;F2 F3;F3 F2 E2;F2 F1;'
        'C2 E2 E5 C5 C2;A1 B1 B2 A2 A1',
    'recovery':
        'C4 C5;C1 E1 E5 C5 C1;B5 B4 A4;F1 F2;F6 E6;E1 E2 F2;E1 F1;F2 F1;'
        'C2 E2 E5 C5 C2;F1 F2 F3;C5 C6;D1 C1',
    'loss':
        'E4 E5 D5 D4;C6 B6;D6 C6;B6 A6;C6 D6;A2 A1;D3 E3;C5 B5;C1 B1;F1 F2;'
        'B4 C4;D4 C4;C5 C6;D1 C1;B2 C2;E4 E3;E4 E5;E5 F5;D4 D3;F6 F5;E2 E3;'
        'C6 C5;C4 B4;A2 A1',
  },
  '005': {
    'clear':
        'A4 B4 B3;B4;E1 E2 E3;F1 F2 F3 F4;F4;A3 B3 B2;A1 C1 C3 A3 A1;'
        'A5 F5 F8 A8 A5;A1 C1 C8 A8 A1;C5 F5 F7 C7 C5',
    'alternate':
        'A4 B4 B3;B4;E1 E2 E3;F1 F2 F3 F4;F4;A3 B3 B2;A1 C1 C3 A3 A1;'
        'A5 F5 F8 A8 A5;F1 G1 G2 F2 F1;C5 F5 F7 C7 C5',
    'recovery':
        'A4 B4 B3;B4;E1 E2 E3;F1 F2 F3 F4;F4;A3 B3 B2;A1 C1 C3 A3 A1;'
        'A5 F5 F8 A8 A5;A7 B7;F1 G1 G2 F2 F1;C5 F5 F7 C7 C5',
    'loss':
        'A4 B4 B3;B4;E1 E2 E3;F1 F2 F3 F4;F4;A3 B3 B2;A1 C1 C3 A3 A1;'
        'A5 F5 F8 A8 A5;A7 B7;B3 B2;A5 A4;B4 B5;D4 E4;D5 D6;H4 H3;D7 C7;A1;'
        'B2 B3;E6 E7;G2 G3;G2 G1;G2 G1;C4 B4;F8 F7;F6 G6;A4 B4;H6 G6;D5 D4;'
        'D4 D5;F6 G6;G6 F6',
    'withoutDiamond':
        'A4 B4 B3;B4;E1 E2 E3;F1 F2 F3 F4;F4;A3 B3 B2;A1 C1 C3 A3 A1;'
        'A5 F5 F8 A8 A5;A5 C5 C8 A8 A5;C5 F5 F7 C7 C5',
    'goalOrder':
        'A4 B4 B3;B4;E1 E2 E3;F1 F2 F3 F4;F4;A3 B3 B2;A1 C1 C3 A3 A1;'
        'A5 F5 F8 A8 A5;A5 C5 C8 A8 A5;H6 H5 H4;B8 B7;C5 F5 F7 C7 C5',
    'reverseGoalOrder':
        'A4 B4 B3;B4;E1 E2 E3;F1 F2 F3 F4;F4;A3 B3 B2;A1 C1 C3 A3 A1;'
        'A5 F5 F8 A8 A5;A2 C2 C6 A6 A2;A7 B7 C7 D7;H3 H4 H5;A6 A5 B5 B4;'
        'D4 E4 E5;E2 E3;B5 B4;F3 F4;B3 C3 C7 B7 B3',
  },
  '006': {
    'clear':
        'E1 H1 H4 E4 E1;B5 B4 C4 C3;H6 G6;F4;A5 C5 C6 A6 A5;D2 F2 F3 D3 D2',
    'alternate':
        'E2 G2 G4 E4 E2;C3 C4 B4 B5;H6 G6;F4;A4 B4 B5 A5 A4;D2 F2 F3 D3 D2',
    'recovery':
        'E1 H1 H4 E4 E1;H4 H3;G2 H2 H6 G6 G2',
    'loss':
        'A4 A5;H2 H3;C5 C4;E2 E1;F2 G2;H3 H4 H5;E1 E2;C5 C4;E4 E5;A4 B4;A1 A2;'
        'E4 D4;A2 A1;G4 H4;E2 D2;A1 B1;D2 C2 C1;D3 D2;F2 E2;F3 F2;B3 A3;B3 C3;'
        'E2 F2;G2 G3;G1 G2;F2;G2 H2;F3 F2;H3 H2;H2 H3;F1 F2',
    'goalOrder':
        'B2 C2 C3 B3 B2;G2 G1;A4 C4 C5 A5 A4;C3 C4 D4;C2 B2;E3 H3 H5 E5 E3',
  },
  '007': {
    'clear':
        'D4 C4 C5 C6;E2 G2 G6 E6 E2;B1 A1 A2;C3 D3 D4;G2;D4 D3;D2 E2;D1 D2 D3;'
        'C3 E3 E5 C5 C3;B4 D4 D5 B5 B4;C1 D1 D2 C2 C1',
    'alternate':
        'E2 G2 G6 E6 E2;E2 D2 D3;G1 G2 G3;G3;D1 E1;B4 D4 D6 B6 B4;D3 D4 E4;'
        'D5 D4 D3;D5;E6 F6 F5;D5 E5 F5;E2 E3;C5 G5 G6 C6 C5;C3 C4 C5',
    'recovery':
        'E2 G2 G6 E6 E2;C3 C2;C1 D1 D2 C2 C1;C2;C4 D4 D5 C5 C4;F1 G1 G2 F2 F1;'
        'E5 D5;G4 G5 G6;A2 A3',
    'loss':
        'G5 G4;D4 C4 C5 C6;C6 C5 D5 E5;D2 D3;E6 D6;E2 F2;E4;D4 E4;C2 C3;C3 C2;'
        'D4 D3;D2 E2;D1 C1;F2 E2;C3 B3;E1 D1;E1 D1;C1 D1;E1 D1;D1 E1;D2 E2;'
        'D3 E3 E2;E3 F3 G3;F2 G2;E5 F5;C5 C4;E6;E6;D5;C1 D1;D5 E5',
  },
  '008': {
    'clear':
        'B3 E3 E6 B6 B3;F2 F3 F4 E4;E1 F1 F2 F3;F2 F3 E3;D3 E3 F3;F7 F6;A5 A6;'
        'A2 A3;D5;E1 F1',
    'alternate':
        'B2 D2 D6 B6 B2;E4 F4 F3 F2;E1 F1 F2 F3;E3 F3 F2;F3 E3 D3 C3;F7 F6;'
        'F2 F3;F3 F2;C3;D5;F6',
    'recovery':
        'B2 D2 D3 B3 B2;C5 C6;F2 F3 F4 E4;F3 F2;F2 F3 E3;D3 E3;C2 C1 D1;C1 C2;'
        'A6 A5;D5;D1;C4 B4',
    'loss':
        'F2 F3;F7 F6;D3 E3 E6 D6 D3;A7 B7;F7 F6;E6 F6;B6 C6;B3 A3;D3 C3 C4;'
        'F5 F4;F1 E1;A6 B6;F3 F4;F1 E1;C2 C1;B3 C3;F5 F6;D2 D1;F7 E7;F6 F7;'
        'E3 D3;F3 F4;B3 B4;D3 E3',
    'lastMove':
        'D3 E3 E6 D6 D3;F2 F3 F4 E4;F3 F2 F1 E1;E3 F3 F2;F3 E3 D3 C3;A6 A5;'
        'F7 F6;F6;D5;D3 C3;E5 D5 D4;D1 C1;C3;D3 C3 C4;C2 B2;E6 E5;E4 F4;'
        'A7 A6 A5;E6 F6;B2 B3;A7;C6 B6;C4 C5;A1 D1 D4 A4 A1',
    'withoutDiamond':
        'B3 E3 E6 B6 B3;E4 F4 F3 F2;F3 F2 F1 E1;E3 F3 F2;D3 E3 F3;A5 A6;F7 F6;'
        'D5;F6;E3;C1 D1',
    'goalOrder':
        'B2 D2 D3 B3 B2;F7 F6;A5 A6;A1 A2;B7 A7 A6 A5;B6 C6 C7;F6 F5 F4 E4;'
        'E5 F5 F4;F4 F3 E3 D3;A1 A2 A3;F4 E4 E3;D5',
    'reverseGoalOrder':
        'F7 F6;F4 F5;A7 B7;C3 C4;B2 D2 D3 B3 B2;D5;D5 D4 C4 C3;B3 B2 B1;B2 C2;'
        'D1;D5 D6;A7 A6;E6 E5',
  },
  '009': {
    'clear':
        'D1 H1 H2 D2 D1;E3 G3 G4 E4 E3;E2 E1;E4 E3;E4 D4 D3;E1 D1;'
        'D3 F3 F8 D8 D3;B2 E2 E4 B4 B2;E1 H1 H2 E2 E1;D5 D4 C4 C3',
    'alternate':
        'B7 A7 A8;B2 E2 E7 B7 B2;E5 G5 G6 E6 E5;B3 F3 F7 B7 B3;A4 E4 E5 A5 A4',
    'recovery':
        'A5 B5 B6;D1 H1 H2 D2 D1;C1 E1 E4 C4 C1;B3 E3 E4 B4 B3;A2 A1 B1;'
        'F1 G1 H1;B3 B4;B2 B3',
    'loss':
        'E5 G5 G7 E7 E5;B3 B2;G8 H8;G5 F5;F8 E8;C5 B5;C7 C8;C3 C4;E4 E5;D1 E1;'
        'B2 B3;C1 D1;C1;C5 B5;F1 G1;H4 H5;C8 B8;G8 F8;B2 B1;C2 C3;G8 H8;G1 H1;'
        'F8;D2 E2;C4 D4;G5 F5;F2 G2;G5 F5;G5 G4;C3 C4;G2 H2',
  },
  '010': {
    'clear':
        'D4 H4 H5 D5 D4;H6 H7;B4 G4 G5 B5 B4;C6 E6 E7 C7 C6;B7 D7 D8 B8 B7',
    'alternate':
        'D5 D4;G5 H5 H7 G7 G5;D7 E7 E8 D8 D7;D7 E7 E8 D8 D7;B4 G4 G6 B6 B4',
    'recovery':
        'D4 H4 H5 D5 D4;H6 H7;D7 E7 E8 D8 D7;D4 E4 E8 D8 D4;B5 G5 G6 B6 B5',
    'loss':
        'A2 A1;D5 D4;B1 C1;D7 E7;G5 F5;G2 G1;G3 H3;H4 H5;G1 F1;B6 B7;G4 H4;'
        'C8 B8;C2 C1;C4 D4;B7 C7;F3 E3;B3 B4;E1 F1;H7 G7;C4 B4;C3 C4;B8 B7 A7;'
        'B5 B4;C1 C2',
    'lastMove':
        'F5 G5 H5 H6;B2 C2 C4 B4 B2;H4 G4 G3 H3;C4 B4 B5 A5;B3 B4 A4 A5;F2;'
        'E3 E4 F4;C7 C6;B4 C4;E5 E4 F4;G6;E8 E7 D7 D6;D7 C7 B7 B8;B6 B5 A5;'
        'G6 G7 F7;E3 F3;G7 G8;C1 C2 C3;F8 G8;H5 H6;B8 C8;C8 C7;A8 B8;'
        'E1 G1 G3 E3 E1',
    'withoutDiamond':
        'D4 H4 H5 D5 D4;H6 H7;E5 G5 G8 E8 E5;C6 E6 E7 C7 C6;A4 C4 C5 A5 A4',
    'goalOrder':
        'D4 H4 H5 D5 D4;C8 B8 B7 B6;B7 E7 E8 B8 B7;C7 E7 E8 C8 C7;'
        'C7 D7 D8 C8 C7',
    'reverseGoalOrder':
        'D4 D5 E5 F5;C8 B8 B7 B6;B5 C5 C7 B7 B5;C7 D7 D8 C8 C7;C4 H4 H7 C7 C4;'
        'A7 C7 C8 A8 A7',
  },
  '011': {
    'clear':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;F2 F1;G5 F5 E5;H4 G4 F4;'
        'G3 G2 G1;E1 F1 G1;F1 F2 G2;G3',
    'alternate':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;F2 F1;F6 F5 E5;E5;'
        'F1 G1 H1;E2 E1 D1;D1;C1 D1 D2 E2;E2;D2;A2 D2 D3 A3 A2;C1 F1 F2 C2 C1;'
        'H5 G5 G6;G6 G5',
    'recovery':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;A3 A2;F1 F2;C5 D5 E5;'
        'E2 F2 F3;H1 G1 F1;F3;F2 F1 E1;G3 G2 F2;F4;E5;E5 D5 D6;E1 H1 H4 E4 E1;'
        'A2;E1 F1 F6 E6 E1;E2;E1 H1 H2 E2 E1;E2 H2 H4 E4 E2;H5 H4',
    'loss':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;A6 A5;A5 A6;D5 C5;A3 A2;'
        'C4 C3;A6 A5;A5 A6;A6 A5 B5;H1 G1;G1 G2;A6 A5;G3 G2;A2 A3;A3 A2;A3 A4;'
        'F5 G5;E2 E1;A2 B2;B1 B2 C2;G2 G3;B1 C1;A4 A5;A6 A5;A4 A3;A3 B3;A3 A4;'
        'A3 A4',
    'lastMove':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;F2 F1;G5 F5 E5;H4 G4 F4;'
        'F2 G2 G1;E2 E1 F1;E5;F5;G2;G2;A4 A3 A2;A2 E2 E3 A3 A2;E2 F2 G2 G1;'
        'E5 E4 E3 F3;F3;G3;D1 E1 E2 E3;C3 C2 B2 B1;C1 D1 D2 C2 C1;H2 H3 G3 G4;'
        'A2;B2;A6 A5 A4;A6 A5 A4;A3;B3 B2 B1 C1;C1;F5',
    'withoutDiamond':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;E2 D2;F2 F1;G5 F5 E5;'
        'H4 G4 F4;F2 G2 G1;E2 E1 F1;G2;F2;G5 G6;H5 G5',
    'goalOrder':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;G5 F5 E5;E3 F3;E5;'
        'E4 E5 F5;G5 H5;H5 G5 G6;F5',
    'reverseGoalOrder':
        'C1 C2;A2 B2;B3 B4;A3;F4 G4;F3;E2 H2 H5 E5 E2;C5 D5 E5;E5;E5 E4 F4;'
        'E5 E4 E3 E2;E5;F5 G5 G6 F6 F5;D3 E3 E4 E5;E5',
  },
  '012': {
    'clear':
        'D2 C2;D3 D4 C4;B4;C3 C4;A4 A5;D3 D2 C2;C2;A3 B3 B2;B3',
    'alternate':
        'A3 A4;C2 D2;C1 D1;D1 C1;B4;A5 A4 A3 B3;A3;C2 B2;D4 D3;A3 D3 D5 A5 A3;'
        'B1 C1 C4 B4 B1;C5 B5 B4;B2 E2 E4 B4 B2;B3 B4 B5;E4 E5 F5;F3 E3 E2;E3;'
        'D5 D4 E4;C1 D1 D2;A1 B1 C1;E4',
    'recovery':
        'B4;D4 D3;E3 F3;B1 F1 F3 B3 B1;E4 E5 F5;F3 F2 E2;B1 C1 C2 B2 B1;C4 B4;'
        'B1 C1;E4 E5 F5;D1 D2 C2;F2 E2 D2;F5',
    'loss':
        'B4;D4 D3;E3 F3;D2 D1;B2 C2;B1 B2;D1 D2;E1 D1;A4 A3;A3 A4 A5;A4 A5;'
        'D2 C2;D1 D2;D2 D1;A3 E3 E5 A5 A3;A3 A4;E5 E4;D2 E2;B3 B2;A1 B1;B2 B1;'
        'F3 F2;E2 D2;F3 F2;B1 A1;F1 E1;A4 A5;A4 A5;A4 A3;F1 E1',
    'lastMove':
        'B3 C3;B4;A5 B5 B4;B5;A1 B1 C1;C1;D2 C2;A1;B3 A3 A4;A5 A4 A3;'
        'A3 D3 D4 A4 A3;E1;C3 B3 A3 A4;D1 F1 F3 D3 D1;E4 E5 F5;D2 D1 E1;'
        'C1 C2 D2;D1 C1 C2;B2 B1 C1;C3 B3 B2;D1 C1 B1;B3;D4;E3;E3;'
        'E1 F1 F2 E2 E1;E2;A3 D3 D5 A5 A3;B2 C2 C4 B4 B2;C5 B5',
    'withoutDiamond':
        'B4;D4 D3;E3 F3;B1 F1 F3 B3 B1;E4 E5 F5;F1 E1 E2;B1 C1 C2 B2 B1;D4 C4;'
        'B1 B2 C2;D2 D1 C1;B2',
    'goalOrder':
        'B3 C3;B4;A5 B5 B4;B5;A1 B1 C1;C1;D2 C2;A1;B3 A3 A4;A5 A4 A3;'
        'A3 D3 D4 A4 A3;E1;C3 B3 A3 A4;D1 F1 F3 D3 D1;E4 E5 F5;D2 D1 E1;'
        'C1 C2 D2;D1 C1 C2;B2 B1 C1;C3 B3 B2;D1 C1 B1;B3;D4;E3;E3;'
        'E1 F1 F2 E2 E1;E2;A3 D3 D5 A5 A3;B2 C2 C4 B4 B2;C5 B5',
    'reverseGoalOrder':
        'D2 C2;A3 A4;B4;A1 B1;B1 A1;C1 C2;B1 B2 C2;C2;B3 C3;D1 D2 D3 E3;'
        'D1 E1 E3 D3 D1;E4 E5 F5;D3 D2 E2;D3;D3 D2 C2;D4 D3 D2;C1 D1 D2;'
        'A1 B1 C1;D2',
  },
  '013': {
    'clear':
        'E5 E4;B1 C1;C1 B1;D4;B4 B3 C3 D3;D3;C5',
    'alternate':
        'B1 C1;D4;C1 C2;E3 E2 E1 F1;E1 E2 D2 D3;C5;C1 D1 D2 D3;D3',
    'recovery':
        'B4 B3;E4 E5;C4;D3 C3 C4 D4;D5;E3 E2 E1 F1;F1;D5;B3 F3 F4 B4 B3;E5;E2;'
        'E2 F2 F3 E3 E2;E1 F1 F2 E2 E1;F1;C1 E1 E5 C5 C1;A1 D1 D2 A2 A1;'
        'A5 F5 F6 A6 A5;C6 C5;C5 C6;C2 E2 E4 C4 C2;B1;A1 D1 D2 A2 A1;D6',
    'loss':
        'E4 E5;C3 C2;E4 E5;F3 F4;C1 C2 D2;B5 B4;B2 C2;E6 E5;D6 E6;C6 B6 B5;'
        'B2 A2;E5 E4;E2 E3;E2 E3;E1 F1;E2 E1;E6 D6;F5 E5;E1 F1;F2 F3;C1 D1;'
        'B1 B2;C1 D1;A2 B2;A2 A1;A2 A1;A1 A2;D1 C1;E1 E2;D1 C1 B1;B1;D2;D2 E2;'
        'C2 C3;D2 E2',
    'lastMove':
        'C6 B6;B5 B4;E5 E4;D6 D5;B1 C1;C4 C3 D3 D2;D2 D1 C1;D2 D1 C1;E3 E2;'
        'C4 B4;B4 C4;B2 A2;D6;B1 B2;C1 D1 E1 F1;D5;D5 D4 C4;C4;B2 A2 A1;A2 A1;'
        'B1 A1;B3 B2;B5 A5;F4 F3;F2 E2 E3 D3;F1;A4 B4 C4;C2 D2 E2 E1;'
        'C2 B2 B1 C1;A2 A1;B1 A1 A2 B2;C4 C5 B5;E4 F4;E2 E1 D1 C1;C4',
    'withoutDiamond': 'E5 E4;B1 C1;C1 B1;D4;B4 B3 C3 D3;D3;C5',
    'goalOrder':
        'B4 B3;E4 E5;C4;C4 C3 D3 D4;D5;E3 E2 E1 F1;D5;F1;D3 D4 D5;E2 E3 E4;E5;'
        'D3 E3 E6 D6 D3;B1 C1 D1 D2;E1 E2;D3;B4 F4 F5 B5 B4;C1;E1 F1 F3 E3 E1;'
        'A1 E1 E2 A2 A1;F6 E6 E5;D5 F5 F6 D6 D5;D3 E3 E4 D4 D3;A4 F4 F6 A6 A4;'
        'C5 C6;C6 C5;C2 C1',
    'reverseGoalOrder':
        'E5 E4;B1 C1;C1 B1;D4;B4 B3 C3 D3;C5;D4 C4 C5 B5;B5',
  },
  '014': {
    'clear': 'F5 E5 D5;E5;C1 B1;B2 B1',
    'alternate': 'F3 F2;B1 B2;B1 B2;B1 B2;C5 C4 C3;C4 D4 D5;E4',
    'recovery':
        'F5 E5;E5;D4 D3 C3;E3 D3 D2;D3;B3 B2 B1;B1 B2 B3;B3 B2',
    'loss':
        'B3 B4;A4 A3;D2 D3;D1 C1;D3 D4;C1 D1;C2 C1;A1 A2;C1 C2;E5 F5;D2 D1;'
        'C4 C5;A2 A1;C2 C1;E3 D3;C2 B2;A2 B2;C2 B2;C2 D2;D2 D1;E2 E3;B2 A2;'
        'E2 E3;E2 E3;C1 C2;B1 B2;A1 A2;D2 E2;D4 D3;D2 C2;D2 C2 C1;E2 E3;E2 E3;'
        'C3 C2;C1 B1',
    'lastMove':
        'D2 D3 C3;E3;C4 C5 D5;D1 D2 C2;C2;C2;D5;F3 F2 E2 D2;A2 D2 D3 A3 A2;D2;'
        'A1 D1 D4 A4 A1;A3 D3 D4 A4 A3;A1 C1 C2 A2 A1;D3;A1 D1 D3 A3 A1;D2;'
        'C1 C2 C3 D3;C2 F2 F3 C3 C2;A2 E2 E4 A4 A2;D2;C2 D2 D3 C3 C2;'
        'A1 D1 D3 A3 A1;D2;A2 E2 E4 A4 A2;A2 D2 D3 A3 A2;C2 F2 F3 C3 C2;A1;'
        'A1 D1 D2 A2 A1;F3 F2 E2 E3;A4 D4 D5 A5 A4;D3 E3 F3 F2;D4 D3 D2 D1;'
        'D2 C2 C3 D3;F2 E2 E3 E4;B2',
    'withoutDiamond':
        'B2 B1;F3 F2;F2 F1;F2 F1;E3;B4 B3 C3;A4 A3;E4 E5 D5;F2 F3 E3;B2',
    'goalOrder': 'F5 E5 D5;D5;C3 B3 B4;B3 B4;B4 B3',
    'reverseGoalOrder':
        'B2 B1;F2 F3;B4 B3 C3;F2 F1;F1 F2;A3 A2 B2;F5 E5 D5;D3 D2 E2;E2;D5',
  },
  '015': {
    'clear':
        'C3 F3 F4 C4 C3;B3;D1 D2 C2 B2;B2;B2',
    'alternate':
        'F2 F1;A4 B4;C4 C3 B3 B2;B3;A2 B2;A1 A2 A3 B3;B3',
    'recovery':
        'C5 C4;A4 B4;E2;F2 F3;F2 F1;F2 F1;B4;D2 D1 C1 B1;D4 C4 C3 B3;B3',
    'loss':
        'D1 D2;F4 F3;A2 A1;C5 C4;D2 C2;C5 D5;C4 D4;C4 C3;C2 C3;C4 D4;G1 G2;'
        'C2 C1;G2 F2;E3 D3;G2 F2;B2 C2;F1 G1;G3 G4;D4 D3;D4 D3;A1 B1 B2;C1 C2;'
        'A2 A1;E4 E5;D2 E2;E1 E2;D3 E3;A1 A2;E3 E2 E1;C1 D1;E2 D2',
    'lastMove':
        'G4 G5;B3;C5 C4 B4 B3;D2 D1 C1 B1;B1;E2;F2 F3;F3 F2;F1 F2;B4;D3;F1 F2;'
        'E1 G1 G2 E2 E1;A1 G1 G2 A2 A1;A1 G1 G4 A4 A1;E1;D1 G1 G2 D2 D1;E4;'
        'C1 D1 D2 C2 C1;D4 E4 E3;A2 D2 D4 A4 A2;A1;F1 E1 E2;A1 G1 G2 A2 A1;'
        'E3 G3 G4 E4 E3;A2 B2 B3 A3 A2;B1;B1 G1 G2 B2 B1;B1 D1 D3 B3 B1;'
        'A2 D2 D3 A3 A2;F3 F4',
    'withoutDiamond':
        'C5 C4;A4 B4;E2;F3 F2;F1 F2;F2 F1;B4;D2 D1 C1 B1;D4 C4 C3 B3;B3',
    'goalOrder':
        'F2 F1;A4 B4;C3 F3 F4 C4 C3;D1 D2;G5 G4 F4 F3;F4;E4 D4 C4 C5;B4',
    'reverseGoalOrder':
        'G4 G5;B3;C5 C4 B4 B3;D2 D1 C1 B1;B1;E2;F2 F3;F3 F2;F1 F2;B4;D3;F1 F2;'
        'E1 G1 G2 E2 E1;A1 G1 G2 A2 A1;A1 G1 G4 A4 A1;E1;D1 G1 G2 D2 D1;E4;'
        'C1 D1 D2 C2 C1;D4 E4 E3;A2 D2 D4 A4 A2;A1;F1 E1 E2;A1 G1 G2 A2 A1;'
        'E3 G3 G4 E4 E3;A2 B2 B3 A3 A2;B1;B1 G1 G2 B2 B1;B1 D1 D3 B3 B1;'
        'A2 D2 D3 A3 A2;F3 F4',
  },
  '016': {
    'clear':
        'C1 D2 C3 B2 C1;D1 E1 E2;E2;F1 E1;E7 E6 D6;F1 E1;C2 D2 E2;G2 G1 F1;F1;'
        'E2;D1 E1;F1 G1 G2;E2 E1 F1;C2 D2 E2;D2 D1 C1;E2',
    'alternate':
        'C1 D2 C3 B2 C1;E5 D5 D6;D1 E1;E1 D1;E6 E5 E4;D6;F1 E1;F1 E1;D7 E7 E6;'
        'E2 D2 D1;B5 C5 C6 B6 B5;D1 G1 G2 D2 D1',
    'recovery':
        'C1 D2 C3 B2 C1;B5 B6;E5 D5 D6;D1 E1;D1 E1;E6 E5 E4;E6;D1 E2 D3 C2 D1;'
        'D1 E2 D3 C2 D1;G6;D1 E2 D3 C2 D1;D2 C2 B2;E1 D1 C1;D3 D2 D1;E1 D1 D2;'
        'C2 F2 F7 C7 C2',
    'loss':
        'C1 D2 C3 B2 C1;C7 B7;G3 G2;D1 E1;C4 C3;D1 C1;C5 C4;C1 C2;B4 A4;A7 B7;'
        'A5 B5;A1 B1;A3 B3;B1 A1;D5 E5;E2 E1;E5 E6;E5 E4;D3 D2;E5 F5;A3 A4;'
        'D2 D1;D2 D1;A2 B2;D3 D2;D5 E5;C3 D3;A1 B1;B3 B2;B2 B3;E5 E4;A3 A2;'
        'D4 E4;A6 B6;D2 D1;A2 B2',
    'fourRemaining':
        'C1 D2 C3 B2 C1;F6 E6 D6;F1 E1;E1 F1;D6;C4 D5 C6 B5 C4;D1 C1;C5 D5 E5;'
        'C3 D3 D4 C4 C3;B5 C6 B7 A6 B5;A5 B5 C5;B1 B2 C2;B3 B4 C4;A1 B1 B2;'
        'C1 B1 A1;D1 C1 B1;E4;D2 D1 C1;E1 E2 D2;G2 F2 E2;F3 F2 F1;D6 C6 B6 B7;'
        'A6 A5 B5;B6 A6 A5 A4;A1;B4 A4 A3 A2;A2 A1 B1;A5 A4 A3;G7 G6;G1 F1 F2;'
        'G2 G1 F1;C3',
    'lastMove':
        'C1 D2 C3 B2 C1;F6 E6 D6;F1 E1;E1 F1;D6;C4 D5 C6 B5 C4;D1 C1;C5 D5 E5;'
        'C3 D3 D4 C4 C3;B5 C6 B7 A6 B5;A5 B5 C5;B1 B2 C2;B3 B4 C4;A1 B1 B2;'
        'C1 B1 A1;D1 C1 B1;E4;D2 D1 C1;E1 E2 D2;G2 F2 E2;F3 F2 F1;D6 C6 B6 B7;'
        'A6 A5 B5;B6 A6 A5 A4;A1;B4 A4 A3 A2;A2 A1 B1;A5 A4 A3;G7 G6;G1 F1 F2;'
        'G2 G1 F1;E6 F6;D1 D2;D1 C1;D5 D6;C3',
    'withoutDiamond':
        'C1 D2 C3 B2 C1;D1 E1 E2;E2;F1 E1;E5 D5 D6;F1 E1;C2 C1 D1;C2;C1 B1;'
        'D1 E1 F1;E2 E1 D1;F1;F2 F1;D6',
    'goalOrder':
        'C1 D2 C3 B2 C1;D1 E1 E2;E2;E1 F1;E5 D5 D6;F1 E1;C2 D2 D1;'
        'A1 D1 D3 A3 A1;B5 C6 B7 A6 B5;E1 E2 F2;D3 D4 C4;C4',
    'reverseGoalOrder':
        'C1 D2 C3 B2 C1;C2 D2 E2;C1 D1;D1 C1;E7 E6 D6;E5;E1 F1;E4 E5 E6;D6;'
        'C4 D5 C6 B5 C4;E1 D1;E4 E5 E6;D1 E1 E2;F5;D1 G4 D7 A4 D1',
  },
  '017': {
    'clear':
        'A2 G2 G4 A4 A2;B3 F3 F4 B4 B3;C4 C3 B3;D2 D3 D4;F4 F3 F2;'
        'C1 D1 D5 C5 C1;F2 F3 G3;G3;B4;C3 D4 C5 B4 C3;C3 D4 C5 B4 C3;'
        'C3 D4 C5 B4 C3;A3 D3 D4 A4 A3;B4 E4 E6 B6 B4;B1 C2 B3 A2 B1;F2 E2 E1;'
        'G5 F5 F6;E2',
    'alternate':
        'A2 D2 D5 A5 A2;B3 F3 F4 B4 B3;E5 D5 D4;F4 F3 F2;A5 C5 C6 A6 A5;'
        'A3 A4 B4;B1 B2 C2;A1 A2 B2;C2;A2 B2 B3;B2 A2 A1;C2 C1 B1;A2;'
        'A2 C2 C3 A3 A2;B1;E2 G2 G4 E4 E2;B1 C2 B3 A2 B1;A2 D2 D4 A4 A2;'
        'C5 E5 E6 C6 C5;C2 D2 D4 C4 C2;C4;B5;B1 C2 B3 A2 B1',
    'recovery':
        'A2 G2 G4 A4 A2;B3 F3 F4 B4 B3;E5 D5 D4;C2 C3 B3;F4 F3 F2;D5;G5 G6 F6;'
        'F4 G4 G3;E2 F2 F1;C1 D1 E1;C2 D2 D3 C3 C2;F2;B1 C1 C6 B6 B1;B3;B4 A4',
    'loss':
        'D3 D2 E2;B5 C5 C6;B4 B5;F3 F2;A5 A4;C4 C3;D2 D1;A1 A2;A5 A6;A3 A4;'
        'D4 C4;A1 B1;C4 C5;B1 A1;E2 D2;E1 D1;D1 C1;A1 B1;C1 B1;D2 E2;C6 B6;'
        'C2 D2;D1 C1;C4 C5;C2 C1 D1 E1;E3 E2;C2 C1 D1;B2 C2 C1;B1 B2;B2 B1;'
        'B1 C1',
    'lastMove':
        'A2 G2 G4 A4 A2;B3 F3 F4 B4 B3;A2 B2 B3;D2 D3 D4;F4 F3 F2;'
        'A5 C5 C6 A6 A5;G5 G4 G3;G5;B4;B3 B2 B1;B3;D5;B1 D1 D5 B5 B1;'
        'C1 D2 C3 B2 C1;C2 D3 C4 B3 C2;E2;D1 D2;D2 D1;A1 C1 C2 A2 A1;'
        'B3 G3 G5 B5 B3;F4 F3 F2 F1;E2 F2 F4 E4 E2;E3;F4;C2 F2 F3 C3 C2;D1;'
        'A6 A5 A4 B4;E5 F5 G5 G6;B6 B5 A5 A6;E1 F1 F2 E2;C4',
    'goalOrder':
        'A2 G2 G4 A4 A2;B3 F3 F4 B4 B3;C4 C3 B3;D2 D3 D4;F4 F3 F2;'
        'C1 D1 D5 C5 C1;F2 F3 G3;G3;B4;C3 D4 C5 B4 C3;C3 D4 C5 B4 C3;'
        'C3 D4 C5 B4 C3;A3 D3 D4 A4 A3;B4 E4 E6 B6 B4;B1 C2 B3 A2 B1;F2 E2 E1;'
        'G5 F5 F6;E2',
    'reverseGoalOrder':
        'B3 B4;F2 F3;C2 C1 D1;D1;D3 C3 C2;A2 G2 G4 A4 A2;C5 C4 C3;B1 B2 C2;'
        'A1 F1 F6 A6 A1;B4 C4 C5;A2 A1 B1;E5;B2;F5 F6;F6 F5;F3;C4 D4 D6 C6 C4;'
        'D3;A2 B2 B5 A5 A2;F3 G3 G4 F4 F3;B3 C3 C4 B4 B3;A1 D1 D3 A3 A1;C4;B5;'
        'C2 D2 D6 C6 C2;F6 E6;F6 E6',
    'withoutDiamond':
        'B3 B4;F3 F2;E2 E1 D1;A2 D2 D5 A5 A2;D2 C2 B2 B3;E2 E3 F3;F3;F5 F4;'
        'F2 F1;G1;E4 E5 F5;F5;F4 F5 F6;F6;F6 F5 F4;F6;G2 G3 F3 F4;C1 B1 B2;'
        'C1 B1;A5 B5;G4 G5;F4;G2 G3 G4;E2 F2 G2;A5 C5 C6 A6 A5;D1 D2 C2 C1;'
        'D2 E2 E6 D6 D2',
  },
  '018': {
    'clear':
        'D2 F4 D6 B4 D2;B4 F4 F5 B5 B4;D5 E6 D7 C6 D5;E6 D6 D5 D4;'
        'A4 D4 D5 A5 A4;D5 E6 D7 C6 D5;G3 G2;C5 C4 C3 B3;B3',
    'alternate':
        'A3 A2 B2 B1;D2 F4 D6 B4 D2;D2 E2 E6 D6 D2;E6 D6 D5 D4;C1 D1 D2 C2;D6;'
        'A2 G2 G4 A4 A2;F2 H4 F6 D4 F2;A2 H2 H4 A4 A2;G3 H4 G5 F4 G3;'
        'F4 G5 F6 E5 F4;D1;C1 D1',
    'recovery':
        'H4;A3 A2 B2 B1;B2;D2 C2 C1 D1;D2;E5 F6 E7 D6 E5;E5 F6 E7 D6 E5;'
        'E5 F6 E7 D6 E5;E5 F6 E7 D6 E5;C6 H6 H7 C7 C6;B1 C1;C1 B1;D4;'
        'E5 F6 E7 D6 E5',
    'loss':
        'B5 C5 C4;A3 B3;G5 G6;F6 E6;F6 F5;G5 F5;D4 D5;G5 G4;D2 E2;D6 D5;C3 C2;'
        'D2 C2;E2 E1;F1 F2;F3 F4;F2 E2;F4 G4;C6 C7;C5 C6;C2 C3;D1 C1;D6 C6;'
        'E6 E7;E5 E6;C4 D4;D3 E3;H6 H7;D3 E3;F4 E4;B5 C5 D5;E3 E2;H3 H2;'
        'H2 G2 F2;C1 C2',
    'lastMove':
        'A3 A2 B2 B1;D2 F4 D6 B4 D2;E5 F6 E7 D6 E5;E5 F6 E7 D6 E5;A5;'
        'E5 F6 E7 D6 E5;D2 D3 C3 B3;C1 D1 D2 D3;D3;B3;F3 F2 G2;F6 E6 E5 F5;E2;'
        'H4;E2 E1 D1 C1;F4 E4 E5 D5;D4 E4 F4;E2 E3;F4;G3 G2 F2 F3;E2;F1 E1;'
        'E6 E5 E4 E3;D7 C7;E6 E7;A3;F4 F3;A2 A3;E2;A1 B1 B2;B2 C2 D2;D1 D2 D3;'
        'A3 A4;C4',
    'withoutDiamond':
        'E5 F5 F6 E6 E5;H5;E6 D6 D5 D4;C4 B4 B3 C3;A3 A4 A5 B5;G5 F5 F4 G4;'
        'E4 E3 E2 F2;D5 D4 D3 E3;D6;G5;B5;A1 D1 D5 A5 A1;C4 H4 H7 C7 C4;E6;'
        'E7 F7;F1 E1;F1 E1;A1 C1 C4 A4 A1;E1 D1;D1 E1',
    'goalOrder':
        'D2 F4 D6 B4 D2;A2 D2 D3 A3 A2;C3 C4 C5 B5;C3 C2;C1 C2;C6 D6 D5 D4;'
        'C5 G5 G6 C6 C5;A4 A3 B3 B2;C1 B1 B2 C2;D1 C1 B1 B2;D2 D1 C1 B1;'
        'D3 D2 D1 C1;E2 E1 D1 D2;C6 H6 H7 C7 C6',
    'reverseGoalOrder':
        'D2 F4 D6 B4 D2;E5 F5 F6 E6 E5;E4 E5 D5 D4;A2 G2 G4 A4 A2;C2 D2;D1 C1',
  },
  '019': {
    'clear':
        'A2 E2 E5 A5 A2;G4 G3 F3;A1 B1 C1;E4 F4 G4;D1 D2 D3 D4;D4;C4 C5;B2 C2;'
        'B1 B2 C2 C1;C2;B7 B6 B5;B4 B3 B2;C4;B7',
    'alternate':
        'C4 B4 B3;G3 G4;E3 F3 G3;D3 D2 D1;A4 B4 B3;C5;B4 B3 A3 A2;B3 B2 B1 A1;'
        'B6 B5 B4 B3;B6;G3;A5;A2 B2 B1;D5;E5;G4 F4;F4 G4;D1 F3 D5 B3 D1;'
        'D1 F3 D5 B3 D1',
    'recovery':
        'B3 G3 G4 B4 B3;A4 B4 B3;C5;B1 A1;A4 A3 B3;E5 D5 D4 D3;E5;E3 E2 F2;'
        'D4 D3 D2 E2;F2;B3',
    'loss':
        'A2 E2 E5 A5 A2;F3 G3 G4;B6 B7;A5 B5;C6 C7;E7 F7;E1 E2;F2 F1;F5 G5;'
        'F2 F3;D2 D3;B2 B3;C1 B1;F7 G7;B1 B2;C2 D2;B1 C1;F1 F2;E1 F1;B2 B1;'
        'A1 B1;A1 A2;B2 A2;B3 A3;C1 B1;D1 C1;C2 B2;B2 B3 B4;D1 C1;D1 C1 C2;'
        'C2 C1;A1 B1;C2 C1;A1 B1;F5 G5',
    'lastMove':
        'C3 D3 D2 D1;A2 E2 E5 A5 A2;B4 B3 B2 C2;C6 D6 D7 C7 C6;F1 G1 G2;G2;'
        'G1 F1 F2;F2;G3 G4 F4;G4 F4;G2 G1;B1 C1 C7 B7 B1;B7;G4 G5;'
        'A5 D5 D7 A7 A5;A3 D3 D6 A6 A3;C2 G2 G3 C3 C2;A2 E2 E4 A4 A2;'
        'A3 D3 D4 A4 A3;A1 D1 D4 A4 A1;A2 F2 F3 A3 A2;B1 F1 F2 B2 B1;'
        'A1 G1 G2 A2 A1;C1 E1 E5 C5 C1;B1 G1 G2 B2 B1;C3 E3 E5 C5 C3;'
        'A3 D3 D4 A4 A3;A5 C5 C6 A6 A5;E1 G1 G2 E2 E1;A1 B1 B4 A4 A1;'
        'A1 F1 F3 A3 A1;A2 D2 D3 A3 A2;C1 E1 E4 C4 C1;C3 G3 G4 C4 C3;G6 G5',
    'withoutDiamond':
        'B3 G3 G4 B4 B3;A4 B4 B3;C5;A1 B1;C4 C3 D3;D4 C4 B4 B3;E4;E4 E3 E2 F2;'
        'E4 F4 G4;F3;C2 D2 E2 E3;E3',
    'goalOrder':
        'A2 E2 E5 A5 A2;G4 G3 F3;F4 E4 D4;C5;E1 F1;F1 E1;E5 E4 D4 C4;B7 B6 B5;'
        'B7;C1 B1 A1;C5;A1;A2 A1 B1 C1;C1',
    'reverseGoalOrder':
        'C4 B4 B3;G3 G4;E3 F3 G3;D3 D2 D1;B1 B2 B3;D1 F1 F4 D4 D1;A3 A2 A1;'
        'B3 B2 A2;B1 D1 D7 B7 B1;B2 B3 B4 B5;B5;D2 D1 C1 B1;B1;E5;F5 G5 G6;'
        'G5 G6;G1 G2;G2 G1',
  },
  '020': {
    'clear':
        'D2 F4 D6 B4 D2;A2 G2 G3 A3 A2;C4 D4 D5 D6;C1 D1 D5 C5 C1',
    'alternate':
        'C4 C5 B5;A3 B3 B5 A5 A3;D5 C5 C4 B4;B4;D6;F4;D3;A1 H1 H5 A5 A1;'
        'D1 H1 H5 D5 D1;E3 G5 E7 C5 E3;E3 G5 E7 C5 E3;G7 F7;F2',
    'recovery':
        'D2 F4 D6 B4 D2;A3 A2;C3;B1 B2;E5;C5 C4 D4 D5;C4 C3 B3 B4;A4 A3 B3 B2;'
        'D5',
    'loss':
        'F4 F5 F6 E6 D6;G2 G1 H1;C6 D6;D1 D2;D5 D4;C3 C4;B2 A2;D2 D1;F4 F5;'
        'G6 G5;E3 E4;E1 D1;E1 F1;D4 E4;D2 E2;C3 C2;C2 D2;D3 D2;C1 B1;D3 D4;'
        'D1 D2;D1 C1;E3 E4;E2 D2;E2 E1;C2 C1;C2 C1;D1 G1 G4 D4 D1;H1 H2;C1 B1;'
        'E7 D7 C7;E2 E1;D4 D3 D2',
    'lastMove':
        'C4 C5 B5;C3;B4 F4 F5 B5 B4;D5 C5 C4 C3;C5;E3;D2;A1 E1 E2 A2 A1;'
        'C1 E1 E2 C2 C1;F7 G7;G7 F7;G7 F7;A3 D3 D5 A5 A3;E1;D3 F5 D7 B5 D3;H3;'
        'F1 G1 G2 F2 F1;F1 H1 H3 F3 F1;G2;E5 F5 F7 E7 E5;C4 F4 F7 C7 C4;'
        'A1 D1 D4 A4 A1;A1 B1 B2 A2 A1;C4;C5;C1 D1 D3 C3 C1;E1 F1 F6 E6 E1;C4;'
        'C1 E1 E3 C3 C1;B2 C2 C5 B5 B2;A1 D1 D5 A5 A1;E1 H1 H4 E4 E1;'
        'D2 F4 D6 B4 D2',
    'withoutDiamond':
        'A3 A2 B2 B1;C4 C5;C3;D4 F4 F6 D6 D4;D6;C5;E2;A2 D2 D3 A3 A2;'
        'E1 G1 G3 E3 E1;F7 G7;F7 G7;F7 G7;G1 F1',
    'goalOrder':
        'D2 F4 D6 B4 D2;A3 A2;C3;B1 B2;E5;C5 C4 D4 D5;C4 C3 B3 B4;A4 A3 B3 B2;'
        'B3',
    'reverseGoalOrder':
        'C4 C5 B5;D5 D4;F5 F6 E6;D6 D5 D4 D3;A3 B3 B5 A5 A3;A3 A2 A1 B1;'
        'A2 B2 B3 B4;F2 H2 H5 F5 F2;A3 C3 C4 A4 A3;E7 F7;F7 G7;B2 E2 E3 B3 B2;'
        'D3 E4 D5 C4 D3',
  },
  '021': {
    'clear':
        'A2;E2 G4 E6 C4 E2;E2 F2;G6 G5 H5;C3 C2 D2;B1 B2 C2;D2;E3 D3 C3;'
        'C2 D2 D1;D1 H1 H6 D6 D1',
    'alternate':
        'A2;A1 E1 E5 A5 A1;A1 A2 B2;G6 G5 H5;D3 D4 D5;C3 D3 D2;A1 B1 C1;D5;D6;'
        'E3 F3 F5 E5 E3;F1 E1;E1 F1;B2',
    'recovery':
        'A2;A4 B4 B5 A5 A4;C3 C2 B2;G6 G5 H5;D3 D4 D5;C1 D1 D2;A1 B1 C1;'
        'A3 A2 A1;D5;D5;E3 F3 F5 E5 E3;E1 F1;F1 E1;B2',
    'loss':
        'A2;A5 B5 B4 A4;B4 B5 B6 A6;G6 F6;C6 B6 A6;H5 G5;D6 C6;H5 G5;'
        'E5 D5 D4 D3;E6 F6;E6 E5;A2 A3;B4 A4;F1 F2 G2;F2 G2;E1;G4 G5;D2 C2;'
        'B1 B2;C6 B6;E3 D3;F6 E6;C1 C2;G6 F6;G2 G3;C2 C3;D3 D2;A1 A2;E2 E3;'
        'E2 E1;D1 E1;E2 D2;F5 F6;F4 F5;E1 F1;F2 F1',
    'lastMove':
        'A2;F6 G6 G5;G6 F6;B1 B2;B1 C1 D1;D4 E5 D6 C5 D4;H1;H1 G1;G3 G2 G1;'
        'D4 D3 D2;D2 D1;D1 D2;D4;D2 C2 B2;F5 E5 E4;E4 E5 F5;F4 G4 H4;F3 F2 F1;'
        'E3 E2 F2;H1;H1 G1 F1;A4 B4 B5 A5;C1 B1 A1 A2;C1 E3 C5 A3 C1;'
        'C1 E3 C5 A3 C1;H2 H1 G1;G3 H3 H2;H2 H1 G1;D6 E6 E5 E4;E5 F5 F6;'
        'D1 C1 C2 C3;E4 E3;D4 D3;E1 D1 D2 C2;E3 E2 F2;F5',
    'withoutDiamond':
        'A2;A1 E1 E5 A5 A1;C3 C2 B2;D3 D4 D5;G6 G5 H5;G4 G3 G2;D5;H5;'
        'E3 F3 F5 E5 E3;E3 F3 F5 E5 E3;G1 F1;A1 H1 H2 A2 A1;C1 B1 B2',
    'goalOrder':
        'A2;E2 G4 E6 C4 E2;E2 F2;C3 C2 D2;G6 G5 H5;H1 G1 G2;D4 E4 E6 D6 D4;A2;'
        'G2 H2 H1;E1 F1 G1;F2 E2 E1;H2',
    'reverseGoalOrder':
        'A2;A1 E1 E5 A5 A1;D2 C2 B2;G6 G5 H5;D3 D4 D5;C3 D3 D2;A1 B1 C1;'
        'A3 A2 A1;D5;D6;E3 F3 F5 E5 E3;F1 E1;B2;B2 C2',
    'otherFiring':
        'A2;D4 E5 D6 C5 D4;F2 E2;E1 H1 H6 E6 E1;D2;D2 D3 E3 F3;H3 H2 H1 G1;'
        'D6 E6 E5;A4 G4 G6 A6 A4;E2 E3 D3;D3',
    'saveSecondFool':
        'A2;E2 G4 E6 C4 E2;F2 E2;G6 G5 H5;C3 C2 D2;A2 B2 C2;D2;A2 E2 E4 A4 A2',
    'withFool':
        'A2;E2 G4 E6 C4 E2;E2 F2;C3 C2 D2;G6 G5 H5;H1 G1 G2;D4 E4 E6 D6 D4;A2;'
        'G2 H2 H1;E1 F1 G1;F2 E2 E1;H2',
  },
  '022': {
    'clear':
        'B4 C5 B6 A5 B4;D3 D2 E2 E1;B2 B1;E2;D4;C3 D3 D2 C2;C3',
    'alternate':
        'A2 E2 E4 A4 A2;F2 F1 G1;G4 F4;A2 D2 D4 A4 A2;G2;E2 E1 D1 C1;'
        'E2 E3 E4 E5;A1 E1 E2 A2 A1;C3 B3 B2 B1;B2;E5;F5;A2 F2 F4 A4 A2;'
        'A3 C3 C6 A6 A3;A2 C2 C3 A3 A2;B3 C3 C5 B5 B3;D4 F4 F5 D5 D4;B3;'
        'B1 C2 B3 A2 B1;B1 C2 B3 A2 B1;D1 F3 D5 B3 D1',
    'recovery':
        'A2 D2 D3 A3 A2;G4 F4 F3;F2 F1;D3 D4 D5 E5;E2;F4 F3 F2 G2;G2;'
        'A3 F3 F5 A5 A3;A3;A2 D2 D4 A4 A2;B1;A2 D2 D3 A3 A2;A1 D1 D5 A5 A1;'
        'F1 G1 G2 F2 F1;A2 D2 D4 A4 A2;C3 G3 G5 C5 C3;E3 F3 F4 E4 E3;'
        'D1 F3 D5 B3 D1;D1 F3 D5 B3 D1',
    'loss':
        'B4 C5 B6 A5 B4;D2 D3 C3;A4 A3 A2;B6 B5;D2 D3;F2 G2;C1 B1;B5 A5;A3 A4;'
        'A4 A3;D1 C1 C2;F3 F4;G1 F1;A1;F2 F1 G1;B1 C1;C1 D1;C2 C1;F1 G1;'
        'A2 F2 F4 A4 A2;C4 C3;C5 C4;A2 A3;F3 F2;C1 C2;D5 C5;A3 A4;A2 A1;F2 F1;'
        'D4 C4',
    'lastMove':
        'F3 F4;B4 C5 B6 A5 B4;D2 E2 F2;F4 F3 E3 E2;D4;D3;C1 D1 D2 C2;C2;B3 B2;'
        'D5 E5 F5 F4;D1 F1 F3 D3 D1;B5 E5 E6 B6 B5;A3 C3 C6 A6 A3;'
        'A2 D2 D4 A4 A2;E3;A1 E1 E5 A5 A1;C4;A1 F1 F3 A3 A1;D1;E4 E5 F5 F6;'
        'A3 D3 D4 A4 A3;E1;F6;G5;C1 E1 E2 C2 C1;A4 D4 D5 A5 A4;A3;'
        'A2 D2 D5 A5 A2;D2;C2 E4 C6 A4 C2',
    'withoutDiamond':
        'C2 G2 G4 C4 C2;D3 D2 E2 E1;A3 C3 C4 A4 A3;C5 D5 D4 C4;F1 F2 F3 G3;C5;'
        'B4 B3;B3 B4;B3 B4',
    'goalOrder':
        'C2 G2 G4 C4 C2;D3 D2 E2 E1;A3 C3 C4 A4 A3;D4 D5 C5 C4;F1 F2 F3 G3;C5;'
        'C5;B5 B4;B4 B5;B4 B5',
    'reverseGoalOrder':
        'B4 C5 B6 A5 B4;D3 D2 E2 E1;B2 B1;E2;D4;C3 D3 D2 C2;C3',
    'withFool':
        'C2 G2 G4 C4 C2;D3 D2 E2 E1;A3 C3 C4 A4 A3;E2;E6 F6 F5 G5;D2 D3 D4 D5;'
        'E2 F2 F3 G3;D5;C2;D1 G1 G2 D2 D1;E2 F2 F5 E5 E2;B1 F1 F6 B6 B1;'
        'D3 E4 D5 C4 D3;D3 E4 D5 C4 D3',
    'withoutFool':
        'C2 G2 G4 C4 C2;D3 D2 E2 E1;A3 C3 C4 A4 A3;D4 D5 C5 C4;F1 F2 F3 G3;C5;'
        'C5;B5 B4;B4 B5;B4 B5',
  },
  '023': {
    'clear':
        'A5 B5 C5 D5 E5;E5;B4 C4;C1 C2;E2 E3 E4 E5 F5;F5;G2;H5',
    'alternate':
        'A5 B5 C5 D5 E5;E5;H4;E1 H1 H4 E4 E1;G3 H4 G5 F4 G3;B3 A3 A2 A1 B1;B2',
    'recovery':
        'A5 B5 C5 D5 E5;E5;E3 E4 E5;F3 E3;G1;H4;G4;E2 H2 H5 E5 E2;'
        'B3 A3 A2 A1 B1;B2',
    'loss':
        'A5 B5 C5 D5 E5;E5;H5 G5 G4;D5 D4 D3;E1 E2;A6 B6;E5 E4 D4;E5 D5;B1 A1;'
        'A1 A2;E1 E2;F4 G4;C5 D5;E2 E3;C4 C5;A1 A2 B2;E3 E2;E2 E1;D3 D4;D3 D4;'
        'D5 D4;D4 D3;E2 E3;F3 E3;E1 E2;E3 D3;E3 E2;A5 A6;A2 A3;A3 A2;A3 A4',
    'lastMove':
        'A5 B5 C5 D5 E5;E5;H5 G5 G4;E2 E1;E4 E5 F5;C5 D5;A5 A4;B3 A3 A2 A1 B1;'
        'B2;H5;E2 E3;G5;E2 E3;E2 E3;B1 C1 C3 B3 B1;G6 F6;E1 E2;G3;E3;'
        'B3 B2 B1 C1 C2;A1 C1 C5 A5 A1;C5 B5;C2;E1 H1 H3 E3 E1;E1;'
        'E2 H2 H4 E4 E2;A3 A2 B2 B3;A2 A1 B1 B2;A2;E1 H1 H2 E2 E1;C5',
    'withoutDiamond':
        'A5 B5 C5 D5 E5;E5;G5 H5;A4 E4 E5 A5 A4;B6 A6;A4 A3;H5;B4 A4 A3 A2 B2;'
        'B3;G2;F2 G2;G2 F2;G1 F1',
    'goalOrder':
        'A5 B5 C5 D5 E5;E5;A4 E4 E5 A5 A4;B2 C2;B3 A3 A2 A1 B1;B2;H4',
    'reverseGoalOrder':
        'A5 B5 C5 D5 E5;E5;D5 D4 D3;H5 G5 F5;F4 G4 G3;H5;E5 E4 E3 E2 F2;F2;G4',
  },
  '024': {
    'clear':
        'A2 D2 D5 A5 A2;F6 G6 G8 F8 F6;H7 H6 G6 G7 G8;F2 F3 E3;E2;'
        'E3 E2 E1 D1 C1;E6 E7 E8;G8;G8 F8 F7 F6 F5;F8',
    'alternate':
        'A6 B6 C6;F5 G5 G4;F7 G7 G8 F8 E8;G3 G4 F4 F3 F2;F2 F3 E3;'
        'G5 G4 G3 G2 F2;E2;F6 G6 G8 F8 F6;F6 G6 G8 F8 F6;G7;F2 G2 G3 F3 F2',
    'recovery':
        'A2 D2 D5 A5 A2;F6 G6 G8 F8 F6;H7 H6 G6 G7 G8;F5 F6 F7 F8 E8;E8;'
        'G8 F8 F7 F6 F5;E1 F1 F2 E2 E1;A4 B4 C4;A2 B2 B6 A6 A2',
    'loss':
        'F8 F7 G7 G8;G8 F8;F8 G8;A1 B1;F5 G5;E4 F4;E1 F1;F2 E2;F4 G4;C1 B1;'
        'G2 H2;G2 H2;A1 B1;H7 H6;G3 G4;A6 B6;G2;B5 B4;C3 C2;D2 C2;E6 E7;A2 B2;'
        'H8 H7',
    'lastMove':
        'G8 G7 F7 F8 E8;A2 D2 D5 A5 A2;E2;F5 G5 G6 F6 F5;C4 D5 C6 B5 C4;'
        'D7 D8 C8;D2 E2 E3 F3 G3;B4 D4 D5 B5 B4;D3 D4 C4;G6 H6 H7 H8 G8;'
        'H3 H2 G2;H7 H6 H5 H4 H3;G8;G5 H5 H6;H3 H2 G2;G4 H4 H3;F8 G8;'
        'C1 F1 F8 C8 C1;G3 G2 H2;B2 C2 C3;A5;B1;A2 D2 D3 A3 A2',
    'withoutDiamond':
        'A2 D2 D5 A5 A2;F6 G6 G8 F8 F6;F5 F6 F7 F8 G8;E6 E7 E8;E4;G8;E2 E1 D1;'
        'D1;G4;H3 G3 G2 F2 F1;F2',
    'goalOrder':
        'A2 D2 D5 A5 A2;F6 G6 G8 F8 F6;F5 F6 F7 F8 E8;F2 F3 E3;E2;'
        'G6 H6 H7 G7 G8;G8;G6 F6 F5;H6 H5 G5;B2 B1 C1;F6',
    'reverseGoalOrder':
        'A6 B6 C6;F5 G5 G4;F7 G7 G8 F8 E8;G3 G4 F4 F3 F2;F2 F3 E3;'
        'G5 G4 G3 G2 F2;E2;F6 G6 G8 F8 F6;F6 G6 G8 F8 F6;G7;F2 G2 G3 F3 F2',
    'withFool':
        'G8 G7 F7 F8 E8;A2 D2 D5 A5 A2;E2;F5 G5 G6 F6 F5;E6;F5 G6 F7 E6 F5;'
        'G7 F7 F6 E6 E7;F3 F2 G2;C2 D2 E2 E3 E4;B1 E1 E2 B2 B1;B6 B5 C5;'
        'G6 F6 F5;E3 H3 H4 E4 E3',
    'withoutFool':
        'A2 D2 D5 A5 A2;F6 G6 G8 F8 F6;F5 F6 F7 F8 E8;F2 F3 E3;E2;'
        'G6 H6 H7 G7 G8;G8;G6 F6 F5;H6 H5 G5;B2 B1 C1;F6',
  },
  ...magicianReplays,
  ...archivistReplays,
  ...orchardReplays,
  ...bridgeReplays,
  ...foundryReplays,
  ...loversReplays,
};
