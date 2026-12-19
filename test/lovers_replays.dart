const loversReplays = <String, Map<String, String>>{
  '141': {
    'clear': 'C3;C3 F3 F6 C6 C3;G2 G3;B2 G2 G6 B6 B2;C3 B3 A3;B5 C5 C6;C4;C6',
    'alternate':
        'C3;C2 C3;B5 G5 G6 B6 B5;C5 G5 G6 C6 C5;A3;B2 G2 G5 B5 B2;C4;F5;'
        'C1 F1 F5 C5 C1',
    'recovery':
        'C3;C3 F3 F6 C6 C3;G2 G3;B2 G2 G6 B6 B2;C3 B3 A3;B5 C5 C6;C4;C6',
    'loss':
        'C3;A3 B3;G4 G3;A2 B2;C2 C3;F3 E3;B4 C4;B6 A6;E1 E2;E1 E2;F3 F2;'
        'G3 F3;G6 G5;G2 G3;E1 F1;A2 A3;A3 A2;H5;F4 F5;F4 F5;D5;F1 F2;C2 D2;'
        'D1 D2;F2 F1;D6 D5;D6 D5;E5',
    'lastMove':
        'C3;C3 F3 F6 C6 C3;F5;D1 D2 C2;G4 G3;C2;D3 E3;G4 G3 G2;G4;F3 F4 G4;'
        'G2 H2;C1 D1 D3 C3 C1;E2 E1;D5 D6;A6 B6;G2 H2 H3 G3;E2 E1 F1;H6;A3;'
        'D2 C2 B2 B3;A4 B4 B5;D6 D5 E5 E6;D3;C2 C3 C4;C1 D1 D3 C3 C1;'
        'A2 F2 F3 A3 A2;F5 F6 G6;D3',
    'withoutDiamond':
        'C3;C3 F3 F6 C6 C3;G2 G3;B2 G2 G6 B6 B2;C3 B3 A3;B5 C5 C6;C4;C6',
    'goalOrder':
        'C3;B5 G5 G6 B6 B5;E6;D1 C1 C2;A3 A2;A2;B3 B4 B5;C1 C2;B3 C3;'
        'C3 C4 B4;B4;B4',
    'reverseGoalOrder':
        'C3;C3 F3 F6 C6 C3;F5;F4 F3 F2 G2;A2 B2 B6 A6 A2;A5 D5 D6 A6 A5;A3;'
        'A4 A5;A2 G2 G3 A3 A2;C1',
    'built': 'C3;C3 F3 F6 C6 C3;G2 G3;B2 G2 G6 B6 B2;C3 B3 A3;B5 C5 C6;C4;C6',
  },
  '142': {
    'clear':
        'B5 F5 F6 B6 B5;A1 D1 D2 A2 A1;E3 E4 F4 G4;C2;A3 A4 B4 B3;G4;B2;'
        'A1 C1 C2 A2 A1;A1 B1 B4 A4 A1',
    'alternate':
        'B5 F5 F6 B6 B5;A1 D1 D3 A3 A1;E5 E4 F4 G4;G4;B1 A1;B1 A1;'
        'B2 C2 C1 B1;B2',
    'recovery':
        'B5 F5 F6 B6 B5;A1 D1 D3 A3 A1;E5 E4 F4 G4;G4;B1 A1;A1 B1;'
        'B2 C2 C1 B1;B2',
    'loss':
        'C6 B6;A2 A1;F5 F6;F3 G3;A3 B3;B2 A2;A6 B6;E6 D6;B3 A3;G5 G4;A4 A3;'
        'G3 G2;F3 G3;E3 F3;E3 D3;A6;A2 A3;B7 A7;B3 C3;A3 A2;A1 A2;A4;B1 C1;'
        'B2 C3 B4 A3 B2;D6 D5;D5 D6;A2 A3;B2 A2;A1 A2;D6 D5;D3 D2;D2 D3;'
        'D1 D2;D2 D3;C2;D1 D2 D3',
    'lastMove':
        'B5 B6 A6;F6 E6 D6 C6 C7;E6;D5 E5 E6 E7;F6;B3 B4 A4 A3;C7;A5;'
        'G3 F3 F4 E4;G3 F3 E3 E4;E4;B1;A6 A7;A3 F3 F6 A6 A3;A7;D2;F6;A7;'
        'A5 G5 G6 A6 A5;C7 B7 A7;A1 B1 B7 A7 A1;A6 A5 B5;E5 G5 G6 E6 E5;'
        'B2 C2;D3 D2 C2;C7;B6 G6 G7 B7 B6;F4;A5 D5 D7 A7 A5;D2 C2 C1 B1;A5;'
        'B4;E3 F3 F5 E5 E3;A7 A6 B6;A5 D5 D7 A7 A5;A4',
    'withoutDiamond':
        'B5 F5 F6 B6 B5;A1 D1 D3 A3 A1;E5 E4 F4 G4;G4;B1 A1;A1 B1;'
        'B2 C2 C1 B1;B2',
    'goalOrder':
        'F4;A3 B3 B2;A1 B1 B2;F3;A2 D2 D3 A3 A2;A1;B1 B2 A2 A3;A3;E4 F4 F5;'
        'F5;F3;D3 E3 F3 G3;G3;F5;A6;D7 D6;D7 D6;D6 D7;D6 G6 G7 D7 D6',
    'reverseGoalOrder':
        'B5 F5 F6 B6 B5;A1 D1 D3 A3 A1;E3 E4 F4 G4;G4;B1 A1;A1 B1;'
        'E3 G3 G7 E7 E3;E6 E7 D7 C7;C7',
    'built':
        'B5 F5 F6 B6 B5;A1 D1 D3 A3 A1;E5 E4 F4 G4;G4;B1 A1;A1 B1;'
        'B2 C2 C1 B1;B2',
  },
  '143': {
    'clear': 'A4 A5;D1 C1 C2;A2 G2 G3 A3 A2;B1 C1 D1;B1 D1 D4 B4 B1',
    'alternate':
        'A5 A4;A2 G2 G3 A3 A2;D1 C1 B1 B2 C2;D1 F3 D5 B3 D1;B1 E1 E2 B2 B1',
    'recovery': 'A4 A5;D1 C1 C2;A2 G2 G3 A3 A2;B1 C1 D1;B1 D1 D4 B4 B1',
    'loss':
        'C1 C2;G3 G2;A6 B6;A4 B4;B3 B2;E1 F1;C2 B2;B4 C5 B6 A5 B4;A4 A5;'
        'B2 B1;B2 B1;D7;A3 A2;A2 A3;D1 C1;E2 E1;E1 D1;B3;G4 G5;G3 G2;C1 D1;'
        'C2 B2;C5;D6;E1 E2;E1 E2;C1 D2 C3 B2 C1;C1 C2;C5 C6;B6 C6;F7 E7;'
        'E1 E2;C2 C3;E1 E2',
    'lastMove':
        'E5 E4;D4;F2;D1 E1;C2;E4 E5;B2;E3 G3 G6 E6 E3;E2 G2 G7 E7 E2;'
        'A2 D2 D3 A3 A2;E3 E2 F2;F2;C3 C2 D2 D1;D1 E2 D3 C2 D1;'
        'C1 E1 E5 C5 C1;E7;E6 D6 C6;A2 D2 D3 A3 A2;E4;C6;C1 E1 E5 C5 C1;'
        'D1 F1 F4 D4 D1;B1 E1 E4 B4 B1;E5 E6 E7 F7;F7;E1 E2 E3 F3;C5;'
        'C3 D3 D5 C5 C3;B1 C1 C4 B4 B1;B7 C7;E3 E2;D4 C4 C5;E2 D2 D1 C1;D6',
    'withoutDiamond': 'A4 A5;D1 C1 C2;A2 G2 G3 A3 A2;B1 C1 D1;B1 D1 D4 B4 B1',
    'goalOrder':
        'F2;C2 F2 F4 C4 C2;E1;C2 C1 D1;C1 B1;C3 D3 E3 F3 F4;F4;'
        'D2 G2 G6 D6 D2;B2 C2 C3',
    'reverseGoalOrder':
        'D4;E5;F6;C6 G6 G7 C7 C6;D2 F4 D6 B4 D2;C2 C3;B1 C1 C2;D7;C3 C2;'
        'C1 C2 C3 C4 C5;C5',
    'built':
        'A5 A4;A2 G2 G3 A3 A2;D1 C1 B1 B2 C2;D1 F3 D5 B3 D1;B1 E1 E2 B2 B1',
  },
  '144': {
    'fastest': 'B4 C4 C7 B7 B4;F3;A4 D4 D6 A6 A4;C1 G1 G4 C4 C1;A3 H3 H5 A5 A3',
    'clear':
        'C3;F3;A3 F3 F5 A5 A3;A3 D3 D4 A4 A3;E1;C1 G1 G5 C5 C1;'
        'G1 F1 E1 D1 C1 C2;C2',
    'alternate':
        'E5;D1 F1 F7 D7 D1;C1;E5 G5 G6 E6 E5;E1;D4 D3 D2 E2 E1 F1;F1;'
        'C1 H1 H4 C4 C1',
    'recovery':
        'C3;F3;A3 F3 F5 A5 A3;A3 D3 D4 A4 A3;E1;C1 G1 G5 C5 C1;'
        'G1 F1 E1 D1 C1 C2;C2',
    'loss':
        'A4 B4;F4 F5;A4 A5;G5 G4;C7 B7;C3 B3;G2 G3;A4 A3;F2 F3;C5 C6;E1 F1;'
        'G6 G5;E6 F6;G1 G2;E1;D1 E1;B7;A5 B5;A5 A6;B1 C1;B4 C4;A7 B7;C7 B7;'
        'F1',
    'lastMove':
        'B4 C4 C7 B7 B4;A4 D4 D6 A6 A4;C6 C7;C2;E7 F7;F5 E5 D5 D4 C4 C3;'
        'F1 E1;A5;A4 D4 D7 A7 A4;A3 D3 D7 A7 A3;A3 D3 D7 A7 A3;'
        'A4 D4 D7 A7 A4;E5 E6;A3 D3 D6 A6 A3;A4 G4 G6 A6 A4;A4 D4 D6 A6 A4;'
        'C6;H1;D1 F1 F5 D5 D1;D4 D3 C3;F6;A6 B6;D2 D1 E1 F1;G5',
    'withoutDiamond':
        'C3;F3;A3 F3 F5 A5 A3;A3 D3 D4 A4 A3;E1;C1 G1 G5 C5 C1;'
        'G1 F1 E1 D1 C1 C2;C2',
    'goalOrder':
        'F3;B4 C4 C7 B7 B4;E5;A3 D3 D4 A4 A3;A4 E4 E5 A5 A4;C5;'
        'E1 G3 E5 C3 E1;D3 D4 C4 B4 B5 B6;C5',
    'reverseGoalOrder':
        'B4 C4 C7 B7 B4;A4 D4 D6 A6 A4;B5 B4 B3;C3;C4;B5;A4 D4 D7 A7 A4;'
        'A3 H3 H5 A5 A3;C5;A3 D3 D6 A6 A3;C1 H1 H4 C4 C1;D1 G1 G5 D5 D1',
    'built':
        'C3;F3;A3 F3 F5 A5 A3;A3 D3 D4 A4 A3;E1;C1 G1 G5 C5 C1;'
        'G1 F1 E1 D1 C1 C2;C2',
  },
  '145': {
    'clear':
        'E3;A5;A1 B1 B3 A3 A1;B2 A2 A3 B3 C3;B2 E2 E6 B6 B2;A1 C1 C3 A3 A1',
    'alternate':
        'A5;A2 F2 F5 A5 A2;A2 D2 D3 A3 A2;A4 A5 B5;G3 G4 G5;G5;D3 D4 C4;F2;'
        'F1 E1;C4;A2 D2 D4 A4 A2',
    'recovery':
        'E3;A5;A1 B1 B3 A3 A1;C3 B3 B2 A2;A1 B1 B3 A3 A1;A2;E3 D3 C3;C3',
    'loss':
        'F3 F4;C3 B3;C6 C5;C3 B3;F5 F4;A2 B2;A5;C6 B6;C3 B3;C2 D2;E2;F2 E2;'
        'C1 B1;E2 E1;A3;A2 A3 A4;B1 A1;A3 A2;C2 D2;F1 E1;A1 A2;A2 A3;A1 B1;'
        'C6 B6;A1;F1 E1;E3;E3 E2 E1;G4;C5 B5;G4 F4;E2 F2',
    'lastMove':
        'F3 F4;F5 F4;E3;B2 E2 E3 B3 B2;D2 E2 E3 D3 D2;C3;G4;C3 D3;A2 B2 B1;'
        'G4 G3 F3;F3;B3 G3 G4 B4 B3;E5 E4 E3 F3;F4;E2 F2 F3;A5;F4;E2;'
        'E2 F2 F3 E3 E2;D3 D2 C2 B2;C2 F2 F5 C5 C2;A2 D2 D3 A3 A2;C1 B1;'
        'C5 B5;E2 E1;G5;E3 G3 G5 E5 E3;D3 F3 F5 D5 D3;E1 F1 F3 E3 E1;D2;'
        'D3 G3 G4 D4 D3;C2 D2 D6 C6 C2',
    'withoutDiamond':
        'E3;A5;A1 B1 B3 A3 A1;B2 A2 A3 B3 C3;B2 E2 E6 B6 B2;A1 C1 C3 A3 A1',
    'goalOrder':
        'A4 B4;F1 F2;G4;G3 G4;C4 G4 G5 C5 C4;C2 D2;G3;F5 G5 G4;G5;'
        'E3 G3 G5 E5 E3;E2 E3;E1 E2 F2;F2',
    'reverseGoalOrder':
        'E3;A5;A1 B1 B3 A3 A1;B2 A2 A3 B3 C3;B2 E2 E6 B6 B2;A1 C1 C3 A3 A1',
    'built': 'E3;A5;A1 B1 B3 A3 A1;C3 B3 B2 A2;A1 B1 B3 A3 A1;A2;E3 D3 C3;C3',
  },
  '146': {
    'clear':
        'C3;A2 D2 D7 A7 A2;C2 D2 D6 C6 C2;H1 H2 G2 F2 E2 E3 E4 F4 F3;'
        'A3 H3 H6 A6 A3',
    'alternate':
        'D4;D2 G2 G6 D6 D2;E3 E4 F4 G4 G5 F5 E5 E6 F6;E4 F4 F5 E5;'
        'A2 C2 C6 A6 A2',
    'recovery':
        'C3;A2 D2 D7 A7 A2;C2 D2 D6 C6 C2;H1 H2 G2 F2 E2 E3 E4 F4 F3;'
        'A3 H3 H6 A6 A3',
    'loss':
        'C3;A2 D2 D7 A7 A2;A3 D3 D6 A6 A3;B6;A2 D2 D6 A6 A2;'
        'C3 C2 D2 E2 E3 E4 F4 F3;C3 H3 H4 C4 C3;A3 D3 D6 A6 A3;'
        'H2 G2 G3 F3 E3 E4 E5 F5;F5;G4;E2 H2 H6 E6 E2;A2 D2 D6 A6 A2;'
        'C3 H3 H6 C6 C3;D6 D5 D4 E4 E3 E2 D2 C2;D1 G4 D7 A4 D1;'
        'C5 C4 C3 D3 D2 D1 C1 C2;C5;E3 D3 C3 C4 C5 C6 B6 B7;A2 D2 D5 A5 A2;'
        'A4 F4 F6 A6 A4;D1 E2 D3 C2 D1;B2 B1 C1 D1 D2 E2 F2 G2;'
        'B3 H3 H5 B5 B3;G1 F1 F2 F3 E3 E2 D2 D1;H5 H6 G6 G7 F7;D2;'
        'E6 E5 E4 E3 E2 D2 C2 C3;C3;A5 A4 A3 B3 B2 B1;B3;E4 E3 D3 C3;E4;'
        'A2 D2 D7 A7 A2;D1 F3 D5 B3 D1;D2 C2 B2 A2 A3 A4 A5 B5',
    'lastMove':
        'C3;A2 D2 D7 A7 A2;C2 D2 D6 C6 C2;H1 H2 G2 F2 E2 E3 E4 F4 F3;E4 D4;'
        'A4 A3;D6 D5;G6 F6;G5 H5;E2 E3 E4;C1 B1;F2 F3;B7 B6;F6 G6;F3 E3 D3;'
        'A3 A2;D4 D3;H2 H1 G1;F6 G6;D1 D2 D3;D5 D6;F6 E6;C6 C7;C1 C2;G4 H4;'
        'H1 H2;H2 H1 G1;G1 H1;B7 C7;D4 D3 C3;E2 E3;F2 F1;C4 C3;F1 F2;F1 F2;'
        'E6',
    'withoutDiamond':
        'C3;A2 D2 D7 A7 A2;C2 D2 D6 C6 C2;H1 H2 G2 F2 E2 E3 E4 F4 F3;'
        'A3 H3 H6 A6 A3',
    'goalOrder':
        'C3;A2 D2 D7 A7 A2;A3 D3 D6 A6 A3;B6;A2 D2 D6 A6 A2;'
        'H3 H2 G2 F2 E2 E3 E4 F4 F3;C2 H2 H4 C4 C2;A3 G3 G6 A6 A3',
    'reverseGoalOrder':
        'D4;D2 G2 G6 D6 D2;C5;B5 C5;E6 E5 F5 F6 F7;E2 G2 G4 E4 E2;'
        'E4 F4 F3 G3 H3 H2 H1 G1 F1;F3',
    'built':
        'C3;A2 D2 D7 A7 A2;C2 D2 D6 C6 C2;H1 H2 G2 F2 E2 E3 E4 F4 F3;'
        'A3 H3 H6 A6 A3',
  },
  '147': {
    'clear': 'B1 B2;A1 D1 D7 A7 A1;A1 D1 D5 A5 A1;C8;A2 D2 D7 A7 A2',
    'alternate': 'A1 D1 D7 A7 A1;A3 A2;E2 E3 E4 F4;C1;A2 B2 C2 D2 D1 C1 B1;B2',
    'recovery': 'B1 B2;A1 D1 D7 A7 A1;A1 D1 D5 A5 A1;C8;A2 D2 D7 A7 A2',
    'loss':
        'B1 B2;B2 B1;D6 D5;B1 B2 C2;D3 E3;A1 B1 B2;D6 D7;D3 E3;E2 E3;F1 E1;'
        'E3 E2;C2 D2;D1 D2;E7;E2 D2;E1 D1;E5 D5;D2 D1;E2 D2;D1 E1;D1 E1;'
        'E2 E1;E3;E2 E1;D2 D1 E1;B2 A2;C1 B1;C1 D1;E3 E4;D2 D1;D4 E4;D2 C2;'
        'D1 C1;E1 D1;E2 E1;E1 D1',
    'lastMove':
        'A1 D1 D7 A7 A1;E5 E4 E3 E2 F2;D3 D4 E4 F4;C1;D2 E2 E5 D5 D2;'
        'E5 E4 E3 D3 D2 C2 B2;B2;A1 B1 B4 A4 A1;A3 A4;D7 C7 B7;E4;B7;F3;'
        'A1 F1 F2 A2 A1;F2;D2 E2 E3 D3 D2;D4 E4 E3 F3;E1 E2 F2;F2;E1 F1;'
        'D2 E2 E1 D1;E2;D1 E1;C5 B5;B1 E1 E2 B2 B1;E2 E1;A6 A7;E1 E2;E2;'
        'B1 A1 A2 A3 B3 B4;A2 A1 B1 C1;B4;F4 F5;E1 E2 E3 E4 F4;'
        'A1 D1 D5 A5 A1;A1 E1 E2 A2 A1',
    'withoutDiamond': 'B1 B2;A1 D1 D7 A7 A1;A1 D1 D5 A5 A1;C8;A2 D2 D7 A7 A2',
    'goalOrder':
        'A5;F6 F5;F2 F1;E3 E2 E1 D1 C1 B1 A1;E3;A2;D7;F5 F6;F5 F6;F6 F5;E1;'
        'A1 D1 D5 A5 A1;B7;C7;D2 E2 E4 D4 D2;D1',
    'reverseGoalOrder': 'A1 D1 D7 A7 A1;A2 A3;C1;A1 B1;A3 B3 B2 C2 D2 E2 F2;F2',
    'built': 'A1 D1 D7 A7 A1;A2 A3;C1;A1 B1;A3 B3 B2 C2 D2 E2 F2;F2',
  },
  '148': {
    'clear':
        'G3;F7 F6;A3 D3 D5 A5 A3;A6 B6 B5 B4 C4;B6 B7;B2 G2 G5 B5 B2;'
        'B3 D3 D5 B5 B3',
    'alternate':
        'D6 D7;E1 G1 G5 E5 E1;E3 E2 D2 D1 C1;F2;H4 H3 G3 F3;G4 G5 H5;'
        'C1 F1 F7 C7 C1',
    'recovery':
        'G3;F7 F6;A3 D3 D5 A5 A3;A6 B6 B5 B4 C4;B6 B7;B2 G2 G5 B5 B2;'
        'B3 D3 D5 B5 B3',
    'loss':
        'E1 D1;C4 D4;D1 C1;E3 E4;E2 F2;C4 C3;D7 D6;D1 E1;H2 G2;H3 H2;F1 E1;'
        'D1 E1;D7;D1 D2;C6 C7;D7;G6 F6;E4 F4;F7 E7;E7 F7;D5 E5;D4 C4;D2 E2;'
        'E1 D1;D1 E1;D1 D2;E1;E2 F2;B4;F3 G3;A3 A4;D5 D4;E2 E1;F1 F2;B3 A3;'
        'B5 B6',
    'lastMove':
        'D6 D7;E1 D1;F7 E7;F2 G2;C4 C5;E4 E3;D5;C7 B7;H2 H3;H3 H4;C5 D5 D4;'
        'A5 A6;G3;H4 G4;C1 F1 F6 C6 C1;E2 E1 F1;E4 F4;C1 F1 F7 C7 C1;'
        'E7 E6 E5;E3 E4;E3 E2 E1;D3 D4;F6 E6;C3 B3;E2 E3 E4;B6 A6;G6;E5 E4;'
        'E2 D2 D1 E1 F1;F4 E4;E3 E2;G2 H2;G1 F1;G1 F1;A4 A3 B3;H5',
    'withoutDiamond':
        'G3;F7 F6;A3 D3 D5 A5 A3;A6 B6 B5 B4 C4;B6 B7;B2 G2 G5 B5 B2;'
        'B3 D3 D5 B5 B3',
    'goalOrder':
        'G3;H3;G1 G2;A5 B5 B4;B3 H3 H5 B5 B3;B2 E2 E6 B6 B2;C3 C4 D4 E4 F4;'
        'C2 H2 H5 C5 C2',
    'reverseGoalOrder':
        'E1 G1 G5 E5 E1;D5;E2 E3 D3 C3 C2;C3;C4;A5 D5 D6 A6 A5;B3 C3;C3;'
        'E2 H2 H3 E3 E2;H3;F1 G1;D1 F1 F7 D7 D1;F6 F7 E7',
    'built':
        'G3;F7 F6;A3 D3 D5 A5 A3;A6 B6 B5 B4 C4;B6 B7;B2 G2 G5 B5 B2;'
        'B3 D3 D5 B5 B3',
  },
  '149': {
    'clear': 'G4 G3 F3 E3 E2;C3;D2 G2 G5 D5 D2;B3 B4 B5 A5;A3 D3 D4 A4 A3',
    'alternate':
        'G3 F3 E3 E2;F1 G1 G4 F4 F1;D3;F5;C3 F3 F6 C6 C3;A4;B3;E4;'
        'E3 E2 D2 D1 E1 F1 G1 G2 F2;B3 G3 G6 B6 B3;A3 A4 A5 B5;'
        'A3 D3 D5 A5 A3',
    'recovery': 'G4 G3 F3 E3 E2;C3;D2 G2 G5 D5 D2;B3 B4 B5 A5;A3 D3 D4 A4 A3',
    'loss':
        'B3;A3;F2 F3 G3;F1 F2 G2;C5;E5;A3 G3 G6 A6 A3;B3 E3 E6 B6 B3;'
        'F3 F4 E4 E5 E6 F6;A5;B4 B5 B6 A6 A5 A4 A3 B3;B3 A3 A2 A1 B1 B2;'
        'E1 G3 E5 C3 E1;B5;E1 G3 E5 C3 E1',
    'lastMove':
        'E3 F3 F6 E6 E3;E1 F2 E3 D2 E1;D2 G2 G6 D6 D2;F6;E1 G1 G5 E5 E1;'
        'C3 E3 E5 C5 C3;A3 A4 A5 B5 C5 D5 D6 C6 B6;E2 E1;C4 F4 F6 C6 C4;'
        'E4 E3 E2 F2 F1;C6;D2 E2 E4 D4 D2;D3 C3 B3;B3;B7',
    'withoutDiamond':
        'G4 G3 F3 E3 E2;C3;D2 G2 G5 D5 D2;B3 B4 B5 A5;A3 D3 D4 A4 A3',
    'goalOrder':
        'F1 F2 G2;D6 E6;F1 G1 G4 F4 F1;D3 G3 G6 D6 D3;D4;C4;'
        'E5 D5 D6 C6 B6 B5 A5 A4;A4 D4 D6 A6 A4;D6 C6 C5 C4 B4 B3 B2 B1 A1;'
        'D2 D3;B3 E3 E6 B6 B3;A1',
    'reverseGoalOrder':
        'B3;A3;G3 F3 F2;F1 G1 G2;G2 G1;C5;E4 E3 F3;F3;G4 G3 G2;F2 F1 G1 G2;'
        'D1 E1 F1 F2;A5;A4 A3 A2 B2 B3 C3 D3 D2 D1;D3',
    'built':
        'B3;A3;F2 F3 G3;G2 F2 F1;D1 G1 G2 D2 D1;C6;'
        'A1 B1 B2 A2 A3 A4 B4 C4 C5;E1 F2 E3 D2 E1',
    'withE': 'G4 G3 F3 E3 E2;C3;D2 G2 G5 D5 D2;B3 B4 B5 A5;A3 D3 D4 A4 A3',
    'withoutE':
        'B3;A3;F2 F3 G3;G2 F2 F1;D1 G1 G2 D2 D1;C6;'
        'A1 B1 B2 A2 A3 A4 B4 C4 C5;E1 F2 E3 D2 E1',
  },
  '150': {
    'clear': 'D3;B1 G1 G5 B5 B1;E4',
    'alternate':
        'C3;C1 D1 D3 C3 C1;G4 G5;G3 G2 H2 H1 G1 F1;G4 G5;B1 G1 G4 B4 B1',
    'recovery': 'D3;E3 D3 C3 B3;B1 G1 G5 B5 B1',
    'loss':
        'A2 A1;G1 G2;G1 G2 H2;D2 E2;B2 B3;B3 B2;D2 D1;D5 D6;E2 D2 D1;A2 A1;'
        'D2 D1;B7 C7;H2 H1;A7 B7;A5 B5;A2;A1 B1;C7;B1 C1;C2 C1;C7;B2 B3;'
        'B4 B3;E3;D2 D3;F1 E1;E4 E3;E5 E6;B2 C2 C1;D3 D4;C2 D2;E2 E1 D1;'
        'F1 E1;E2 E1;D5;C1 B1',
    'lastMove':
        'A2 A1;D5 D6;A2 A1;D3 D2 D1;C7 B7;G3 G4;C4;F3;D3 F3 F4 D4 D3;F1;'
        'C2 D2;C2 C1;G6;G7 G6;D3 D4;E3 E2 F2 F1 E1;D1 E1 E2;E1 E2;D2 D1;'
        'G3 G4 F4;G3;G5;H1;D5;D6;C1 B1 B2 C2;A1 D1 D2 A2 A1;B2;'
        'C2 C1 D1 D2 E2 E1 F1;G4 G3 G2;E5 F5;A6 B6;C3 C2 C1;C2 C1 B1;C1 B1;'
        'E2 G2 G3 E3 E2',
    'withoutDiamond': 'D3;B1 G1 G5 B5 B1;E4',
    'goalOrder':
        'G6;E3;D5;C2 C1 D1 E1 F1 G1;D1 G1 G5 D5 D1;D2;F5 F4 F3;D1;'
        'E2 G2 G5 E5 E2;D5',
    'reverseGoalOrder': 'D3;B1 G1 G5 B5 B1;E4',
    'built': 'D3;H1 H2;B1 G1 G5 B5 B1;G2 G3 F3 F2 E2 D2;B1 F1 F4 B4 B1',
    'withP': 'D3;B1 G1 G5 B5 B1;E4',
    'withoutP':
        'C3;C1 D1 D3 C3 C1;G4 G5;G3 G2 H2 H1 G1 F1;G4 G5;B1 G1 G4 B4 B1',
  },
  '151': {
    'clear':
        'E4 B2;C2 G2 G3 C3 C2;F1 E1 D1 D2 C2 C1;C2;B2 G2 G5 B5 B2;'
        'D3 E3 F3 F2 E2 D2;D6 G5',
    'alternate':
        'E4 F6;B4 G4 G6 B6 B4;D3 D4 D5 D6 C6 C7;C6;D1 E1 E2 D2 C2 B2;'
        'B3 E3 E5 B5 B3;A3 D3 D5 A5 A3',
    'recovery':
        'E4 B2;C2 G2 G3 C3 C2;F1 E1 D1 D2 C2 C1;C2;B2 G2 G5 B5 B2;'
        'D3 E3 F3 F2 E2 D2;D6 G5',
    'loss':
        'E4 B2;E5 E6;E6 E5;G5 G4;E3 E4;C7 B7;C2 B2;D2 D3;A4 A5;A5 A4;A4 A5;'
        'A7 B7;F1 F2;G4 G5;F1 F2;A7 B7;C4 C3;G5 G4;C4 C3;F2 F1;F2;G2 G3;'
        'B2 C2;F2 E2;C4 C3;C2 C1;C2 C1;A7 B7;A3 A4;A4 A3;B3 A3;B3 B2;B2 B3;'
        'B3 A3;G4 G5;G5 H5',
    'lastMove':
        'E4 C5;B4 G4 G5 B5 B4;F2 F3 G3;F2;D2 D1 C1 C2;E4 B5;'
        'G3 F3 E3 D3 D4 C4;C1 E1 E5 C5 C1;B3 C3 C7 B7 B3;B6;C2;D1 D2 C2;C2;'
        'E6 E5;B4 C4 C3 C2 C1 D1;D1;E3 H3 H5 E5 E3;A3 F3 F4 A4 A3;'
        'B2 E2 E3 B3 B2;C1 D1 D2 E2;D2 D1 E1;C3;H4 H3 G3;C3;G3;D4 D3 D2 C2;'
        'B2 D2 D3 B3 B2;C2;C2 E2 E3 C3 C2;E1 D1 D2 E2 F2;D4 D3 C3;F2;'
        'D3 D2 C2;D3 H3 H5 D5 D3;E3 E2 F2;B2 G2 G4 B4 B2',
    'withoutDiamond':
        'E4 B2;C2 G2 G3 C3 C2;F1 E1 D1 D2 C2 C1;C2;B2 G2 G5 B5 B2;'
        'D3 E3 F3 F2 E2 D2;D6 G5',
    'goalOrder':
        'E4 B2;C2 G2 G3 C3 C2;D4 E2;F4;G4 G3 G2 F2 E2 E1;E2;F2 G2;'
        'D2 E2 E1 F1 F2 G2;G2;E1;E3 H3 H4 E4 E3',
    'reverseGoalOrder':
        'E4 B2;F1 F2 G2 G3;C3 C2 C1;C3;A4 B4;G3 F3 E3 E2 D2 C2;C2;'
        'E1 D1 D2 C2 C3 B3;B2 C2 C7 B7 B2',
    'built':
        'E4 B2;C2 G2 G3 C3 C2;F1 E1 D1 D2 C2 C1;C2;B2 G2 G5 B5 B2;'
        'D3 E3 F3 F2 E2 D2;D6 G5',
    'first':
        'E4 B2;C2 G2 G3 C3 C2;F1 E1 D1 D2 C2 C1;C2;B2 G2 G5 B5 B2;'
        'D3 E3 F3 F2 E2 D2;D6 G5',
    'second':
        'E4 F6;B4 G4 G6 B6 B4;D3 D4 D5 D6 C6 C7;C6;D1 E1 E2 D2 C2 B2;'
        'B3 E3 E5 B5 B3;A3 D3 D5 A5 A3',
    'withL':
        'E4 B2;C2 G2 G3 C3 C2;F1 E1 D1 D2 C2 C1;C2;B2 G2 G5 B5 B2;'
        'D3 E3 F3 F2 E2 D2;D6 G5',
    'withoutL':
        'C7 B7 B6;B2 G2 G5 B5 B2;A4 B4 C4;F4;F3 F2 E2 E1 F1;A3 H3 H5 A5 A3;'
        'D1 F1 F5 D5 D1;D1 C1 C2 C3 C4 C5;B2 G2 G5 B5 B2;E3 H3 H5 E5 E3;'
        'D4 D3 C3 C2 B2 B3;E3 H3 H5 E5 E3',
  },
  '152': {
    'clear': 'D4 G4;F3 F4 G4 G3;G1 G2;C3 C4 B4 B3;A5;A3 A2;F2 F1 G1 G2;G2',
    'alternate':
        'F2 G2 G3;C1 G1 G4 C4 C1;B5;B6 B7 C7 D7;D5 F7;B2 A2 A3 B3;B3;C3',
    'recovery': 'D4 G4;F3 F4 G4 G3;G1 G2;C3 C4 B4 B3;A5;A3 A2;F2 F1 G1 G2;G2',
    'loss':
        'G6 F6;C7 B7;A2 A3;B2 B1;E4 F4;D3 D4;E4 E5;C2 C3;G3 G2;E7 E6;G2 G1;'
        'A2 A3;G3 F3;E4 E5;D1 E1;B2 C2;B3 B2;G4 F4;F4 G4;D5 E6;E7 E6;'
        'E6 E5 D5;E4 D4;E1 D1;C3 D3;D4 E4;D1 C1;E1;E5 E4;E5 E4;G4 F4;A5;'
        'A7 A6;B2 A2;A3 A2',
    'lastMove':
        'D4 A5;G3 G2;C4 C3 C2 B2;B2;C7 B7;D3 D2 C2 C3;B4 B5 B6;C3;F7;D2;'
        'D3 C3 C4 B4;B4;D7;C3;F3;B6;B2 C3 B4 A3 B2;D1 G1 G5 D5 D1;'
        'A3 B3 B7 A7 A3;A7 A6 A5 A4 B4;A5 A4 A3 A2;D2 C2 B2;F5;B4;'
        'A2 B2 B5 A5 A2;D5 D4;B3;E5;D1 F1 F4 D4 D1;F3;D1 G1 G5 D5 D1;G4;'
        'F2 G2 G1;G2;F1 G1 G4 F4 F1',
    'withoutDiamond':
        'D4 G4;F3 F4 G4 G3;G1 G2;C3 C4 B4 B3;A5;A3 A2;F2 F1 G1 G2;G2',
    'goalOrder':
        'F1 F2 G2;D4 D7;B3 B4;A4 A3 B3;B4 F4 F7 B7 B4;A3 B3 B4;C3 B3 B2 A2;'
        'A2;A6 A5 B5 B6;B6',
    'reverseGoalOrder':
        'D4 G4;G4 G3 F3 F4;G1 G2;B4 C4 C3 B3;A5;A3 A2;C1;G1 F1 F2 G2;G2',
    'built': 'D4 G4;F3 F4 G4 G3;G1 G2;C3 C4 B4 B3;A5;A3 A2;F2 F1 G1 G2;G2',
    'withL': 'D4 G4;F3 F4 G4 G3;G1 G2;C3 C4 B4 B3;A5;A3 A2;F2 F1 G1 G2;G2',
    'withoutL':
        'F1 F2 G2 G3;C1 G1 G4 C4 C1;G4;D1 D2 C2;F4 F3;G2 G1 F1 F2;A3;E1 F1;'
        'D2 D1 C1 C2;C2',
  },
  '153': {
    'clear': 'C5;F3 H3;E4 E3 D3 D4 C4 C3;C4;A1 C1 C3 A3 A1',
    'alternate': 'F3 C5;E3 G3 G4 E4 E3;C5 C4 D4 E4 F4 F5;F5;E3 F3 F6 E6 E3;D4',
    'recovery': 'C5;F3 H3;E4 E3 D3 D4 C4 C3;C4;A1 C1 C3 A3 A1',
    'loss':
        'F5 F4;B5 B4;F2 F3;B4 A4;F1 F2;F1 G1 H1;C4 D4;A4 B4;A3 B3;D3 D4;'
        'C3 D3;C1 C2;A2 A1;G2 F2;F1 G1;D6 C6;C6 D6;E4;C2 C1;G1 G2;C4 B4;'
        'D4 D5;C6 D6;C2 C1;B4 C4;D7 D6;D7 D6;C1 B1;D3 E4 D5 C4 D3;D4 D5;'
        'D3 D4;C4 B4;H1 G1;A1 A2;F1 G1',
    'lastMove':
        'F3 A2;H2 H3 H4;H4;E4;C6;D3 D4 D5 D6 C6 C5;E3;C6;C3 E3 E6 C6 C3;'
        'E4 H4 H5 E5 E4;C3;E3 H3 H5 E5 E3;C3;F7 G7;D3 E3 E4 D4 D3;'
        'C4 D4 D5 C5 C4;C6;H3 H2 G2 G1;B1;D4 D5 D6;B4 C4 D4 D5;D3 D4 C4;'
        'D3 C3 C2;E6 E7;B2;A7 B7;C1 C2;D3 C3 C2 C1;A1 A2;B1;H2 H1;F7 G7;'
        'A1 C1 C5 A5 A1;A5 H5 H7 A7 A5;A3',
    'withoutDiamond': 'C5;F3 H3;E4 E3 D3 D4 C4 C3;C4;A1 C1 C3 A3 A1',
    'goalOrder':
        'H5 G5;F3 H4;F1 H1 H2 F2 F1;C2 B2 B3 C3;C3 H3 H7 C7 C3;'
        'G2 G3 F3 E3 D3 C3;C3',
    'reverseGoalOrder': 'F3 H3;C6;D4 H4 H7 D7 D4;A3 F3 F7 A7 A3;A4 B4 B3;A6',
    'built': 'C5;F3 H3;E4 E3 D3 D4 C4 C3;C4;A1 C1 C3 A3 A1',
    'withL': 'C5;F3 H3;E4 E3 D3 D4 C4 C3;C4;A1 C1 C3 A3 A1',
    'withoutL':
        'H5 G5;H4;B1 C1 C4 B4 B1;A1 C1 C3 A3 A1;A3 G3 G5 A5 A3;'
        'E3 D3 C3 B3 B4 B5;A5 D5 D7 A7 A5',
  },
  '154': {
    'clear': 'C5 F3;B7 B6 A6;C1 B1 B2 B3 C3;A2 D2 D3 A3 A2',
    'alternate': 'E3 C2;G3;E7;A2 G2 G3 A3 A2',
    'recovery': 'C5 F3;B7 B6 A6;C1 B1 B2 B3 C3;A2 D2 D3 A3 A2',
    'loss':
        'E1 E2;C2;C4 C3;A1 A2;D3 C3;E3 E2;B2 C2;A2 A3;F2 F1;A2 A3;D5 E5;'
        'D5 E5;D3;E2 F2;F1 E1;E2 E1;F2 F1;B5 A5;E1 F1;B1 A1',
    'lastMove':
        'C5 E6;B2 F2 F5 B5 B2;C4;E1 G1 G2 E2 E1;A2 D2 D3 A3 A2;F3 E3 D3 C3;'
        'C5;C6;A5 D5 D6 A6 A5;B5;E6 C7;D2 C2 C1 B1;A5 A6 A7;F6 G6 G5;A2 A1;'
        'D2 E2 F2 F1 G1;A7;A3;E2 F2 F3;G5',
    'withoutDiamond': 'C5 F3;B7 B6 A6;C1 B1 B2 B3 C3;A2 D2 D3 A3 A2',
    'goalOrder': 'C5 F3;B7 B6 A6;C1 B1 B2 B3 C3;A2 D2 D3 A3 A2',
    'reverseGoalOrder': 'E3 B5;G5;A2 G2 G3 A3 A2;C4;A1 C1 C3 A3 A1',
    'built': 'C5 F3;B7 B6 A6;C1 B1 B2 B3 C3;A2 D2 D3 A3 A2',
    'withL': 'C5 F3;B7 B6 A6;C1 B1 B2 B3 C3;A2 D2 D3 A3 A2',
    'withoutL': 'E6;E1 G1 G3 E3 E1;F3 E3 E2 F2 G2;C2 F2 F5 C5 C2;G6',
  },
  '155': {
    'clear':
        'B7 B6 B5 B4;A5 A4 B4 C4 C5;D1 F1 F5 D5 D1;A3 F3 F4 A4 A3;'
        'A3 G3 G4 A4 A3;E5 A2',
    'alternate': 'E3 C6;B3 B4;B2 B3;B2 B1;B1 B2;B2 B3 B4;B5 C5 C6',
    'recovery':
        'B7 B6 B5 B4;A5 A4 B4 C4 C5;D1 F1 F5 D5 D1;A3 F3 F4 A4 A3;'
        'A3 G3 G4 A4 A3;E5 A2',
    'loss':
        'G7 F7;G4 G5;G3 G2;G4 G5;A4 B4 C4;B1 B2 A2;A1 A2;G5 F5;A1 A2;A2 A3;'
        'A2 A1;F2 G2;E1 F1;G4 G3;G4 G3;B6 B7;B7 B6;A1 A2;E3 E5;E1 F1;E3 E2;'
        'F1 F2;A1 A2;A1 A2;E2 D2;F1 E1;D2 E2;C4;B7 B6;C6;D7 D6;D7;D6 D5;'
        'D2 D3',
    'lastMove':
        'B5 B6 B7;B5 B4;F7 G7 G6 G5;D2;E3 C6;B3 D3 D5 B5 B3;F4 E4 D4;D4;'
        'A2 B2 B5 A5 A2;A3 D3 D4 A4 A3;A2 A3;D1 D2 E2 F2;G2 G3;'
        'A3 G3 G5 A5 A3;D3;E5 E4 E3 F3 F2;E5;F6;D2 D3 D4 D5 C5;F3 E3 E2 F2;'
        'G6 G7 F7;F4;D2;D2 D1;C5;G4 F4 F3;D2 G2 G5 D5 D2;E3 E4 E5;A4 A5 B5;'
        'B5;D1 E1 E3 D3 D1;A3 B3 B2 B1;C5 C6 C7;A3 D3 D6 A6 A3',
    'withoutDiamond':
        'B7 B6 B5 B4;A5 A4 B4 C4 C5;D1 F1 F5 D5 D1;A3 F3 F4 A4 A3;'
        'A3 G3 G4 A4 A3;E5 A2',
    'goalOrder':
        'B7 B6 B5 B4;A5 A4 B4 C4 C5;D1 F1 F5 D5 D1;A3 F3 F4 A4 A3;'
        'A3 G3 G4 A4 A3;E5 A2',
    'reverseGoalOrder':
        'E3 C6;B3 B4;B2 B3;B2 B1;B3 B2 B1;D6;B4 B3;A1 B1 B4 A4 A1;E5 E4 D4;'
        'A3 D3 D5 A5 A3',
    'built': 'E3 C6;B3 B4;B2 B3;B2 B1;B1 B2;B2 B3 B4;B5 C5 C6',
    'withL':
        'B7 B6 B5 B4;A5 A4 B4 C4 C5;D1 F1 F5 D5 D1;A3 F3 F4 A4 A3;'
        'A3 G3 G4 A4 A3;E5 A2',
    'withoutL':
        'B7 B6 B5 B4;A5 A4 B4 C4 C5;D1 F1 F5 D5 D1;C6 B6;A3 G3 G4 A4 A3;'
        'D6 D5 D4;F5',
  },
  '156': {
    'clear':
        'D4 C2;A1 F1 F3 A3 A1;A2 G2 G3 A3 A2;B2 D2 D5 B5 B2;C1 E1 E5 C5 C1',
    'alternate':
        'A1 B1;D4 C2;B1 F1 F5 B5 B1;A1 D1 D3 A3 A1;E5 E4 F4 G4 G3 G2 F2;'
        'E3 H3 H6 E6 E3',
    'recovery':
        'D4 C2;A1 F1 F3 A3 A1;A2 G2 G3 A3 A2;B2 D2 D5 B5 B2;C1 E1 E5 C5 C1',
    'loss':
        'B4 B3;F4 E4;F7 E7;G6 H6;C7 D7;F6 F7;A1 B1;G4 F4;A3 B3;H4 H5;D7 E7;'
        'G3 G2;G7 H7;E1 E2;D4 D5;D2 E2;C6 D6;A4 A3;F5 G5;D6 E6;C1 B1;C1 C2;'
        'F3 G3;F1 F2;A4 A3;B3 A3;E5 D5;D2 E2',
    'lastMove':
        'B4 B3;D4 C2;F2 F3 G3 H3;B1 D1 D3 B3 B1;C2 C3 B3 B2;F3 F2;F2 F1;'
        'F3 F4 F5 F6 E6 D6 D5 E5;F3 G3 G4 H4 H5 H6 H7 G7;C6 C5 D5 E5 F5 F6;'
        'D2 C2 B2;C5 D5 E5 F5 G5;E2 F2;F4 F3 G3 G2 F2 E2;'
        'F4 E4 E5 D5 D6 D7 E7 F7;D1 D2;C4 B4 A4;A1 A2 B2 B1 C1;B1 A1 A2 B2;'
        'G5 F5 E5;D1 E1 E3 D3 D1;D3 E3 E2 E1;F7 G7 H7;H4 H5;D7 D6 E6 F6;'
        'A2 A3;H3 G3;A3 F3 F4 A4 A3',
    'withoutDiamond':
        'D4 C2;A1 F1 F3 A3 A1;A2 G2 G3 A3 A2;B2 D2 D5 B5 B2;C1 E1 E5 C5 C1',
    'goalOrder':
        'D4 E5;G4;E3;G3;H3;B3 H3 H4 B4 B3;H3 G3;H4 H3 G3;G3;'
        'C3 D3 D2 E2 F2 F3 G3;B2 G2 G5 B5 B2;E3 H3 H5 E5 E3;A3 H3 H4 A4 A3;'
        'C1 E1 E7 C7 C1;C3 C2',
    'reverseGoalOrder':
        'D4 C2;A1 F1 F3 A3 A1;F4;B3 D3 D5 B5 B3;A1 D1 D3 A3 A1;C7;'
        'A1 D1 D3 A3 A1;A1 D1 D2 A2 A1',
    'built':
        'D4 G4;C3;E2 G2 G6 E6 E2;A4 E4 E5 A5 A4;B1 C1 D1 D2 C2 C3 C4;'
        'A2 D2 D4 A4 A2',
    'withL':
        'D4 C2;A1 F1 F3 A3 A1;A2 G2 G3 A3 A2;B2 D2 D5 B5 B2;C1 E1 E5 C5 C1',
    'withoutL':
        'G4;F2 G2 G4 F4 F2;B1 F1 F4 B4 B1;A3 F3 F4 A4 A3;E5;A1 D1 D4 A4 A1;'
        'E2 E1 D1 D2 C2 B2 B1;B1 D1 D5 B5 B1',
  },
  '157': {
    'clear': 'C4 C7;F6;E2 G2 G4 E4 E2;E3 G3 G5 E5 E3',
    'alternate': 'C4 B3;F4;E4 E3 D3 C3 C4;D3 G3 G5 D5 D3;E3;A3 D3 D4 A4 A3',
    'recovery': 'C4 C7;F6;E2 G2 G5 E5 E2;E4',
    'loss':
        'F1 E1;G5 G6;F6 G6;F2 G2;D1 D2;F1 F2;B2 C2;F4 G4;C1 D1;E7 D7;E7 D7;'
        'B2;C2 B2;B3;A4 A3;A3 B3 B4;C2 B2;B2 B3;C2 B2;C2 C1;B4 A4;A5 A4;'
        'A4 A3;B2 B3;C2 C1;A3 A4;A4 A3;D7 E7;D1 E1;D2 D1;D1 D2;C7;A4 B4;'
        'A3 A4;A7;B2',
    'lastMove':
        'C4 F5;C7;B3 F3 F4 B4 B3;E3 F3 F5 E5 E3;D1 E1 E5 D5 D1;'
        'G3 F3 E3 D3 C3;G5 G6 F6;G2 F2 F3;A4 B4 B5;C3;D4 G4 G5 D5 D4;'
        'E1 F1 F3 E3 E1;A3;D3;C4 B4 A4;D2 C2 B2;C3 C2 D2;E2 D2 D1 C1 C2 C3;'
        'B2 B3 B4;D3;B4;C2 B2 B3 A3;A3;D5 D4 C4 B4;D1 E1 E2 D2 D1;B5 B6;D3;'
        'C2 D2 D3 D4;D3 D2 C2;C6 C7;A4 A3 B3;E1 F2 E3 D2 E1;'
        'B2 C2 D2 D1 E1 F1 F2 G2;F6;G7 F7;G4',
    'withoutDiamond': 'C4 C7;F6;E2 G2 G5 E5 E2;E4',
    'goalOrder': 'C4 C7;F6;E2 G2 G5 E5 E2;E4',
    'reverseGoalOrder':
        'C4 F5;C2;B3 B2;C7;F1 E1;G5 F5 F6;F6;E2 E1 F1 F2 G2 G3;'
        'A5 A4 A3 B3 B2 C2 D2 E2;D1 F1 F5 D5 D1',
    'built': 'C4 F5;C2;E1 F1;C7;A5 A4 A3 B3 B2 C2 D2 D1;D2',
    'withL': 'C4 C7;F6;E2 G2 G5 E5 E2;E4',
    'withoutL':
        'C7;B5;A3 B3 B6 A6 A3;E4 D4;A5 B5;D3;F2 E2 E1;A7;C4 D4 D5;'
        'C1 D1 D2 C2 C1;D2 E2 F2 F1 E1 D1 C1 C2;F6;E1 F1 F2 E2 E1;'
        'B2 E2 E3 B3 B2',
    'withV': 'C4 C7;F6;E2 G2 G5 E5 E2;E4',
    'withoutV': 'C4 F5;C2;E1 F1;C7;A5 A4 A3 B3 B2 C2 D2 D1;D2',
  },
  '158': {
    'clear':
        'G3 F3;C4 A4;A2 E2 E3 A3 A2;A3;A3 B3;C7 D7 D6 C6 C5 C4 B4;'
        'B2 D2 D5 B5 B2',
    'alternate':
        'C4 A4;F5;B2 C2 C7 B7 B2;F6 G6;D1 G1 G3 D3 D1;C2 C3 B3 B4 A4 A3 A2;'
        'A4',
    'recovery':
        'G3 F3;C4 A4;A2 E2 E3 A3 A2;A3;A3 B3;C7 D7 D6 C6 C5 C4 B4;'
        'B2 D2 D5 B5 B2',
    'loss':
        'C7 D7;F6 G6;F6 E6;B7 C7;E3 E4;D7 C7;A1 A2;C4 C3;B3 A3;B3 B2;F3 F4;'
        'A1 A2;G2 F2;D4;E1 E2;F4 F5;F5 F4;C7 A4;B7 B6;A3 B3 C3;D2 D1;E4 E3;'
        'E2 E3;E2 F2;C3 C2;B3 C3;B3 A3;A2 B2;E2 E1;B3 B4;F5 F4;F2 F1;F2 F1;'
        'F1 F2;F1 F2',
    'lastMove':
        'C7 D7;C5 A4;A4 B4 B5 C5;E5;F7;D1 G1 G3 D3 D1;D2 C2;D6 E6 E7;E4 E3;'
        'G1 F1;C6 D6;E1 D1;B6 F6 F7 B7 B6;D1 F1 F3 D3 D1;D1 E1 F1;A4 A3 A2;'
        'B3 A3 A2 B2;C7 B7;E1 D1;E3 D3 C3;A2 A1;F3;E2 F2;F4;D2 D3 D4 D5;'
        'E4 E5;F1 G1 G3 F3 F1;D1;E2 E3;D2 E2;E2 D2 D1 E1;D7;F1 E1;C3;'
        'C3 C4 D4',
    'withoutDiamond':
        'C4 A4;F5;B2 D2 D7 B7 B2;G6 F6;F1 G1;C2 D2 D3 C3 B3 B2 A2;A2',
    'goalOrder':
        'G3 F3;C4 A4;A2 E2 E3 A3 A2;A3;A3 B3;C7 D7 D6 C6 C5 C4 B4;'
        'B2 D2 D5 B5 B2',
    'reverseGoalOrder':
        'C4 A4;F5;B2 D2 D7 B7 B2;G6 F6;F1 G1;C2 D2 D3 C3 B3 B2 A2;A2',
    'built': 'C4 A4;F5;B2 D2 D7 B7 B2;G6 F6;F1 G1;C2 D2 D3 C3 B3 B2 A2;A2',
    'withL': 'C4 A4;F5;B2 D2 D7 B7 B2;G6 F6;F1 G1;C2 D2 D3 C3 B3 B2 A2;A2',
    'withoutL':
        'B5 C5 C7 B7 B5;B2 F2 F5 B5 B2;A4;A3 B3 B4;D5 D4 C4 B4 B3 A3 A2;E6;'
        'B3 B4;A3;B5 B4',
    'withE':
        'B7 C7 C6;D2;C2;C2 B2 B3;C2 D2 D7 C7 C2;E3 E4 F4 F5 F6 F7 E7;C7 G2;'
        'F3 F2 F1 E1 D1 D2 C2;B3 D3 D5 B5 B3',
    'withoutE': 'C4 A4;F5;B2 D2 D7 B7 B2;G6 F6;F1 G1;C2 D2 D3 C3 B3 B2 A2;A2',
  },
  '159': {
    'clear': 'G2 H2;G3;C4 G6;A4 D4 D5 A5 A4;C2',
    'alternate':
        'H4 H3 H2 G2;C4 D2;C3 C2 D2 E2 F2;A2 D2 D4 A4 A2;C2 H2 H6 C6 C2',
    'recovery': 'G2 H2;G3;C4 G6;A4 D4 D5 A5 A4;C2',
    'loss':
        'A7 A6;H5 H6;A4 A5;F4 F3;C2 D2;F4 F5;H2 H3;C3 C2;H7 H6;H6 H7;G6;'
        'F7 F6;D3;C2 B2;D1 D2;D2 C2;F4 F3;D4 D3;F2 G2;D2 D1;B1;A2 A1',
    'lastMove':
        'C3 C2;H6 H5;A2 A3;F3 F4;C3 C2;A6 A7;F5 F4;H3 H2;H3 H2;E2;H7 H6;'
        'E4 H4 H5 E5 E4;A3 F3 F6 A6 A3;B2 H2 H4 B4 B2;A2 D2 D3 A3 A2;'
        'B2 C2 D2 D3 C3 B3;B3;E5 E6 F6 F7;D1 E1 E2;C6 B6;D2 C2;'
        'A2 H2 H5 A5 A2',
    'withoutDiamond': 'G2 H2;G3;C4 G6;A4 D4 D5 A5 A4;C2',
    'goalOrder':
        'C4 G6;E4;D1;E2 H2 H6 E6 E2;D7 C7 C6 C5 B5;E2 H2 H5 E5 E2;'
        'A2 A3 A4 B4 C4;A3 G3 G6 A6 A3',
    'reverseGoalOrder': 'E2;B4;A2 C2 C6 A6 A2;F2;E2;A4 A3 A2 A1 B1;B1',
    'built': 'H4 H3 H2 G2;C4 D2;C3 C2 D2 E2 F2;A2 D2 D4 A4 A2;C2 H2 H6 C6 C2',
    'withL': 'G2 H2;G3;C4 G6;A4 D4 D5 A5 A4;C2',
    'withoutL': 'E2;B4;A2 C2 C6 A6 A2;A4 A3 A2 A1 B1;F2;F4',
    'withR': 'E2;B4;A2 C2 C6 A6 A2;A4 A3 A2 A1 B1;F2;F4',
    'withoutR': 'G2 H2;G3;C4 G6;A4 D4 D5 A5 A4;C2',
  },
  '160': {
    'fastest': 'B6 B5;A6 A5 A4 A3 B3 B2 C2 C1 D1;D5 F7;A2 D2 D5 A5 A2',
    'clear':
        'F5;D6 C1;B3 H3 H5 B5 B3;A3 B3 B2 C2 C1 D1 E1 E2 F2;A3 F3 F5 A5 A3',
    'alternate': 'D4 F5;B4 B3 B2 C2 C1 D1 D2 D3 C3;C3;B3;C6;A3 D3 D6 A6 A3',
    'recovery':
        'F5;D6 C1;B3 H3 H5 B5 B3;A3 B3 B2 C2 C1 D1 E1 E2 F2;A3 F3 F5 A5 A3',
    'loss':
        'B6 B5;F7;C5 F5 F8 C8 C5;A3 D3 D6 A6 A3;A4 E4 E6 A6 A4;'
        'D1 E1 E2 F2 F3;D5 D6 E6 E5 F5;F3;D1 E1 F1 F2 F3 F4 G4 G5;G3;'
        'C8 C7 C6;G3 F3 F2;C2 F2 F6 C6 C2;E2 H2 H6 E6 E2;E3 H3 H6 E6 E3;'
        'A2 D2 D6 A6 A2;H3 H4 G4 F4 E4 D4 C4 B4;B4;C2 B2 A2 A3 A4 A5 A6;'
        'B1 D1 D6 B6 B1;C1 G1 G6 C6 C1;B1 E1 E5 B5 B1;'
        'H5 G5 G4 H4 H3 H2 G2 G3;A3 A4 B4 B5 C5 D5 D6 C6;C6;C2 G2 G6 C6 C2;'
        'A3 D3 D6 A6 A3;B2 B1 C1 D1 E1 F1;B4;B1 C1 D1 E1;D1 C1 C2;'
        'A2 D2 D4 A4 A2;B2 B3 C3 C2;C5;G2 F2 E2 D2 D1 C1 C2 B2',
    'lastMove':
        'C2 C3;G4 H4;C1 B1;F1 F2;C3 C2;G3 H3;G2 G1;A4 A3;F7 F8;H3 H2;D6 E6;'
        'H6 H5;D3 D2;D1 D2;D1 D2;H4 H3;G3 G4 F4;G2 G1;E4;A2 F2 F5 A5 A2;'
        'B4 A4;E1 E2;A3 D3 D4 A4 A3;B2 B3 B4;A3 B3;D6 C1;A6 A5 B5;'
        'C2 H2 H3 C3 C2;E2 F2 G2 G1 F1 E1 D1 D2 C2;H6 H5;D1 E1;D5 E5;'
        'H3 H2 G2;H2 H3 H4 G4;C2',
    'withoutDiamond':
        'F5;D6 C1;B3 H3 H5 B5 B3;A3 B3 B2 C2 C1 D1 E1 E2 F2;A3 F3 F5 A5 A3',
    'goalOrder':
        'B6 B5;F7;C5 F5 F8 C8 C5;A5 A4 A3 B3 C3 D3 D2 E2 F2;D8 F2;'
        'A3 D3 D6 A6 A3;F3 G3 G4;F4 E4 E3 E2;C4;E1 F2 E3 D2 E1;'
        'D1 E1 E4 D4 D1',
    'reverseGoalOrder':
        'E3;B1 G1 G6 B6 B1;C8;C1 B1;D1 C1;C2 H2 H4 C4 C2;'
        'H5 H4 H3 G3 G2 F2 E2 E3 F3;A2 H2 H4 A4 A2',
    'built':
        'F5;D6 C1;B3 H3 H5 B5 B3;A3 B3 B2 C2 C1 D1 E1 E2 F2;A3 F3 F5 A5 A3',
    'withL':
        'F5;D6 C1;B3 H3 H5 B5 B3;A3 B3 B2 C2 C1 D1 E1 E2 F2;A3 F3 F5 A5 A3',
    'withoutL':
        'B6 B5;F7;C5 F5 F8 C8 C5;A5 A4 A3 B3 C3 D3 D2 E2 F2;A3 D3 D6 A6 A3;'
        'E1 F1 F6 E6 E1',
    'withV':
        'F5;D6 C1;B3 H3 H5 B5 B3;A3 B3 B2 C2 C1 D1 E1 E2 F2;A3 F3 F5 A5 A3',
    'withoutV':
        'B2;C6;B2 B3;B1 B2;A2 B2 B1;D6 E3;F3 F2 F1 E1 E2 D2 D3 E3 E4;B3 B2;'
        'D2;A2 F2 F3 A3 A2;A3;D1 D2 D3 C3 C4 B4 A4 A3 B3;B1 F1 F3 B3 B1;'
        'D6 E6;B2 B1 C1 C2;B1 D1 D2 B2 B1;C1 E1 E4 C4 C1',
  },
};
