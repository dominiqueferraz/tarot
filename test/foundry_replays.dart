const foundryReplays = <String, Map<String, String>>{
  '121': {
    'clear':
        'C3;G2 F2 F1;A5 B5 B4 C4;A2 B2 B3 C3;A2 F2 F5 A5 A2;A3 F3 F6 A6 A3',
    'alternate':
        'C3;B3 B4 C4 D4;E2 D2 C2;C2;D1 C1 B1 B2;C1 F1 F4 C4 C1;C3 C2 B2;B2',
    'recovery':
        'C3;B3 B4 C4 D4;E2 D2 C2;C2;D1 C1 B1 B2;C1 F1 F4 C4 C1;C3 C2 B2;B2',
    'loss':
        'C3;E2 E1 D1;D6 C6;E3 E2;F4 E4;F3 G3;D3 D2;D5 D6;G4 G3;E4 E3;F6 F5 G5;'
        'B5;E3 E4;C4 B4;D1 D2;G3 G4;E4 E3 E2;C2 C3;A3;A2 A3;E6 F6;C3 C2;E3 E4;'
        'F2 F1;A2 A3 A4 A5;D2 D1',
    'lastMove':
        'C3;B3 B4 C4 D4;F2 F1;B1 C1;B3 C3;E2 E3 D3;F2 E2;C5 C4;G4 F4 E4;B4 C4;'
        'E2 F2;G2;D6 C6 C5;C1 D1;E3 E2 E1;E2 E1;D5 D6;E2 F2;C6;E2 E1;E2;E3 E4;'
        'F6 F5;C3 C2;C3 B3 A3;A3',
    'withoutDiamond':
        'C3;G2 F2 F1;A5 B5 B4 C4;A2 B2 B3 C3;A2 F2 F5 A5 A2;A3 F3 F6 A6 A3',
    'goalOrder':
        'C3;G2 F2 F1;B5 B4 C4 D4;B1 B2 C2;C1 B1;B2 A2 A3;A3;F6 F5 G5;A3 A4;E5;'
        'B6',
    'reverseGoalOrder':
        'C3;B3 B4 C4 D4;B1 C1;F4 G4 G5;F3 F2 G2;E5;D3 D2 C2;G3 G2;C2;'
        'D2 E2 E5 D5 D2;B6;G3;C6 D6 D5 C5;C6;C3 D3 D2 D1;C1;A3;A2 F2 F6 A6 A2;'
        'A2 D2 D3 A3 A2',
  },
  '122': {
    'clear':
        'B3;D3;C3 D3 D5 C5 C3;A1 F1 F2 A2 A1;B1 D1 D6 B6 B1;B6 B5 B4;C4 C3 B3;'
        'B1 E1 E4 B4 B1;D7 D6 C6;C5',
    'alternate':
        'E4 D4;E5;B2 C2 C1;D5;F2 E2 D2;C3 C4 C5;B3;E6 F6 F7;C6 B6;F7;E7 E6 F6;'
        'F6;E4;B2 B3;C5 C4 B4;D4 D3 E3;C1 E1 E7 C7 C1;B2 D2 D7 B7 B2;E7;'
        'D5 F5 F7 D7 D5',
    'recovery':
        'B3;D3;C3 D3 D5 C5 C3;A1 F1 F2 A2 A1;B1 D1 D6 B6 B1;C3 C4 C5;B6 B5 B4;'
        'C5;D4 D5 C5;C5',
    'loss':
        'D5 D6 D7 C7;A5 A6;E6 F6 F7;B1 C1;D2 D3 C3;E6 F6;D2 D3;C2 D2;D1 C1;'
        'F3 F2;B2 B1;A1 A2;D2 C2;F6 E6;E2 E1;B1 B2;A1 A2;B1 B2;E2 E1;B1 A1;'
        'B1 A1;B1 A1;A1 A2;E2 D2;E1 D1;D1 E1;D1 E1;C1 D1;F6 E6',
    'lastMove':
        'B3;E5;E1 D1;C5 D5;F2;E2 D2;F6 E6;E2 E1 D1;D6 D7 E7;D7;D6 C6 C5;'
        'E1 D1 D2;D4 D3 D2;C3;D2 E2 E3;F3 F2 F1 E1;B2 B3 B4;E3 E2;E2 E1;D4 E4;'
        'D7 E7;D2 D3 D4 D5;D1 E2 D3 C2 D1;E2 E3;F6 F5;C1 E1 E4 C4 C1;D2;'
        'C5 D5 E5 E6;B6 B5 B4',
    'withoutDiamond':
        'B3;D3;C3 D3 D5 C5 C3;A1 F1 F2 A2 A1;B1 D1 D6 B6 B1;B6 B5 B4;C4 C3 B3;'
        'B1 E1 E4 B4 B1;D7 D6 C6;C5',
    'goalOrder':
        'B3;D3;C3 D3 D5 C5 C3;A1 F1 F2 A2 A1;A2 D2 D3 A3 A2;D2 C2 C1;C2;'
        'B3 D3 D6 B6 B3;D6 D7 C7;C7;A1 C1 C3 A3 A1;B1 D1 D4 B4 B1',
    'reverseGoalOrder':
        'B3;D3;E4;C2 E2 E4 C4 C2;B4 C4;B2 E2 E3 B3 B2;D3 D2;B2 A2;D2 D1 C1;C1;'
        'D1 F1 F3 D3 D1;D2 D1 C1;D3 E3 E4 E5;C7 D7 D6 E6;C1 E1 E3 C3 C1;'
        'D1 E1 E5 D5 D1;D5;D3 D2 C2 C1;E4 E5 E6;B5 B6;D7 D6;D3;D5 D4 C4;'
        'D3 E3 F3;C1 D1;D1 F1 F2 D2 D1;E3 E2 F2;F2',
  },
  '123': {
    'clear':
        'D1 G4 D7 A4 D1;A3 E3 E6 A6 A3;A2 D2 D5 A5 A2;B1 E1 E6 B6 B1;B7;'
        'B3 B2 A2 A3 A4 B4;B4',
    'alternate':
        'D3;D2 E2 E3 E4 D4 C4;C4;A3 E3 E6 A6 A3;A1 D1 D6 A6 A1;A1 E1 E7 A7 A1;'
        'A1 D1 D6 A6 A1;B1 C1 D1 D2 C2 C3;A2 C2 C6 A6 A2;A3 B3',
    'recovery':
        'D1 G4 D7 A4 D1;A3 E3 E6 A6 A3;A2 D2 D5 A5 A2;B1 E1 E6 B6 B1;B7;'
        'B3 B2 A2 A3 A4 B4;B4',
    'loss':
        'G5 G6;F2 E2;C3 C4;D7 C7;E3 E4;E6 E7;C7;F7 E7;E5 E6 E7;C4 B4;B6 A6;'
        'B3 B2;E3 D3 C3;E4 E3 E2 E1;F3 F2;A1 A2 B2 C2;A6 A7;E4 E3;E2 E3;C5 B5;'
        'B3 A3 A2;A4 A3;B5 C5;A1 A2;A2 A1;C6 C5;A1;B2 B3;A1 B1;B4;D1;'
        'D2 E2 E4 D4 D2;B1 B2;D3 D2;E4 D4 C4 C5;F3 E3',
    'lastMove':
        'D1 G4 D7 A4 D1;A3 E3 E6 A6 A3;A2 D2 D5 A5 A2;C3;A3 A2 B2;'
        'B1 E1 E3 B3 B1;E3 E2 E1;G6 G5;D4 D5 C5;D7 E7 F7;A6 A5 B5;A2 A1;B1 B2;'
        'C1 B1;B6 C6 C7;F3 F2;A4;A2 A1 B1 B2;G4 F4 F3 F2;B7 B6;B1 B2 C2 D2 E2;'
        'A4 A5;C6 B6;D5 D4 D3;A1 C1 C4 A4 A1;E3;A4 E4 E5 A5 A4;D4 D5 D6;'
        'E7 E6 E5 E4 F4;F4 F3 E3 D3 D2;G3;D1 D2;D2;D2 E2 F2 F3 F4 E4;'
        'A1 B1 C1 C2 D2;C2 F2 F7 C7 C2',
    'withoutDiamond':
        'D3;D2 E2 E3 E4 D4 C4;C4;A3 E3 E6 A6 A3;A1 D1 D6 A6 A1;A1 E1 E7 A7 A1;'
        'A1 D1 D6 A6 A1;B1 C1 D1 D2 C2 C3;A2 C2 C6 A6 A2;A3 B3',
    'goalOrder':
        'D3;C3 D3;D1;A1 B1;A2 A1;A1 A2;E3 E4 D4 D5 E5 F5;B2;A1 E1 E7 A7 A1;C7;'
        'E7 E6 E5 F5 F4 F3;A1 D1 D3 A3 A1;A6;A1 E1 E3 A3 A1',
    'reverseGoalOrder':
        'D1 G4 D7 A4 D1;A3 E3 E6 A6 A3;A2 D2 D5 A5 A2;B1 E1 E6 B6 B1;B7;'
        'D3 D2 C2 C3 C4 B4;A2 D2 D6 A6 A2',
  },
  '124': {
    'clear':
        'A5 F5 F7 A7 A5;B1 F1 F7 B7 B1;E8 E7 E6 F6 F5;F6;C1 D1 E1 F1 F2;F2',
    'alternate': 'D2 F2 F7 D7 D2;C4 C5;B2 F2 F7 B7 B2;B8;E4 E5 E6 E7 F7;E6',
    'recovery':
        'A5 F5 F7 A7 A5;B1 F1 F7 B7 B1;E8 E7 E6 F6 F5;F6;C1 D1 E1 F1 F2;F2',
    'loss':
        'C7 D7;F5 G5;C1 B1;E1 F1;E1 F1;F3 E3;E3 D3;F4 G4;D6 E6;C5 B5;D1 E1;'
        'F8 E8;F1 E1;E8 F8;B3;C4 C5;C3 C2 D2;C5 C4;C2 D2;D1 C1;D5 C5;E3',
    'lastMove':
        'A5 F5 F7 A7 A5;A4 C4 C6 A6 A4;E7;A4 D4 D6 A6 A4;D3;E5 E6 F6;A4 B4 B5;'
        'E3 F3 F2 G2;G1 F1 F2;E2 E1;E1 E2 D2;E2 E1;D5 D4;D5 C5 C4;D5 D6;C1 D1;'
        'B2 C2 D2 D1 C1;C2;E8 F8;D1 D2 D3 C3 C4;D1 F1 F3 D3 D1;A4 D4 D7 A7 A4',
    'withoutDiamond':
        'A5 F5 F7 A7 A5;B1 F1 F7 B7 B1;E8 E7 E6 F6 F5;F6;C1 D1 E1 F1 F2;F2',
    'goalOrder':
        'D2 F2 F7 D7 D2;D2 F2 F7 D7 D2;E5 E4 E3 E2 E1;E5;D3 E3 E2 E1 D1;D3 C3;'
        'D3;C2 D2 D5 C5 C2;C1 F1 F5 C5 C1;E1 F1 F7 E7 E1;E4;G1',
    'reverseGoalOrder':
        'A5 F5 F7 A7 A5;B1 F1 F7 B7 B1;F7 E7 E6 E5 F5;E3 F3 F7 E7 E3;'
        'A4 F4 F6 A6 A4;B5 A5 A6 A7 A8;A8',
  },
  '125': {
    'clear':
        'D5 D4 C4 B4;D4 F4 F5 D5 D4;B2 D2 D5 B5 B2;D5;A2 E2 E6 A6 A2;'
        'A2 D2 D6 A6 A2',
    'alternate':
        'C3;F3 E3;D4 C4 C5;D2 C2;D4 D3 D2;D2 E2 E1;E3 E2;C5;F4 F5;D4 D3;A1 A2;'
        'A1;A3 A2;A4 A3 A2;A3 A2;A1 A2;A2 D2 D3 A3 A2;B2 D2 D3 B3 B2;C3;E5;'
        'A3 E3 E6 A6 A3;C6 D6 D5;A2 F2 F4 A4 A2;A2 D2 D6 A6 A2',
    'recovery':
        'D5 D4 C4 B4;D4 F4 F5 D5 D4;B2 D2 D5 B5 B2;C5 C4 C3;D5;F5 F4 E4 D4;'
        'B1 B2 C2;C2 B2 B3',
    'loss':
        'F4 F5 F6;B2 C2;D4 D5 D6;F2 F1;F4 F3;C3;C2 C3;B3 A3;A2 A3 A4;'
        'A1 A2 B2 B3;F1 F2;C4 D4;D6 D5;D3 D4;A2 A1;A2 B2;A1 A2;A1 A2;A2 A1;E5;'
        'E2 E3;E2 E3 D3;B2 C2;E3 D3;E3 E2',
    'lastMove':
        'D5 D4 C4 B4;C2 D2;D3 D4 C4 C3;D2 C2 C3 B3;A3 D3 D5 A5 A3;E1 F1;E2 F2;'
        'F2 E2 E3 E4;E3 E2;D3 D2 C2;E1 E2;E2;A2 D2 D4 A4 A2;D6 C6;D5 D4;'
        'E1 E2 E3;A6 A5;F2 E2;E3 E4;A6 A5;A1 A2 A3;A4 A3 A2 B2;D3;B2;'
        'A3 C3 C4 A4 A3',
    'withoutDiamond':
        'D5 D4 C4 B4;D4 F4 F5 D5 D4;B2 D2 D5 B5 B2;D5;A2 E2 E6 A6 A2;'
        'A2 D2 D6 A6 A2',
    'goalOrder':
        'D5 D4 C4 B4;E5;F1 F2;F1 F2;D2;E2 F2 F1;A5 B5 B6;B6;B4 B3 B2;B2 B3 C3;'
        'A1;C2 D3 C4 B3 C2;A4 A3',
    'reverseGoalOrder':
        'D5 D4 C4 B4;D4 F4 F5 D5 D4;B2 D2 D5 B5 B2;F6 F5 F4;A2 C2 C4 A4 A2;'
        'A2 D2 D4 A4 A2;F1 F2;F3 F2;F3 F2',
  },
  '126': {
    'clear':
        'D4;A3 F3 F5 A5 A3;C1 E1 E6 C6 C1;A2 E2 E4 A4 A2;'
        'F1 E1 D1 D2 E2 E3 D3 D4;D4',
    'alternate':
        'C6 C5;D4;F3;A2 F2 F3 A3 A2;C3 B3 A3 A4;B3 A3;F2 F3 G3;C6 C5;C2 C1;'
        'F3 E3 E2 E1;C5 D5 D4 C4 B4 A4 A5;A4 A5;D2 E2;A2 B2;E3 E2;A2 A3;B5;E6;'
        'B4 B3;A4 A5;A5 A6;E2 E1;C4 C3 D3 D2;F6 G6;G2 F2;B1 B2;D7 D6;B2 C2;'
        'B1 F1 F2 B2 B1;C2 D2 D3;A3 A2;B3 A3;E2 E3 F3;D1 F1 F6 D6 D1;'
        'D3 D4 E4 E5 E6 D6 D7 C7;C7',
    'recovery':
        'D4;A3 F3 F5 A5 A3;C1 E1 E6 C6 C1;A2 E2 E4 A4 A2;'
        'F1 E1 D1 D2 E2 E3 D3 D4;D4',
    'loss':
        'D6 D5;A2 B2;B1 B2 C2;E1 D1;E1 D1;B3 C3;B5;B1 B2;E1 D1;A4 A5 B5;G2 G3;'
        'G3 G4;E1 D1;B2 B1;D5 C5 B5;E3 E2;C6 C5;G2 G3 F3;A3;C5 C6;D1 D2;G3 G2;'
        'C2 C1;D2 D1;G3 G2;C1 C2;B2 C2;C1 B1;B1 C1;C2 B2;C2 C1;C1 B1;F2;B5;'
        'C1 D1;A3 A4',
    'lastMove':
        'C6 C5;D4;F3;A2 F2 F3 A3 A2;C3 B3 A3 A4;B3 A3;F2 F3 G3;C6 C5;C2 C1;'
        'F3 E3 E2 E1;C5 D5 D4 C4 B4 A4 A5;A4 A5;D2 E2;A2 B2;E3 E2;A2 A3;B5;E6;'
        'B4 B3;A4 A5;A5 A6;E2 E1;C4 C3 D3 D2;F6 G6;G2 F2;B1 B2;D7 D6;B2 C2;'
        'B1 F1 F2 B2 B1;C2 D2 D3;A3 A2;B3 A3;E2 E3 F3;D1 F1 F6 D6 D1;'
        'D3 D4 E4 E5 E6 D6 D7 C7;C7',
    'withoutDiamond':
        'D4;A3 F3 F5 A5 A3;C1 E1 E6 C6 C1;A2 E2 E4 A4 A2;'
        'F1 E1 D1 D2 E2 E3 D3 D4;D4',
    'goalOrder':
        'C6 C5;D4;F3;A2 F2 F3 A3 A2;C3 B3 A3 A4;B3 A3;F2 F3 G3;C6 C5;C2 C1;'
        'F3 E3 E2 E1;C5 D5 D4 C4 B4 A4 A5;A4 A5;D2 E2;A2 B2;E3 E2;A2 A3;B5;E6;'
        'B4 B3;A4 A5;A5 A6;E2 E1;C4 C3 D3 D2;F6 G6;G2 F2;B1 B2;D7 D6;B2 C2;'
        'B1 F1 F2 B2 B1;C2 D2 D3;A3 A2;B3 A3;E2 E3 F3;D1 F1 F6 D6 D1;'
        'D3 D4 E4 E5 E6 D6 D7 C7;C7',
    'reverseGoalOrder':
        'D4;A3 F3 F5 A5 A3;C1 E1 E6 C6 C1;A3 E3 E4 A4 A3;A2 C2 C5 A5 A2;'
        'D2 F2 F5 D5 D2;D6 E6 E5 E4 E3 E2 F2 F1;F2',
  },
  '127': {
    'clear':
        'C1 B1 B2 C2 D2 E2 E3 E4;C6;B1 D1 D5 B5 B1;A2 D2 D6 A6 A2;'
        'A1 D1 D6 A6 A1',
    'alternate':
        'E6;A6 A5 A4;A1 E1 E8 A8 A1;A2 D2 D8 A8 A2;A4 D4 D7 A7 A4;'
        'B1 C1 C2 B2 B3 B4 C4 C3;C4',
    'recovery':
        'C1 B1 B2 C2 D2 E2 E3 E4;C6;B1 D1 D5 B5 B1;A2 D2 D6 A6 A2;'
        'A1 D1 D6 A6 A1',
    'loss':
        'D3 C3 C2 D2 E2;C2 C1 B1 B2;F4 F3 E3;A7 B7 B8;G8 F8;F3 F4;E3 F3;D8 E8;'
        'A8 A7;B4 A4;A5 A4;A2 A1;E3 E2;D8 E8;A2 A3;A4 A5;B4 A4;B4 A4;C4 B4;'
        'D4 C4;D2;D3 D2;A2 A1;D2 C2;C2 B2;C2 C1;B1 C2 B3 A2 B1;A1 B1',
    'lastMove':
        'E6;A6 A5 A4;A2 C2 C6 A6 A2;C3 D3;B4 E4 E5 B5 B4;A3 A2 B2 B1;'
        'D8 D7 D6 D5 C5 C6;D4 E4 E3 E2 D2;E8 E7 D7 D6 C6 C5 B5;'
        'E3 E4 D4 D5 E5 E6 D6;G7 F7 F6;F3;C5;D3 E3 E7 D7 D3;D7 C7 B7 B6;'
        'E1 D1 D2 E2;E8 F8;B6 B7;E8 D8;C4 D4 D3 D2;F4 F3 E3 D3 D2;G1 F1 E1;'
        'B5 A5 A4;D2 D3;F1 F2 F3;C6;B1 A1 A2 A3 B3 C3 C2 B2;A1 D1 D4 A4 A1',
    'withoutDiamond':
        'C1 B1 B2 C2 D2 E2 E3 E4;C6;B1 D1 D5 B5 B1;A2 D2 D6 A6 A2;'
        'A1 D1 D6 A6 A1',
    'goalOrder':
        'E6;A1 D1 D3 A3 A1;D1 C1 C2 B2 B1 A1 A2 A3;B2;A2 E2 E8 A8 A2;'
        'C6 C7 B7 B8;A1 D1 D7 A7 A1',
    'reverseGoalOrder':
        'E6;A4 A5 A6;A1 D1 D7 A7 A1;A1 D1 D7 A7 A1;C2 E2 E8 C8 C2;'
        'E6 E5 E4 D4 C4 C3 B3 B4;B4',
    'makeSeven':
        'C1 B1 B2 C2 D2 E2 E3 E4;C6;B1 D1 D5 B5 B1;A2 D2 D6 A6 A2;'
        'A1 D1 D6 A6 A1',
  },
  '128': {
    'clear':
        'C5 H5 H7 C7 C5;D1 F1 F5 D5 D1;B4 E4 E7 B7 B4;D6 D5 D4 D3 C3 C4 B4 B3;'
        'B4;C5;C3;C2 E2 E6 C6 C2',
    'alternate': 'C4;F4;E7;F4 F3;G1 F1 E1;F1 G1;F1 G1;B3 C3 C7 B7 B3;B6',
    'recovery':
        'C5 H5 H7 C7 C5;D1 F1 F5 D5 D1;B4 E4 E7 B7 B4;D6 D5 D4 D3 C3 C4 B4 B3;'
        'B4;C5;C3;C2 E2 E6 C6 C2',
    'loss':
        'G7 F7;C5 C6 C7;D2 E2;F6 G6 G7;G4 H4;A5 B5;B7 A7 A6;F1 F2 G2;A5;B7 A7;'
        'A6 A5;B3 C3;B4 B3;H4 H3;G1 G2;B4 B3;F5 G5;E1 F1 G1;G5 G6;C1 B1;G3 G4;'
        'G4 G5;B3 A3;F2 F1;G1 F1 E1;G1 G2;C1 B1;G3 G4 F4;G3 G2;E3 D3;E2 F2;'
        'C1 B1;C1 D1;G1 G2;G1 G2;D1 C1',
    'lastMove':
        'C5 H5 H7 C7 C5;D1 F1 F5 D5 D1;D1 E1 E4 D4 D1;E4 H4 H6 E6 E4;'
        'E1 H4 E7 B4 E1;E6 E5 F5;A4 A3 B3;H4 H3;C5 B5 B4;A5 A6;D2 D3;D6 D5;B5;'
        'G3 H3 H6 G6 G3;G2 G3;E5 E4;D5 D4;F5 E5;G3 H3;A3 B3;H7;C4 B4;F2 E2;'
        'E3 F3;C2 D2 D3;D2 E2 E1 D1 C1 B1;F1 F2 E2 E1;D4;D1 G4 D7 A4 D1;E5 E4;'
        'E5 E6;C5 D5 D4;E1 H4 E7 B4 E1;G6;G3 G2 F2 F1 E1 D1 D2 C2;C2',
    'withoutDiamond':
        'C5 H5 H7 C7 C5;D1 F1 F5 D5 D1;B4 E4 E7 B7 B4;D6 D5 D4 D3 C3 C4 B4 B3;'
        'B4;C5;C3;C2 E2 E6 C6 C2',
    'goalOrder':
        'C5 H5 H7 C7 C5;D1 F1 F5 D5 D1;E1 H4 E7 B4 E1;D4 D3 D2 D1 C1 C2 B2 B3;'
        'B3;B5;F4;A4 D4 D6 A6 A4;B1 G1 G6 B6 B1;F6 G6;H7;F5;D6;H5;'
        'A3 A4 B4 B5 B6 A6;F5 H5 H6 F6 F5;E4 H4 H7 E7 E4;D3 H3 H7 D7 D3',
    'reverseGoalOrder':
        'C5 H5 H7 C7 C5;D1 F1 F5 D5 D1;B4 E4 E7 B7 B4;D6 D5 D4 D3 C3 C4 B4 B3;'
        'B4;C5;C3;C2 E2 E6 C6 C2',
    'withPower': 'C4;F4;E7;F4 F3;G1 F1 E1;F1 G1;F1 G1;B3 C3 C7 B7 B3;B6',
    'withoutPower':
        'C5 H5 H7 C7 C5;D1 F1 F5 D5 D1;B4 E4 E7 B7 B4;D6 D5 D4 D3 C3 C4 B4 B3;'
        'B4;C5;C3;C2 E2 E6 C6 C2',
  },
  '129': {
    'clear': 'E5;A1 E1 E5 A5 A1;F6;B3 F3 F6 B6 B3;A4;A3 B3',
    'alternate':
        'D4;A1 D1 D5 A5 A1;A3 E3 E4 A4 A3;F6;A1 D1 D5 A5 A1;A1 E1 E4 A4 A1',
    'recovery': 'E5;A1 E1 E5 A5 A1;F6;B3 F3 F6 B6 B3;A4;A3 B3',
    'loss':
        'C7 D7;C1 B1;D6 E6;C6 C5;B2 B1;D3 C3;D4 E4;E4 D4;B2 B1;E1 E2;A5 B5;'
        'A2 B2',
    'lastMove':
        'E5;A1 E1 E5 A5 A1;B5 B4;F5 G5;A5;D7 C7;B1 C1;F5 E5;F6;C7;B5;G4',
    'withoutDiamond': 'E5;A1 E1 E5 A5 A1;F6;B3 F3 F6 B6 B3;A4;A3 B3',
    'goalOrder': 'E5;A1 E1 E5 A5 A1;B4 B5;F6;F4 F3;F2 F3',
    'reverseGoalOrder': 'E5;A1 E1 E5 A5 A1;F6;B3 F3 F6 B6 B3;A4;A3 B3',
  },
  '130': {
    'clear':
        'C3;C5 B5 A5;B2 B1 C1;E4;B4 B3 B2 B1;D1 D2 E2 E3;E3;C2 E2 E4 C4 C2;'
        'E4 E3 D3 D4;B1 E1 E4 B4 B1',
    'alternate':
        'B6;C4;B4 B5;A7 A6;B4 B3;A6 A7;B7 B6;A3 C3 C5 A5 A3;A3 A4 B4 B5;'
        'A3 F3 F6 A6 A3;D5 D6 E6;E4 E3;E4 E3 E2 E1;B3 B2;C2 B2;E3 E2;E3 E2;'
        'A3 A4;E2 E1;A3 A4;C6 C5 C4;B1 C1 C2;C1 C2;D4 D3;C3 C4;C2 C1;'
        'B1 B2 C2 C3;C3;D2 C2 C1 B1;B1',
    'recovery':
        'C3;C5 B5 A5;B2 B1 C1;E4;B4 B3 B2 B1;D1 D2 E2 E3;E3;C2 E2 E4 C4 C2;'
        'E4 E3 D3 D4;B1 E1 E4 B4 B1',
    'loss':
        'D1 C1;D5 E5;A5 B5;A7 B7;E1 E2 E3;D4 E4;E2 E3;D4 D5;D3 D4;F4 F3;F4 F5;'
        'E2 E1;E3 D3;D4 D3;D3 D2;E2 D2;B7;B3 B2;B4 B3;C1 D1;E2 D2;A3 B3;E2 D2;'
        'E3 E2;B2 B1;E1 E2;C4;C1 D1;B5 C5;B1 B2',
    'lastMove':
        'B6;C4;B4 B5;A7 A6;B4 B3;A6 A7;B7 B6;A3 C3 C5 A5 A3;A3 A4 B4 B5;'
        'A3 F3 F6 A6 A3;D5 D6 E6;E4 E3;E4 E3 E2 E1;B3 B2;C2 B2;E3 E2;E3 E2;'
        'A3 A4;E2 E1;A3 A4;C6 C5 C4;B1 C1 C2;C1 C2;D4 D3;C3 C4;C2 C1;'
        'B1 B2 C2 C3;C3;D2 C2 C1 B1;B1',
    'withoutDiamond':
        'C3;C5 B5 A5;B2 B1 C1;E4;B4 B3 B2 B1;D1 D2 E2 E3;E3;C2 E2 E4 C4 C2;'
        'E4 E3 D3 D4;B1 E1 E4 B4 B1',
    'goalOrder':
        'C3;C5 B5 A5;E4;F3 F4;C2 E2 E4 C4 C2;B2 B1 C1;C1 B1 B2;D3 E3 F3 F4;E4;'
        'F4 F3 E3 D3;D3;D5 E5 E6 E7;C1 D1 D5 C5 C1;A5 E5 E6 A6 A5;'
        'A3 D3 D5 A5 A3;A4 D4 D5 A5 A4;B6 B5',
    'reverseGoalOrder':
        'C3;A5 B5 C5;B2 B1 C1;B2 B1 C1;E4;D2 D1;C2 E2 E4 C4 C2;E2 E3 D3 C3;C3;'
        'E1 D1 C1 B1;B1;C1 D1 D4 C4 C1',
  },
  '131': {
    'clear': 'E4;F3 F2 E2;B2;B2 C2 C3 B3;A3 F3 F4 A4 A3;A3 E3 E4 A4 A3;C5',
    'alternate': 'C4;B2 E2 E6 B6 B2;F4 E4;B2 B3 C3;B2 E2 E3 B3 B2;C7;D7 C7',
    'recovery':
        'E4;A7 A6;F3 F2 E2;C2 B2 B3;E3 E2 F2;E2;B2 C2 C3 D3;G3 F3 F2;'
        'A3 G3 G5 A5 A3',
    'loss':
        'B3 A3;A3 B3;D3 D2 E2;B3 C3;D3 E3;F2 E2;E1 D1;A3 A4;C2 C1;A4 A3;C1 D1;'
        'B3 C3;A3 B3;C3 B3;C2 B2;E1 E2;B2 B3;A3 B3 C3;C2 B2;A3 B3;F6;G5 G6;'
        'D4 D3;C1 D1 E1',
    'lastMove':
        'E4;F3 F2 E2;E2 F2 F3 E3;E2 F2;E1 E2 F2;B2;B2 B3 C3;D2 C2;D3 D2 D1 C1;'
        'C2 D2 D3;E2 E3;E3 E4 D4;C1 E1 E7 C7 C1;B3 B4 A4;B3 C3 C4;E4 E3 D3;'
        'D2 D1;D1 C1 C2 D2;D2 D1 E1;A3 A4;C4;D7 D6 C6;E1 E2 D2 C2;D5',
    'withoutDiamond':
        'C4;B2 E2 E6 B6 B2;F4 E4;B2 B3 C3;B2 E2 E3 B3 B2;C7;D7 C7',
    'goalOrder':
        'E4;E2 F2 F3;B2;B3 B2 C2 C3;C3 B3;C5 C4 B4;B4;B2 B3 B4;B4;F6;E1',
    'reverseGoalOrder':
        'E4;C1 E1 E3 C3 C1;B2;B2 B3 A3 A4;B4 A4 A5;A6 A5 A4;A5 A6 A7;F6;'
        'A3 D3 D5 A5 A3;A7;D2 D3 C3;C3',
    'echo1:C4': 'C4;B2 E2 E6 B6 B2;F4 E4;B2 B3 C3;B2 E2 E3 B3 B2;C7;D7 C7',
    'echo1:E4':
        'E4;F3 F2 E2;F6;F3 F2;B2;E1 D1;D1 E1;D1 E1 E4 D4 D1;C4 G4 G5 C5 C4;'
        'B2 B3 C3;B3 G3 G5 B5 B3;E3 E2 F2;B3;F2;B2 C3 B4 A3 B2',
    'twice':
        'E4;A7 A6;F3 F2 E2;C2 B2 B3;E3 E2 F2;E2;B2 C2 C3 D3;G3 F3 F2;'
        'A3 G3 G5 A5 A3',
    'withRite': 'C4;B2 E2 E6 B6 B2;F4 E4;B2 B3 C3;B2 E2 E3 B3 B2;C7;D7 C7',
    'withoutRite':
        'F6;E4 F4 F3;B4 E4 E5 B5 B4;B4;B6 B5 A5 A4;A5 A4 B4 B3;B6 B5;D3 C3 C2;'
        'B3;A4 A5 B5;B5',
  },
  '132': {
    'clear':
        'E4;D5;G5 F5 F4;F1 F2;E3 E2 D2 C2 B2 B3;B1 E1 E2 B2 B1;B3;'
        'A2 B2 C2 C3 C4 C5;C5',
    'alternate':
        'D6;G5 G4;A4 A3;A2 A1;A3 A2;A1 A2;E6;E2;A1 A2;B1 C1 D1 D2 E2 F2;F2;'
        'G2 G1 F1 F2 E2 E3;E3;A2 D2 D3 A3 A2;A1 D1 D3 A3 A1;A3;A4 A5;A1 A2',
    'recovery':
        'E4;D5;G5 F5 F4;F1 F2;E3 E2 D2 C2 B2 B3;B1 E1 E2 B2 B1;B3;'
        'A2 B2 C2 C3 C4 C5;C5',
    'loss':
        'A3 A4;A1 A2;A4 B4;C2 B2 A2 A3;C5 C4;A3 A2;G2 G3;C1 B1;C5 C4;A3 A4;'
        'B1 C1;C4 C5;D1 C1;C5;A2 A3;A1;C2 C1;G2;F3 E3;G4 G5 F5;E2 E1;B3 A3;'
        'G3 G4 G5;G2 F2;F2 G2;G2 G1;A2 A1;A2 A1;G2 G1;F3 E3;A2 A1;A1 A2;F3;'
        'G2 F2;E3 E4;G3 F3',
    'lastMove':
        'E4;F3 F4;F3 E3;F2 F1 E1;D2 E2;E5 E6;F2 F1 E1;F3 F2 F1;D2 D1;'
        'A2 F2 F5 A5 A2;E1 E2 E3;A3 D3 D5 A5 A3;C1 D1 E1 F1;E4 F4;B5 A5;A1 B1;'
        'A1 A2;C2 D2 D3;B2 A2 A1 B1 C1;F2 F1 E1 D1;F2 F1;D6;D2 D3;D1 E1 E2;E4;'
        'F2 E2 D2 D3 E3;F3 E3;D5 D4;D4 D3;D3 C3;D2 F2 F5 D5 D2;D3 D4;'
        'G2 G1 F1 E1 D1 D2;D2;F1 E1 D1 C1 B1 A1;A1',
    'withoutDiamond':
        'E4;D5;G5 F5 F4;F1 F2;E3 E2 D2 C2 B2 B3;B1 E1 E2 B2 B1;B3;'
        'A2 B2 C2 C3 C4 C5;C5',
    'goalOrder':
        'E4;D5;G5 F5 F4;F1 F2;E3 E2 D2 C2 B2 B3;B1 E1 E2 B2 B1;B3;'
        'A2 B2 C2 C3 C4 C5;C5',
    'reverseGoalOrder':
        'E4;C5;D2 G2 G4 D4 D2;C1 D1 E1;C1 D1;D4 D3 D2 D1 C1 B1;B1;'
        'A1 D1 D5 A5 A1;A4 D4 D5 A5 A4;D1 D2 C2 B2 A2;C6;B2 C2 C1 D1 E1 F1;'
        'A2 G2 G3 A3 A2',
    'withRite':
        'E4;D5;G5 F5 F4;F1 F2;E3 E2 D2 C2 B2 B3;B1 E1 E2 B2 B1;B3;'
        'A2 B2 C2 C3 C4 C5;C5',
    'withoutRite':
        'D6;G5 G4;A4 A3;A2 A1;A3 A2;A1 A2;E6;E2;A1 A2;B1 C1 D1 D2 E2 F2;F2;'
        'G2 G1 F1 F2 E2 E3;E3;A2 D2 D3 A3 A2;A1 D1 D3 A3 A1;A3;A4 A5;A1 A2',
  },
  '133': {
    'clear':
        'D2;B5;B5 G5 G6 B6 B5;F2 E2 D2 D1 C1 B1;B1;C6 D6 D5 D4 D3 C3;'
        'B3 C3 C7 B7 B3',
    'alternate':
        'B4;F4;E2;D1 E1 E8 D8 D1;B5 G5 G6 B6 B5;D1 D2 E2 F2 F3 G3;G3;'
        'D5 D4 E4 E5 F5 F6;F6;G5 G6 G7;G5;F2 F3 E3 E2 E1;B6 B5;E3;'
        'E2 F2 F5 E5 E2;F3 E3 E2 E1 F1;F1 F2 G2 G1;D8 C8;E2;E1 D1 D2 C2 C1;G2;'
        'E5 E4;C1 E1 E2 C2 C1;C5 D5 D4 C4;E2 E1 D1 D2 D3;A5 B5;B5 B6;'
        'A1 C1 C3 A3 A1;A3;B4',
    'recovery':
        'D2;B5;B5 G5 G6 B6 B5;F2 E2 D2 D1 C1 B1;B1;C6 D6 D5 D4 D3 C3;'
        'B3 C3 C7 B7 B3',
    'loss':
        'D8 E8;D6 E6;E7 F7 F6;D7 E7;G5 G6;G5 G6;E1 E2;B5 A5;A6 A5;A7 A6;'
        'A3 A2 A1;F8 G8;A1 A2;F5 F4;A8 A7 B7;E2 E1;F5 E5;E5 F5;G8 G7;E2 D2;'
        'A1 B1;A3;A2 A1;G1 G2;A2 A1;F3;A1 A2;G7 G8;F5 E5;E2 E1;D1 D2 C2;D2 D1;'
        'G1 F1;F1 G1;B1 A1',
    'lastMove':
        'G7 G6 G5;D2;C3 B3;B2 B1 A1;D2 D1 C1 B1 B2;F6 E6;D2 E2;C1 D1 D3 C3 C1;'
        'F8 F7;F8;B6 C7 B8 A7 B6;A3 A2;A1 B1 C1 C2 D2;A2 B2;C5;D4 D3 D2 C2;'
        'A3 A2;D2 E2 E3;B1 A1 A2 B2;B3 B2;A8 B8;C4 D4;G6 G5;B6;C1 D1 E1 E2;'
        'E2 D2;D5 C5 C4;E7 D7 D6;D1 G1 G3 D3 D1;A2 E2 E3 A3 A2;F7;'
        'C4 D4 D3 D2 C2 B2;B2;D1 D2 C2 B2 A2 A3;A3',
    'withoutDiamond':
        'D2;B5;B5 G5 G6 B6 B5;F2 E2 D2 D1 C1 B1;B1;C6 D6 D5 D4 D3 C3;'
        'B3 C3 C7 B7 B3',
    'goalOrder':
        'D2;B5;B5 G5 G6 B6 B5;C2 B2;C1 B1;E2 D2 D3 C3 C2 B2;B2;'
        'C2 D2 D3 E3 F3 G3;G3;A1 F1 F3 A3 A1',
    'reverseGoalOrder':
        'D2;B5;B5 G5 G6 B6 B5;F2 E2 D2 D1 C1 B1;B1;C6 D6 D5 D4 D3 C3;'
        'B3 C3 C7 B7 B3',
    'withRite':
        'D2;B5;B5 G5 G6 B6 B5;F2 E2 D2 D1 C1 B1;B1;C6 D6 D5 D4 D3 C3;'
        'B3 C3 C7 B7 B3',
    'withoutRite':
        'B4;F4;E2;D1 E1 E8 D8 D1;B5 G5 G6 B6 B5;D1 D2 E2 F2 F3 G3;G3;'
        'D5 D4 E4 E5 F5 F6;F6;G5 G6 G7;G5;F2 F3 E3 E2 E1;B6 B5;E3;'
        'E2 F2 F5 E5 E2;F3 E3 E2 E1 F1;F1 F2 G2 G1;D8 C8;E2;E1 D1 D2 C2 C1;G2;'
        'E5 E4;C1 E1 E2 C2 C1;C5 D5 D4 C4;E2 E1 D1 D2 D3;A5 B5;B5 B6;'
        'A1 C1 C3 A3 A1;A3;B4',
  },
  '134': {
    'clear':
        'D4;D3 G3 G7 D7 D3;E2 H2 H6 E6 E2;G7;E5 E4 E3 F3 F2 G2 G1 F1;'
        'C2 G2 G5 C5 C2',
    'alternate':
        'D5;B5;D5 C5 C4 C3 C2 C1 B1 A1;A1;B3;F1 G1 G5 F5 F1;E7 E6 E5 E4;F7;'
        'G4 G3 G2;D5 D6 C6 C7;A2;B5 G5 G7 B7 B5;F7;G1 H1 H6 G6 G1;'
        'E2 H2 H4 E4 E2;E2 H2 H5 E5 E2;G2 H3 G4 F3 G2;B3 D3 D5 B5 B3;G4',
    'recovery':
        'D4;D3 G3 G7 D7 D3;E2 H2 H6 E6 E2;G7;E5 E4 E3 F3 F2 G2 G1 F1;'
        'C2 G2 G5 C5 C2',
    'loss':
        'G4 G3;C7 B7;B2 C2 C1 B1;C2 C3;B4 C4;E3 E2;D6 D7;D5 C5;G1 H1;C6 C5;'
        'E2 E3 E4;D3 D2;D3 D2;F1 G1;H1 H2;E2 E3 E4;C6 C5;C1 C2 D2;C3 D3;C3 C4;'
        'H2;H2 H1;G4 G3;G5 G4;D3 C3 C2 B2;A1 A2;A2 A1;F2 E2;F2 G2;F2 E2;A2 A1;'
        'B2;C5 C4;B1 A1',
    'lastMove':
        'D4;C4 C3 D3 D2;H6 H5 G5;E7 E6 E5;D3 G3 G7 D7 D3;E3 E2 F2 F1;C5 D5 D4;'
        'C1 B1;C4 F4 F6 C6 C4;G5 G4 G3;F6 E6 D6 D5;E4 E5 E6 E7;D3 E3;'
        'D4 D3 E3 F3 G3;H2 H1 G1 F1;E6 E7;B6 E6 E7 B7 B6;C3 D3;G1 G2;B4;C2 C3;'
        'B1 A1;H1 G1;D5;G2 H2;C3 D3 D4 C4;C4;A3 G3 G6 A6 A3;'
        'F2 E2 D2 C2 B2 A2 A1 B1;B2;G6 G7;A6;D2 F4 D6 B4 D2;A3 D3 D5 A5 A3',
    'withoutDiamond':
        'D4;D3 G3 G7 D7 D3;E2 H2 H6 E6 E2;G7;E5 E4 E3 F3 F2 G2 G1 F1;'
        'C2 G2 G5 C5 C2',
    'goalOrder':
        'D5;B5;D5 C5 C4 C3 C2 C1 B1 A1;A1;B3;F1 G1 G5 F5 F1;E7 E6 E5 E4;F7;'
        'G4 G3 G2;D5 D6 C6 C7;A2;B5 G5 G7 B7 B5;F7;G1 H1 H6 G6 G1;'
        'E2 H2 H4 E4 E2;E2 H2 H5 E5 E2;G2 H3 G4 F3 G2;B3 D3 D5 B5 B3;G4',
    'reverseGoalOrder':
        'D4;D3 G3 G7 D7 D3;E2 H2 H6 E6 E2;F6;E5 E4 E3 E2 F2 F1 G1 G2;G2;'
        'E2 H2 H3 E3 E2;D2 G2 G7 D7 D2;H1',
    'withRite':
        'D4;D3 G3 G7 D7 D3;E2 H2 H6 E6 E2;G7;E5 E4 E3 F3 F2 G2 G1 F1;'
        'C2 G2 G5 C5 C2',
    'withoutRite':
        'B2;B2 C2 C7 B7 B2;A1 B1 B6 A6 A1;B3 A3 A2 B2;F1 H1 H6 F6 F1;A3 A2;'
        'A2 G2 G4 A4 A2;C2 H2 H4 C4 C2;G2;G1 H1 H5 G5 G1;F1 G1;H2;H5 H4 H3 H2;'
        'G2 G1 H1 H2;G2 G1 H1 H2;E2 H2 H4 E4 E2;E2 F2 G2 G1 F1;G2;'
        'G1 H2 G3 F2 G1;A3 G3 G4 A4 A3;D7;C6;E2;C1 C2 D2 E2 E3 E4 D4 C4;C4',
  },
  '135': {
    'clear':
        'A1 G1 G3 A3 A1;D5;A4 D4 D7 A7 A4;C1 D1 D6 C6 C1;C4 C3 C2;A1 B1 C1;'
        'C3 C2 C1 D1 D2;C1 E1 E5 C5 C1',
    'alternate':
        'A1 D1 D3 A3 A1;C5 C4 B4 B3;E6;A5 A4 A3 A2 A1;A3 G3 G4 A4 A3;C3 C2;'
        'F5 E5;B4 A4;D3 E3 E4 D4 D3;D2 D3;D2 D1;E1 E2 E3;E2 E3;D3 E3 E2 E1;'
        'B1 A1 A2 A3;E1 F1 G1;B1 A1 A2;G1;G1;E7 E6;E2 D2 D1 E1;D2 E2 E1 D1;'
        'E2 D2 D1 E1;A3 A2;D2 E2;D1 D2;G2 G1;G4;A6',
    'recovery':
        'A1 G1 G3 A3 A1;D5;A3 D3 D7 A7 A3;C4 C5 C6;C6 C5 C4 C3 B3;B3;'
        'A1 D1 D5 A5 A1;B5 A5;B1 A1',
    'loss':
        'G3 G2;A5 A4;B3 C3;C3 C4;A2 A1;A7 A6;G1 F1;F1 G1;A2 A3;B5;D1 D2 E2;'
        'D1 E1 E2 E3;D2 E2;D4 E4;A4 A3;A6 A5;C3 D3 E3;E4 E3 D3 C3;A4 B4;E1 E2;'
        'B4 B3;A4;B4 B5;D1 E1 E2;B5 C5;D1 E1;B1 A1;B4 B3;D1 E1;F1 E1;C1 B1',
    'lastMove':
        'A1 G1 G3 A3 A1;D6 D7;A3 A2 A1;C4 C5;E1 E2;C4 C5;A7 B7 C7;B3 C3 D3 E3;'
        'A2 A3 A4 B4;A2 A3;A1 A2;C1 C2;A2 A1;A2 A1;C2 C1;D3 D4;E3 E4;C7;G3 F3;'
        'G4 G5 F5;C4 C5;E3 E4;A1 B1 C1;D1 D2 E2 E3;A6;E2 E3;A3 A4 B4;F3 F4;'
        'E3 E2 E1 D1 D2;A2 A3 A4;A1 G1 G4 A4 A1',
    'withoutDiamond':
        'A1 G1 G3 A3 A1;D5;A4 D4 D7 A7 A4;C1 D1 D6 C6 C1;C4 C3 C2;A1 B1 C1;'
        'C3 C2 C1 D1 D2;C1 E1 E5 C5 C1',
    'goalOrder':
        'A1 G1 G3 A3 A1;D5;A3 D3 D7 A7 A3;C4 C5 C6;C6 C5 C4 C3 B3;B3;'
        'A1 D1 D5 A5 A1;B5 A5;B1 A1',
    'reverseGoalOrder':
        'A1 G1 G3 A3 A1;A5 A4 A3 A2 A1;A5;D5;A1 B1;A1 B1;A1 B1;C1 E1 E4 C4 C1;'
        'G1 F1 E1 E2;A1 B1',
    'withPower':
        'A1 G1 G3 A3 A1;D5;A4 D4 D7 A7 A4;C1 D1 D6 C6 C1;C4 C3 C2;A1 B1 C1;'
        'C3 C2 C1 D1 D2;C1 E1 E5 C5 C1',
    'withoutPower':
        'A1 G1 G3 A3 A1;D6 D7;C4 C5;C2 C1 D1;F1 G1;A5 A6 A7 B7 C7;C7;A4 A5;'
        'A2 A1;A1 A2',
  },
  '136': {
    'clear':
        'B4;A6 A7 B7;A2 C2 C7 A7 A2;C2 F2 F7 C7 C2;F1 G1 G2 F2 E2 E3 F3;F3;G1;'
        'E3',
    'alternate':
        'E3;C2 G2 G7 C7 C2;E1 F1 F3 E3 E1;E3 E2 D2 D1 E1 F1 G1;G1;F1 G1;'
        'A2 E2 E7 A7 A2;A2 F2 F7 A7 A2',
    'recovery':
        'E3;C2 G2 G7 C7 C2;E1 F1 F3 E3 E1;E3 E2 D2 D1 E1 F1 G1;G1;F1 G1;'
        'A2 E2 E7 A7 A2;A2 F2 F7 A7 A2',
    'loss':
        'E6 E7;D6 E6;E2 E3 E4;A4 A5;E4;A6 B6;E2 E3 D3;A5 A4 A3;D3 E3;C8 B8;'
        'B7 A7;E4 E3 E2;E2 E1 F1;D8 C8;B7 A7;B5 C5;C3;C2 B2 B3 B4 C4;'
        'C2 D3 C4 B3 C2;D2 C2;A3 A2;C2 B2;G5 G6;B4 C4;A3 A2 B2;F2 E2;E3 E2;'
        'G6 G5;A7 A8;A3 A4;A2 A3;E2 E1',
    'lastMove':
        'E3;C2 G2 G7 C7 C2;B4 C4;B8 B7;E5 E6 E7;E2 F2;E6 E5 E4 E3 F3 F2;F1 F2;'
        'B2 F2 F7 B7 B2;F7 E7;A4 A5 A6;D2 E2 E3 D3 D2;B2 A2 A3 A4;D2 C2;E6 E7;'
        'B6;B5 A5;B5 A5 A6;F2 F3 E3;E4;B8 B7;F2 F1 E1 E2 D2 D1;F1 E1 D1;'
        'D1 D2 E2 E1 F1;A5 A4;F2 E2 E1;C5 B5 B6;F1 F2;A4 B4;F3;'
        'E2 E3 E4 F4 F3 G3 G4;E1 G1 G5 E5 E1',
    'withoutDiamond':
        'B4;A6 A7 B7;A2 C2 C7 A7 A2;C2 F2 F7 C7 C2;F1 G1 G2 F2 E2 E3 F3;F3;G1;'
        'E3',
    'goalOrder':
        'E3;C2 G2 G7 C7 C2;E1 F1 F3 E3 E1;E3 E2 D2 D1 E1 F1 G1;G1;F1 G1;'
        'A2 E2 E7 A7 A2;A2 F2 F7 A7 A2',
    'reverseGoalOrder':
        'B4;A6 A7 B7;A2 C2 C7 A7 A2;C2 F2 F7 C7 C2;F1 G1 G2 F2 E2 E3 F3;'
        'E1 F1 F5 E5 E1;E3;E1 G1 G2 E2 E1',
    'withRite':
        'B4;A6 A7 B7;A2 C2 C7 A7 A2;C2 F2 F7 C7 C2;F1 G1 G2 F2 E2 E3 F3;F3;G1;'
        'E3',
    'withoutRite':
        'E3;E5;G1;E1 F1 F2;A3 A2 B2;A3 A2 B2;A2 B2 C2;B2;F1 G1;G5;C2 B2;'
        'C4 C3 C2;F6;C3;E3 F3 F5 E5 E3;F7',
  },
  '137': {
    'clear':
        'B5;D7 D6;E5 D5 C5 C4 B4;B1 E1 E6 B6 B1;E1 E2 E3 E4 D4;C3 D3 D7 C7 C3;'
        'A7 B7;A1 D1 D2 A2 A1;A1 C1 C2 A2 A1',
    'alternate':
        'B7 A7 A6;D7 D6;B3 C3 C2 D2;F3 E3;E6;A1 E1 E2 A2 A1;B6;B2 E2 E4 B4 B2;'
        'C1 C2 B2 B3 C3;C3',
    'recovery':
        'B5;D7 D6;E5 D5 C5 C4 B4;B1 E1 E6 B6 B1;E1 E2 E3 E4 D4;C3 D3 D7 C7 C3;'
        'A7 B7;A1 D1 D2 A2 A1;A1 C1 C2 A2 A1',
    'loss':
        'B5;D7 D6;B1 E1 E6 B6 B1;C7 D7 D6 D5 D4;D4;D1 E1 E2 E3 F3;F3;D1;B6;F5;'
        'G2;C3 E3 E5 C5 C3;A1 D1 D2 A2 A1;A1 G1 G2 A2 A1;E1;A2 A1 B1 B2;B2;'
        'B2 C2 D2;C1 D1 D5 C5 C1;C1 D1 D4 C4 C1;C5;C4 E4 E6 C6 C4;D3;'
        'C1 D1 D4 C4 C1;D4;C1 D1 D4 C4 C1;C3 F3 F5 C5 C3;A5 F5 F6 A6 A5;'
        'A7 B7 B6 B5',
    'lastMove':
        'F3 G3;A6 A7 B7;C1 F1 F2 C2 C1;D1 E1;E6 E7;E3 E4;D5 C5 B5 B4;B6;'
        'B4 B3 B2 B1 C1;A7 A6 A5;A1 D1 D2 A2 A1;D3 C3 C4;D1 D2 C2 C1;'
        'B2 C2 C1 D1;D1 C1 B1;D1 E1;B7 B6;A6 A5;E2 E3 D3;B3;D2 E2 E1 D1;B7 B6;'
        'B3;E1 D1;B1 E1 E6 B6 B1;E3 E4 D4;E1 G3 E5 C3 E1;D2 F2 F6 D6 D2;'
        'B1 E1 E7 B7 B1',
    'withoutDiamond':
        'B5;D7 D6;E5 D5 C5 C4 B4;B1 E1 E6 B6 B1;E1 E2 E3 E4 D4;C3 D3 D7 C7 C3;'
        'A7 B7;A1 D1 D2 A2 A1;A1 C1 C2 A2 A1',
    'goalOrder':
        'F3 G3;D2;E3;E7 E6 E5 E4 D4;B6;D4;C6;A7 B7 C7;C3;B7 A7;A1 D1 D2 A2 A1;'
        'B7;E4 E3 E2 F2 G2;B6;E3 F3 F6 E6 E3;D1 F1 F3 D3 D1;D4 D5;F7;B2 B1;G2;'
        'D3 D2 D1;D5 D6;E1 E2 D2 C2;G6;G7 F7;F7 G7;E1 D1;D3',
    'reverseGoalOrder':
        'B5;D7 D6;E5 D5 C5 C4 B4;B1 E1 E6 B6 B1;E1 E2 E3 E4 D4;C3 D3 D7 C7 C3;'
        'A7 B7;A1 D1 D2 A2 A1;A1 C1 C2 A2 A1',
    'withRite':
        'B5;D7 D6;E5 D5 C5 C4 B4;B1 E1 E6 B6 B1;E1 E2 E3 E4 D4;C3 D3 D7 C7 C3;'
        'A7 B7;A1 D1 D2 A2 A1;A1 C1 C2 A2 A1',
    'withoutRite':
        'B5;D7 D6;C6 C5 D5 E5 E4;C5 B5;A5 B5;A2 B2;D2;E3 F3 F4 E4 D4;D4;'
        'C1 D1 D7 C7 C1;C7 B7;C1 D1 D7 C7 C1;E1;B5;B2 C2 C6 B6 B2;'
        'A5 D5 D6 A6 A5;C1 F1 F4 C4 C1;B1 E1 E2 B2 B1;F4;D2 F2 F5 D5 D2;E3;C5;'
        'B6',
  },
  '138': {
    'clear': 'C5;A6 B6;C4 C3 B3;C4 H4 H6 C6 C4;B2 A2 A3;G4 F4 E4 E3 E2;D4',
    'alternate':
        'G5;A4 B4 B5 A5;A2 B2;A2 F2 F3 A3 A2;A2 B2 B1;C2 B2;G4 H4 H5 G5;'
        'G1 G2 H2;E1 E2 E3 F3;E3 E2;H3 H4 H5 H6;H4;H3 H2;C7 D7 E7;D1 D2 E2 E3;'
        'E2 G2 G7 E7 E2;C5;C2 C3 D3 D2 D1;D3;A3 B3 C3 C2 C1;B2;F6 F5',
    'recovery': 'C5;A6 B6;C4 C3 B3;C4 H4 H6 C6 C4;B2 A2 A3;G4 F4 E4 E3 E2;D4',
    'loss':
        'D7 E7;B2 B1;H6 H5;A3 A2;D1 C1 B1;E3 E2;C1 B1;A5 B5;E2 E3 F3;D6;'
        'G2 H2 H3;E5 E4;B5 A5;D2 D3 C3;E1 E2 E3 D3;A3 A4;H3 H2;D2 D1 C1;G1 G2;'
        'F1 G1;H3 H2;A2 A3',
    'lastMove':
        'C5;A6 B6;E3 F3;A3 D3 D4 A4 A3;C2 B2;F5 G5;E3 E4 E5 E6 F6;H3 H4 H5;'
        'C4 H4 H6 C6 C4;G2 G3;B2 F2 F7 B7 B2;F7 G7 G6 F6;D7 D6 C6;'
        'B3 H3 H4 B4 B3;E1 F1 F2;E2 E3;C5 C6;A3 A2;F3;C6;C3 D3 D2;'
        'A2 F2 F3 A3 A2',
    'withoutDiamond':
        'C5;A6 B6;C4 C3 B3;C4 H4 H6 C6 C4;B2 A2 A3;G4 F4 E4 E3 E2;D4',
    'goalOrder':
        'C5;C6;E3 H3 H6 E6 E3;D6;C3 B3;F2 G2 G1 F1 E1;E1;C1 G1 G3 C3 C1;'
        'B3 F3 F7 B7 B3;E2 G2 G6 E6 E2;B1 E1 E7 B7 B1;A2 F2 F4 A4 A2;C4;'
        'C4 H4 H6 C6 C4',
    'reverseGoalOrder':
        'C5;A6 B6;A3 D3 D4 A4 A3;C4 H4 H6 C6 C4;B3 B2 B1;E2 H2 H6 E6 E2;'
        'A5 A4 A3 A2 B2;B2',
    'both': 'C5;A6 B6;C4 C3 B3;C4 H4 H6 C6 C4;B2 A2 A3;G4 F4 E4 E3 E2;D4',
    'withPower': 'C5;A6 B6;C4 C3 B3;C4 H4 H6 C6 C4;B2 A2 A3;G4 F4 E4 E3 E2;D4',
    'withRite': 'C5;A6 B6;C4 C3 B3;C4 H4 H6 C6 C4;B2 A2 A3;G4 F4 E4 E3 E2;D4',
    'withoutPower':
        'G5;A4 B4 B5 A5;A2 B2;A2 F2 F3 A3 A2;A2 B2 B1;C2 B2;G4 H4 H5 G5;'
        'G1 G2 H2;E1 E2 E3 F3;E3 E2;H3 H4 H5 H6;H4;H3 H2;C7 D7 E7;D1 D2 E2 E3;'
        'E2 G2 G7 E7 E2;C5;C2 C3 D3 D2 D1;D3;A3 B3 C3 C2 C1;B2;F6 F5',
    'withoutRite':
        'G5;A4 B4 B5 A5;A2 B2;A2 F2 F3 A3 A2;A2 B2 B1;C2 B2;G4 H4 H5 G5;'
        'G1 G2 H2;E1 E2 E3 F3;E3 E2;H3 H4 H5 H6;H4;H3 H2;C7 D7 E7;D1 D2 E2 E3;'
        'E2 G2 G7 E7 E2;C5;C2 C3 D3 D2 D1;D3;A3 B3 C3 C2 C1;B2;F6 F5',
  },
  '139': {
    'clear':
        'B6;D5 G5 G8 D8 D5;A3 D3 D7 A7 A3;A1 D1 D7 A7 A1;'
        'A2 B2 C2 D2 D3 D4 C4 C5;B1 E1 E7 B7 B1',
    'alternate':
        'E4;A2 C2 C7 A7 A2;A1 C1 C5 A5 A1;E2 E1 D1 C1 B1 B2 B3 C3;C3;'
        'B1 D1 D5 B5 B1;A1 D1 D2 A2 A1',
    'recovery':
        'B6;D5 G5 G8 D8 D5;A3 D3 D7 A7 A3;A1 D1 D7 A7 A1;'
        'A2 B2 C2 D2 D3 D4 C4 C5;B1 E1 E7 B7 B1',
    'loss':
        'D1 C1;D3 E3;D8 D7;F6 F5;B2 C2;C4 D4;C2 D2;B1 B2;C7 C8;F5 G5;F4 F5;'
        'D1 D2 E2;B3 C3;D3 E3;E1 E2;F2 E2;E3;D2 D1;C6;C3 C4;D7 D6 D5;F3 E3 E2;'
        'A1 B1 B2;D7 D8;D2 D1;D4 C4;B6 B7;E1 E2 F2 F3;D3 C3;C2 D2 D3 E3;C1 B1;'
        'E1 E2;B1 C1;C1 B1;C2 C1 B1;C2 C1',
    'lastMove':
        'B6;D7 D8;G6 F6 F5;F6;C7 B7;C1;E5 E4 E3 D3 D2;D6 D5;A2 F2 F7 A7 A2;'
        'E1 E2;A2 A3 A4;A2 B2 C2;B1 C1;A1 B1;A2 D2 D6 A6 A2;E6 E5 E4 E3 E2;'
        'A3 D3 D5 A5 A3;C3 C2 D2 D3 E3 E4 E5;D2 D3 E3 F3 F2 E2 E1;D2 D3;E1;'
        'A3 A4;B5 B4 C4;A1 A2 B2;A3 E3 E7 A7 A3;E5 E6 E7 E8;D1 E1 E2 D2;E8 F8;'
        'A1 A2 B2;A1 A2;G5 F5 E5;F8;B2 G2 G6 B6 B2;E6 E5 E4 E3 E2 E1 D1 C1;'
        'B3 C4 B5 A4 B3;A3 D3 D4 A4 A3',
    'withoutDiamond':
        'B6;D5 G5 G8 D8 D5;A3 D3 D7 A7 A3;A1 D1 D7 A7 A1;'
        'A2 B2 C2 D2 D3 D4 C4 C5;B1 E1 E7 B7 B1',
    'goalOrder':
        'B6;D5 G5 G8 D8 D5;C3 E3 E8 C8 C3;C5 C6;C2 C3;C4 E4 E7 C7 C4;'
        'A2 D2 D7 A7 A2;E3 E2 E1 D1 C1 C2 C3 C4;C4',
    'reverseGoalOrder':
        'B6;D5 G5 G8 D8 D5;A3 D3 D7 A7 A3;A1 D1 D7 A7 A1;A2 C2 C4 A4 A2;'
        'B3 E3 E7 B7 B3;F4 E4 E3 E2 E1 D1 C1 B1;A1 D1 D6 A6 A1',
    'withRite':
        'B6;D5 G5 G8 D8 D5;A3 D3 D7 A7 A3;A1 D1 D7 A7 A1;'
        'A2 B2 C2 D2 D3 D4 C4 C5;B1 E1 E7 B7 B1',
    'withoutRite':
        'F6 F5;G4 G3;F7 E7;D8 D7;C3;E4;C2;B2 E2 E3 B3 B2;D2 G2 G5 D5 D2;'
        'D2 F2 F5 D5 D2;F3 G3;F3;D3 G3 G5 D5 D3;D4 F4 F8 D8 D4;C6;'
        'B1 C1 D1 D2 D3 D4 C4 B4;A1 D1 D4 A4 A1;B2 D2 D4 B4 B2;A2 F2 F4 A4 A2;'
        'A6',
  },
  '140': {
    'clear':
        'A4 G4 G7 A7 A4;B4 B5;F7 G7 G8 H8;B2 G2 G6 B6 B2;'
        'H3 G3 G2 G1 F1 E1 D1 C1;B1 D1 D7 B7 B1',
    'alternate':
        'D4;D1 G1 G6 D6 D1;F6 F7;B8;A3 A4 A5;D1 G1 G7 D7 D1;'
        'G4 G5 F5 E5 D5 C5 C4 B4;B4;A3 G3 G5 A5 A3;D4 G4 G7 D7 D4',
    'recovery':
        'A4 G4 G7 A7 A4;B4 B5;F7 G7 G8 H8;B2 G2 G6 B6 B2;'
        'H3 G3 G2 G1 F1 E1 D1 C1;B1 D1 D7 B7 B1',
    'loss':
        'C5 B5;D5 D6;F7 E7;B3 A3 A4;F2 F3 E3 E4;H5 G5 G4;D2 D1;G4 G3;G4 G3;'
        'E7 E6;E3 F3;D2 D1;E6 E7;G5;A4 A5;A6 A5 A4;D1 C1;E3 E2;C1 D1;A4;C5 B5;'
        'E1 F1;A5 A6;E7 E6;C1 B1;C5;A4 A3;B6 B5;B5 A5;E3 E2 F2 F1;E4 F4;G4 G5;'
        'B1 B2;B3 B2',
    'lastMove':
        'A4 G4 G7 A7 A4;B3 A3;B1 D1 D7 B7 B1;A6 A7;A3 H3 H7 A7 A3;G7 F7;B7 B8;'
        'E3 E2 E1 D1;B2 B1 C1;E6 E5;C4 C5 C6;A6 B6;H5 H4;A3 A4 B4;G2;H7 H8;'
        'G2 F2;F2 E2;A4 A3;B1 G1 G6 B6 B1;E4 E3;B3 A3 A4;A8 B8 B7;D5 D6 D7;'
        'D2 E2;G2 F2;B1 G1 G6 B6 B1;H3 H4;D6 D5 D4;D5 D4;D1 E1 E2 D2 D1;'
        'C1 D1 D2 D3 E3 E2 E1 F1;D2 G2 G6 D6 D2;F6',
    'withoutDiamond':
        'A4 G4 G7 A7 A4;B4 B5;F7 G7 G8 H8;B2 G2 G6 B6 B2;'
        'H3 G3 G2 G1 F1 E1 D1 C1;B1 D1 D7 B7 B1',
    'goalOrder':
        'A4 G4 G7 A7 A4;B1 D1 D7 B7 B1;F7 G7 G8 H8;B5 G5 G7 B7 B5;'
        'C1 E3 C5 A3 C1;E7 E6 E5 E4 E3 E2 D2 C2;E4',
    'reverseGoalOrder':
        'A4 G4 G7 A7 A4;B1 D1 D7 B7 B1;F7 G7 G8 H8;F3 F2 E2 E1 D1 C1 C2 B2;B2;'
        'B2 G2 G6 B6 B2;B2 E2 E7 B7 B2',
    'withRite':
        'A4 G4 G7 A7 A4;B4 B5;F7 G7 G8 H8;B2 G2 G6 B6 B2;'
        'H3 G3 G2 G1 F1 E1 D1 C1;B1 D1 D7 B7 B1',
    'withoutRite':
        'B7;C3;E3;D3;A5 G5 G7 A7 A5;E3 H3 H5 E5 E3;D5;E4 E5;D4;'
        'G5 G4 H4 H3 G3 G2 F2 F3;F3;F3 H3 H8 F8 F3;E1 F1;F7 G7;G8 G7;'
        'B2 E2 E3 B3 B2;D1 F1 F3 D3 D1',
  },
};
