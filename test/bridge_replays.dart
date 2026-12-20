const bridgeReplays = <String, Map<String, String>>{
  '101': {
    'clear':
        'C4;E4;C2 B2 A2;C3 B3 B2;A3;B2;C3;B5 B6;C4 B4 A4',
    'alternate': 'C4;E4;C3 B3;F1 E1;B1;B2 C2;C3 B3 B2;C3;B4;B5;C5;C4',
    'recovery':
        'C4;E4;C2 B2 A2;C2 B2 B3 C3;F2 F1 E1;F2 F1;F1;E1 F1;E1 F1;B2 B1;B1 B2;'
        'B1 B2;E2 F2 F4 E4 E2;C3;E4;C2 D2 D3 C3 C2;D3',
    'loss':
        'C4;E4;D6 C6;C5 C6;A5 A6;B5 A5;B6 B5 A5;F5 F6;C5 C4;B6 C6;C5 C6;'
        'A1 B1 B2;E1 E2;F3 F4;D4 C4;F2 F1 E1;A1 A2 B2;E3 E4;B2 A2 A1;F4 F3;'
        'D2 E2;E4 E3;B2 A2;E3 E4;E2 E1;A3;A1 A2;A1 A2;F1;A5;B2 A2;A2 B2;B2 C2',
    'lastMove':
        'C4;E4;F1 F2;B3 C3;F1;E4 F4;C3 C4;E2;C3 C4;E2 F2;C2 B2;D3;E1;E3 F3;'
        'F1 E1;F5;E2 E1;C3 D3 D2;E2 D2 C2;D2;C3 C4;E1 E2 D2 D3;E1 E2 E3 F3;'
        'D2 E2 E3 D3 D2;F5 E5;E2;F3 F2 F1;F4 E4 E5 E6;E1 F2 E3 D2 E1;'
        'E1 F2 E3 D2 E1;F2 F3 E3 E4;E1 F1 F2;C4',
    'withoutDiamond':
        'C4;E4;C2 B2 A2;C2 B2 B3 C3;B2 B1;F1 E1;F5 F6;F3 F4;B1;A4 A3 A2 A1;'
        'B2 B1;C2;C3 C2 B2 B1;F1 E1;E3 E2 E1 F1;D3;B5',
    'goalOrder':
        'C4;E4;C2 B2 A2;C3 C2 B2 B3;F2 F1 E1;B1 B2;B3 A3;A1 B1;F1 F2;F1;F1;'
        'F1 E1;A2 A3 B3 B4;B4;B2;B1 A1 A2 B2 C2;C2;C4;A2 D2 D3 A3 A2;D3',
    'reverseGoalOrder':
        'C4;E4;F1 F2;B3 C3;F1;E4 F4;C3 C4;E2;C3 C4;E2 F2;C2 B2;D3;E1;E3 F3;'
        'F1 E1;F5;E2 E1;C3 D3 D2;E2 D2 C2;D2;C3 C4;E1 E2 D2 D3;E1 E2 E3 F3;'
        'D2 E2 E3 D3 D2;F5 E5;E2;F3 F2 F1;F4 E4 E5 E6;E1 F2 E3 D2 E1;'
        'E1 F2 E3 D2 E1;F2 F3 E3 E4;E1 F1 F2;C4',
  },
  '102': {
    'clear':
        'D4;D4 D3;F1 E1 D1 C1;D2 D1;C1;C1 B1;B4;B2;D2;F1 E1 D1 C1;B2 B1;C2;A2;'
        'A2 B2 B1 C1;B3;A3 A4 B4;D5;E4 E3 D3 C3;C3;D1 D2 C2 B2;A2',
    'alternate':
        'D3 E3 E4;D4;E6 D6 D5;E2 D2;E1 D1;C5 B5;B1 C1;C1 B1;E3;B1 B2;B1 C1 C2;'
        'C2;B1;D3 C3;D1 C1 B1 B2;B2;E4;A2;A2 A3;C5;B2 C2 C3 C4;B1 F1 F2 B2 B1;'
        'C5 C4 B4 B3;B4;E3 E4 D4 C4;A2 A3 B3 B2;E4',
    'recovery':
        'D4;D4 D3;F1 E1 D1 C1;D2 D1;C1;C1 B1;B4;B2;D2;F1 E1 D1 C1;B2 B1;C2;A2;'
        'A2 B2 B1 C1;B3;A3 A4 B4;A2;C2;E2 D2 C2 B2;B2',
    'loss':
        'D3 E3 E4;D4;E6 D6 D5;E2 D2;E1 D1;C5 B5;D6;C6 D6;D2 D3;E5;E1 D1;'
        'D1 E1 E2;D5 C5;E1 D1;D3 E3;E1 F1;B1 C1 C2;C2 C1 B1;C5 D5;E3;E2 D2;'
        'E1 E2;E6;E1 D1;D1 D2;F5;E4 F4;E2 E1;F1 F2 E2;B5;B2 B1;A2 B2;E2 F2',
    'lastMove':
        'E4 E3 D3 D2;C1 D1;C2 B2;E1 D1 C1 B1;B1 C1 D1;D4;C1 C2;D2;E2 D2;'
        'E2 D2 D3 C3;C3;E4 D4 D3;D3;E2 E3 E4 F4;B5 B4 C4 C3;C4;B5 B4 C4 C3;C3;'
        'F4;F2 F1 E1 E2;A3;A5 A4 A3 B3;D3 D4 D5 C5;D2 C2 C1 D1;D6;F2;D3 C3 C2;'
        'D2 C2 C1;F4;B1 C1 C2;C2;D4 D3 D2;A3 D3 D5 A5 A3',
    'withoutDiamond':
        'D3 E3 E4;D4;E6 D6 D5;E2 D2;E1 D1;C5 B5;E1;E3;D1;D2;C3;C2;B2;C1 B1;'
        'C2 B2 B3 C3;E2;D3 D4 C4 B4;C4;D2 D3 C3 C4;A3 A4 B4 B5;B5',
    'goalOrder':
        'D3 E3 E4;D4;E6 D6 D5;E2 D2;E1 D1;C5 B5;E1;E3;D1;D2;C3;C2;B2;B1 C1;'
        'C2 B2 B3 C3;E2;D3 D4 C4 B4;D4;B3 A3 A4 B4;C2 B2 B3 A3;B4',
    'reverseGoalOrder':
        'D3 E3 E4;D4;E6 D6 D5;E2 D2;E1 D1;C5 B5;E1;D1;D1 E1;E2;D1;F1 E1 D1 C1;'
        'E1 D1;D1 C1 C2 C3;C2;C3 C2 B2 A2;A2;C1 B1 B2 A2;A2;C3;C1 C2 B2 A2;A2;'
        'C1 C2 B2 A2;A2',
    'fillStamp':
        'D3 E3 E4;D4;E6 D6 D5;E2 D2;E1 D1;C5 B5;E1;E3;D1;D2;C3;C2;B2;B1 C1;'
        'C2 B2 B3 C3;E2;D3 D4 C4 B4;D4;B3 A3 A4 B4;C2 B2 B3 A3;B4',
  },
  '103': {
    'clear':
        'C5 D5 D4 C4;F7 F6 F5 G5 G6;F4;E5 E4 F4 G4 G5;F4;G5',
    'alternate':
        'C4 C5 D5;G6;F2 G2;F4 F5;A4 B4;F4;A3 A2 B2 B1 A1;E2;A3',
    'recovery':
        'C5 D5 D4 C4;G5 G6 F6 F7;F4 G4 G5 F5 F4;F2;B7 B6 B5;B3 A3 A2 A1 B1;'
        'G2 F2 E2 E1 F1;A1 B1 B3 A3 A1',
    'loss':
        'C5 D5 D4 C4;G5 G6 F6 F7;F4 G4 G5 F5 F4;F2;B7 B6 B5;B4 B3 A3 A2 B2;'
        'D5 D4;A6 A7;G2 F2;E2 E1;G1 F1 F2;G4 G5;G7 F7;A3 A2 B2;F5 G5;A2 B2 B3;'
        'F1 G1;G4 F4;E1 F1;G2 G3;F1 F2;B2 B1;A1 A2;B2 A2 A1',
    'lastMove':
        'A6 A7;B2 B1;B7 B6 B5;B5 A5;A5 A6 B6;G6 F6;D4 C4;G4;C5 D5;D4;'
        'D2 C2 C1 B1;B6 A6;A4 D4 D5 A5 A4;B4 G4 G5 B5 B4;B4 G4 G5 B5 B4;'
        'B2 B3 B4 B5 B6;F4;B2;G2 G1;E1 G1 G2 E2 E1;F2;A1 A2 A3 A4;B4 B3;B7',
    'withoutDiamond':
        'D4 C4 C5 D5;F6 F7;G2 G1;F2;F1;G2 F2 E2 E1 F1;F2',
    'goalOrder':
        'A6 A7;B2 B1;B7 B6 B5;B5 A5;A5 A6 B6;G6 F6;D4 C4;G4;C5 D5;D4;'
        'D2 C2 C1 B1;B6 A6;A4 D4 D5 A5 A4;B4 G4 G5 B5 B4;B4 G4 G5 B5 B4;'
        'B2 B3 B4 B5 B6;F4;B6',
    'reverseGoalOrder':
        'C4 C5 D5;G6;F2 G2;F4 F5;A4 B4;F4;A3 A2 B2 B1 A1;E2;A3',
  },
  '104': {
    'clear':
        'D3;E1 D1 C1;B3;C1 C2 B2 B3 A3;B2;F2 G2 G6 F6 F2;B3;H3 H4 G4 G5;'
        'D3 C3 C2 C1;A3 A2 B2 C2;B1 B2 A2 A3;C2;G5;C3',
    'alternate':
        'D3;E2 F2 G2 G3;B3;B4 B3 A3;D1 C1 B1 B2 A2;C2 B2 B3;D6;A2 D2 D3 A3 A2;'
        'E6 D6;A3;C2 B2;G6;G3 G2 F2 F1;F2;E2 D2 C2 C1;C2;D1 D2 C2 B2;B2',
    'recovery':
        'B2 C2 C3;D6;B3;C4 C3 C2 B2;F2 F1 E1 D1;E1 D1 C1 B1;D3 D2 D1 C1;C1;'
        'C2 C3 C4 B4;E2 E3 D3 C3;B4;A3 A2 B2 B1;B6',
    'loss':
        'A5 B5;E3 E2;F6 G6;F3 G3 H3;B3 C3 C2;A3 A2;C2 C3;E2 E1;B6;E2 E1;E1 E2;'
        'F6 G6;G7 G6 G5;G4;E5;G7;G7 G6;F6 F5;C5 B5;G2 H2;F4 F5;G4 H4',
    'lastMove':
        'D3;E2 F2 G2 G3;B3;C3 B3 A3;B3 B2 C2;G3;A2 B2 B1;H3 G3 G2 G1;D6;'
        'C1 C2 C3 B3;B3;B1 C1;A3 B3;B6;D2 D1 C1 B1;C1;F1;E2 E3;D3 D2;'
        'C2 C3 C4 B4;D1 D2 E2 E1;D1 E1 E2 D2 D1',
    'withoutDiamond':
        'D6;B6;C2;A2;A2;B7;F3 H3 H5 F5 F3;F1 E1 E2 F2;F2;C3 C2 C1 B1;H3 G3 F3;'
        'B1;G2;H2 H3 H4 G4;G4;C1 D1 E1 F1;C3 C2 D2 D1;D2',
    'goalOrder':
        'D3;E2 F2 G2 G3;B3;C3 B3 A3;B3 B2 C2;G3;A2 B2 B1;H3 G3 G2 G1;D6;'
        'C1 C2 C3 B3;B3;B1 C1;A3 B3;B6;D2 D1 C1 B1;C1;G4',
    'reverseGoalOrder':
        'D6;B6;C2;A2;A2;B7;F3 H3 H5 F5 F3;E3 E2 E1 F1;D1 E1 E2;A4 A3 A2 B2;B2;'
        'G3 H3 H4 G4;G4;H2 H3 G3 F3;F3;E1 D1 C1 B1;D3 D2 D1 C1;F2 F3 E3 D3;B1',
  },
  '105': {
    'clear':
        'D3;B2 C2 C3;A3 B3 B2;A1 B1;C4;C3;B4;A2 B2 B3;A1 B1;C4 B4 A4;A1 A2 B2;'
        'B2;A2 A3 B3;B5;A4 B4 B3;A3',
    'alternate':
        'C3;E3 E4;C2 B2;D3 C3;A3 B3 B2;A1 B1;B3;D5 E5;E2 D2;D3;B1 B2 A2;'
        'D3 D4 C4;B1;A2 B2;B1 A1;A2 D2 D4 A4 A2;C2 B2 B3;B3;A3 A4 B4;A1 B1 B2;'
        'D5;B2 A2 A1;A2;B1 A1 A2;A2',
    'recovery':
        'B3 B4;D3;B3 C3 C4;D2;D4 D3 D2;D2 D3 D4;D4 D5;A2 B2 B3;C2;C3 C2 B2 B3;'
        'C3;B1 B2 B3;E2 E3 D3;B3;D3;D3 D2 C2;D5 D4 D3;E2 E3 D3;D3',
    'loss':
        'E5 D5;B5 B6;B6 B5;A3 B3;E3 E4;E2 E3;B3 B2;B2 B3;D5;C2 C3 D3;D5 E5;'
        'D3 D2 C2;E2 E3 D3;A1 B1;B3 B2;B5 B6;C2 D2 E2 E3;A4 B4;B4 B3;A1 A2;C3;'
        'A2 A1;D5;C6;A1 A2',
    'lastMove':
        'D3;C3 C2 B2;A4 A3 B3 B2;C3;B2 C2;B1 B2 A2;C2 B2 B1;A4;A1 B1;A3 A2 B2;'
        'C3;B3;A1 A2 B2;A4 A3 B3;C5;A1 A2 A3;B1 B2 A2;E3 D3 C3;C3 B3 B2;'
        'D2 C2 B2;E2 D2 C2;E3 E2 D2;E5 D5 D4 C4;D3 E3 E4;B4',
    'withoutDiamond':
        'B3 B4;D3;B3 C3 C4;D2;D4 D3 D2;D2 D3 D4;D4 D5;A2 B2 B3;C2;C3 C2 B2 B3;'
        'C3;B1 B2 B3;E2 E3 D3;D3;B3;B2 A2 A1;A2',
    'goalOrder':
        'D3;B2 C2 C3;A3 B3 B2;A1 B1;C4;C3;B4;A2 B2 B3;A1 B1;C4 B4 A4;A1 A2 B2;'
        'B2;A2 A3 B3;B5;A4 B4 B3;A3',
    'reverseGoalOrder':
        'B3 B4;D3;B3 C3 C4;D2;D4 D3 D2;D2 D3 D4;D4 D5;A2 B2 B3;C2;C3 C2 B2 B3;'
        'C3;B1 B2 B3;E2 E3 D3;B3;D3;D3 D2 C2;C4 D4 D3;D4',
  },
  '106': {
    'clear':
        'A3 B3 C3 C4 D4;D5;C3 D3 D6 C6 C3;E1;B2 B3;C2 B2 A2 A3 B3;B3;'
        'A3 B3 C3 C2 B2;G1 G2 F2 E2;B3;D6 D5 D4 D3 C3;C3;D2 F2 F4 D4 D2',
    'alternate':
        'A3 B3 C3 C4 D4;D5;F2 G2;F1 F2;D2;E2 F2 F1;B3 C3;G1 F1;F2;'
        'E3 E2 E1 F1 G1;G1;G3 G2 G1 F1 E1;E1;D4 D3 D2 E2 E3;E3;D6 D5 D4 D3 E3;'
        'E3',
    'recovery':
        'D5;B3 C3 C2 D2;F1 G1;F1 G1;D6 D5 C5 C4 D4;D4;D2 E2 E1 F1 F2;F2;G3;D2;'
        'D4;C2 D2 E2 E1 F1;F1;F1 F2 F3 F4 F5;F5',
    'loss':
        'A3 B3 C3 C4 D4;G1 F1 E1;C2 B2;E1 E2;C5 B5;C4 C3;B5 C5;F5 E5 E4;'
        'A2 B2 C2;A3 A2 A1;A3;A3 A2;A1 A2;A1 A2;C2;D2 C2 B2;B1 A1;E1 F1;A1 A2;'
        'C3;F2 F1 E1;D5;C4 D4 D5 D6 D7;D4 D5;D7;G2 F2;G4 G5;E1 E2;C7 D7;C7 D7;'
        'B3 C3',
    'lastMove':
        'C5 B5;F1 E1;F5 E5 E4;C3 B3;A3 B3 C3 C4 D4;B3 C3 C4;D4;C3 C2;C3 C2;'
        'B5 C5;C3 B3 B2;D2 D3 D4 C4 C5;C5;D5 C5 C6;F2;B5;D2 C2 B2 B1 A1;A1;'
        'A3 A2 A1 B1 B2;B2;B1 A1 A2 A3 B3;B3;E2;F4 G4;G4 F4;D2;A2 D2 D3 A3 A2;'
        'C4 G4 G5 C5 C4;D6;C6;F4',
    'withoutDiamond':
        'B2 C2;F2;F1 G1 G2;F1 G1 G2;G3 G2;G1 G2;G3 G2 G1;A3 B3 C3 C4 D4;D5;'
        'D2 D3 D4 E4 E5;E5;B2 C2 C3 D3 D4;D4;D2 E2 E1 F1 G1;G1;G1 F1 E1 E2 D2;'
        'E4;D4',
    'goalOrder':
        'B2 C2;F2;F1 G1 G2;F1 G1 G2;G3 G2;G1 G2;G3 G2 G1;A3 B3 C3 C4 D4;D5;'
        'D2 D3 D4 E4 E5;E5;B2 C2 C3 D3 D4;D4;D2 E2 E1 F1 G1;G1;G1 F1 E1 E2 D2;'
        'E4;D4',
    'reverseGoalOrder':
        'A3 B3 C3 C4 D4;D5;F2 G2;F1 F2;D2;F1 F2 E2;B3 C3;C4 D4 D6 C6 C4;'
        'F4 E4 D4 D3 D2;D4;F2;B1 A1 A2 A3 B3;B3;E1;B5;C5;A3 A2 B2 B1 A1;A3;'
        'C7 C6 C5 C4 C3;C4 D4 D5 D6 C6;A2 A3 B3 C3 C2;C6',
  },
  '107': {
    'clear':
        'E4;A4 B4 B5 A5 A4;C2 B2 B3 A3;F2 F3 F4;D7 D6 D5 E5;E5 E6 D6;D6;'
        'C5 D5 D6 E6 E5 E4 E3;E6;D5 E5 E4 E3 F3 F2 F1;C2;A1 A2 B2;B2;F3',
    'alternate':
        'D6 D5 C5;E4;B3;D5;B3 B2 A2;F3 F2;B3 B2;E3;E1;D2;D2;B2 F2 F5 B5 B2;'
        'A1 A2 B2 C2 D2 D3 C3;C3;D6 D5 E5;F1 F2 E2 E3 D3 D2 C2;C2',
    'recovery':
        'E4;B2;E3;E1;D2;D3;F1 F2 F3;A5 B5 B4 B3 A3;F1 F2 F3;C5 C6;C5 C6;C6 C5;'
        'F3;D3 E3 F3 F2 E2 E1 F1;F3;E1 F1 F2 F3 E3 E2 D2;D2',
    'loss':
        'C5 D5 D6 C6;B3;E4;E3;F1 F2;F5 F6;A3 A4;B5 B4;A3 A4;E1 E2;B1 A1;D7 D6;'
        'E1 F1;F3 E3;F6 F5;A4 A5;D7 D6;A4 B4;A5 A4;B1 B2;A1 A2;E2 E1;E1 E2;'
        'F2 E2 E3;A1 B1;A4;A5 B5;A2 B2;B1 A1;E1 E2;A4 A3',
    'lastMove':
        'E4;C5 C6;C5 C6 C7;C7 C6 C5;C7 C6 C5;B2;A4 A5 B5 B4 B3 A3 A2;A5;E3;E1;'
        'D2;C6;B2 C2 D2 E2 E3 D3 C3;A1 B1 B3 A3 A1;B6;A2;D7;B1 B2 A2 A3 B3;A1;'
        'B3 B2 A2 A1 B1;A5 A4 A3 A2 A1;D3 E3 F3;F3;F2 E2 D2 D3 E3 F3 F4;D3;'
        'C3 D3 D2 C2;E1 F2 E3 D2 E1;E4 E3 D3 C3 B3 A3;F2 E2 E3 D3 C3 C2 B2;'
        'A2 D2 D3 A3 A2;C7',
    'withoutDiamond':
        'E4;B2;E3;E1;D2;D3;F1 F2 F3;A5 B5 B4 B3 A3;F1 F2 F3;C6 C5;C6 C5;C6 C5;'
        'F3;D3 E3 F3 F2 E2 E1 F1;F3;E3 F3 F2 F1 E1 E2 D2;D2',
    'goalOrder':
        'C5 C6 D6 D5;E4;F1 F2 F3;F1 F2 F3;E3;B2;B5 A5 A4 B4 B3 A3 A2;A5;C3;C3;'
        'A1 A2 B2 C2 D2 E2 F2;F2',
    'reverseGoalOrder':
        'E4;B2;E3;E1;D2;D3;F1 F2 F3;A5 B5 B4 B3 A3;F1 F2 F3;C6 C5;C6 C5;C5 C6;'
        'A2 C2 C3 A3 A2;B1 A1 A2 A3 B3 B4 A4;A4;B3;F6 E6 E5;'
        'E1 E2 E3 D3 D2 C2 C3;C3',
  },
  '108': {
    'clear':
        'E4 E5 F5;C3 B3;D6;C1 D1 D2;C4;D2;F3 F2 E2 D2 D1;D6 G6 G7 D7 D6;'
        'E1 D1 D2 C2 B2;E4 E3 D3 C3 C4;C4;E4 E3 D3 C3 C2;B3',
    'alternate':
        'E5 F5;B3 C3;D6;E1 D1 D2;C1 D1;C1 D1;C4;C1 D1 D2 D3 C3;B2;'
        'B2 C2 D2 D1 C1;C2;C4 D4 D5 D6 C6;C6;C1 C2 C3 C4 C5;D7 D6 D5 D4 C4;C4',
    'recovery':
        'E4 E5 F5;C3 B3;D6;C1 D1 D2;C4;D2;F3 F2 E2 D2 D1;D6 G6 G7 D7 D6;'
        'E1 D1 D2 C2 B2;E4 E3 D3 C3 C4;C4;E4 E3 D3 C3 C2;B3',
    'loss':
        'C3 B3;E3 F3;G5 G6;D7 C7;B5 C5;E5 E6;E1 E2;E5 E4;E1 D1 D2;E2 E1;C5;'
        'B5 C5;E3 F3;E2 E1;E2 E3 F3;D1 E1;G3 G4;D2 D1;G4 G3;E1 E2;B3 C3;F5;'
        'D2 D1;F6 F5;E5;E7 E6',
    'lastMove':
        'E4 E5 F5;C3 B3;D6;C1 D1 D2;C4;D2;F3 F2 E2 E1 D1;D1;F4 F3 E3 D3 C3;C3;'
        'D7 D6 D5 C5 C6;C6;B2 C2 D2 D1 C1;D6;B2;B2 E2 E5 B5 B2;D2 C2 B2 B3 B4;'
        'C1;D1 E2 D3 C2 D1;D1 E2 D3 C2 D1;C2 C1 D1 D2;F2 E2 D2 D1 C1;'
        'D1 E1 E2 D2 D1;A4 A3 B3;G5 G6;B4',
    'withoutDiamond':
        'E4 E5 F5;B3 C3;D6;E1 D1 D2;C1 D1;C4;E3 D3 D2 C2 C3;B2;D3 D4 D5 C5 C6;'
        'C6;D2 D3 C3 C4 C5;C5;C3 C4 C5 C6 C7;C7',
    'goalOrder':
        'E4 E5 F5;C3 B3;D6;C1 D1 D2;C4;C2 C1;F2;D5 G5 G7 D7 D5;E5 E6;'
        'E5 E4 D4 C4 B4;B4;C4;D2 D3 C3 B3 A3;A3;E1 E2 D2 D1 C1;D1;'
        'D4 D3 D2 D1 C1;C1',
    'reverseGoalOrder':
        'E5 F5;B3 C3;D6;E1 D1 D2;C1 D1;C1 D1;C4;C1 D1 D2 D3 C3;B2;'
        'B2 C2 D2 D1 C1;C2;C4 D4 D5 D6 C6;C6;C1 C2 C3 C4 C5;D7 D6 D5 D4 C4;C4',
    'withPopess':
        'E4 E5 F5;B3 C3;D6;E1 D1 D2;C1 D1;F6;E3 G3 G4 E4 E3;E4 E3 D3 C3 B3;B3;'
        'C3 B3 A3 A4 B4;B4;D6 G6 G7 D7 D6;C2 D2 D3 E3 F3;F5 E5 E6 D6 C6;'
        'D2 D3 E3 E2 F2;F4',
    'withoutPopess':
        'E4 E5 F5;C3 B3;D6;C1 D1 D2;C4;C2 C1;F2;D5 G5 G7 D7 D5;E5 E6;'
        'E5 E4 D4 C4 B4;B4;C4;D2 D3 C3 B3 A3;A3;E1 E2 D2 D1 C1;D1;'
        'D4 D3 D2 D1 C1;C1',
  },
  '109': {
    'clear':
        'D5;D2 E2 F2;D2 E2;E5;H2 H3 G3 F3 F2;F3;D2 D3 D4 D5 D6;B6;F6',
    'alternate':
        'E5;F2 F1;F1 F2;D4 D5 D6;F2 F3;F3 E3 E4 E5 D5;D5;G3 G2 F2 F1 G1;G3;B6;'
        'C5;B3;E3;D2',
    'recovery':
        'D5;G2 G1 F1;F3 F2 E2 D2;E5;G7 F7 F6 E6 D6;D3 E3;D3 E3 E2 F2 G2;G2;B6;'
        'G6;A2 E2 E3 A3 A2;G2;G1 H1 H2 G2 G1;F5',
    'loss':
        'E5;H3 H2;D4 D5;G1 G2;A2 A1;A1 A2;A3 B3;E3 E2;C3 B3;D4 D3;A2 A3;H5 H6;'
        'D4 D5;C7 C6',
    'lastMove':
        'E5;F2 F1;F1 F2;F1 F2;C1 B1;A1 B1;E6;E3 E4 E5 E6 D6;F6;H7 G7 G6 F6 F5;'
        'H3 H2 G2 F2 F1;G6 H7 G8 F7 G6;H3;E3',
    'withoutDiamond':
        'D5;F3 F2 E2 D2;F2;E5;B3;G4;H2 H1 G1 G2 F2;C3 D3 D4 D5 D6;D6;F5',
    'goalOrder':
        'D5;F3 F2 E2 D2;F2;E5;B3;G4;G1 H1 H2 G2 F2;C3 D3 D4 D5 D6;F3;'
        'G3 H3 H4 G4 G3;A2;A3;A5',
    'reverseGoalOrder':
        'E5;F2 F1;F1 F2;F1 F2;C1 B1;A1 B1;E6;E3 E4 E5 E6 D6;F6;H7 G7 G6 F6 F5;'
        'H3 H2 G2 F2 F1;G6 H7 G8 F7 G6;H3;E3',
  },
  '110': {
    'clear':
        'B3 B2 C2;C3;C3 C4 C5;E3;C5;A4 B4 B3 B2 C2 C1;A3 B3 B4;D4;C3 B3 B2;B3;'
        'D2;D2;C3 B3 A3;C3',
    'alternate':
        'C3;C4;B2 B3 B4;E3;D2;A4 B4;D2;E3 D3 C3;D3;B3 B4 A4;B5 B4 B3;A4;B5;'
        'B2 B3;A3 A4 B4;B4;C2;B2;C4 B4 B3;A3',
    'recovery':
        'D5 C5;B2 B3 C3;C4;D3 D2;C2 C1;E3;D2;C5 C4 B4;B4;C3;D2 D1 C1;D2;C3 C4;'
        'B2 B3 B4;C1 C2;B4;C5 B5 B4;D2 D1 C1;B2;B5;D5 D4;D2',
    'loss':
        'C3;D3 D2;D2 D3;D5 C5;C2 C1;D2 D3;C1 C2;D2 D3;E3;D2 C2;E3 E2;D2 C2;'
        'C2 B2;F3 E3;E3 E2;C5 D5;D3 E3;D5;C5;B3 B2;E2 D2;E3 E4 E5 D5;E3 E2;'
        'C4 C5;E3 E2;C1 C2;B2 B3',
    'lastMove':
        'D5 C5;B4 B3 C3;C3;B5;C1 C2 B2 B3;E3;D2;D4;C2 C3;D5;B2 C2;D3 D4 C4;C4;'
        'C5;C2 C3;C3 D3 D4;D2;D2 D1 C1;D2;C1 C2 B2;C4;D1 C1 C2;C1 D2 C3 B2 C1;'
        'B3 A3 A4;C3 B3 A3;D2 C2 B2;A4',
    'withoutDiamond':
        'D3 D2;E3;C3;C4;D2;D5 D4 C4;E2 E3 D3;E5 E4 E3;C4;D2;B3 F3 F4 B4 B3;C3;'
        'D6 D7 C7;C7;B5;D2 D3 C3;C4',
    'goalOrder':
        'B3 B2 C2;C3;C3 C4 C5;E3;C5;A4 B4 B3 B2 C2 C1;A3 B3 B4;D4;C3 B3 B2;B3;'
        'C5;D4;D6 D7 C7;C3 B3 A3;C7;C1 C2 B2;A3',
    'reverseGoalOrder':
        'D3 D2;E3;C3;C4;D2;D5 D4 C4;E2 E3 D3;E5 E4 E3;C4;D2;B3 F3 F4 B4 B3;C3;'
        'D6 D7 C7;C7;B5;D2 D3 C3;C4',
  },
  '111': {
    'clear':
        'D4;D2;D4;C1 C2 D2 E2;F2 F1;F2 F1;D3 D2 C2;C5;A4 A5 B5;B1 A1;A4 A3 A2;'
        'A3 D3 D5 A5 A3;F2 F3 G3;E3 E2 F2;F3 E3 E2;G1 F1 E1;G2 G1 F1;E1',
    'alternate':
        'A2 D2 D5 A5 A2;D5;F3 F2;C5;G1 F1 F2;E1 F1 G1;E1 F1 G1;D2 C2 B2;'
        'A4 A3 B3;A4 B4 B6 A6 A4;E5 F5 F6;A4 B4 B5;A6',
    'recovery':
        'A2 D2 D5 A5 A2;D5;F2 F3;C5;G1 F1 F2;G1 F1 E1;G1 F1;G6 F6 F5;F1 F2;'
        'A4 B4 B3;A4 A3 B3;B4;C4 C3;C5 C4 B4;D3 C3 C2;A1 B1 C1;B2 B1 A1;'
        'A3 A2 B2;B1 A1 A2;B4',
    'loss':
        'A2 B2;A2 D2 D5 A5 A2;F3 E3;A1 A2;E3 E2;A3 B3;D3 D2;A5;C2 C1;A2 A3;'
        'A4 A3;A6 B6;C2 D2;D2 C2;F6;A1 A2;A2 A3;A1 A2;B5 B4;F1;F2 G2;F1 E1;'
        'G1 G2;G2 G3;G2 F2;A3 A2 A1;E2 E1;B4 B5;F6 F5',
    'lastMove':
        'D4;A1 A2 A3 A4 A5 B5;B5;F3 F2;F1 E1;E1 F1;C1 B1 A1;A6;F1 E1;E1 F1;'
        'E2 E3 E4;F3 E3 E2;B1 C1;C2;A6;A5 A4 B4;B3;C4;B3 A3 A4;A3 A2 A1;'
        'B1 A1 A2;B1;C4 B4 B3;B2 C2 C1;C3 B3 B2;C2 B2 B1;E1 E2 D2;'
        'E1 F1 F2 E2 E1;B3',
    'withoutDiamond':
        'D4;D2;D4;C1 C2 D2 E2;F1 F2;D3 D2 C2;C5;A4 A5 B5;A4 A3 A2;C2 B2 A2;A2;'
        'A4;B5;A1 B1',
    'goalOrder':
        'D4;D2;D4;C1 C2 D2 E2;F2 F1;A4 A5 B5;A2 A1;C5;A5 B5 C5;A3 A2 A1;'
        'A2 B2 B1;A3;B1 C1;B1;A1 A2',
    'reverseGoalOrder':
        'A2 B2;A2 D2 D5 A5 A2;C2;F1 F2;F2 F3 G3;G3 F3 F2;G1 F1 F2 F3;C2;B2;C2;'
        'B2;A5;A2 A3 A4;B3 A3 A2;C4;G1 G2;G2 G1;G2 G1;A3;B5 A5 A6;B2 A2 A1;A6;'
        'C3 B3 A3;B3 B2 B1;C3 C2 B2;D3 C3 C2;D2 C2 C1;C3',
    'otherFiring':
        'A2 D2 D5 A5 A2;D5;F3 F2;C5;G1 F1 F2;G1 F1 E1;E1 F1 G1;G6 F6 F5;F1 F2;'
        'D2 C2 B2;A2 A3 B3;B3;C4 C3;B3 A3 A4;A5',
    'withEmperor':
        'D4;D2;D4;C1 C2 D2 E2;F2 F1;A4 A5 B5;A2 A1;C5;A5 B5 C5;A3 A2 A1;'
        'A2 B2 B1;A3;B1 C1;B1;A1 A2',
    'withoutEmperor':
        'A2 B2;A2 D2 D5 A5 A2;C2;F1 F2;F2 F3 G3;G3 F3 F2;G1 F1 F2 F3;C2;B2;C2;'
        'B2;A5;A2 A3 A4;B3 A3 A2;C4;G1 G2;G2 G1;G2 G1;A3;B5 A5 A6;B2 A2 A1;A6;'
        'C3 B3 A3;B3 B2 B1;C3 C2 B2;D3 C3 C2;D2 C2 C1;C3',
  },
  '112': {
    'clear':
        'E4;F1 E1 D1;D5;E2 D2;D1;C1 B1;B1 C1;B6 B5 C5;F1;B6;A6 B6 C6;A4 A3 A2;'
        'C3 B3 A3;A4',
    'alternate':
        'E4;F4 F3;F1 E1;D5;B6 B5 C5;F5 F4 F3;B6;F1 F2 E2 D2;E4 F4 F3;F4;D1;D2;'
        'C2 C3 B3;B3',
    'recovery':
        'B3;A3 B3 C3;D1;B2 B1;B2;B1 B2 C2;C1 C2;B3 C3;C1;C2;B1 B2 C2;D2 D3 C3;'
        'B3;D1 D2 C2;E3 E2 D2;D1 E1 E2;F1 E1 D1;C2',
    'loss':
        'B5 B6;F5 F6;F4 F5 E5 D5;D2;E4;E6 F6;B6;E2 F2 F1;E2;A3 A4;F1 F2;'
        'E2 F2 F3;E4;A2 B2 B1;F5 F6;D2 D3 C3;E2 E1;D3 D4;E3 D3 D2;D1 D2;D1 D2;'
        'E3 E2;E3 E2;D2 E2;E2 D2',
    'lastMove':
        'E4;F4 F3;E1 F1;E1 F1;D5;F2 E2;F2;E4 E3 F3;F3;F1 F2;D6 D5 C5;E1 E2 D2;'
        'E3;D5 D4 E4;D6 D5 C5;C3;C1 C2 B2;D3 D2 C2;E2 E1 D1;F1 F2 E2;F4 F3 F2;'
        'F6 E6;F1 F2 F3;E1 E2 F2;D2',
    'withoutDiamond':
        'E4;E1 F1;D5;D2 E2;D1;D2;E1 D1;D6 D5 C5;F1;C1 C2 B2;D2 C2 B2;A3 B3 C3;'
        'B3;C3 B3 A3;D1 C1 B1;D2 D1 C1;C3 D3 D2;B1',
    'goalOrder':
        'B2 C2 C3;E4;F1 E1 D1;D5;D1 D2 C2;D4;C1 B1;C6;B2 C2 C3;D4 D5 D6;B2;'
        'E5 E4 D4;B2;D2;F3 E3 E2;B3 B2 C2;A3 A2 B2;E1',
    'reverseGoalOrder':
        'E4;B3;C1 B1;B1 C1;C1 B1;E2 F2 F1;E2 F2 F1;E2 F2;B6 B5 C5;A2 A3 B3;F2;'
        'A4 A5 A6;B5 B6 C6;C6;B5',
    'withEmperor':
        'E4;B3;C1 B1;B1 C1;C1 B1;E2 F2 F1;E2 F2 F1;E2 F2;B6 B5 C5;A2 A3 B3;F2;'
        'A4 A5 A6;B5 B6 C6;C6;B5',
    'withoutEmperor':
        'B2 C2 C3;E4;F1 E1 D1;D5;D1 D2 C2;D4;C1 B1;C6;B2 C2 C3;D4 D5 D6;B2;'
        'E5 E4 D4;B2;D2;F3 E3 E2;B3 B2 C2;A3 A2 B2;E1',
  },
  '113': {
    'clear':
        'C2;E2 D2 D1 C1 C2;B2 B1 A1;C2;A1 A2 B2;D2 C2;C4 C3 D3 E3 E2;E3;C5 B5',
    'alternate':
        'F4;C5;G1 G2;C3 C2;C7;C2 D2 E2 E3 F3;F3;F3;G3;F4;E4 D4 D5 D6 C6;C6',
    'recovery':
        'C2;D2 D1;B5 C5;B1 A1;D4 D3 D2 C2 C3;B2 C2;C4;B4 C4 C5;C4 D4 D3 D2 E2;'
        'E2;E4',
    'loss':
        'C2;D3 D2 E2;B2 B1 A1;E3 E2 D2;D1 D2 C2;C3;G1 G2;D7 D6 C6;D3 E3 E2 F2;'
        'G3 F3;F2 E2;E3 F3 G3 G2;E2 D2;D2 C2;E4 E3;F3 F2;F7 E7;E3 E4 D4;E4 E3;'
        'D1 D2 C2;D7 D6;E2 F2;D1 D2;D2 D1',
    'lastMove':
        'F4;B7 C7 D7;A2 B2 C2 C1 D1;B2 C2 C1;A5 B5 B6 B7;C2 C1 B1;B5 B4;E3 E2;'
        'G2 G1;C7;D3;C1 D1 D2 E2;D5 D4;C2;F3;E2 F2;C3;C2 D2 D3 D4 C4;C4;A1;C3;'
        'C2 D2 D7 C7 C2;D2 F2 F3 D3 D2;D4',
    'withoutDiamond':
        'C2;E2 D2 D1 C1 C2;B2 B1 A1;C2;A1 A2 B2;D2 C2;C4 C3 D3 E3 E2;E3;C5 B5',
    'goalOrder':
        'F4;C7 B7 B6 C6;D6;C3 C2;C3 C2 C1 B1;E4 E3 E2 F2 F3;G1 G2 F2;D5;F4;'
        'D3 D4 D5 D6 E6;F2 E2 E3 E4 D4;E6',
    'reverseGoalOrder':
        'C2;E2 D2 D1 C1 C2;B2 B1 A1;C2;A1 A2 B2;D2 C2;C4 C3 D3 E3 E2;E3;C5 B5',
    'withEmperor':
        'C2;B5 C5;G1 G2;D1 E2 D3 C2 D1;E3 D3 D2 C2 C3;D2 D3 C3;C1 D1;C4;'
        'G3 F3 E3 E2 F2;F3',
    'withoutEmperor':
        'F4;C7 B7 B6 C6;D6;C3 C2;C3 C2 C1 B1;E4 E3 E2 F2 F3;G1 G2 F2;D5;F4;'
        'D3 D4 D5 D6 E6;F2 E2 E3 E4 D4;E6',
  },
  '114': {
    'clear':
        'B3;E1 D1 C1 C2 C3 B3 A3;D1 D2 D3;H4 G4 G5;A3;D3;A4 B4;B2 B3;F5;E1;'
        'G7 F7;F3 F2 G2 G3;H3 G3 G2 F2 F1 E1 D1;D1;F2',
    'alternate':
        'B3;E1 D1 C1 C2 C3 B3 A3;A3;C2 C3;E6 F6 F7;E2;E4;F7;F4 F3;'
        'F2 E2 E3 E4 E5 F5 G5;G5',
    'recovery':
        'B3;E1 D1 C1 C2 C3 B3 A3;A3;C2 C3;E6 F6 F7;E2;E4;F7;F3 F4;'
        'F2 E2 E3 E4 E5 F5 G5;G5',
    'loss':
        'B5 C5 D5 E5;E6 F6 F7 G7 H7;G3;E1 E2;C6;G3 G4;E5 F5;C6 C7;B7 B8;A4 A3;'
        'H4 H3;A4 A3;E6 D6;G5 H5;D2 D3;C6 D6;A3 A4;D2 E2;E2 E1;D6 E6;E2 D2;'
        'D6 D5;F7;F5 E5;E1 F1 F2;E1 F1;E5 D5;D5 D6;C2 C1;H3 H4;H3 H4;C1 D1',
    'lastMove':
        'B5 C5 D5 E5;F5;B3 A3;B4;F1 F2;H4 H5 G5;C1 C2 D2;F3;G2 F2;E2;C3 B3 B4;'
        'D3 D2 C2;G3 H3;A4;B3 B4;F6 F5 E5 E4 E3 E2 E1;E5;B4 B3;C5;'
        'E4 F4 F3 E3 E2 D2 C2;B2 B3 A3 A4 A5 B5 C5;D2 G2 G3 D3 D2;'
        'D3 D2 D1 E1 E2;F4 F3 E3 E4 E5;E1;E3 E4 E5 E6 F6 F5 F4;E2 D2 C2 B2;'
        'F2 F3 E3 D3 D2 D1 C1;F2;E1 D1 D2 D3 E3;G7 H7 H8;C5',
    'withoutDiamond':
        'B5 C5 D5;B4;B2 B3 C3 D3;B3 C3 C2;H8 H7 G7 F7 F6 E6;C3 C2;'
        'H4 H3 G3 F3 E3 E2 E1;E3;G2 F2 F1 E1 D1 C1 C2;F7;C3',
    'goalOrder':
        'B5 C5 D5 E5;F5;B3 A3;B4;F1 F2;H4 H5 G5;C1 C2 D2;F3;G2 F2;E2;C3 B3 B4;'
        'D3 D2 C2;G3 H3;A4;B4 B3;F6 F5 E5 E4 E3 E2 E1;C1 E1 E3 C3 C1;E4;'
        'E4 E3 E2 D2 D3 C3 B3;B3',
    'reverseGoalOrder':
        'B5 C5 D5;B4;B2 B3 C3 D3;B3 C3 C2;H8 H7 G7 F7 F6 E6;C3 C2;'
        'H4 H3 G3 F3 E3 E2 E1;E3;G2 F2 F1 E1 D1 C1 C2;C3;A3;E3 E4 E5;E3',
    'withEmperor':
        'B5 C5 D5;B4;B2 B3 C3 D3;B3 C3 C2;F6 F7 G7 H7 H8;C3 C2;'
        'E1 E2 E3 F3 G3 H3 H4;H4;E2 F3 E4 D3 E2;F2;F4;F7;G2;'
        'G2 G3 F3 F4 F5 G5 G6;G6',
    'withPopess':
        'B5 C5 D5;B4;B2 B3 C3 D3;B3 C3 C2;F6 F7 G7 H7 H8;F7;F5;C2 C3;C3 C2;'
        'E3 H3 H5 E5 E3;G2 F2 E2 D2 D3 E3 E4;E4;E2 E1 D1 C1 C2 C3 B3;B3',
    'withoutEmperor':
        'F5;G3;C6;A5 A4;B4 A4 A3;C5;E1;B3;E2;E3;E3;E3 H3 H4 E4 E3;C5;F4 E4;'
        'C1 C2 B2 B3 A3 A4 A5;A5;C5 B5;F4 G4 G7 F7 F4;E5 F5;E2;'
        'F1 F2 E2 E1 D1 D2 C2;C2',
    'withoutPopess':
        'B5 C5 D5;B4;B2 B3 C3 D3;B3 C3 C2;H8 H7 G7 F7 F6 E6;C3 C2;'
        'H4 H3 G3 F3 E3 E2 E1;E3;G2 F2 F1 E1 D1 C1 C2;C3;A3;E3 E4 E5;E3',
  },
  '115': {
    'clear':
        'D5 C5;E2;C2 D2 E2 E3;C5;C2;E3 E2 D2 C2;D3;D2 D1;B4;C1 D1 D2;'
        'E1 E2 E3 D3;F4 F3 E3;E3',
    'alternate':
        'C5 D5;B2;E2;D2 E2 E3;D2;E1 E2 E3 F3;E2;C2;B3 B2 B1;C5;D2;B3 B2 C2;'
        'A3 A2 B2 B3;B3;C2 C3 B3 A3;A3;E2 D2;E1 D1',
    'recovery':
        'C3;B3 C3;A2 B2;E4 F4;E1 E2 E3 E4;E3;E2 E1;E4 E3 D3 D2;E4;C5 D5;D1 C1;'
        'D1 C1;E2;C2;E2 E3 F3 F4;D3;A2 A3 B3 C3;C4',
    'loss':
        'E2;C1 B1;D2 E2 E1;E5 F5;D5 C5;C5 D5;F3 E3;C3;B3 C3;E3 F3;F3 F4;F4 E4;'
        'A2 A3;A2 A3;E4;F3 F2;E2 D2;E1 E2;A3 A2;D1;D2 E2;B3 A3;B3 A3;A3 A2;C3;'
        'E1 D1',
    'lastMove':
        'C3;C2 D2 E2 E3;E1 E2;C5 D5 E5;D5 C5;B1 C1 D1;E3 E2 D2 C2;C2;C1 C2 B2;'
        'C1 B1;D1 D2 E2 E3;E2;B1 C1;F3 F2 E2 E3;E4;B2 E2 E3 B3 B2;B2;D2 D1 C1;'
        'D1 D2 E2 E1;E3 E2;E1 E2 D2;E2;A2 D2 D3 A3 A2;B2 B3;B1;E4',
    'withoutDiamond':
        'C3;C2 D2 E2 E3;E1 E2 F2;E2 E1 D1 C1;F2 E2;D1 E1;E1 D1;E1 D1;D1 E1;'
        'D1 E1;E4;C3 B3;C2;E2 E1 D1 C1;E4;B3 B2 B1;C2 C3 D3 E3;A2 B2 B1 C1;E3;'
        'C1;A2',
    'goalOrder':
        'C3;C2 D2 E2 E3;E1 E2 F2;E2 E1 D1 C1;F2 E2;D1 E1;E1 D1;E1 D1;D1 E1;'
        'D1 E1;E4;C3 B3;C2;E2 E1 D1 C1;E4;B1 B2 B3;C2 C3 D3 E3;E1 D1 D2 C2;B3',
    'reverseGoalOrder':
        'C5 D5;B2;E2;D2 E2 E3;D2;E1 E2 E3 F3;E2;C2;C2 B2 B1;E2;D1 C1;C1 D1;'
        'E1 D1 C1;E1 E2 E3 E4;E3;E3 E2 D2 C2;B2',
    'withEmperor':
        'C3;C2 D2 E2 E3;E1 E2 F2;E2 E1 D1 C1;F2 E2;D1 E1;E1 D1;E1 D1;D1 E1;'
        'D1 E1;E4;C3 B3;C2;E2 E1 D1 C1;E4;B1 B2 B3;C2 C3 D3 E3;E1 D1 D2 C2;B3',
    'withoutEmperor':
        'C5 D5;B2;E2;D2 E2 E3;D2;E1 E2 E3 F3;E2;C2;C2 B2 B1;E2;D1 C1;C1 D1;'
        'E1 D1 C1;E1 E2 E3 E4;E3;E3 E2 D2 C2;B2',
  },
  '116': {
    'clear':
        'G3 G2 F2 F3 F4;D5 D6 C6;B2;F4;F4 F3 E3 E2 D2;D2;D4 D3 D2 E2 E3;E3;'
        'C4 D4 D3 D2 E2;F2 F3;A2 A1 B1 C1 C2;C2',
    'alternate':
        'C6 C5 D5;E5;C1 C2;D4;D4;C1 C2;C2;D2 C2 C3;C2;C2 D2 D3 C3 B3;'
        'D2 E2 E3 E4 F4;F4;B3;F3;F2 E2 D2 D3 D4;D4;C2 D2 E2 F2 G2;G2;G4;'
        'F4 F3 F2 G2 G3;G3',
    'recovery':
        'C5 D5 D6;E5;D4 D5 D6 E6 F6;E2 E3 E4 E5 D5;E3 E4 F4;D5;F6;E5 F5;C2 D2;'
        'F6 F5;F2 F3 G3 G4 F4;F4;E2 E3 E4 F4 F5;F5;D2;F5 F4 G4 G3 F3;'
        'G2 F2 E2 D2 C2;B1;C4',
    'loss':
        'C5 C6 D6 D5;B2;A1 B1 C1 C2;A1 B1;B1 A1;F3 F4;G3 F3;B6 A6;B6 A6;D7 D6;'
        'D7 D6 E6;A1 A2;E2 E3;A1 A2;E6;D2 C2;E5 E4;E6 E5;E6 E5;E6 E5 E4;E3 E2;'
        'E2 E3;D5 E5;E3 E2;E3 E2;E3 E4;E4 D4;E2 G2 G4 E4 E2;G3 G2;C2 C1 B1;'
        'E2 D2;D2 E2',
    'lastMove':
        'C5 D5 D6 C6;C1 B1;A1 B1 C1;C1 B1 A1;E5;B5 B4;D4;E2 D2 C2 C1 B1;B1;C4;'
        'A1 B1 C1 C2 B2;B2;E2 D2 D3 D4 D5;D2 E2 E3 E4 D4;B4 E4 E5 B5 B4;A2;E6;'
        'G2 F2 E2 D2 C2;C7;B1 C1 C2 B2 B3;D3 D2 C2 C1 B1;D3 E3 E2 D2 C2;'
        'C7 D7 D6 C6;D6 D5 D4 D3 C3;F3;D2 E2 E3 E4;E4 E5 E6;D7 D6 E6 E5 D5;G2;'
        'E2 D2;F5 F6 G6;B4',
    'withoutDiamond':
        'C5 C6 D6 D5;B2;A1 B1 C1 C2;A1 B1;B1 A1;G2 G3 F3 F4 F5;E4;'
        'D4 E4 F4 F5 F6;E5;F4 E4 E5 E6 F6;D2;F6;F3 F2 E2 D2 C2;C2;'
        'C1 C2 D2 D3 C3;C3',
    'goalOrder':
        'C6 C5 D5;E5;C1 C2;D4;D4;C1 C2;C2;D2 C2 C3;C2;C2 D2 D3 C3 B3;'
        'D2 E2 E3 E4 F4;F4;B3;F3;F2 E2 D2 D3 D4;D4;C2 D2 E2 F2 G2;G2;G4;'
        'F4 F3 F2 G2 G3;G3',
    'reverseGoalOrder':
        'C5 C6 D6 D5;B2;A1 B1 C1 C2;A1 B1;B1 A1;G2 G3 F3 F4 F5;E4;'
        'D4 E4 F4 F5 F6;F6;F2 F3 F4 F5 F6;E5 E4 E3 E2 F2;F2;D2;F6;'
        'C2 D2 E2 F2 F3;F3',
    'withEmperor':
        'C5 D5 D6 C6;C1 B1;A1 B1 C1;C1 B1 A1;E5;B5 B4;D4;E2 D2 C2 C1 B1;B1;D4;'
        'B3 C3 D3 D4 D5;D5;E6 D6 D5 C5 B5;B5;A2 B2 C2 C3 B3;B3;F4;'
        'C2 D2 E2 F2 G2;G2',
    'withoutEmperor':
        'C5 C6 D6 D5;B2;A1 B1 C1 C2;A1 B1;B1 A1;G2 G3 F3 F4 F5;E4;'
        'D4 E4 F4 F5 F6;F6;F2 F3 F4 F5 F6;E5 E4 E3 E2 F2;F2;D2;F6;'
        'C2 D2 E2 F2 F3;F3',
  },
  '117': {
    'clear': 'B3;F1 F2 E2;F6;F2',
    'alternate':
        'E5;E1 F1 F2 G2 G3;F1 E1;D7;B4;C6 D6 E6 E5 D5;D1 E1 E2 D2 C2 B2;C3',
    'recovery':
        'E5;E1 F1 F2 G2 G3;E2;F1 F2 E2 E3;B4;E6 E5 D5;D5;B5 B4 B3 C3 D3 D2;D3',
    'loss':
        'C7 B7;A5 A6;C2 C1;B3 A3;B7 B6;D6 E6;D2;B2 C2 C3;G3 G2',
    'lastMove':
        'E5;E1 F1 F2 G2 G3;E2;F1 F2 E2;C1 D1 E1 F1 F2 G2;C1;G4 F4 F5 G5;F2 F1;'
        'G4',
    'withoutDiamond': 'B3;F1 F2 E2;F6;F2',
    'goalOrder': 'B3;F1 F2 E2;F6;F2',
    'reverseGoalOrder':
        'E5;E1 F1 F2 G2 G3;E2;F1 F2 E2;C1 D1 E1 F1 F2 G2;G2',
    'withEmperor': 'B3;F1 F2 E2;F6;F2',
    'withEmpress': 'D2;B3;B5 C5;G4;C6 D6',
    'withoutEmperor':
        'E5;E1 F1 F2 G2 G3;E2;F1 F2 E2;C1 D1 E1 F1 F2 G2;G2',
    'withoutEmpress': 'B3;F1 F2 E2;F6;F2',
  },
  '118': {
    'clear':
        'D6;F2 G2 G1;F8 F7 E7 D7 D6;E3;D6;G1 H1;A3 A2 A1 B1 B2;B2;'
        'A2 A3 B3 B2 B1;B3;E4 E3 D3 C3 C2;E4 E5 E6 D6 D7;B5 B4;B3 H3 H6 B6 B3;'
        'A5 A4 A3 B3 B2;B3;C7 B7;E7;D8',
    'alternate':
        'F2;F2 G2 G1;F2 G2 G1 H1;B3;A1 B1;B1 A1;F6 E6;F6 E6;E6 F6;'
        'D4 E4 E5 E6 F6;F6;E4 E3 F3 F2 G2;D7;C3 D3 E3 F3 F2;F3;G1 G2 F2 F3 E3;'
        'D3;D4 G4 G6 D6 D4;E7 E6 F6 G6 G5;F2 H2 H4 F4 F2',
    'recovery':
        'D6;F2 G2 G1;F8 F7 E7 D7 D6;E3;D6;A3 A2 A1 B1 B2;B2;A3 B3 B4;'
        'H4 H3 H2 H1 G1;B5 B6;B1 B2 A2;E4;E3 H3 H6 E6 E3;A5 A4 A3 A2 B2;B2;G7',
    'loss':
        'D6;F2 G2 G1;F8 F7 E7 D7 D6;E3;E4 E5;G3 H3;A4 A5;A3 A4;H2 H1;D8 E8;'
        'E5 D5;G1 G2 H2;E4 E3;H3 H4;A2 A3;E6 D6;H1 H2;H2 G2;A3 A2;E3 E4;E4 E5;'
        'H2 H1;H1 H2 H3 H4;A2 A3;H4;E3 F3;G3 G2;H3 H2;G2 G1;E3 E4;A3 B3;A3 A2',
    'lastMove':
        'F2;G1 G2 F2;G1 G2;B3;B1 A1;F6 E6;F6 E6;E6 F6;F2 F3 E3;E3 E4 E5 E6 F6;'
        'D6;F4;G2 F2 F3 E3 D3;F2 F3 F4 E4 E3;G1 H1 H4 G4 G1;D3 C3 C2 B2 B1;'
        'F8 E8 E7 E6 F6;C3 D3 E3 E4 F4;B2;G6 G5;G5 G6;D8;C4;E7 E6 E5 E4;'
        'C8 C7 B7 B6;D5 E5 E6;E6;E5 E6 E7 E8;D8 D7 C7;D4 D5 E5 E4;E4;F6',
    'withoutDiamond':
        'F6 E6;D4;D5 D4;C3 D3;A2 B2 C2 C3 D3;D3;C8 C7 B7 B6 C6;C8;B3 C3 C2;'
        'D6 D5 D4 D3 C3;B4;D3 C3 C2 B2 B1;B2;C3 B3 A3 A2 B2;B3',
    'goalOrder':
        'D6;F2 G2 G1;F8 F7 E7 D7 D6;E3;D6;G1 H1;A3 A2 A1 B1 B2;B2;'
        'B3 A3 A2 B2 B1;B3;E4 E3 D3 C3 C2;E4 E5 E6 D6 D7;D7;C4;B6 B5;E7;D8;'
        'F7 F8;F2 G2',
    'reverseGoalOrder':
        'F6 E6;D4;D5 D4;C3 D3;A2 B2 C2 C3 D3;D3;C8 C7 B7 B6 C6;C8;B3 C3 C2;'
        'D6 D5 D4 D3 C3;E3;C4;C4 C3 C2 B2 B1;B2;F3 F4;F4 F3;E5;F2 F3 E3 D3 C3;'
        'C3',
    'withEmperor':
        'D6;F2 G2 G1;F8 F7 E7 D7 D6;E3;D6;A3 A2 A1 B1 B2;B2;A3 B3;'
        'H4 H3 H2 H1 G1;B4 B5;E4;E4 E5 E6 D6 D7;F3 F2;D7;H3;D3 D4 D5 D6 D7;D7',
    'withoutEmperor':
        'F6 E6;D4;D5 D4;C3 D3;A2 B2 C2 C3 D3;D3;C8 C7 B7 B6 C6;C8;B3 C3 C2;'
        'D6 D5 D4 D3 C3;E3;C4;C4 C3 C2 B2 B1;B2;F3 F4;F4 F3;E5;F2 F3 E3 D3 C3;'
        'C3',
  },
  '119': {
    'clear':
        'B5 C5 D5 E5;E3;A3 A2 B2;B2;C5 C4;B3 C3 C2;B5 B4 C4;C4;C4;B3;E5 F5;'
        'B4 B5 C5;A1 A2 B2;C5;B4;D4',
    'alternate':
        'B5 C5 D5 E5;B4 B5 C5;C4;D5 C5 B5;E3 E2 D2;D2;D2;B2 C2 D2;D2 C2 B2;'
        'B3 A3;A2 B2;B5;C2 B2 B3;B3;D3 D4 C4;C4;D5;C3;C2 D3 C4 B3 C2;'
        'E4 F5 E6 D5 E4;C3 B3 B2;C4 B4 B5;C3 B3 B2;B4',
    'recovery':
        'D2;E5 D5 C5 B5;B4 B5 C5;A2 B2 B3;C4;B5 B4 B3 B2 C2;C3 C2 B2;B4;E3;'
        'A1 A2 A3;A3;A3 A2 A1;A3;A3 A2 A1;B4 B3 B2;C2 C3 B3;E3 D3 C3;E3 E2 D2;'
        'E5 E4 E3;D4 E4 E3;E3 E2 D2;B3',
    'loss':
        'D5 C5;E2;E2 E3;B4 B5;G2 F2;E5 E4;A3 A2;E3;E2 F2 F3;E3 F3;F1 F2;D5 D4;'
        'A3 A2 A1;A2 A3;D5 D4;B3 B2;B5 C5;B3 B2;C5 B5;D4 D5;D4 D5;E4;E4 E5;'
        'F6 F5;E2 E3;D5 D4;E3 E4;E4 E5',
    'lastMove':
        'C5 D5 E5;C4;A2 A3;A2 A1;A1 A2;A2 A1;D5;C4;C5 C4 B4;D2 C2;D2;C2 C3;C3;'
        'D3 D2;B3;C2 B2 B3;C2 B2 A2;E5;D2 C2 C3;C3;A3 A2 B2;B2;A2 A3 B3;A5;'
        'C3 B3 B2;C3;A3 A2 A1;A5',
    'withoutDiamond':
        'E5 D5 C5 B5;B3 B4;C4;E3;B2 C2;D5 D4 C4;C4;D2;A1;D5 D4 C4;C4;D4 D3;'
        'C2 D2;D2 C2;C2 D2;C4;B4;D3 E3 E2;A1 A2;A1;A2 B2 B3;A3 A2 A1;B3',
    'goalOrder':
        'D2;E5 D5 C5 B5;B4 B5 C5;A2 B2 B3;C4;B5 B4 B3 B2 C2;C3 C2 B2;B4;B4;'
        'B2 C2 C3;C3;D5 D4 C4;A2;C5 B5 A5;A3 A2 B2;B3 A3 A2;A3;D3;E3;A5;A2 B2',
    'reverseGoalOrder':
        'E5 D5 C5 B5;B3 B4;C4;E3;C2 B2;D5 D4 C4;C4;D2;A1;D5 D4 C4;C4;D3 D4;'
        'D2 C2;D2 C2;C2 D2;C4;B4;E2 E3 D3;C4 D4 D3;C4 B4 B3;A1 A2 B2;B4;'
        'C3 B3 B2;C2 B2 A2;D2 C2 B2;D3',
    'withEmperor':
        'E5 D5 C5 B5;B3 B4;C4;E3;C2 B2;D5 D4 C4;C4;D2;A1;D5 D4 C4;C4;D3 D4;'
        'D2 C2;D2 C2;C2 D2;C4;B4;E2 E3 D3;C4 D4 D3;C4 B4 B3;A1 A2 B2;B4;'
        'C3 B3 B2;C2 B2 A2;D2 C2 B2;D3',
    'withoutEmperor':
        'D2;E5 D5 C5 B5;B4 B5 C5;A2 B2 B3;C4;B5 B4 B3 B2 C2;C3 C2 B2;B4;B4;'
        'B2 C2 C3;C3;D5 D4 C4;A2;C5 B5 A5;A3 A2 B2;B3 A3 A2;A3;D3;E3;A5;A2 B2',
  },
  '120': {
    'clear':
        'F2;D4;B1 C2 B3 A2 B1;H3;E3 D3 D4 D5 D6;D6;E3 E2;A3 A2 A1 B1 B2;B2;'
        'C1 B1 A1 A2 A3;A3;C4 C3 D3 D2 E2;G8 F8;F2;D2 C2 B2 A2 A3;G2 F2 E2;A4',
    'alternate':
        'E4;E5 E4;E2 E3 F3;G5;F3 F2 G2 H2;F1 F2;A3;A2;B3 A3;C2 C1 B1 A1 A2;A2;'
        'H3;G2;H3 H2 H1 G1 F1;F1;F2 F3;F6;H1 H2 G2 G1 F1;F1;F1 F2 E2 D2 C2;'
        'E3 E4 E5 E6 D6;C2',
    'recovery':
        'D4;F3 F2 F1 G1;F2 F1;G1 F1;F1 F2;E3;E3 E4 D4;F4 E4 E5 E6 D6;D5;'
        'E3 E2 D2 D3 C3;B1 C1 C2 C3 D3;H3;C2 B2 A2 A3 B3;B3;G5 G6;G5 G6;'
        'H4 H3 H2 G2 G1;G2',
    'loss':
        'E3 F3;B3 C3;C1 B1;F3;G2 F2 F1 G1;E2 F2;A1 A2;E3;E2 D2;D3 E3;C2 B2;'
        'B6 C6;D4 D3;F7 F8;H5 H4;B2 C2;B6 A6;D3 C3;G6 H6;B3 C3;A6 B6;E2 F2;'
        'D2 D3;G8 H8;E2 E3;A3 A4;F1 F2;A4 A3;E5 E4;D3 D4;F8 G8;A3 A4',
    'lastMove':
        'D4;F3 F2 F1 G1;G1 F1 F2;B5 B6 C6 D6;B1 B2;G5 G4 F4;F4 G4 G5;'
        'A2 D2 D3 A3 A2;D2 D3 C3 C2 B2;H4;F3;A4 A3;D3 C3 B3 A3 A2;'
        'B3 C3 C2 B2 B1;A3;E2 F2 G2 G1 F1;F2;D5 D4 D3 D2 E2;D4;G7 G6;'
        'G1 H1 H2 G2 G1;B4;F7 G7 G8 F8 F7;B6 C6 C8 B8 B6;D5 D6 C6 C7 C8;'
        'D4 D5 E5 E4 F4;A6 A5 A4 B4 B3;C3 B3 B2 B1 A1;E4 E3 D3 C3 B3;G4;'
        'G5 H6 G7 F6 G5;D2 F2 F3 D3 D2',
    'withoutDiamond':
        'D4;F3 F2 F1 G1;G1 F1 F2;B5 B6 C6 D6;B1 B2;G5 G4 F4;F4 G4 G5;'
        'A2 D2 D3 A3 A2;C3 D3 D2 C2 B2;H4;F3;D2 E2;A1 B1 C1 C2 D2;D2;'
        'B3 C3 C2 C1 B1;B2;G7 G6;F3;H1 H2 G2 F2 E2;E2;G1;H2 H1 G1 G2 F2;F2',
    'goalOrder':
        'E4;E5 E4;E2 E3 F3;G5;F3 F2 G2 H2;F1 F2;A3;A2;B3 A3;C2 C1 B1 A1 A2;A2;'
        'H3;G2;H3 H2 H1 G1 F1;F1;F2 F3;F6;H1 H2 G2 G1 F1;F1;F1 F2 E2 D2 C2;'
        'E3 E4 E5 E6 D6;C2',
    'reverseGoalOrder':
        'E4;A3;A2 A3;B1 A1;D4;G2 G1;B1 A1;F3;A3 B3 C3 D3 D2;D3;D4 D5 E5 E6 D6;'
        'D6;F4 E4 E3 E2 F2;H2 H3 H4 H5 G5;G5;H1 H2 H3 H4 H5;H5;F3',
    'withEmperor':
        'D4;F3 F2 F1 G1;G1 F1 F2;B5 B6 C6 D6;B1 B2;G5 G4 F4;F4 G4 G5;'
        'A2 D2 D3 A3 A2;C3 D3 D2 C2 B2;H4;F3;D2 E2;A3 B3 C3 D3 D2;D3;'
        'C3 E5 C7 A5 C3;B4 E4 E6 B6 B4;B3 B2 A2 A1 B1;D2 D3 D4 D5 E5;E5;B3;G5;'
        'E2 F2 G2 G1 H1;H1',
    'withoutEmperor':
        'E4;A3;A2 A3;G5;F3 F2 F1;E2;C1 B1 A1;E3 E4 E5 E6 D6;D6;E4 E3 E2 F2 F1;'
        'F2;D2;D5 D4 D3 D2 C2;A2 D2 D4 A4 A2;F7 G7 G6 G5 G4;G7;E6 F6 F7 F8 G8;'
        'G8',
  },
};
