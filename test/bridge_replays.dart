const bridgeReplays = <String, Map<String, String>>{
  '101': {
    'clear': 'C4;E4;C2 B2 A2;C2 B2 B3 C3;A2;B3;A2 A3 B3 B4;A2 D2 D3 A3 A2;D3',
    'alternate':
        'C4;E4;C3 B3;F1 E1;B1;B2 C2;B3 C3 C2;C3;B3 C3 C2;C2 B2 B1;'
        'B4 F4 F6 B6 B4',
    'recovery':
        'C4;E4;C2 B2 A2;C2 B2 B3 C3;A2;B3;A2 A3 B3 B4;A2 D2 D3 A3 A2;D3',
    'loss':
        'C4;E4;E3 F3;E3 E4;A5 A6;B3 C3 C4;B2 A2 A1;F2 F1;F1 F2;E4 E3;B5 A5 A4;'
        'B5 B6;B3 B2;B4 B5;D6 C6;E4 E3;E3 E2;E3 E2;E2 E1;D2;F1 E1;A5;A2 A3 B3;'
        'A4 A3',
    'lastMove':
        'C4;E4;C2 B2;B3 C3;C3 C2;D6 C6;E4 E3 E2;C4 C3;F1 E1;D2;C2 D2 E2;'
        'E4 E3 F3;F2 E2;C3;B4 F4 F6 B6 B4;F1 E1 E2 E3 F3;B6 C6;E4 E3 E2;'
        'E3 E4 E5 E6;D4 D3 D2;D2 E2;E2 F2 F1;B2 D2 D3 B3 B2;F3',
    'withoutDiamond':
        'C4;E4;C2 B2 A2;C2 B2 B3 C3;A2;B3;A2 A3 B3 B4;A2 D2 D3 A3 A2;D3',
    'goalOrder':
        'C4;E4;C3 B3;F1 E1;B1;B2 C2;B3 C3 C2;C3;B3 C3 C2;C2 B2 B1;'
        'B4 F4 F6 B6 B4',
    'reverseGoalOrder':
        'C4;E4;C2 B2 A2;C3 C2 B2 B3;A2;B3;B4 B3 A3 A2;B3;B4 F4 F6 B6 B4;'
        'C2 E2 E6 C6 C2',
  },
  '102': {
    'clear':
        'D2 D3 E3;E1 D1 C1;D2 E2 E1 D1;D2;E2 E3;D3 D2 C2 C1;E1 E2 D2 D1;'
        'B1 C1 C2 C3;B4;C2;B1 C1',
    'alternate':
        'D2 D3 E3 E4;D1 C1;D1 D2 E2 E1;D2 D1 C1;D1 E1 E4 D4 D1;E1 D1 D2;D3 E3;'
        'B4;B2;D2 C2 B2 A2;A2',
    'recovery':
        'D2 D3 E3;E1 D1 C1;D2 E2 E1 D1;D2;E2 E3;D3 D2 C2 C1;E1 E2 D2 D1;'
        'B1 C1 C2 C3;B4;C2;B1 C1',
    'loss':
        'D5 D6 E6;E1 D1 D2 E2;C2 B2;B5 C5;D2 E2 E5 D5 D2;D2 E2;E6 F6;D2 D1;'
        'D2 E2;D2 D1 C1 C2;C1 D1;B1;E3;E2 D2;C2 C1;D2 D1;B5;B2 B1;E1 E2;B1 B2;'
        'C1 B1;B2 A2;C1 B1;C1 D1 E1;B1 B2;C2 B2;C2 B2 B1;E3;E2;D1 D2 E2 F2;'
        'F2 F1 E1;B2 B1',
    'lastMove':
        'D2 D3 E3 E4;F2 E2 E1;B4;F6 E6;D5 D6 E6;F1 F2;D2;E2 E1 D1 D2;D2;A2;A2;'
        'D1 E1 E6 D6 D1;E4 F4;C1 E1 E2 C2 C1;A2 D2 D3 A3 A2;B3;B3 B2 A2 A3;'
        'E4 E5;C1 D1 D3 C3 C1;B5 C5 C6;C4 C5;B1 C1 C2 C3;C2 C3 D3;D3 C3 B3;'
        'C1 C2 D2 D3;B2 C2 D2 E2;E2;A2 D2 D5 A5 A2;C3 B3;C1 E1 E2 C2 C1;'
        'A2 C2 C5 A5 A2;A2 C2 C5 A5 A2',
    'withoutDiamond':
        'D2 D3 E3;E1 D1 C1;D2 E2 E1 D1;D2;E2 E3;D3 D2 C2 C1;E1 E2 D2 D1;'
        'B1 C1 C2 C3;B4;C2;B1 C1',
    'goalOrder':
        'D2 D3 E3 E4;C1 D1;D1 D2 E2 E1;C1 D1 D2;D2;E2 E3 E4 F4;F4;E2 F2 F1;'
        'E1 F1 F2;F2 F1;B4;A2;A3;A4',
    'reverseGoalOrder':
        'D2 D3 E3 E4;C2 D2 E2 E1;C1 C2 D2;E2;E1 F1 F2;D3 D4 E4 F4;F4;E1 D1 C1;'
        'D1 C1;C1 B1;B1;B4;A2;A2;A4 F4 F5 A5 A4',
  },
  '103': {
    'clear': 'C5 D5 D4 C4;F4 G4 G7 F7 F4;F2 G2 G3 G4 F4;F4;D2',
    'alternate': 'C4 C5 D5;F4 G4 G7 F7 F4;F2 G2 G3 G4 F4;F4;A2 G2 G4 A4 A2',
    'recovery': 'C5 D5 D4 C4;F4 G4 G7 F7 F4;F2 G2 G3 G4 F4;F4;D2',
    'loss':
        'A6 A7;B2 B1;B7 B6 B5;B5 A5;A5 A6 B6;G6 F6;D4 C4;B2 A2;C5 D5;A2 A1;'
        'B5 C5 D5;B6 A6;D2;A4 B4 B3;E2 D2;B7;A3 A2 B2;D2 C2;E1 E2;E2 E1;F1 E1;'
        'F2 F1;F1 E1;B2;B4 B5;C4 B4;A3 A2;F1 E1 E2;F1 E1 E2;C2 C1;A3 B3;B5 A5;'
        'B6 B5;E2 E1;B5 C5;A1 B1 B2 A2 A1',
    'lastMove':
        'C5 D5 D4;F6 F7 G7;F6 G6 G5 F5;F2 E2 D2;A1 A2;F5 G5 G4 F4;G2;F1 E1 E2;'
        'A1 B1 B2;D4 D5;B1 B2;B1 B2 B3 A3;A4 A3;A3 B3 B2;E7 F7 F6;F4 G4;G6 F6;'
        'F1 F2 E2;E1 E2;F1 G1 G2;G2;F1;F2 F1 E1 E2;E2 E1 F1 G1;E1 E2;B2 B1;'
        'E2 F2;D5;A6 A7;B7 B6 B5;A3 A2 A1;A2 A3 B3;E1;F6;B7;F1 G1 G6 F6 F1',
    'withoutDiamond': 'C5 D5 D4 C4;F4 G4 G7 F7 F4;F2 G2 G3 G4 F4;F4;D2',
    'goalOrder': 'D4 C4 C5 D5;G5 G4 F4;F2 F1 G1 G2 G3;G3;G7 F7 F6',
    'reverseGoalOrder': 'C5 D5 D4 C4;F4 G4 G7 F7 F4;F2 G2 G3 G4 F4;F4;E2',
  },
  '104': {
    'clear': 'B2 C2 C3;D6;B3;C4 C3 C2 B2;B3 B2 B1 C1;B1 B2;B3 A3 A4 B4;B4',
    'alternate': 'D6;B6;C2;A2;B2 F2 F6 B6 B2;B7;C3 B3 B2 B1;B3',
    'recovery': 'B2 C2 C3;D6;B3;C4 C3 C2 B2;B3 B2 B1 C1;B1 B2;B3 A3 A4 B4;B4',
    'loss':
        'A5 B5;E3 E2;F6 G6;F3 G3 H3;B3 C3 C2;A3 A2;C2 C3;E2 E1;B2 B1;E2 E1;'
        'A3 A2;F6 G6;G7 G6 G5;G3 F3;E5;G7;G3 H3 H2;F5 G5 G6;A2 A3;F3 E3;'
        'H5 G5 G6',
    'lastMove':
        'D3;B3;C4 B4 B3 A3;A3 B3;A5 A4;C3 C4;C1 D1;C1 B1;A2;A5 B5;E2 F2;F2 F1;'
        'F2 E2 E1;F1 G1;F3 F2;E2 F2;D6;E1 F1 F2 G2;G2;E6 E5;B6',
    'withoutDiamond': 'D6;B6;C2;A2;B2 F2 F6 B6 B2;B7;C3 B3 B2 B1;B3',
    'goalOrder': 'D6;B6;C2;A2;B2 F2 F6 B6 B2;B7;C3 B3 B2 B1;B3',
    'reverseGoalOrder': 'D6;B6;C2;B3;B4 B3;B2 B1;B7;A3;B6 B5 B4 B3;B6;A2;A2',
  },
  '105': {
    'clear': 'D3;D2;E2 D2 D3;B3;D2 C2 C3;C3 C2 B2;B1 A1;C4 C3 C2;C4;C3',
    'alternate':
        'C3;C4;E3 D3;D2;B1 B2 C2;D3 E3 E5 D5 D3;D2 C2;B2 B3;B4 B3 B2;B4;'
        'B2 C2 D2;D2 C2;B3 B2 A2;A2;A3',
    'recovery': 'D3;D2;E2 D2 D3;B3;D2 C2 C3;C3 C2 B2;B1 A1;C4 C3 C2;C4;C3',
    'loss':
        'E5 D5;B5 B6;B6 B5;A3 B3;E3 E4;E2 E3;B3 B2;B2 B3;D5;C2 C3 D3;D5 E5;'
        'D3 D2 C2;E2 E3 D3;A1 B1;B3 B2;B5 B6;C2 D2 E2 E3;A4 B4;B4 B3;A1 A2;'
        'B3 B2;B2 B1;B2 B1;C6;A1 A2;A1 A2;E3;E4 E3 E2;E2 E3;E2 E3',
    'lastMove':
        'D3;B6 B5;B3 C3;D2 E2;B4 A4;A1 B1 B2 C2;C2 D2;D5 E5;E2 D2 C2;D5;'
        'C2 B2 B1;E2 E3;D4;D3;E5 E4 E3 E2;B2 C2 D2 D3;A2 B2 B4 A4 A2;'
        'A1 B1 B2 C2;D3;C2 D2 D3;B2 B3 A3;D2 C2 C3;D2 D3 E3 E4;E3 E2 D2;E3 E4;'
        'D4 D3 D2;E3 D3 D2 E2;C3 D3 D2 C2;C2;B4',
    'withoutDiamond':
        'D3;D2;E2 D2 D3;B3;D2 C2 C3;C3 C2 B2;B1 A1;C4 C3 C2;C4;C3',
    'goalOrder':
        'C3;C4;E3 D3;B1 B2;D2;D3 D4;D3 D2 C2;C2 B2;B3 B2 A2;A2;B1 A1 A2;'
        'B5 B4 A4;A4;B5 B4;D5 D4 D3 C3 B3;D4',
    'reverseGoalOrder':
        'D3;D2;E2 D2 D3;B3;B2 C2 C3;C2 C3;A2 B2 C2;B4 C4;B2;C2 B2 B3;A1 B1',
  },
  '106': {
    'clear':
        'B2 C2;F2;B2 C2 C3 B3;E1 E2;E1 F1;F5 E5 E4;E5;D2 C2 C3 C4 D4;E5;'
        'F1 E1 E2 D2 C2;C2;G5 F5;G5 G4;F2;E1 G1 G2 E2 E1;D2 G2 G4 D4 D2;'
        'E1 G1 G3 E3 E1;E1 F1 F5 E5 E1',
    'alternate':
        'D5;B3 C3 C2 D2;F1 G1;F1 G1;D6 D5 C5 C4 D4;C3 D3 D5 C5 C3;'
        'G1 F1 E1 E2 F2;F2;F2',
    'recovery':
        'D5;B3 C3 C2 D2;F1 G1;F1 G1;D6 D5 C5 C4 D4;C3 D3 D5 C5 C3;'
        'G1 F1 E1 E2 F2;F2;F2',
    'loss':
        'A3 B3 C3 C4 D4;G1 F1 E1;C2 B2;E1 E2;C5 B5;C4 C3;B5 C5;F5 E5 E4;'
        'A2 B2 C2;A3 A2 A1;A3;A3 A2;A1 A2;A1 A2;C2;D2 C2 B2;B1 A1;E1 F1;A1 A2;'
        'C3;C4 C5;C2 C3;F1 G1;F1 G1;F1 F2;B2;A3 A2;F1 E1;A3 A2;A2 A1;A3 B3;'
        'B3 A3;B3 C3;B2 C2;C4 C3;A2 A3',
    'lastMove':
        'B5 C5;B2 C2;B2 B3 C3 C2;F1 G1;C4 C5 B5;D5;C3 B3 B2;G1 F1;G1 F1 E1;'
        'C4 C5;F2 E2;D2 C2 C3;C2 C3;D5 D6;E2 D2 D3 D4;F2 G2;D6;E4 D4;B3 C3;'
        'F1 E1;E1 F1 F2;E5 D5 C5;G4 F4 F5;D2 D3 D4 C4;E1 G1 G2 E2 E1;C3;'
        'D3 D4 C4 C3 C2;F3 E3 E4 E5;D3 D4 D5 D6;G4 F4;E2 E1 F1 F2;E3 E4;C4;'
        'C2 D2 D3 C3 C4;E4;C4',
    'withoutDiamond':
        'D5;B3 C3 C2 D2;F1 G1;F1 G1;D6 D5 C5 C4 D4;C3 D3 D5 C5 C3;'
        'G1 F1 E1 E2 F2;F2;F2',
    'goalOrder':
        'D5;B3 C3 C2 D2;F1 G1;F1 G1;C2 D3 C4 B3 C2;B2 A2;C3 C2 D2 E2 F2;F2;'
        'E2 F3 E4 D3 E2;C3 D3 E3 F3 G3;G3',
    'reverseGoalOrder':
        'D5;B3 C3 C2 D2;D6 D5 C5 C4 D4;D4;G2 F2 F1 E1 E2;E2;E4;C2;'
        'C2 E2 E3 C3 C2;E2;C2 E2 E4 C4 C2;E1 F1 F4 E4 E1',
  },
  '107': {
    'clear': 'C5 D5 D6 C6;B3;E4;E3;E1 F1 F2;C6 C5 D5;D3;D2 E2 E3 F3 F4 F5 E5',
    'alternate':
        'C5 D5;B2;E2;E4;D3;D3;A4 A3 B3 B4 B5 A5;B1 A1;A4 A3 A2;A3 A2;E3 E2;E1;'
        'B1 A1;A4 A3 A2 B2;C5 D5 E5;F1 E1 E2 E3 D3 D2 C2;C2;C5 C6 D6;D3;B3;'
        'A2 E2 E3 A3 A2;E1;A2 D2 D3 A3 A2;C3;A2 C2 C3 A3 A2;E4 E3 E2 F2;E3;'
        'B3 E3 E5 B5 B3;B2 F2 F6 B6 B2;B2 E2 E5 B5 B2',
    'recovery':
        'C5 D5 D6 C6;B3;E4;E3;E1 F1 F2;C6 C5 D5;D3;D2 E2 E3 F3 F4 F5 E5',
    'loss':
        'B5 A5 A4;F1 E1;A4 B4 B5;A1 B1;A6 A5;B3 B2;E2;A3 B3;F2;A1 A2;D7 C7;'
        'C5 C6;D6 D5;A1 A2;A5 A4;D6 D5;A2 A1;C7 D7;A4 A3;D7 C7;F1 F2;A1 A2;'
        'B1 B2;A1 B1;B2 A2;C7 D7;D6 D5;B3 B2;B3 A3;A4 A3;A4 B4;A1 A2;D6 D5;'
        'D6 D5;B1 A1;A4',
    'lastMove':
        'D6 C6 C5 D5;C5 D5;D7 C7;A3 B3 B4;B2 B1 A1 A2;A2 A3;B2;D6 D5 E5;E3 E2;'
        'D5;E1 E2 F2;E1 F1;A2 A3 A4;E5 D5 C5;F1 F2 F3;C5;E6 F6;E1 F1 F2;'
        'E3 E2 F2 F1 E1;E3 E2 E1;E3 E4;F2 E2;E1 E2;E3 E2 F2 F1 E1;E2 F2 F3;'
        'E1 E2 E3 F3 F2 F1;F2 F3 E3 E2 E1;D2;A3 B3;B1 B2 A2 A1;D5 E5 F5;'
        'E1 E2 E3;D3 E3 E2 E1 F1 F2 F3;F3;E2 E3 E4 F4 F3 F2;B2',
    'withoutDiamond':
        'C5 D5 D6 C6;B3;E4;E3;E1 F1 F2;C6 C5 D5;D3;D2 E2 E3 F3 F4 F5 E5',
    'goalOrder':
        'D6 C6 C5 D5;E4;B2;B1 A1 A2;A1 B1;B1 A1;E1 E2 F2 F3 F4 F5 E5;E4;D3;A2',
    'reverseGoalOrder':
        'C5 C6 D6 D5;E4;C5 C6;C5 C6;C2;C3 C2;B5 A5 A4 B4 B3 C3 C2;C3;'
        'A2 F2 F5 A5 A2',
  },
  '108': {
    'clear':
        'C3 B3;C1 E1 E6 C6 C1;B3 C3 C2;F5;F3 F4 F5;D1 D2 C2 B2 B3;B3;'
        'D2 D3 D4 D5 C5;C5',
    'alternate':
        'E4 E5 F5;C3 B3;D6;C1 D1 D2;C4;D1 F3 D5 B3 D1;E3 D3 D4 C4 B4;B4;'
        'A4 A3 B3 B2 C2;C2',
    'recovery':
        'C3 B3;C1 E1 E6 C6 C1;B3 C3 C2;F5;F3 F4 F5;D1 D2 C2 B2 B3;B3;'
        'D2 D3 D4 D5 C5;C5',
    'loss':
        'E3 E2;D2 D1;D7 C7;G6 G5;E4 E3;E3 E2;E3 F3;B5 C5;F5;B5 C5;F3 F2;B3 B2;'
        'B3 C3;C1 C2;G5 G4;E4 E5;E5;E2 E1;G4 G5;C2 C1;F4 F3;F6 E6;E2 E1;F6;'
        'F6 F7;C1 C2;E5 E6;E1 E2 F2;E5 F5;E1 E2 E3;B2;E3 E2;E4 E5 E6 F6;B3 B4;'
        'G4 F4',
    'lastMove':
        'E5 F5;C3 B3;G4 F4;E4 E3;E2 E1;E1 D1 C1;E1 E2 F2;F2;G5 G6;D6;C3;C4 B4;'
        'D2 E2 F2;F5 G5 G6;C2 F2 F7 C7 C2;D1 D2;E2 D2 C2 B2;D1 C1 C2;C2 D2;E6;'
        'D1 C1 C2;E7 D7;C3 C2 C1;F3 E3 D3;G6 G7;F2 E2 D2;C2 C3 D3;D2 D3;'
        'E1 D1 C1 C2 B2;C3;C2 B2 B3 C3;D2 C2 C3;B2 C2 C3 B3 A3;D4 G4 G6 D6 D4;'
        'B4',
    'withoutDiamond':
        'C3 B3;C1 E1 E6 C6 C1;B3 C3 C2;F5;F3 F4 F5;D1 D2 C2 B2 B3;B3;'
        'D2 D3 D4 D5 C5;C5',
    'goalOrder':
        'E4 E5 F5;C3 B3;D6;C1 D1 D2;C4;D1 F3 D5 B3 D1;E3 D3 D4 C4 B4;B4;'
        'A4 A3 B3 B2 C2;C2',
    'reverseGoalOrder':
        'F5 E5 E4;B3 C3;D6;C1 D1 D2;C4;D2;G3 F3 E3 D3 C3;C3;C4 C3 D3 D2 C2;C4;'
        'A3 E3 E4 A4 A3',
    'withPopess':
        'C3 B3;C1 E1 E6 C6 C1;B3 C3 C2;F5;F3 F4 F5;D1 D2 C2 B2 B3;B3;'
        'D2 D3 D4 D5 C5;C5',
    'withoutPopess':
        'E4 E5 F5;C3 B3;D6;C1 D1 D2;C4;D1 F3 D5 B3 D1;E3 D3 D4 C4 B4;B4;'
        'A4 A3 B3 B2 C2;C2',
  },
  '109': {
    'clear': 'D5;A3 E3 E6 A6 A3;A2 H2 H3 A3 A2;C3 D3 E3 E2 F2;F2',
    'alternate':
        'E5;D2 D3 D4 D5 D6;E6 F6;A2 F2 F3 A3 A2;A3 B3;C5 E5 E6 C6 C5;D3;G6;D2;'
        'D2',
    'recovery': 'D5;A3 E3 E6 A6 A3;A2 H2 H3 A3 A2;C3 D3 E3 E2 F2;F2',
    'loss':
        'A2 A1 B1 C1;G1 G2;H3 G3;D6 E6;C3 C2;C2 D2;C1 C2;H6 H5;A2 A1;B3;H2 H1;'
        'H6 G6;A3 A2;A4 A3',
    'lastMove':
        'D5;A3 E3 E6 A6 A3;B2 H2 H3 B3 B2;C6 B6;D2;C3 C2 D2 D3;C2 D2;E3 E2 F2;'
        'B8 B7 C7;A2 A3 A4;E2 F2 F3;A3 A2 A1 B1 B2;G6;A1 B1 B7 A7 A1',
    'withoutDiamond': 'D5;A3 E3 E6 A6 A3;A2 H2 H3 A3 A2;C3 D3 E3 E2 F2;F2',
    'goalOrder':
        'E5;D2 D3 D4 D5 D6;E6 F6;A2 F2 F3 A3 A2;C3 B3 A3;C5 E5 E6 C6 C5;'
        'B2 G2 G3 B3 B2;G6;F6;A3 D3 D6 A6 A3;D6',
    'reverseGoalOrder':
        'D5;A3 E3 E6 A6 A3;B2 H2 H3 B3 B2;D3 E3 E2 F2 G2;A2 E2 E3 A3 A2;G2',
  },
  '110': {
    'clear':
        'E3;B2 E2 E3 B3 B2;B3 B2 C2 C1;E3 F3;C2;C4;B2 C2;C5 D5;E3;D2;D1 C1;'
        'D1 C1',
    'alternate':
        'C3;C4;E3;E3;D1 C1 C2 C3;C4 C3;C2 C3;B2 B3 B4;C3 C2 B2;C3 C2;B4 A4 A3;'
        'A4;C3 E3 E4 C4 C3;D2',
    'recovery':
        'E3;B2 E2 E3 B3 B2;B3 B2 C2 C1;E3 F3;C2;B3;B3 B4;B2 C2 C3;C3;D2;'
        'B2 E2 E5 B5 B2;E4;D2',
    'loss':
        'B4 B3 B2 C2;D1 C1;D5 C5;C2;B3;B4 B3;B3 A3;C5 D5;E3;E2 E3;D2 D1;D1 D2;'
        'C2 C3;E2 E3;C3 C2;D5;A4 B4;A3 A4;D1 D2 D3;A3 A4;D1 D2;D1 D2;D1 D2;'
        'D3 D4 D5;A3 A4;A3 A4;E3 F3;E2 E3;D2 D3 D4;D3 D4;E3 F3',
    'lastMove':
        'C5 D5;B3 B2 C2 C3;E3;D2 C2;E3 F3;A4 B4;C3;C4;D3;B2 B3;C2 B2 B3 C3;'
        'E5 E4 E3 E2;E2 E3 E4 E5;A3 E3 E4 A4 A3;C2 C3;A4 A3;C2 D2;E4;E3 E2;E3;'
        'D3 D2 C2 C3;D2 D1;E3 E2;E2 E3 D3;D1 C1;B4 C4;B5;C4 C5 B5;B5;B4 B3 C3;'
        'C3',
    'withoutDiamond':
        'E3;B2 E2 E3 B3 B2;B3 B2 C2 C1;E3 F3;C2;C4;B2 C2;C5 D5;E3;D2;D1 C1;'
        'D1 C1',
    'goalOrder':
        'E3;B2 E2 E3 B3 B2;B3 B2 C2 C1;F3 E3;C2;C4;C2 B2;E2;D5 C5;D2;E3 F3;F3;'
        'B3 B4 C4 C3 C2;C4',
    'reverseGoalOrder':
        'E3;B2 E2 E3 B3 B2;B3 B2 C2 C1;E3 F3;C2;C4;C2 B2;E2;C5 D5;D2;C1 C2;E3;'
        'E5',
  },
  '111': {
    'clear':
        'A2 D2 D5 A5 A2;B1 C1 C2 B2 B1;A2 D2 D4 A4 A2;A1 B1 C1 C2;C2 C1;C1 C2;'
        'C1 C2;B1 B2 C2;D5',
    'alternate':
        'D4;A4 A5 B5;D3 D4 D5;D5;A1;B1 B2;B1 B2;A5 B5 C5;A3;C3 B3;C5 B5 B6;'
        'A2 D2 D5 A5 A2;B3 D3 D5 B5 B3;A1 C1 C4 A4 A1;A2;B2 B1;A2 D2 D3 A3 A2',
    'recovery':
        'A2 D2 D5 A5 A2;B1 C1 C2 B2 B1;A2 D2 D4 A4 A2;A1 B1 C1 C2;C2 C1;C1 C2;'
        'C1 C2;B1 B2 C2;D5',
    'loss':
        'F3;B2 A2;D3 E3;A4;B3 A3;B3 B4;G2 G1;E5;F6 G6;G5 F5 E5;G3 G2 G1;F5 E5;'
        'E3 D3;E4 E3;G2 F2 F1 G1;D2 D3;E4 E3;A2 A1;E1 E2;F2 F1;D2 D3;C2;D3 D2;'
        'A2 A1;A1 A2;G3;F4',
    'lastMove':
        'A2 D2 D5 A5 A2;C2 C1 B1 B2;C4 B4 B5;C2 B2;B3;B3 B4;D3 D4;D2 E2;A2 A3;'
        'A5 A6;B3;A6 A5;D4;E2 D2;G1 F1;E1 G1 G5 E5 E1;G4 G5 F5;E2 E1;G1 G2;'
        'B3 A3;E2 D2;A4 A5 B5;F3 G3;F3;E3 E2 E1;B5;F1 E1',
    'withoutDiamond':
        'A2 D2 D5 A5 A2;B1 C1 C2 B2 B1;A2 D2 D4 A4 A2;A1 B1 C1 C2;C2 C1;C1 C2;'
        'C1 C2;B1 B2 C2;D5',
    'goalOrder':
        'A2 D2 D5 A5 A2;B1 C1 C2 B2 B1;C1 B1;A2 D2 D4 A4 A2;A1 B1 B2;D3 C3 C2;'
        'C3 C2;C2 C1;A2 A3 B3;A2 D2 D4 A4 A2;B4',
    'reverseGoalOrder':
        'A2 D2 D5 A5 A2;A2 D2 D4 A4 A2;C1 C2 B2;D5;B4 B3 B2 A2;B1 B2;'
        'A2 D2 D3 A3 A2;C1 B1;B1 C1;C1 B1',
    'otherFiring':
        'A2 D2 D5 A5 A2;B1 C1 C2 B2 B1;C1 B1;A2 D2 D4 A4 A2;A1 B1 B2;D3 C3 C2;'
        'C3 C2;C2 C1;A2 A3 B3;A2 D2 D4 A4 A2;B4',
    'withEmperor':
        'D4;A4 A5 B5;D3 D4 D5;D5;A1;B1 B2;B1 B2;A5 B5 C5;A3;C3 B3;C5 B5 B6;'
        'A2 D2 D5 A5 A2;B3 D3 D5 B5 B3;A1 C1 C4 A4 A1;A2;B2 B1;A2 D2 D3 A3 A2',
    'withoutEmperor':
        'A2 D2 D5 A5 A2;C1 B1 B2 C2;B3 B4 B5;A2 D2 D4 A4 A2;A2 D2 D4 A4 A2;'
        'D4 D3 D2;F3;E5;F3;A2 F2 F5 A5 A2;E4 E3 E2 E1;B6 A6;D3;B1',
  },
  '112': {
    'clear': 'B3;E2;F2 E2;D2;A2 D2 D3 A3 A2;E2 E1 D1;C2 C3 B3 A3',
    'alternate': 'E4;F1 E1 E2;F4 F3 E3;E2 E1 F1;D2;D2;C5;E1 F1;F1 E1',
    'recovery':
        'B3;E2;E2 F2;D2;F2 F1 E1 D1;A2 D2 D3 A3 A2;A3 B3 C3 C2;A2 D2 D3 A3 A2',
    'loss':
        'F6 E6;B2 A2 A3;B6 B5;E5;A3 A2;F5 F6;B3 B2;E5 F5;E5 E4;F1;E2 E1;A3 B3;'
        'B6;B6 A6;A2 B2;D1 C1;E4 E5;E5;F5 E5;A4 A3;C2 C1 B1;E5 E4;A2 A3;E4 E5;'
        'E1 E2 D2 D1',
    'lastMove':
        'B3;E1 F1;E2;E2 E1 F1;E2;A2 A3 B3;F3 F4;D2 C2;D3 D2 D1;D1 C1;F2 F1;'
        'D2 D1;A2 A3;E1 F1 F6 E6 E1;E6;E4 E5 E6;E2 E3 D3;E4 E3 F3;A2 A3;'
        'E3 E4 D4;E1 F2 E3 D2 E1;E4 F4;E2 D2 D1 E1;D2 D3 E3 E2;D4',
    'withoutDiamond': 'B3;E2;F2 E2;D2;A2 D2 D3 A3 A2;E2 E1 D1;C2 C3 B3 A3',
    'goalOrder': 'B3;E2;F2 E2;D2;A2 D2 D3 A3 A2;E2 E1 D1;C2 C3 B3 A3',
    'reverseGoalOrder':
        'B3;E2;A3 B3 C3;D2;D2;C1 C2;C2 C1;C1 C2;C1 C2;C1 C2;E2 F2 F6 E6 E2;E5',
    'withEmperor': 'B3;E2;F2 E2;D2;A2 D2 D3 A3 A2;E2 E1 D1;C2 C3 B3 A3',
    'withoutEmperor': 'E4;F1 E1 E2;F4 F3 E3;E2 E1 F1;D2;D2;C5;E1 F1;F1 E1',
  },
  '113': {
    'clear':
        'F4;C5;C3 C2 C1;C3;C3 C2 B2 B1;C1 B1 A1;A4 B4 B5 C5 C6;C6;'
        'D1 D2 C2 C1 B1;B2;B1 D1 D2 B2 B1;E2 E3 E4 D4;E4',
    'alternate':
        'C2;B5 C5 C4;A1 B1 B2 C2;B1 A1;C4 D4 D3 D2 C2;A1 B1 C1 C2;C5;'
        'D2 D1 C1 B1 A1;A1',
    'recovery':
        'C2;B5 C5 C4;A1 B1 B2 C2;B1 A1;C4 D4 D3 D2 C2;A1 B1 C1 C2;C5;'
        'D2 D1 C1 B1 A1;A1',
    'loss':
        'B5 B6;F2 E2 E3;B6 B7 C7;F3 G3;G6 F6;D7 E7;C2 D2 D1;C7;D2 D3;D2 D1;'
        'F7 E7;A6 B6 C6;C6;E4 E3;B7 B6;F2;C4 C5;D1 C1;B7 B6;F4 E4;G3 F3 E3 D3;'
        'C1 D2 C3 B2 C1;B1 B2;D1 D2;D2 D3;D3 D2 E2;C1 D1 D2 C2 C1;D2 C2;A1 A2;'
        'E4 E3;E3 E4;B2 B1;D2 D3;A2 A1;B2 B1;F2 E2',
    'lastMove':
        'F4;E3 F3 F4;G4 F4 F3 F2;F3 F2;F2 F3 E3;F3 F4 G4;F2 F3 E3;D6;E3 F3 F2;'
        'B2 B1;C1 D1 D2;B4 C4 C3;C2 D2 D1;C2 B2;D2 D1 C1 C2;E3 E2 D2;B7 B6;C5;'
        'D7 C7;C4 B4;B4 C4;D2 D3 C3;D2 C2 C3 D3;E7 E6;D1 D2 C2 C1 B1;C7 D7 E7;'
        'B4 B5;D1 D2 C2 B2;D6 D5 C5;A1 B1;D4 D3 D2 E2;B5 D5 D7 B7 B5;F4;'
        'C4 C3 C2 B2 B1;F3;B2',
    'withoutDiamond':
        'C2;B5 C5 C4;A1 B1 B2 C2;B1 A1;C4 D4 D3 D2 C2;A1 B1 C1 C2;C5;'
        'D2 D1 C1 B1 A1;A1',
    'goalOrder':
        'C2;B5 C5 C4;A1 B1 B2 C2;B1 A1;C4 D4 D3 D2 C2;A1 B1 C1 C2;C5;'
        'D2 D1 C1 B1 A1;A1',
    'reverseGoalOrder':
        'C2;C1 B1;B5 C5 C4;B2 B1 C1;C4 D4 D3 D2 C2;C4;A5 B5 B4 C4 C3;C4;C7;'
        'G6 F6 E6 D6 C6;C6;D2;C7;C2 D2 D4 C4 C2;C2 E2 E6 C6 C2',
    'withEmperor':
        'C2;B5 C5 C4;A1 B1 B2 C2;B1 A1;C4 D4 D3 D2 C2;A1 B1 C1 C2;C5;'
        'D2 D1 C1 B1 A1;A1',
    'withoutEmperor':
        'F4;C5;C3 C2 C1;C3;C3 C2 B2 B1;C1 B1 A1;A4 B4 B5 C5 C6;C6;'
        'D1 D2 C2 C1 B1;B2;B1 D1 D2 B2 B1;E2 E3 E4 D4;E4',
  },
  '114': {
    'clear': 'B3;E1 D1 C1 C2 C3 B3 A3;A3;C5 C6;C3 C2 C1;D1 F1 F2 D2 D1;E4;F5',
    'alternate':
        'F5;G3;C6;A5 A4;B4 A4 A3;C5;E1;B3;E2;E3;E3;E2 E1 D1 D2 D3 E3 F3;F3',
    'recovery':
        'B3;E1 D1 C1 C2 C3 B3 A3;A3;C5 C6;C3 C2 C1;D1 F1 F2 D2 D1;E4;F5',
    'loss':
        'E6 F6 F7 G7 H7 H8;B7 A7;D3 D2;H3 H4;H5 G5;B2 C2;A4 B4;F3 G3 G2 F2;'
        'A5 A4 A3;B7 B8;B4 A4 A3;H4 H5;H5 H4;D2 D1;C3;C2 C1;B5 B6;B3 A3 A4;F3;'
        'C1 D1;A5 A4;B4 B3;B6 B5;H4 H3;F2 E2;B2 B3;D1 C1;F2 F3;F1 F2;G3 F3 F2;'
        'H5;E2 E1;B2;C2 B2;C2 C1 D1;C2 C3',
    'lastMove':
        'C5 D5 E5;A7 B7;B4;D3 C3 B3 B4;C3 B3;F5;H4 G4 G5;G3 G4;F3 G3 G2;C5 D5;'
        'C6 C7;G3;C3 C2 D2 D1;D5 C5 C6;C2 C1 D1 E1 E2 F2;F1 E1 D1 C1;H3 H4;'
        'H8 H7 G7;D5 E5 E4;F2 F1 E1 D1 C1 C2;D1 C1 C2 B2;F3;H8 G8;G4 H4;H5 H4;'
        'H3 H4;C5 F5 F6 C6 C5;F2 E2 D2 D1 C1;B3 H3 H5 B5 B3;E5 E4;G5 H5;'
        'E4 E3 E2 D2 D1 E1;F3 F2 F1 E1 E2 D2;E1 E2 F2 F3 F4 G4 G5;C5;G7',
    'withoutDiamond':
        'B3;E1 D1 C1 C2 C3 B3 A3;A3;C5 C6;C3 C2 C1;D1 F1 F2 D2 D1;E4;F5',
    'goalOrder':
        'B3;A4 B4;H7 G7 F7 F6 E6;F7;F3 F2;F1 F2;E6 F6;B4 B5 A5 A4;F7;'
        'F2 G2 G6 F6 F2;G4 H4 H3 G3 F3 F4 F5;F5;E4;E2',
    'reverseGoalOrder':
        'B3;E1 D1 C1 C2 C3 B3 A3;A3;C5 C6;C3 C2 C1;D1 F1 F2 D2 D1;E4;F5',
    'withEmperor':
        'B3;E1 D1 C1 C2 C3 B3 A3;A3;C5 C6;C3 C2 C1;D1 F1 F2 D2 D1;E4;F5',
    'withPopess':
        'B3;E1 D1 C1 C2 C3 B3 A3;A3;C5 C6;C3 C2 C1;D1 F1 F2 D2 D1;E4;F5',
    'withoutEmperor':
        'F5;G3;C6;A5 A4;B4 A4 A3;C5;E1;B3;E2;E3;E3;E2 E1 D1 D2 D3 E3 F3;F3',
    'withoutPopess':
        'B3;E1 D1 C1 C2 C3 B3 A3;A3;C6 C5;C2 C3;D1 F1 F2 D2 D1;B3;C2 C1;'
        'B2 E2 E6 B6 B2;E2;E3',
  },
  '115': {
    'clear':
        'C3;C2 D2 E2 E3;D1;D3;C1 C2 D2 D1;C1 D1 D4 C4 C1;C3 C2 C1;D5 C5;C1 D1;'
        'C1 D1 D2',
    'alternate':
        'C5 D5;B2;E2;D2 E2 E3;F3 F4 E4;E3 E4 F4 F5;F2 F3 F4;E3;D3 D2 E2;D1 C1;'
        'C1 B1;C1 B1;E2 F2;D1 D2 C2;E4;E2;E2 D2 D3 C3;C3',
    'recovery':
        'C3;D1 E1 E2 E3;D2;C5 D5;D5 C5;B1 C1;C2 C1;B1 C1 C2;B1 C1 C2;'
        'B1 C1 C2 C3;C3',
    'loss':
        'E1 D1;F5 E5;B1 C1;E2 E1;E2 D2;C5 D5;D5 C5;D1 D2;E1 E2;F2 F3;C1 B1;'
        'B1 C1;E1 D1;E2 E3;F2 F3;C5 D5;D2 D1;C3 B3;C2 B2;B1 B2;B1 C1;B2 B1;'
        'B1 C1;B3;B3 B2;C5;F4 F3',
    'lastMove':
        'C3;C2 D2 E2;D1 E1 E2 E3;D1 D2 C2;C3 B3;D1;B2 B1;B2 B1;B1 B2;D2 D1;'
        'D2 C2 B2;E5 F5;E4 E3 E2;E1 E2 E3;F4 E4 E3;D2;C1 D1;E3 E2 D2 C2;B1 C1;'
        'D5 C5;E2;C3 C2;E4 E5;C5 D5;C3 B3;B1 C1;A2',
    'withoutDiamond':
        'C3;C2 D2 E2 E3;D1;D3;C1 C2 D2 D1;C1 D1 D4 C4 C1;C3 C2 C1;D5 C5;C1 D1;'
        'C1 D1 D2',
    'goalOrder':
        'C3;D1 D2 E2 E3;E2 F2 F5 E5 E2;F3 F2;F3 F2;F3 F2;D2;E3;D3;C3 C2;B1 C1',
    'reverseGoalOrder':
        'C3;D1 E1 E2 E3;D2;C1 B1;C1 B1;A2;A2;D1 C1 C2 B2;A2 D2 D3 A3 A2;'
        'A2 D2 D3 A3 A2;B2',
    'withEmperor':
        'C3;C2 D2 E2 E3;D1;D3;C1 C2 D2 D1;C1 D1 D4 C4 C1;C3 C2 C1;D5 C5;C1 D1;'
        'C1 D1 D2',
    'withoutEmperor':
        'C5 D5;B2;E2;D2 E2 E3;F3 F4 E4;E3 E4 F4 F5;F2 F3 F4;E3;D3 D2 E2;D1 C1;'
        'C1 B1;C1 B1;E2 F2;D1 D2 C2;E4;E2;E2 D2 D3 C3;C3',
  },
  '116': {
    'clear':
        'C5 D5 D6 C6;B5;A1 B1 C1 C2;G2 G3 F3 F4 F5;E4;G1 G2 F2 F3 F4;E6;D4;C2',
    'alternate':
        'E5;D2 E2 E3 E4 D4;E2 G2 G3 E3 E2;D4;F3 G3;C7 D7;D2;G3 G4;D2;D2 D3;'
        'D4 D3;D2 D3;D5 D4 D3;D4 D3 D2 C2 C1;C2;C4;D2 E2 E5 D5 D2;'
        'D3 F3 F4 D4 D3;G2;C5;B1 C1 C3 B3 B1;B2 G2 G3 B3 B2;B2 D2 D6 B6 B2;'
        'B6 C6 C7',
    'recovery':
        'C5 D5 D6 C6;B5;A1 B1 C1 C2;G2 G3 F3 F4 F5;E4;G1 G2 F2 F3 F4;E6;D4;C2',
    'loss':
        'G2 F2 F3 F4;B6 A6;A5 A4;B2 C2;C7 D7;C7 C6;B1 A1;E4;F3 E3;C1 C2 D2;'
        'E3 E4;G2 G1;C7 C6;D5 D4;E3 E2;F5;F2 G2 G1;G3 F3 F2;D5;D6 D5;C1 C2;'
        'D4 E4;B6 A6;C5 D5;E5 D5 D4;F2 E2;F2 E2 E3;G2;G3 F3;D6 D5 D4;A5 B5;'
        'A5 B5;F4;G4 G3;E2 E3 E4 F4;E3 E4',
    'lastMove':
        'C6 C5 D5 D6;B6 C6;C1 B1;C1 C2;C6 D6;C2 C1;E5;C5 D5;D5 D4 E4 F4;C6 B6;'
        'E4 E5;F4;D6 D5;D4;C6 C5 D5;E6 D6;B1 A1;A2;B2 G2 G4 B4 B2;C3 B3;'
        'C1 C2 B2;E3 E2;E2 D2 C2;E3 D3 D2;E5 E4 F4;C4 D4 D3;E5 E4 D4 D3;'
        'C1 C2 D2 E2;E3;E4 E3;B6 A6;D4 E4 E3 D3;A1 B1 C1 C2 D2;B3;'
        'D5 D4 D3 C3 C2;C3',
    'withoutDiamond':
        'C5 D5 D6 C6;B5;A1 B1 C1 C2;G2 G3 F3 F4 F5;E4;G1 G2 F2 F3 F4;E6;D4;C2',
    'goalOrder':
        'D5 D6 C6 C5;B2;F2 G2 G3 F3 F4;F4;A2 A1;A2 A1;D2;F6;D3 E3 E2;E5;'
        'E4 E3 E2 D2 C2;C2;C4;D5;C4 D4 E4 E5;D2 E2 E3 D3 D2;A2 B2 B1;E2 D2;B2;'
        'E3;C2 F2 F5 C5 C2;F6 F5;G2 F2',
    'reverseGoalOrder':
        'D5 C5 C6 D6;B4 D4 D6 B6 B4;C5 C6;B4 C4 D4;E2;F3 G3 G2 F2 E2;E2;'
        'G2 F2 E2 E3 E4;E4;D2;C2;F5;D4 E5 D6 C5 D4;B2',
    'withEmperor':
        'C5 D5 D6 C6;B5;A1 B1 C1 C2;G2 G3 F3 F4 F5;E4;G1 G2 F2 F3 F4;E6;D4;C2',
    'withoutEmperor':
        'C5 C6 D6 D5;B2;A1 B1 C1 C2;A1 B1;B1 A1;G2 F2 F3 F4 F5;F5;'
        'F3 F2 E2 D2 C2;C2;B1',
  },
  '117': {
    'clear': 'B3;F1 F2 E2;F6;F2',
    'alternate': 'E5;E1 F1 F2 G2 G3;F2;G4 G3 G2 F2 F1 E1;B4',
    'recovery': 'E5;E1 F1 F2 G2 G3;F2;G4 G3 G2 F2 F1 E1;B4',
    'loss':
        'C7 B7;A5 A6;C2 C1;B3 A3;B7 B6;D6 E6;D2;B2 C2 C3;G2 G3;D6 E6;A5 A6;'
        'D1 C1;G2;C3 B3',
    'lastMove':
        'E5;G3 G2 F2 F1;F6 E6 E5;D2 D1 E1 F1;D1 E1;D1 D2 E2;C6 C7 B7;'
        'B3 C3 C2 D2 D3;E2 D2 D1 C1;D3 D2 D1 E1 E2 E3;B5;D1;D6;F4',
    'withoutDiamond': 'B3;F1 F2 E2;F6;F2',
    'goalOrder': 'E5;G3 G2 F2 F1;F6 E6 E5 D5;D2 D1 E1 F1 F2 E2;B4;E2',
    'reverseGoalOrder':
        'E5;G3 G2 F2 F1;F2;F1;F2;E2 G2 G3 E3 E2;B3 B2;B7 C7 C6;'
        'C2 D2 D3 C3 B3 B2;B5',
    'withEmperor': 'B3;F1 F2 E2;F6;F2',
    'withEmpress':
        'E5;G3 G2 F2 F1;D6;C6;D2 D1 C1 C2 B2 B3;B3;E6;F5;F1 E1 E2 F2 G2;D7;'
        'C3 C2 D2 D3;F4;G2',
    'withoutEmperor': 'E5;G3 G2 F2 F1;F2;F1;F2;G4;F4',
    'withoutEmpress': 'B3;F1 F2 E2;F6;F2',
  },
  '118': {
    'clear': 'D6;F2 G2 G1;F8 F7 E7 D7 D6;E3;D3 E3 E4 E5 D5;D6;D6;D3',
    'alternate':
        'F2;G1 G2 F2;F2 G2 G1;F2 G2 G1 H1;D5 D4 D3 E3 F3;D6;H4 H3 H2 H1 G1;G1;'
        'D3',
    'recovery': 'D6;F2 G2 G1;F8 F7 E7 D7 D6;E3;D3 E3 E4 E5 D5;D6;D6;D3',
    'loss':
        'B7 C7 C8;F8 F7 E7;G2 H2 H3 H4;B5;A3 A2;C7 B7;H1 H2 H3;A1;A2 A3 B3;'
        'D7 D8;E5 D5;E4 E3;F6;A3 A2;D5;E3 E4 D4;A2 A1;G7 G6;E4 E3;F6 G6;H2 H1;'
        'G6 F6;G2 G1;A3 A2;A3 A2;E6;E6 E5;E6 E5;E5 E4 E3;D6;C3 C2;E4 E5 D5;'
        'A3 A2',
    'lastMove':
        'E6 F6;E3 H3 H6 E6 E3;D5;F3 F2 G2 G1;H1 G1;H1 G1;G6 H6;E7 F7;H5 H4;D7;'
        'D3 D4 D5;H3 H2 H1;E3 H3 H6 E6 E3;F2 H4 F6 D4 F2;E3 E4 D4 D5;D3 C3;'
        'G5 G4 F4 E4;G6 G5;C7 B7;G2 G3;D7;D6 D5 D4 D3;F6 F7 G7;C2 B2;C7 C6;D6;'
        'H2 H1 G1 G2 G3;G6 H6;D7 D8;G4;C3 C2 B2 B1 A1;F7;A1',
    'withoutDiamond': 'D6;F2 G2 G1;F8 F7 E7 D7 D6;E3;D3 E3 E4 E5 D5;D6;D6;D3',
    'goalOrder':
        'D6;F8 F7 E7 D7 D6;D7;A1 B1 B2;C3 D3 D4 D5 D6;D5;D3;E3;F7;D3;C4 B4;'
        'B2 B1;B1 B2',
    'reverseGoalOrder':
        'D6;F2 G2 G1;H1 G1;H3 H2 G2 G3 F3;F3;G2 F2;F8 F7 E7 D7 D6;D7;'
        'B1 C2 B3 A2 B1;A3 D3 D6 A6 A3;B2 C3 B4 A3 B2;C2 E4 C6 A4 C2',
    'withEmperor': 'D6;F2 G2 G1;F8 F7 E7 D7 D6;E3;D3 E3 E4 E5 D5;D6;D6;D3',
    'withoutEmperor':
        'F2;F2 G2 G1;F2 G2 G1 H1;B3;D5 D4 E4 E3 F3;F3;F3 E3 E4 D4 D3;D4;B1 B2;'
        'B2 B1',
  },
  '119': {
    'clear':
        'E5 D5 C5;E3;C5 C4;A3 A2 B2;B2;C2 C3 B3;B4 D4 D5 B5 B4;B3 B4 C4;'
        'B2 E2 E5 B5 B2',
    'alternate':
        'E5 D5 C5 B5;E3;C5 C4;C2 C3;C3 B3;C2 E2 E5 C5 C2;C4 C3 B3 A3;'
        'B2 E2 E3 B3 B2;C2 B2',
    'recovery':
        'E5 D5 C5;E3;C5 C4;A3 A2 B2;B2;C2 C3 B3;B4 D4 D5 B5 B4;B3 B4 C4;'
        'B2 E2 E5 B5 B2',
    'loss':
        'E3 E4;E2 E3;B2 B3;A3 A2;E4 E3;C5 B5;B5 C5;C2;D2 C2;E4 E3;E2 E3 F3;'
        'A2 B2;A3 A2 A1;A2 A1;A2 A1;E2 E3;F3 E3;E4 E3 E2;E2;A2 A1;A2 A1;A1 A2;'
        'E3 E2;E3 E2;E3 E2;E2 F2;E2 F2;E2',
    'lastMove':
        'D2;B5 C5 D5;B4 B5;B3 B2 C2 D2;C4;B3 B2;D2;C2 B2;C3;C2 C3;B2;F3 E3;'
        'F2 F1;C4 C3;C3 C2;C2 D2;D5 D4;D4 D5;D3 E3;E3 E2;E3 D3 C3;C4;A2 A1;'
        'C2 D2;D3 D2;E2 E3 D3 D2;D4;B6',
    'withoutDiamond':
        'E5 D5 C5;E3;C5 C4;A3 A2 B2;B2;C2 C3 B3;B4 D4 D5 B5 B4;B3 B4 C4;'
        'B2 E2 E5 B5 B2',
    'goalOrder':
        'B5 C5 D5 E5;E3;A3 A2 B2;B2;C5 C4;B2 C2 C3 B3 B2;B3 B2 C2 C3;C2 B2;'
        'B3 B2 C2;B2 B3;A3 B3 B4 C4 C3;E2 E3 E4 E5;D2 E3 D4 C3 D2;C4',
    'reverseGoalOrder':
        'B5 C5 D5 E5;E3;C5 C4;C2 C3 B3;B3 C3;C2 B2;B5 B4 B3;C4;B2 E2 E3 B3 B2;'
        'C5;A3 B3 B2',
    'withEmperor':
        'E5 D5 C5;E3;C5 C4;A3 A2 B2;B2;C2 C3 B3;B4 D4 D5 B5 B4;B3 B4 C4;'
        'B2 E2 E5 B5 B2',
    'withoutEmperor':
        'D2;B5 C5 D5;B4 B5;B3 B2 C2 D2;C4;B3 B2;D2;C2 B2;C3;C2 C3;B2;F3 E3;'
        'F2 F1;C4 C3;C3 C2;C2 D2;D5 D4;D4 D5;D3 E3;E3 E2;E3 D3 C3;C4;A2 A1;'
        'C2 D2;D3 D2;E2 E3 D3 D2;D4;B6',
  },
  '120': {
    'clear':
        'E4;E5 E4;E2 E3 F3;G5;F3 F2 G2 H2;F1 F2;A3;A2;B2 C2 C1 B1 A1;A1;'
        'F3 H5 F7 D5 F3;C2 E2 E4 C4 C2;C1 B1 A1 A2 B2;B2',
    'alternate':
        'D4;F3 F2 F1 G1;G1 F1 F2;F1 F2;F3 F2;E3 E4 E5 E6 D6;H2;F1 F2 E2 D2 C2;'
        'C2',
    'recovery':
        'D4;F3 F2 F1 G1;G1 F1 F2;F1 F2;F3 F2;E3 E4 E5 E6 D6;E6;F1 F2 E2 E3 F3;'
        'F3;F2',
    'loss':
        'F7 F8 G8;F8 G8;B5 B6 C6;D3 D2;G1 G2 F2 F3;H4 H3;A3;B5 A5;E3 E2;H8 G8;'
        'F2 F1 G1;A3 A2 A1;C6 B6;B1 A1 A2;F7 G7;B1;E2 E3;B3 B2;F2 F3;G1 H1;'
        'E2 F2;C6 B6;B3 B2;A1 A2;B3 A3;C2 B2;C1 B1;F2;C3 B3;F2 F3 E3;G2 F2 F1',
    'lastMove':
        'D4;G5 G4;F7 F8 G8 H8;G4 F4 F3;F7 F6;F1 G1;H3;A3 A2 A1;E4 E5 E6 D6;'
        'H4 H3;A2 B2;G8 G7;E3 E4;E3 E2 F2 F1;H4 H5 G5;D4 D5;C1 C2 D2 D3;A2 A1;'
        'A2 A3;A1 C1 C2 A2 A1;G1 H1 H2;B5 B6;C2 B2 B3;B7 B6;B5 A5;D6;C2 D2 E2;'
        'E3 E2 D2 C2 B2;B2;D2 C2 C1 B1 A1;A1',
    'withoutDiamond':
        'D4;F3 F2 F1 G1;G1 F1 F2;F1 F2;F3 F2;E3 E4 E5 E6 D6;H2;F1 F2 E2 D2 C2;'
        'C2',
    'goalOrder':
        'D4;F3 F2 F1 G1;G1 F1 F2;F1 F2;F3 F2;E3 E4 E5 E6 D6;E6;F1 F2 E2 E3 F3;'
        'F3;F2',
    'reverseGoalOrder':
        'D4;F3 F2 F1 G1;G1 F1 F2;F1 F2;F2 F3;E3 E4 E5 E6 D6;H2;F1 F2 E2 D2 C2;'
        'C2',
    'withEmperor':
        'D4;F3 F2 F1 G1;G1 F1 F2;F1 F2;F3 F2;E3 E4 E5 E6 D6;H2;F1 F2 E2 D2 C2;'
        'C2',
    'withoutEmperor':
        'E4;E5 E4;E2 E3 F3;G5;F3 F2 G2 H2;F1 F2;A3;A2;B2 C2 C1 B1 A1;A1;'
        'F3 H5 F7 D5 F3;C2 E2 E4 C4 C2;C1 B1 A1 A2 B2;B2',
  },
};
