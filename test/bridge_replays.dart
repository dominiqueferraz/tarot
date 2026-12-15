const bridgeReplays = <String, Map<String, String>>{
  '101': {
    'clear': 'C4;E4;B4 F4 F6 B6 B4;C3 C4;C3 C2;C2 E2 E6 C6 C2;B1 B2 C2 D2;B2 B3;B2 B1',
    'alternate':
        'C4;E4;C3 B3;F1 E1;C2 B2;C2 B2;E1 E2 E3 E4;F1 E1 E2 E3;B4 F4 F6 B6 B4;'
        'C3 B3 B2 B1',
    'recovery':
        'C4;E4;C3 B3;B4 F4 F6 B6 B4;B1 B2 C2;E2 F2 F5 E5 E2;E3 E4;F5 F6;C5 B5;F2 F3;'
        'F2 F1;F1 F2',
    'loss':
        'C4;E4;E1 F1;E1 F1;F1 E1;B2 C2;C2 B2;B2 C2;A6 A5;A1 A2;A1 A2;C4 C5;F3 E3 E4;'
        'B4 F4 F6 B6 B4;D4;C3;B4 B3;F5 E5 E6;E6 E5 F5;A6 B6;F3 E3;A1 B1 B6 A6 A1;'
        'A1 B1 B3 A3 A1;A3 B3 B2 A2',
    'lastMove':
        'C4;E4;E1 F1;C3 B3;F1 E1;F1 E1;C5 C4;C4 C3;B4 F4 F6 B6 B4;B2 C2 C3;A5 A6 B6;F3;'
        'E1 E2 F2 F3;E3 E2 E1;E2 E3 E4;E6 E5;E1 E2 E3;E6 E5 E4 E3;E1 E2 E3;B3 B2;F5 F6;'
        'B3 B2;E4;F5 F6',
    'withoutDiamond': 'C4;E4;B4 F4 F6 B6 B4;C3 C4;C3 C2;C2 E2 E6 C6 C2;B1 B2 C2 D2;B2 B3;B2 B1',
    'goalOrder':
        'C4;E4;C3 B3;B4 F4 F6 B6 B4;B1 B2 C2;B5 C5;E6 E5 E4 E3;E3 E4;E3 E2;F3 E3;'
        'A5 A6 B6;D4 C4 C3;C4;C3 C4 B4;F5 E5 E4 E3;E1 E2 E3 E4;E3 E2 D2;F1 E1 E2 E3;'
        'E2 F2 F1 E1;C4 C3 C2;C4;B2 B3 A3 A4;A3 A2 B2;B1 A1',
    'reverseGoalOrder':
        'C4;E4;C3 B3;B4 F4 F6 B6 B4;B1 B2 C2;E2 F2 F5 E5 E2;E3 E4;F5 F6;C5 B5;F2 F3;'
        'F2 F1;F1 F2',
  },
  '102': {
    'clear': 'D2 D3 E3 E4;C1 D1;D2 D3;C1 D1 D2;D2 D3 E3;E1 D1 D2;C1 D1 D2 E2',
    'alternate': 'D3 E3 E4;A2 E2 E4 A4 A2;A2 C2 C3 A3 A2;A2 D2 D4 A4 A2;B2;C2 B2 B1 C1;B2 A2',
    'recovery':
        'E3 D3 D2;D4;A2 E2 E4 A4 A2;E6 D6;B2 E2 E5 B5 B2;A2 D2 D5 A5 A2;A2 D2 D5 A5 A2;'
        'A4 D4 D5 A5 A4',
    'loss':
        'D4;D3 D4;D2 D3;D1 D2;D1 E1;E1 D1;E1 D1;A2 E2 E4 A4 A2;B4 C4;C1 C2;E4 E3 E2 E1;'
        'D2 D3;F2 E2 D2 D1;E3 E4;A3 A2;A5 A4;C4 B4;C5 B5 B4;B2 B3 C3 C2;D5 C5;C3 C4 D4;'
        'D5;C6 C5;A2 C2 C3 A3 A2',
    'lastMove':
        'E4 E3 D3 D2;D4;C1 D1 E1;D1 E1 F1;D2 D3 C3 C2;F1 E1;E2;D1 E1;C1 D1;D2 D3;E6 D6;'
        'E6 F6;E4 E5;D3 D2 D1;E1 E2 D2 C2;C3 C4 D4;B1 C1 C2;B2 C2;B4;E3 E2 E1 F1;'
        'E2 E3 D3;E6 F6;E4 E3;B1 E1 E2 B2 B1',
    'withoutDiamond':
        'D2 D3 E3 E4;C1 D1;D2 D3;C1 D1 D2;D2 D3 E3;E1 D1 D2;C1 D1 D2 E2',
    'goalOrder':
        'D4;D5 D6;E5 D5;E1 D1 D2;D1 E1 E4 D4 D1;E1 D1;D4 E4;D2 E2 E1 D1;D1 E1 E3 D3 D1;'
        'C2 D2 D3 D4;E3 E4 F4;E2 E1;F4;E3 E2 E1 F1;D1 E1 E3 D3 D1',
    'reverseGoalOrder':
        'D2 D3 E3 E4;C1 D1;D2 D3;C1 D1 D2;D2 D3 E3;E1 D1 D2;C1 D1 D2 E2',
  },
  '103': {
    'clear': 'C4 D4 D5 C5;D2 C2 C1;G4;G2 G1 F1;G5 G4',
    'alternate': 'D4 D5 C5;F6 F7;F1 F2;F2 F1 G1;F1 G1;G1;G1 F1 F2;F2 E2 E1;G5;A2 B2;A3 A2;G5',
    'recovery': 'C4 D4 D5 C5;C2 C1;A2 B2 B1;A2 B2;C1 B1;G4;C1 B1',
    'loss':
        'D5 C5 C4;D2 C2 C1;A7 A6;F2 F3 G3;F2 F1;F2 F1 G1;G4;A4 A3 B3;A2 A1 B1;F5;F1 G1;'
        'F2 F3 F4;B1 B2 B3 A3;B6 B7;G3 G2;A5 B5 B4;A1 A2;A1 B1 B4 A4 A1;A3 A2 A1 B1;'
        'A3 A2 A1 B1;B3 A3 A2;A3 A4 A5 A6;A1 A2;B4;B1 A1 A2 A3;A4 A3 A2 B2',
    'lastMove':
        'D4 C4 C5 D5;C1 C2 D2;C2 C1;G4;G3 G2;B1 B2 A2 A1;A2 A1;B2 B1;A2 B2 B3;C2 C1;'
        'B6 B7;A6 A7 B7;A1 A2 A3;F5;A5 B5 B6;G6 G5;A1 A2 B2 B1;G1 F1 F2;C5 B5;F3 G3;'
        'E1 E2;G6 G5;E1 F1 F2 E2;F2 F1;G1 G2;F3',
    'withoutDiamond': 'C4 D4 D5 C5;D2 C2 C1;G4;G2 G1 F1;G5 G4',
    'goalOrder': 'C5 D5 D4 C4;C2 C1;C2 D2;G4;F1 G1 G2;F5',
    'reverseGoalOrder': 'C4 D4 D5 C5;C2 C1;A2 B2 B1;A2 B2;C1 B1;G4;C1 B1',
  },
  '104': {
    'clear': 'E5;G1 F1 E1;B1 B2 C2;B1 B2 C2 C3;C3 B3 B2;B2 C3 B4 A3 B2',
    'alternate':
        'B2 C2 C3;C1 B1;B3;A2 A3;B1 C1 C2;B1 C1 C2;A2 A3;A2 E2 E3 A3 A2',
    'recovery':
        'B3;B4 B3 C3;C1 B1;D2 E2;D1 E1;E1 D1;A2 D2 D3 A3 A2;D1 C1 C2 C3;B2 C2',
    'loss':
        'C3 C2 B2;B3;E5;E3;B1 G1 G2 B2 B1;B2 B3;F6 F5 F4 G4 G5;F3 F2 E2 D2 C2;A5 B5;'
        'H4 G4;C5 B5 B6 B7;D1 F1 F3 D3 D1;G5;D2 E2 F2 G2 G3;E1 D1;F3 E3;F1 G1 G6 F6 F1;'
        'A4 A5 B5',
    'lastMove':
        'B2 C2 C3;C1 B1;B3;C1 C2;A2 A3;C1 C2;C1 B1;C1 B1;E2 F2;D3 C3;C1 D1 D3 C3 C1;E5;'
        'H3 G3;F2 G2 H2;E3 E2;B7 B6;F6 G6;G2 F2',
    'withoutDiamond':
        'B2 C2 C3;C1 B1;B3;A2 A3;B1 C1 C2;B1 C1 C2;A2 A3;A2 E2 E3 A3 A2',
    'goalOrder':
        'B3;B4 B3 C3;C1 B1;D2 E2;D1 E1;E1 D1;A2 D2 D3 A3 A2;D1 C1 C2 C3;B2 C2',
    'reverseGoalOrder':
        'B2 C2 C3;B3;A2 B2;A2 A3;A2 A3;B1 C1;G1 F1;F1 G1;G1 F1;G1 F1',
  },
  '105': {
    'clear': 'B2 E2 E5 B5 B2;B2 C2;C3;C3 C2 D2;D2 C2 C3;B1 B2 A2;B1 A1',
    'alternate': 'D2 C2;B2 E2 E5 B5 B2;C6;A3 D3 D4 A4 A3;C2 B2 B1;C2 B2;C3 B3;C3 C2;C3 C2',
    'recovery':
        'B2 E2 E5 B5 B2;C3;D5 D4 D3 C3 C2;C3;B2 A2;A2 D2 D4 A4 A2;B3 E3 E4 B4 B3;E4;'
        'A2 D2 D3 A3 A2;C2 B2 B3 C3;A2 E2 E4 A4 A2',
    'loss':
        'C3;B2 C2 D2;C4 B4;C2 D2;C3 B3;B5 B6;B6 B5;B3 C3;D2;D4 D3;D3 C3;D3 D2;D2 D3;'
        'D2 D3;A2 B2 B3 B4 C4;E5 D5;D2 C2 B2 A2;C6 C5 D5;A3 A2 A1;A2 C2 C3 A3 A2;'
        'A1 A2 B2;A1 A2 A3 A4;A2 E2 E4 A4 A2;A4 A3 A2 A1',
    'lastMove':
        'B2 E2 E5 B5 B2;C3;C6;B1 A1;A1 B1;D5 D4 C4 C5;D2 C2;D2 C2;C2 D2;B2 B3 C3;C4 D4;'
        'C5;B2 B3;A2 B2 C2;B4;A3 A2;D3 D2 C2;C2;D3 E3;E2 E3 E4 E5;D3 E3 E5 D5 D3;E3 E2;'
        'B2 B3 A3;E5',
    'withoutDiamond':
        'B2 E2 E5 B5 B2;B2 C2;C3;C3 C2 D2;D2 C2 C3;B1 B2 A2;B1 A1',
    'goalOrder': 'D2 C2;B2 E2 E5 B5 B2;C6;A3 D3 D4 A4 A3;C2 B2 B1;C2 B2;C3 B3;C3 C2;C3 C2',
    'reverseGoalOrder': 'B2 E2 E5 B5 B2;C3;C6;A1 B1;B1 A1;E3 D3 D4 D5 C5;D3 D4;C3 C2;C2 C3 D3;C4 C5',
  },
  '106': {
    'clear': 'D5;B3 C3 C2 D2;F1 G1;C2 D3 C4 B3 C2;A2 B2 B1;B1 B2',
    'alternate': 'A3 B3 C3 C4 D4;B5 C5 C4;D5;C2 D2;C2 D2;C2 D2;D2 C2;B3 C3 C2',
    'recovery':
        'D5;B3 C3 C2 D2;G1 F1;F1 E1;B5 C5 C4 D4;D2 C2 C3 B3;C5 B5;B5 C5;F1 E1',
    'loss':
        'A3 B3 C3 C4 D4;C4 C5 B5;D5;G2 F2 F1;F1 F2;F2 F1;E2 E1;D4 D5;D2 D3;G1 G2;E4 F4;'
        'C3 C2 B2 A2;B7 C7;D5 D4;B5 C5;A1 A2;F1 G1;D2 D3 D4;C4 D4 D3 C3;B2 D2 D3 B3 B2;'
        'D4 D3 C3 C2;D2 C2 B2 A2;D4 D3 C3 B3;C2 C3',
    'lastMove':
        'D5;B3 C3 C2 D2;G1 F1;F1 E1;C2 D3 C4 B3 C2;A2 A1 B1;A2 A1;C6 D6 D5 D4;A5 A6;'
        'F2 E2;F1 E1 E2;B5 C5;B5 C5 C6;C6 C5;A3 A2;D5 D6;D4;D6;E6 E5 E4;C2 D2 D3 C3 C2;'
        'E2 E1 F1 F2 G2;C6;C5 D5 D4;D6',
    'withoutDiamond': 'D5;B3 C3 C2 D2;F1 G1;G1 F1;D5 D6 C6;D3 D2 C2 B2;D3 D2',
    'goalOrder':
        'D5;D2 C2 C3 B3;B2 A2;C5 B5;C2 C3;C2 C3;C3 C4;C2 C3;C3 C4;D5 D6;D2 C2;B7 C7;'
        'C2 B2 B3;A2 A1;B1 B2 C2;C2;B6 B5;D6 D5 D4;E2 F2;D4',
    'reverseGoalOrder':
        'D5;B3 C3 C2 D2;G1 F1;E1 F1;C2 D3 C4 B3 C2;A2 A1 B1;D2 E2',
  },
  '107': {
    'clear': 'D5 C5 C6 D6;B2;A2 F2 F5 A5 A2;B1 B2 A2;E3 F3 F2',
    'alternate': 'A2 F2 F5 A5 A2;B1 A1;F2 F3;F2 F1;F2 F1;F3 F2 F1',
    'recovery': 'A4 B4 B5 A5 A4;B4;A2 A1;A2 A1;A2 A1;A2;B1 B2;B2 B1;C5 B5;A2 A3 B3;E2;E1',
    'loss':
        'E3 E4 E5;C5 C6 D6;C2 D2;A5 A4 B4 B3;B2 C2 D2;B4;F5 F6;F2 F1;F1 F2 E2 E1;'
        'F1 E1 E2 F2;D5 D6 E6;F3 E3 E2 E1;E2 F2 F1 E1;E2 F2 F5 E5 E2;E4 E3 E2 F2;A3 A2;'
        'F2 E2;F1 E1 E2 E3;F1 E1 E2 F2 F3;E2 F2 F6 E6 E2;F2 E2 E3 F3;E6 E5;F1 F2 E2 E3;'
        'D5 D6 D7;C7 C6',
    'lastMove':
        'A2 F2 F5 A5 A2;F3 F2;F1 F2;A1 B1;F2 F1;F2 F1;A4 A3 A2;D3 D2 E2;D2 E2;D3 D2;'
        'A5 A4 A3;A4 A5;D6 D5;E1 E2 E3 D3;E4 E3 D3;E2 E1 F1;E1 E2;F1;A6 A5;D2 D3;D3 D2;'
        'E1 E2;A3 B3 B6 A6 A3;A2 B2 B5 A5 A2;F3',
    'withoutDiamond': 'D5 C5 C6 D6;B2;A2 F2 F5 A5 A2;B1 B2 A2;E3 F3 F2',
    'goalOrder': 'A2 F2 F5 A5 A2;B1 A1;F2 F3;F2 F1;F2 F1;F3 F2 F1',
    'reverseGoalOrder': 'A4 B4 B5 A5 A4;B4;A2 A1;A2 A1;A2 A1;A2;B1 B2;B2 B1;C5 B5;A2 A3 B3;E2;E1',
  },
  '108': {
    'clear': 'F4;C1 E1 E6 C6 C1;E4;C3 C4 B4;D1 G4 D7 A4 D1',
    'alternate': 'F5 E5 E4;C3 B3;D6;C1 D1 D2;D1 C1;D1',
    'recovery': 'E4 E5 F5;C3 B3;D6;C1 D1 D2;C4;B2;C1 D1',
    'loss':
        'E5 F5;E2 E1;E2 F2;E2 E1;E6 E5 D5 C5;E3 E2;C5;E5 E4;C2;G6 G7;C3 C2 B2;D6 D7;'
        'B3 B4;C6 C7;C1 C2;C3 B3 B4 B5;B4 B5;E2 E1;E2 E1;F3 F4;G3 F3 F4;G4 G3 F3 F2;'
        'D6 D7;D1 C1 C2;E1 D1 D2',
    'lastMove':
        'F4;C1 E1 E6 C6 C1;E4;C3 C4 B4;D4 G4 G7 D7 D4;D5 D6 C6;G5 G6;E2;E4 E3 E2 D2;'
        'D7 D6 D5 D4;C2 C1;C2 D2;D4 D3 D2;D2 D3 E3;E2 D2;D3 D4 D5;E1 E2 D2 D1;E7 E6 D6;'
        'D3 E3 E4;E1 D1 D2 E2;E4 D4 D5 D6;E2 D2 D3 D4;D1 D2;D5;C1 E1 E4 C4 C1',
    'withoutDiamond': 'F4;C1 E1 E6 C6 C1;E4;C3 C4 B4;D4 G4 G7 D7 D4;F3 F2',
    'goalOrder': 'D6;F5;E2 F2 F7 E7 E2;E2;D5 G5 G7 D7 D5;B5 C5;F2 F3;E3 G3 G4 E4 E3;G5;E7;C5',
    'reverseGoalOrder': 'E4 E5 F5;C3 B3;D6;C1 D1 D2;C4;B2;C1 D1',
    'withPopess': 'F4;C1 E1 E6 C6 C1;E4;C3 C4 B4;D1 G4 D7 A4 D1',
    'withoutPopess': 'F5 E5 E4;C3 B3;D6;C1 D1 D2;D1 C1;D1',
  },
  '109': {
    'clear': 'D5;E2 F2 F1;G1 F1;D2 E2 E5 D5 D2;D2 E2;D5 E5;D3 E3',
    'alternate':
        'H5 H6;A3 H3 H6 A6 A3;G3 F3 F2;F1 F2;D3 D4 D5 D6;C2 C1;E4 E3 D3 C3;'
        'A2 E2 E3 A3 A2',
    'recovery':
        'H5 H6;A3 H3 H6 A6 A3;G3 F3 F2;F1 F2;D3 D4 D5 D6;C2 C1;E4 E3 D3 C3;'
        'A2 E2 E3 A3 A2',
    'loss':
        'E5;F1 F2;F1 F2;F2 F1;D2 H2 H3 D3 D2;G4;G3 H3;C2 H2 H3 C3 C2;B2 A2 A1;F3 F2 F1;'
        'D4 D5 D6;E4 E5 E6;A3 B3 C3;H3 H2',
    'lastMove':
        'D5;E2 F2 F1;F1 G1;E4 D4 D5 D6;C2 C1;D2 C2 C1;D5 D4 D3 C3;D5 D4 D3 D2;'
        'G1 H2 G3 F2 G1;E4 E3;F1 H3 F5 D3 F1;E2 H2 H6 E6 E2;H4 H3 H2 H1;A2 F2 F3 A3 A2',
    'withoutDiamond': 'D5;E2 F2 F1;G1 F1;D2 E2 E5 D5 D2;D2 E2;D5 E5;D3 E3',
    'goalOrder':
        'D5;F1 F2 E2;E4 E5 D5 D6;D3 E3;E4 D4 D3;D5 D4;C2 D2 D3;F1;F1 G1',
    'reverseGoalOrder':
        'H5 H6;A3 H3 H6 A6 A3;G3 F3 F2;F1 F2;D3 D4 D5 D6;C2 C1;E4 E3 D3 C3;'
        'A2 E2 E3 A3 A2',
  },
  '110': {
    'clear': 'C5 D5;D2 F4 D6 B4 D2;C3 C2 C1;B2 D2 D3 B3 B2;B4 B3 A3;B4 B3 A3;B4 B3;B2 B3',
    'alternate':
        'C3;C4;C1 C2;D5 C5;B2;B2 B3 A3;B3 A3;B2 C2 C5 B5 B2;C2 C3 B3 B4;B2 B3',
    'recovery':
        'C3;B2 B3;C4;C5 C4;B2 C2 C3;B2 C2 C1;B2 C2;E3;E2 D2 D1;E3 E2 D2;E2 F3 E4 D3 E2;'
        'C2 D2',
    'loss':
        'C3;C4;C1 C2;E3;E4 E3;E2 E3;E2 E3;E3 E2;C3 F3 F4 C4 C3;E4 F4;D3;D3 C3 C4;B3 B4;'
        'D3 D2 D1;D1 D2 D3 D4;D1 D2 D3 D4;C1 D1 D2 E2;E4 D4;F4 F3;E3 E2;C3 C2;E4;'
        'D3 D2 D1;E2 D2',
    'lastMove':
        'D5 C5;D2 F4 D6 B4 D2;C1 C2 C3;C4 B4;B2 C2 C1;C1 D1;C1 D1;B3 C3;D4 D5;E4 E3 E2;'
        'E2 D2 D1 C1;D5 D4;D3 D2 D1 C1;C5 D5;B5 C5;B2 B3 A3;E4 E3 E2;E3 D3 D2;D3 E3 E2;'
        'D3 D2 C2;C5;D3 D2;C2 C3;D2 D1',
    'withoutDiamond':
        'E3;B2 E2 E3 B3 B2;C2 B2;E3 F3;B2 C2 C1;C1 C2;C3 C2;C2 C1;C2 C1;C2 C1',
    'goalOrder':
        'D3 D2;D5 C5;C1 D1;E3;F3 E3 D3;D2 E2;D2 F4 D6 B4 D2;A3 B3 B2 C2;B3;'
        'C2 D3 C4 B3 C2;D3 D4 C4 B4;B4;D3 E3 E4;C2 D2 E2;F4 F3;E2 E3;C4 D4 D5;'
        'C2 D2 D3 C3 C2;D1 D2 C2 C1;C1 D1 D2 C2 C1;E2 E3 E4;C4;E4 E5;E4',
    'reverseGoalOrder':
        'C3;B2 B3;C4;C5 C4;B2 C2 C3;B2 C2 C1;B2 C2;E3;E2 D2 D1;E3 E2 D2;E2 F3 E4 D3 E2;'
        'C2 D2',
  },
  '111': {
    'clear':
        'A2 D2 D5 A5 A2;D5;C1 B1 B2 C2;A2 D2 D5 A5 A2;C2 B2 B3 C3;A2 D2 D4 A4 A2;B4 A4;'
        'A1 A2',
    'alternate':
        'D3 E3;E1 F2 E3 D2 E1;B1 A1;G3 F3 F2 E2;A2 D2 D5 A5 A2;B3 B2 C2;B6;C1 B1 B2;'
        'B3 B2',
    'recovery':
        'D4;G2 F2 F3;D2;C1 C2;C2 C1;C2 C1;B3 A3 A4 A5;B1 C1;B1 C1;A2 D2 D5 A5 A2;'
        'A3 D3 D5 A5 A3;C1 D2 C3 B2 C1',
    'loss':
        'D4;A3 A2;F3 F2 G2;F1 F2;F3 F2;F2 F1;D2;D3 D4;D3 D2;E1 F1;A4 A5 B5;F1 E1;E1 F1;'
        'A2 D2 D5 A5 A2;C5 B5 B6;D5 D4 C4 B4;D4 D5;F3 E3 E2 E1 F1;A1 B1;E3 D3;D2 E2 E1;'
        'E5 D5 D4 E4;A1 B1 C1;A1 B1',
    'lastMove':
        'A2 D2 D5 A5 A2;B1 C1 C2 B2 B1;B1 C1;D4 C4;F1 E1;E1 F1;F1 E1;F1 E1;A4 A3 A2 A1;'
        'A3 A4;A3 B3 B4 B5;C4 C5;A5 A6;F3;A2 D2 D4 A4 A2;C1 B1;F2 F3 E3;F1 F2 E2 E1;E5;'
        'E2 F2 F1;E3 E2 E1 F1;F2 E2 E1 F1;E2 D2 C2;B2',
    'withoutDiamond':
        'A2 D2 D5 A5 A2;D5;C1 B1 B2 C2;A2 D2 D5 A5 A2;C2 B2 B3 C3;A2 D2 D4 A4 A2;B4 A4;'
        'A1 A2',
    'goalOrder':
        'A2 B2;F3;D3 E3;D4;E1;A1 B1;D2 E2 E3 D3 D2;D3 D2 C2;D3 D2;E1;D2 D3 D4 D5;'
        'A4 A5 A6 B6 B5;A1 A2 A3;B4 B5;A2 D2 D5 A5 A2;A2 D2 D5 A5 A2;A2 D2 D5 A5 A2;'
        'A2 D2 D5 A5 A2',
    'reverseGoalOrder':
        'D4;G2 F2 F3;D2;C1 C2;C2 C1;C2 C1;B3 A3 A4 A5;B1 C1;B1 C1;A2 D2 D5 A5 A2;'
        'A3 D3 D5 A5 A3;C1 D2 C3 B2 C1',
    'otherFiring':
        'A2 B2;F3;D3 E3;D4;E1;A1 B1;D2 E2 E3 D3 D2;D3 D2 C2;D3 D2;E1;D2 D3 D4 D5;'
        'A4 A5 A6 B6 B5;A1 A2 A3;B4 B5;A2 D2 D5 A5 A2;A2 D2 D5 A5 A2;A2 D2 D5 A5 A2;'
        'A2 D2 D5 A5 A2',
    'withEmperor':
        'D4;G2 F2 F3;D2;C1 C2;C2 C1;C2 C1;B3 A3 A4 A5;B1 C1;B1 C1;A2 D2 D5 A5 A2;'
        'A3 D3 D5 A5 A3;C1 D2 C3 B2 C1',
    'withoutEmperor': 'A2 D2 D5 A5 A2;C2 B2 B1 C1;A2 D2 D4 A4 A2;A1 B1 C1 C2;C3;C1 B1;C1 B1;C1 B1',
  },
  '112': {
    'clear': 'B3;F1 E1;F4 F3;D3 D2;C1 D1 D2;F2 F1',
    'alternate': 'D5 E5;E1 D1;F2 F3;D1 E1 F1 F2;E1 D1;D1 E1;D4;D2',
    'recovery':
        'E4;A3 A2 B2 C2 C3;B3;B2 C2 C1;F1;F6 E6;B1 C1 C2;D1 C1 C2 C3;B1 C1',
    'loss':
        'E4;D1 E1;D1 E1;A2 B2 C2 D2;F6 F5 F4;E1 F1;E5 F5 F4 E4;B5 B6;A3 A2;B1 B2;E4 F4;'
        'A2 A3;D4;E4 F4;D2 E2;F4 E4;B2 A2 A3;B1 C1;B3 B2;F1 E1;B3 B2;B3 A3;B3 A3;D1 E1;'
        'D1 E1',
    'lastMove':
        'B3;F1 E1;D2 D3;F3 F4;F1 F2;F2;D2 D1 C1;D3 D4;F4 F5 F6;B3 A3;E2 E1 D1 D2;'
        'A2 B2 B1;E5 F5 F4;B2;C2 C1;D3 D4;D1 D2 E2 E1 F1;B6 B5;C2 D2 D3 C3;B1 C1;'
        'C1 C2 D2;F5;A3 A2 B2;C2 B2;C2 C1 B1',
    'withoutDiamond': 'B3;F1 E1;F4 F3;D3 D2;C1 D1 D2;F2 F1',
    'goalOrder':
        'B3;F1 E1;F4 F3;F1 F2;F1 F2;F3;F2 F3;B6 B5;B1 C1;F2 F1 E1 E2;F5 F6 E6;F1 F2;'
        'D6 E6;D1 D2;C5 D5;A2 D2 D3 A3 A2;A2 D2 D3 A3 A2;E6 E5 E4;B2 A2 A3;B2 C2;D5 D6;'
        'B2 A2;D1 C1 B1 B2;E5 E6;D2',
    'reverseGoalOrder': 'B3;F1 E1;F4 F3;D3 D2;C1 D1 D2;F2 F1',
    'withEmperor': 'B3;F1 E1;F4 F3;D3 D2;C1 D1 D2;F2 F1',
    'withoutEmperor': 'D5 E5;E1 D1;F2 F3;D1 E1 F1 F2;E1 D1;D1 E1;D4;D2',
  },
  '113': {
    'clear': 'C2;C2 C3 C4;C2 C3;A1 B1 C1 C2;B1 C1 C2 C3;C2 C1',
    'alternate': 'F4;E2 F2;E2 F2;F2 E2;F2 E2;F2 F3;F3;G4 F4 F3 F2',
    'recovery': 'B7 C7 C6;F4;C3;C6 C5;B4 C4 C3;C2 C3;C2 C1;C2 C1;C2 C1',
    'loss':
        'E7 D7;B6 B7;B6 B7 C7;E2 E3;F6 E6;C2 C1 B1;F7 E7;B7;C2 B2 B1 A1;G3 F3;'
        'C2 B2 A2 A1;B1 A1;A1 B1;B1 A1;D7;A1 B1;B5 B6;F7;D2 D1;F3 G3;B6 B5;E3 E4;F2 E2;'
        'B2 B1',
    'lastMove':
        'F4;F2 E2;F2 E2;F2 E2;E2 F2;F2 F3;B2;C1 B1 A1;C4 B4 B5 B6;E7 D7 C7 B7;D2 D1;'
        'E2 D2 D1 C1;E3 E4;F6 G6;C2 C3;E3 E2 D2 D1;B2 C2 C1;A1 A2;E6 F6;F6;E4 E3 E2 D2;'
        'D2 E2 E3;E3;B2 C2 C3',
    'withoutDiamond': 'C2;C2 C3 C4;C2 C3;A1 B1 C1 C2;B1 C1 C2 C3;C2 C1',
    'goalOrder': 'B7 C7 C6;F4;C3;C6 C5;B4 C4 C3;C2 C3;C2 C1;C2 C1;C2 C1',
    'reverseGoalOrder': 'C2;C2 C3 C4;A1 B1;C3 C2;C3 C2;C1 C2;F3 F2;F3 F2',
    'withEmperor': 'C2;C2 C3 C4;C2 C3;A1 B1 C1 C2;B1 C1 C2 C3;C2 C1',
    'withoutEmperor': 'F4;E2 F2;E2 F2;F2 E2;F2 E2;F2 F3;F3;G4 F4 F3 F2',
  },
  '114': {
    'clear': 'B3;E5 D5 C5;B2 G2 G6 B6 B2;C6 C5 B5 B4;B3 B4',
    'alternate': 'F5;B4;B3 B2 C2 C1;A3 B3 B2 C2;B3',
    'recovery': 'F5;B4;E2;E2;H3;G2 F2;F7 G7 H7 H8;G4',
    'loss':
        'E5 D5 C5 B5;B4;F5;B2 B3 C3;B4;C2 C3 B3;H7 G7 F7;H5 H4 H3;H3;A5 A4 A3;B4 A4 A3;'
        'D2 D1 C1;D2 E2 E1 D1;E1 F1;B5 A5;H4;A3 B3 B2;A3 B3 B4 A4 A3;B4 A4 A3;'
        'B3 A3 A4 B4;A3 B3 B4 A4;A5 A4 B4;H3 G3 F3;A5',
    'lastMove':
        'B5 C5 D5 E5;C3;C1 C2 D2;C2 C1;C1 C2;G2;G7 H7;D2 D1 C1 C2;D2 D3 C3 B3;'
        'D3 D2 E2 F2;B2 B3;H5 G5 G6;B2 D2 D3 B3 B2;E6 F6 F7;H3 H4 H5;B5 A5;'
        'G3 H3 H5 G5 G3;G6;E2 F2 F3;F2 E2 E1;F1 F2 E2 E1;B6 C6;D6 E6;D3',
    'withoutDiamond': 'B3;E5 D5 C5;B2 G2 G6 B6 B2;C6 C5 B5 B4;B3 B4',
    'goalOrder':
        'E5 D5 C5 B5;C1 D1;D1 C1;D1 C1;D1 C1;B4;D1;F5;H8 H7;F1 E1 E2 F2;E1 E2 D2 D3;'
        'D1 D2 E2 E1;A7 B7;D3 D2 D1;B2 D2 D3 B3 B2;E1 E2 D2 C2 C1;H4;H4 H3 G3 G2;'
        'D2 E2 E1 F1;D1 E1 E2 D2;F1 E1 E2 D2;G4 H4 H5;G2 G3 H3 H4;C1',
    'reverseGoalOrder': 'F5;B4;E2;E2;H3;G2 F2;F7 G7 H7 H8;G4',
    'withEmperor': 'B3;E5 D5 C5;B2 G2 G6 B6 B2;C6 C5 B5 B4;B3 B4',
    'withPopess': 'F5;B4;B3 B2 C2 C1;A3 B3 B2 C2;B3',
    'withoutEmperor': 'B5 C5 D5;D1 C1;C3;C1 C2;C3 C2 D2;B2 G2 G6 B6 B2',
    'withoutPopess': 'B3;E5 D5 C5;B2 G2 G6 B6 B2;C6 C5 B5 B4;B3 B4',
  },
  '115': {
    'clear':
        'D5 C5;E2;D1 E1 E2 E3;D2;D3 D2 C2 C1;D1 C1 C2;C2 C3;C2 C1;B1 C1 C2;B2',
    'alternate': 'E4 F4;F5 E5 E4;E2 E1 D1;C1 D1;E2 E3 E4 D4;E2 E1 D1 C1;B1 C1 D1;E1 D1 C1;E3;B2',
    'recovery':
        'C5 D5;C4;B1 C1;E1 D1 D2 E2 E3;E2 F2 F5 E5 E2;E2 E3;C1 D1 E1 E2 F2;C2 D2 E2 F2;'
        'A2 A3;D1;C3;B1 C1 C4 B4 B1',
    'loss':
        'C3;D2 D1;D1 E1 E2 E3;E3 E2 F2;E5 F5;D1 E1;D2;E3 D3;D1 C1 B1;B1 C1 D1 D2;D2 D3;'
        'A2 A3;E2 D2 D3;D3;E2 E3 E4;F5 E5 D5 C5;C5 D5 E5 F5;D5 C5;F2 F3 E3 E2;'
        'D2 F2 F3 D3 D2;A2 A3;D1 E1 E5 D5 D1;C2 D2;B1 C1 C4 B4 B1',
    'lastMove':
        'C5 D5;B2;F4 E4;F5 E5 E4;F4 E4;E4 D4 D5 E5;D2 E2;E1 D1;D1 E1;E1 D1;E1 D1;A3 A2;'
        'D2 E2;A3 A2;E4 E5;D1 D2;E4 E3;A2 B2;A2 A3;A3 A2;A3 A2;A3 B3;B1 B2 C2;D1 D2',
    'withoutDiamond':
        'D5 C5;E2;D1 E1 E2 E3;D2;D3 D2 C2 C1;D1 C1 C2;C2 C3;C2 C1;B1 C1 C2;B2',
    'goalOrder':
        'D5 C5;E2;C4;B2 C2 D2 E2 E3;A2 E2 E3 A3 A2;F3 F4 E4;F3 F2;E2 E3 E4 E5;E1 E2;'
        'E1 E2;E1 E2',
    'reverseGoalOrder':
        'D5 C5;E2;D1 E1 E2 E3;D2;D3 D2 C2 C1;D1 C1 C2;C2 C3;C2 C1;B1 C1 C2;B2',
    'withEmperor':
        'C3;E1 E2 E3;F2 F3 E3;A3 A2;A3 A2;A2 A3;A3 A2;A2 A3;A2 A3;A2 A3',
    'withoutEmperor':
        'D5 C5;E2;D1 E1 E2 E3;D2;D3 D2 C2 C1;D1 C1 C2;C2 C3;C2 C1;B1 C1 C2;B2',
  },
  '116': {
    'clear': 'D5 C5 C6 D6;B1 C1 C2;B1 C1 C2;C1 C2;E5;C2 C1',
    'alternate': 'E5;D6 C6 C5;A1 B1 C1;B1 C1;B1 C1;B1 C1;C2',
    'recovery': 'C6 D6 D5 C5;E5;A1 B1 C1 C2;D2;E2 D2;E2 D2;D2 E2',
    'loss':
        'D6 D5 C5 C6;B2;A5 A4;B4 A4 A5;B1 C1 C2;B1 C1 C2;B1 C1;D5 D4;G3 F3 F2;A2 A1;'
        'A2 A1;A6 A5 A4;B5 A5 A6;E4;D6 D7;F2 E2;B1 B2 A2;B1 A1 A2 B2;B2 B1 A1 A2;B1;'
        'C2 B2;B2 A2 A1 B1;A6 A5;G2 F2',
    'lastMove':
        'D5 D6 C6 C5;C2 C1;B2;A2 A1;E4;E2;E2 D2 D3;F2 F3 E3 E2;C7 D7;D3 E3 E2 D2;D3 D2;'
        'E2 G2 G3 E3 E2;D7 D6 E6;A1;A2 A1 B1 B2;D2 D3;A1 B1 B2;B2 A2 A1;G3 G4;E3 D3;'
        'E4 E3 E2;D7 D6;F4 E4;F4 F3',
    'withoutDiamond': 'D5 C5 C6 D6;B1 C1 C2;B1 C1 C2;C1 C2;E5;C2 C1',
    'goalOrder': 'C6 D6 D5 C5;E5;A1 B1 C1 C2;D2;E2 D2;E2 D2;D2 E2',
    'reverseGoalOrder': 'D5 C5 C6 D6;B1 C1 C2;B1 C1 C2;C1 C2;E5;C2 C1',
    'withEmperor': 'D5 C5 C6 D6;B1 C1 C2;B1 C1 C2;C1 C2;E5;C2 C1',
    'withoutEmperor': 'D5 C5 C6 D6;B1 C1;B4 D4 D6 B6 B4;D4;B5 B4 C4;B2 B1 A1;A1 A2 B2 B1;A6 B6;A1 B1',
  },
  '117': {
    'clear': 'E5;D2 D1;F2 E2 D2 D1;D2 D1 C1;C1 D1;C1 D1',
    'alternate': 'B3;D3;C1 E1 E2 C2 C1;D1 C1;B4;B5 B4;B4 B5 B6',
    'recovery':
        'E5;E6 E5 D5;E1 D1;D1 E1;B4;C5 F5 F6 C6 C5;C1 F1 F2 C2 C1;A5 F5 F6 A6 A5;'
        'B5 B4 A4',
    'loss': 'B3;B7 C7;G3 G2;B3 B2;F6 E6;B4 B3;B3 B4;B3 B2;E6 E5 D5;E2 E1;D5;C1 C2;A5 A6',
    'lastMove':
        'B3;D3;C1 E1 E2 C2 C1;C1 D1;B4;B3 B2;B4 B5;B5;F1 E1 E2;C6 C5 D5;D3 C3 C2;'
        'G2 G3 G4;B6 B5',
    'withoutDiamond': 'E5;D2 D1;F2 E2 D2 D1;D2 D1 C1;C1 D1;C1 D1',
    'goalOrder': 'E5;D6;B3;C2 C3 B3;F5 E5;E1 F1;B3 B2;C2 B2 B3',
    'reverseGoalOrder':
        'E5;F2 E2;F1 E1;D1 D2;D2 D1;D2 D1;C7 B7;A5 A6;B3 B2;G3 G4;B2 B3;B3 B2',
    'withEmperor': 'B3;D3;C1 E1 E2 C2 C1;D1 C1;B4;B5 B4;B4 B5 B6',
    'withEmpress': 'B3;D3;C1 E1 E2 C2 C1;D1 C1;B4;B5 B4;B4 B5 B6',
    'withoutEmperor': 'E5;D2 D1;F2 E2 D2 D1;D2 D1 C1;C1 D1;C1 D1',
    'withoutEmpress': 'E5;D2 D1;F2 E2 D2 D1;D2 D1 C1;C1 D1;C1 D1',
  },
  '118': {
    'clear': 'D6;D3 H3 H6 D6 D3;E7;E4;E3 G3 G6 E6 E3',
    'alternate': 'E6 F6;E3 H3 H6 E6 E3;G1 G2 F2 F3;D5;E3 H3 H6 E6 E3;F6 G6 G5',
    'recovery':
        'D6;D3 H3 H6 D6 D3;E7;E4;E4 E5 E6;A2 C2 C3 A3 A2;E3 G3 G6 E6 E3;A3 D3 D6 A6 A3;'
        'B5 B6;B1 B2;A4 D4 D6 A6 A4;A4 A5;D4 D5 D6 D7;E5 E4 D4;D7 D6 E6 E5;'
        'D3 E3 E7 D7 D3;E3 D3 D4;B5',
    'loss':
        'D6;F2 G2 G1;H2 H3 G3 G2;G1;H3 G3 G2 F2;B7 C7 C8;D5 D4 D3 E3;A3 B3 C3;E7 F7;C3;'
        'H4 H3;C7 B7;B4 B5;H1 H2 H3;D5 E6 D7 C6 D5;E7 D7 D6 E6;E4 E5 E6;E4 E5 E6;'
        'E7 E6 E5 E4;H4 H3 H2;D4 D5 D6;C3 D3 D4 E4;D5 D4 D3;E3 E4 D4;A4 B4;'
        'A1 B1 B4 A4 A1',
    'lastMove':
        'F2;F2 G2 G1;F2 G2 G1 H1;G2 F2;D4 D5 E5 E4;D4 E4;E3 D3;B3;C7 F7 F8 C8 C7;'
        'D3 D4 D5;E5 E6 E7 F7;C6 C7;A4 B4;B2 A2 A1 B1;B4;H2;A2 B2;E3 E4;B1 A1;H3 H4;F7;'
        'D4 E4;D3 E3 E4 D4;E6 D6 C6;F8 E8;D3 E3 E5 D5 D3',
    'withoutDiamond': 'D6;D3 H3 H6 D6 D3;E7;E4;E3 G3 G6 E6 E3',
    'goalOrder': 'F2;B3;D6;B1 B2 B3;C4 C3 B3;C4 C3 C2;F2 G2',
    'reverseGoalOrder':
        'D6;D3 H3 H6 D6 D3;F3;F4;C3 C2 B2;E4 E3;C3 C2;G3 F3 E3 E4;A3 A2;A3 D3 D6 A6 A3;'
        'E5 E4 D4;H2 H1;A4 A5 A6;C8 C7;A3 A4 A5;A2 B2 C2 C3;G3 G2;A5;B5 B6;H4 H3 G3;'
        'H3 H2 H1 G1;E5;G7 G6 G5;F7 G7',
    'withEmperor': 'D6;D3 H3 H6 D6 D3;E7;E4;E3 G3 G6 E6 E3',
    'withoutEmperor':
        'E6 F6;E3 H3 H6 E6 E3;G1 G2 F2 F3;D5;E3 H3 H6 E6 E3;F6 G6 G5',
  },
  '119': {
    'clear':
        'E5 D5 C5;C4;B4 D4 D5 B5 B4;B2 C2 D2;C2 D2 E2;C2 D2 E2;F1 F2;F3 F2;B3',
    'alternate':
        'B5 C5 D5 E5;B2 C2;C4;C2;C3 C2 B2;C3 C2 B2;A2 B2;B2 C2 D2;C2 B2',
    'recovery':
        'E5 D5 C5 B5;D4;B2;C4 C3 B3 B2;B3 B2 C2;D2 C2 B2;B2 C2;C2 B2;C3 B3;'
        'A2 C2 C3 A3 A2;B4 D4 D5 B5 B4;A2 A1',
    'loss':
        'D5 C5;C2 B2;C4;C2;C3 C2 B2;C3 C2 B2;B2 A2;B5 B4 B3;B3 B2;B3 B2;C5 C4 B4;B4;'
        'C4 D4 D5 C5 C4;E3 F3;D5 C5;C3;D4 D3 C3 C2;A1 A2;D2 C2;E2 D2;A2 A1;D4;'
        'A2 B2 B3 B4;A2 A1;A1 A2;E3 F3 F2',
    'lastMove':
        'B5 C5 D5 E5;B2 C2;C4;C2;C3 C2 B2;B2 C2 C3;B2 C2;C2 B2;B2 C2;E3 E2;A1 A2;C5 C4;'
        'B3 B4 B5;F5 E5;B4 B5;D4 D5;E2 E3 E4 D4;D2 E3 D4 C3 D2;A1 A2;A3;A2 A1;D4;'
        'B2 D2 D5 B5 B2;B2 E2 E3 B3 B2;B4 B5;D2 C2',
    'withoutDiamond':
        'E5 D5 C5;C4;B4 D4 D5 B5 B4;B2 C2 D2;C2 D2 E2;C2 D2 E2;F1 F2;F3 F2;B3',
    'goalOrder':
        'E5 D5 C5 B5;C2 B2;E3;C2;C3 C2 D2 E2;C2 E2 E4 C4 C2;C3 C2;C3 C2;B3 D3 D5 B5 B3;'
        'E3 D3 D2;D3 E3 E4 E5;D5 D4 D3 D2;B3 B2 C2;E4 D4;B2 B3',
    'reverseGoalOrder':
        'E5 D5 C5 B5;D4;B2;C4 C3 B3 B2;B3 B2 C2;D2 C2 B2;B2 C2;C2 B2;C3 B3;'
        'A2 C2 C3 A3 A2;B4 D4 D5 B5 B4;A2 A1',
    'withEmperor':
        'E2;E5 D5 C5 B5;B2 B3;B3 B2;B3 B2;B2;B2 B3;B4 B3 B2;B4 B3;B3 B2',
    'withoutEmperor':
        'E5 D5 C5;C4;B4 D4 D5 B5 B4;B2 C2 D2;C2 D2 E2;C2 D2 E2;F1 F2;F3 F2;B3',
  },
  '120': {
    'clear': 'E4;B2 C2;B1 C1 C3 B3 B1;C1 C2 C3 B3;A2 H2 H6 A6 A2',
    'alternate': 'D4;F3 F2 F1 G1;H8 G8 F8 F7;E2 H2 H4 E4 E2;H4',
    'recovery': 'D4;F3 F2 F1 G1;G1 F1 F2;A6 B6 B5;B1 B2;G6 G7;E3 E4 E5 E6 D6;E3 F3 F2 E2',
    'loss':
        'B5 B6 C6 D6;D3 D2;F3 E3;C6 B6;F7 F8 G8 H8;C6 B6;F3 F2 F1 G1;F1 G1 H1;E4;F2 F1;'
        'D3 C3;E4 E3 F3;D2 D3 C3;E3 D3 D2 E2;C3 C2 D2 D3;C1 D2 C3 B2 C1;E3;G6;E3 F3;A5;'
        'A3;C1 D2 C3 B2 C1;A2 B2 B4 A4 A2;A3 A2;H1 H2 H3 H4;F4 F3 E3;E2 F3 E4 D3 E2',
    'lastMove':
        'E4;G5;F1 F2 G2;G2 G1;G1 F1 F2;F2 F1;G7 G6 F6;A6 B6 B5;E3 E2 F2 F1;G2 F2 E2;'
        'F1 F2 G2;F6 F7 F8;G6 F6 E6 D6;A3 A2;E2 E3 F3 F4;F4 F3 E3 E4;E4 F4 G4 H4;'
        'G2 H2 H1;F3 E3 E2;E2 E3;H2 H1;F2 G2 H2 H1;F8 G8;F3 F2 F1;F6 E6;H1 H2 G2;'
        'A3 E3 E6 A6 A3',
    'withoutDiamond': 'E4;B2 C2;B1 C1 C3 B3 B1;C1 C2 C3 B3;A2 H2 H6 A6 A2',
    'goalOrder': 'D4;G1 F1 F2 F3;F1 H1 H4 F4 F1;F1 F2;H4;E4',
    'reverseGoalOrder': 'D4;F3 F2 F1 G1;G1 F1 F2;A6 B6 B5;B1 B2;G6 G7;E3 E4 E5 E6 D6;E3 F3 F2 E2',
    'withEmperor': 'D4;F3 F2 F1 G1;H8 G8 F8 F7;E2 H2 H4 E4 E2;H4',
    'withoutEmperor': 'E4;B2 C2;B1 C1 C3 B3 B1;C1 C2 C3 B3;A2 H2 H6 A6 A2',
  },
};
