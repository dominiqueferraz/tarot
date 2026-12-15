const orchardReplays = <String, Map<String, String>>{
  '076': {
    'clear':
        'B3 B4 C4;A3 F3 F5 A5 A3;D3 C3 B3 B2;F5 F4;F2 F3 E3;F3;F5;E4 D4 D5 C5;'
        'C5',
    'alternate':
        'E1 F1;B3 B4 C4 D4;A3 F3 F5 A5 A3;C3 B3 B2 B1;A2 A3 A4 B4;B4;E4 D4;'
        'B2 B1;B2 B1;C4 B4 B3 B2;B4',
    'recovery':
        'B3 B4 C4;A3 F3 F5 A5 A3;D3 C3 B3 B2;F5 F4;F2 F3 E3;F3;F5;E4 D4 D5 C5;'
        'C5',
    'loss':
        'E2 F2;B6 C6;A2 B2;E6 E5 D5;D6 D5;B4 B5;B3 A3;A3 A4;B5 B4;D6 D5;E2 E3;'
        'D6 D5;D4 D3;C5 C6;B6 C6;E1 F1;E2 E1;A2 A1;C3 C4;A3;B4 C4;D3 D4 C4;'
        'D4 E4;A3 A2;F4 E4;A4 A5;A4 B4;E3 F3 F4;E3 F3;C3 D3;E1 F1;A2 B2',
    'lastMove':
        'D4 C4 B4 B3;E2 F2;E1 F1;C6 B6;C5 E5 E6 C6 C5;C3 C4 C5;D3 D4 D5;'
        'C5 D5 D4;E2 E3;F1 F2;D3 C3;D5 C5;D5 C5 C6;D5 E5;A5 A4;B3 A3 A2 A1;'
        'D4 D3 C3 B3;B4 B3;B2 B3 B4;A2 B2;C3 B3;B2 B1;B4 B3;A3 D3 D4 A4 A3;'
        'A3 B3 B4;A2 A3 B3;A2 A3 A4;A4 A5;A2 A3 A4 B4;B6 B5;B2 A2 A3 A4;C6',
    'withoutDiamond':
        'B3 B4 C4;A3 F3 F5 A5 A3;D3 C3 B3 B2;F5 F4;F2 F3 E3;F3;F5;E4 D4 D5 C5;'
        'C5',
    'goalOrder':
        'B3 B4 C4;A3 F3 F5 A5 A3;D3 C3 B3 B2;F4 F5;F1 F2;F2 F3 E3;F1 F2;'
        'B1 B2 B3 A3;A3;F4 E4 E5 F5;F5;B1 B2',
    'reverseGoalOrder':
        'B3 B4 C4;A3 F3 F5 A5 A3;D3 C3 B3 B2;B3 B2;B1 B2 B3 C3;B3 B4 A4 A3;'
        'B4 B3 C3;A4;A2 A3 B3 B4;B4',
    'completeCoinCorner':
        'E1 F1;B3 B4 C4 D4;A3 F3 F5 A5 A3;C3 B3 B2 B1;A2 A3 A4 B4;B4;E4 D4;'
        'B2 B1;B2 B1;C4 B4 B3 B2;B4',
    'gatherOre':
        'C5 D5;E4;F3 E3 D3 D4;E2 F2 F1;D4;B3 C3 D3 E3;D5 C5 C4 D4;'
        'A3 F3 F5 A5 A3;F3 F4 F5 E5;B5 B4 C4;F2 F3',
  },
  '077': {
    'clear':
        'D2 E2 E3 D3;D4 E4 F4;E1 E2;E3 E2 F2;E1 E2 E3;F4;D3 D2 D1;D3;E3 E4',
    'alternate':
        'D2 E2 E3;B5 A5;F2 E2;D4 E4 F4;F4;E2 E1 D1;E2 E1;E2 E1;E2 E1;F2 E2 D2;'
        'D2',
    'recovery':
        'D2 E2 E3 D3;D4 E4 F4;E1 E2;E3 E2 F2;E1 E2 E3;F4;D3 D2 D1;D3;E3 E4',
    'loss':
        'B6 C6;D5 D4 E4;F6 G6;E2 E1;D6 C6;B3 A3;E4 D4 D3 E3;G4 G5;D3 D4 E4;'
        'A4 A3;D2 D1;E2 E1;G1 G2;B4 B3;B3 A3;E2 E1;D2 D1;E2 E1;B2 C2;A1 A2;'
        'B1 A1;A1 A2;E4 E3;D4 D3;E4;E3;E2 E3;D2 C2;G3;G5 G4;E4 E3',
    'lastMove':
        'E3 D3 D2 E2;D5 D4 E4 F4;E2 E3;A4 B4;A1 B1;C6 B6;D1 E1;F2;D1 E1;'
        'E1 E2 F2;D4 D5;D6 C6;E1 E2;F6 G6;A2 E2 E6 A6 A2;D5 D4;F4 G4;A2;D6;'
        'E1 E2 D2 D1;E3 E2 E1;A4 A5;D2 C2 B2;F4 E4 E3 E2;D6 E6;D1 E1 E3 D3 D1;'
        'D6 D5;B6 A6;B3 B2 C2;F6;C2',
    'withoutDiamond':
        'D2 E2 E3 D3;D4 E4 F4;E1 E2;E3 E2 F2;E1 E2 E3;F4;D3 D2 D1;D3;E3 E4',
    'goalOrder':
        'D2 E2 E3 D3;G3 G4 F4;F4;D2 D1 E1;E1;E3;D4;F2 G2 G1;G2 G1;G1 G2;G2 G1',
    'reverseGoalOrder':
        'D2 E2 E3 D3;E2 F2;E2 E1;E1 E2;G3 G4 F4;F4;E1;G1 G2 F2;E1 E2 D2;D2;'
        'D2 C2',
  },
  '078': {
    'clear':
        'D4;C5 D5;C2 C1 D1 E1;B1 E1 E2 B2 B1;B2 B1 C1;D2 C2 C3 D3;'
        'B2 F2 F3 B3 B2;C1 B1 B2 C2;B2 E2 E4 B4 B2',
    'alternate':
        'D5 C5 C4;D1 C1 C2;B1 C1;D5;E2 D2 D1 C1;C3 C2;D1 C1 B1;B3 C3 C2 B2;'
        'A2 D2 D4 A4 A2',
    'recovery':
        'D4;C5 D5;C2 C1 D1 E1;B1 E1 E2 B2 B1;B2 B1 C1;D2 C2 C3 D3;'
        'B2 F2 F3 B3 B2;C1 B1 B2 C2;B2 E2 E4 B4 B2',
    'loss':
        'F3 F2;C2 D2;E4 F4 F3;C7 C6 D6;F3 F4;C1 B1 B2;A4 A3;C6 B6;E4 E5;F2 F3;'
        'F3 F2;C2 B2;A3 A2;A2 E2 E4 A4 A2;D3 D4;E2 D2 C2 B2;C2 C1 B1;E4 E3;'
        'A4 A3 A2;A3 A4 B4;E2 E1;D1;E3 E4;D1 D2;A2 A3;D2 D1;D6;C2 C1;A3 A4;'
        'C1 D1 D2 E2;C7 C6;D1 D2 E2 E1',
    'lastMove':
        'D5 C5;D1 C1;B4 A4 A3;F5 F4 E4 D4;E4 F4 F5 E5 E4;E2 D2;B4 B5;A2 A3;'
        'B1 E1 E3 B3 B1;D3 D2;C4 D4;B3 C3;E3 E4;D2;C3 D3;C1 D1 E1;B5 A5;C3 B3;'
        'C7 C6 D6;D5;B1 C1 C2;B5 B6;F5 F4 F3;B6 B5 A5;A3 B3;B3 C3 C4 D4;'
        'D5 C5 B5;B2 C2 C4 B4 B2;E2 E1 D1 C1;B1;C1 C2 B2 A2;A2',
    'withoutDiamond':
        'D4;C5 D5;C2 C1 D1 E1;B1 E1 E2 B2 B1;B2 B1 C1;D2 C2 C3 D3;'
        'B2 F2 F3 B3 B2;C1 B1 B2 C2;B2 E2 E4 B4 B2',
    'goalOrder':
        'D5 C5 C4;D1 C1 C2;D5;C3 C2 C1 B1;C1 C2;C1 E1 E4 C4 C1;D3 D2;'
        'E4 E3 E2 E1;E4;D1 C1 C2 B2;B2',
    'reverseGoalOrder':
        'C4 C5 D5;D1 C1 C2;D5;B1 C1 C2 C3;C1 C2;A4 A3 B3 B2;B3;C2 B2 A2 A3;A3;'
        'B2 A2',
  },
  '079': {
    'clear':
        'B3 G3 G5 B5 B3;C1 C2 C3;D1;F2 E2 D2 C2 C1;E3 E2 D2;G2 F2 E2 D2 D3;'
        'C3 F3 F7 C7 C3',
    'alternate':
        'E1 H4 E7 B4 E1;C1 F1 F7 C7 C1;A4 B4 B5 C5;B2 B3 C3 C4;D3 C3 B3 B4 B5;'
        'B5;A3 A4 B4 B5 A5;A5',
    'recovery':
        'B3 G3 G5 B5 B3;C1 C2 C3;D1;F2 E2 D2 C2 C1;E3 E2 D2;G2 F2 E2 D2 D3;'
        'C3 F3 F7 C7 C3',
    'loss':
        'A4 B4;D1 C1;F2 E2;B2 C2;F4 F3;F5 G5 G6;B5 A5;G2;G2;E1 E2;'
        'E2 G4 E6 C4 E2;C4 C5;E6 D6 C6;F3 E3;H4 G4;D6;E5 E6 D6 D5 C5;E2 E1 D1;'
        'E7 D7;E1 E2;E7 D7 D6 E6;D6 D7;D5 E5;E2 E3;A3 B3;D1 E1;B3 C3;E1 D1;'
        'E3 D3 C3;F2;E6 E5',
    'lastMove':
        'B3 G3 G5 B5 B3;D1;B4 B5;E2 E1;F1 E1 E2;E2 D2;D3 E3;F2 F1;F2 E2;'
        'G2 F2 F1;C1 D1;E5 E6 D6;D2 D1;E2 D2;E5 D5;F1 E1 E2;B4 A4;E1;F5 G5;'
        'D3 D2 E2 E1;D3 D2 D1 C1;E3 E2 D2 D3 C3;B4 A4;F6 E6;B4 B5;C3;F2 F1;'
        'F2 G2;G2 F2 F3 E3 D3;C6 C5;D3',
    'withoutDiamond':
        'B3 G3 G5 B5 B3;C1 C2 C3;D1;F2 E2 D2 C2 C1;E3 E2 D2;G2 F2 E2 D2 D3;'
        'C3 F3 F7 C7 C3',
    'goalOrder':
        'C2 B2;D1 E2 D3 C2 D1;F2 G2;E6;D2 C2 C1 D1 E1;C2 G2 G5 C5 C2;'
        'C3 B3 A3 A4 B4;B4;C3 C4;D3',
    'reverseGoalOrder':
        'B3 G3 G5 B5 B3;D1;B4 B5;E2 E1;F1 E1 E2;E2 D2;D3 E3;F2 F1;F2 E2;'
        'G2 F2 F1;C1 D1;E5 E6 D6;D2 D1;E2 D2;E5 D5;F1 E1 E2;B4 A4;E1;F5 G5;'
        'D3 D2 E2 E1;D3 D2 D1 C1;E3 E2 D2 D3 C3;B4 A4;F6 E6;B4 B5;C3;F2 F1;'
        'F2 G2;G2 F2 F3 E3 D3;C6 C5;D3',
    'withFool':
        'E1 H4 E7 B4 E1;E6;D1 D2;F4 F3;E2 E1 F1 F2 G2;H3;E3;C1 D1 D2;F2;'
        'A3 G3 G5 A5 A3;B4 C4 C5;C4 C5;B2 E2 E3 B3 B2;B3 B2;B2 B3',
    'withoutFool':
        'B3 G3 G5 B5 B3;C1 C2 C3;D1;F2 E2 D2 C2 C1;E3 E2 D2;G2 F2 E2 D2 D3;'
        'C3 F3 F7 C7 C3',
  },
  '080': {
    'clear':
        'B2 C2 C3 D3;E2 D2 D1;D2;C3 C2 C1;D1 C1 C2;C3 C2 B2;B2 D2 D3 B3 B2;'
        'A2 B2 B1 C1;C1 B1 B2',
    'alternate':
        'B2 C2 C3;C2 C1 B1;D5 E5 F5;E2 E1;C3 C2 B2 B3;C3 B3 B2 C2;B3 C3;E4;'
        'F3 F2;D1 E1;F4 F3;E1 D1;C1 E1 E3 C3 C1;F2 E2;D4 D5 E5;C1 B1;D2 D1;'
        'D2 E2;E1 E2;F4 E4;F3 F2;E2 E3;D3 D2 C2;C2;C2 C1 D1 D2;D2 C2 C1;'
        'C1 E3 C5 A3 C1',
    'recovery':
        'B2 C2 C3 D3;E2 D2 D1;D2;C3 C2 C1;D1 C1 C2;C3 C2 B2;B2 D2 D3 B3 B2;'
        'A2 B2 B1 C1;C1 B1 B2',
    'loss':
        'D5 E5;B1 C1 D1;B2 C2;F5 F4;D2 D1;D1 E1 E2;D2 E2;E2 D2;C2 B2 B1;B2 C2;'
        'D1;D4 D3;E2 E3;B2 C2;B2 B3;C2 D2;C2 C3 B3;E3 E2 E1;B1 C1;E4;D5 E5;'
        'E2 D2 C2;D5 E5;E5 F5;E2 E1;F2 F3;C1 B1',
    'lastMove':
        'B2 C2 C3;C2 C1 B1;D5 E5 F5;E2 E1;C3 C2 B2 B3;C3 B3 B2 C2;B3 C3;E4;'
        'F3 F2;D1 E1;F4 F3;E1 D1;C1 E1 E3 C3 C1;F2 E2;D4 D5 E5;C1 B1;D2 D1;'
        'D2 E2;E1 E2;F4 E4;F3 F2;E2 E3;D3 D2 C2;C2;C2 C1 D1 D2;D2 C2 C1;'
        'C1 E3 C5 A3 C1',
    'withoutDiamond':
        'B2 C2 C3 D3;E2 D2 D1;D2;C3 C2 C1;D1 C1 C2;C3 C2 B2;B2 D2 D3 B3 B2;'
        'A2 B2 B1 C1;C1 B1 B2',
    'goalOrder':
        'B2 C2 C3 D3;E2 D2 D1;D2;C3 C2 C1;D1 C1 C2;B1 D1 D3 B3 B1;F3 F2;F2 F3;'
        'E2 E3;D3 D2 D1;D3 D2;D1 D2',
    'reverseGoalOrder':
        'B2 C2 C3 D3;E2 D2 D1;D2;C3 C2 C1;D1 C1 C2;B1 D1 D3 B3 B1;F2 F3;F3 F2;'
        'E1 E2 E3;E2;C1 B1;B1 D1 D2 B2 B1;E2 E3 F3;F3',
  },
  '081': {
    'clear':
        'B5 B6;B4 E4 E6 B6 B4;B1 B2;E5;E3 E2 D2 C2 B2;A2 E2 E6 A6 A2;'
        'B2 E2 E6 B6 B2;E6 E5 F5;D2;E1 D1 D2 C2 B2;A2 D2 D6 A6 A2;C6',
    'alternate':
        'B5 B6;B4 E4 E6 B6 B4;E5;A2 E2 E6 A6 A2;B2 B1;A6 B6 C6;A2 B2;'
        'A6 A5 A4 A3 A2;B5;B2 E2 E5 B5 B2;E3 E2 D2 C2 B2;A2 D2 D6 A6 A2',
    'recovery':
        'B5 B6;B4 E4 E6 B6 B4;B1 B2;E5;E3 E2 D2 C2 B2;A2 E2 E6 A6 A2;'
        'B2 E2 E6 B6 B2;E6 E5 F5;D2;E1 D1 D2 C2 B2;A2 D2 D6 A6 A2;C6',
    'loss':
        'B5 B6;B4 E4 E6 B6 B4;E2 D2 D1 E1;F6 F7 E7;C3 C2;B4 B3;A2 A3;D2 D3 D4;'
        'B2 C2 D2;C4 D4 D3 C3;C4 C3;F3 F2;E5 D5 C5;F2 F3;D3;D2 D3;B3 C3 C4;'
        'F7 E7;C4;F7 F6;D4 E4;E4 E3 E2;C5 C4 C3 B3;B3;C5 C4;D1 C1 C2;'
        'E2 E1 D1 C1;E3 E4 F4 F5;D5 D6;D5 D4;C4 C3 C2 B2;F4 E4;E1 E2 F2;F5 F4;'
        'F4 F5;E1 E2',
    'lastMove':
        'B5 B6;B4 E4 E6 B6 B4;E6 E7;E7;E7 E6;E4 D4;C1 B1;E4 E3;E5;E3 E2;C1 B1;'
        'D6 E6;B4 B3;C3 C2 C1;D1 C1 C2;E2 D2 D1 C1;D1 C1 B1;A2 D2 D6 A6 A2;'
        'B5 B6 A6;B6;A2 D2 D4 A4 A2;A2 D2 D6 A6 A2;D6 D5;E5 F5;A4 A5 A6;E3 E2;'
        'B2 B1;E2 E3;D2 E2 E1;B2 B3 A3;A3;A2 D2 D5 A5 A2;B2 B1 C1;'
        'B1 C1 C2 B2 A2;D5 D6;A2',
    'withoutDiamond':
        'B5 B6;B4 E4 E6 B6 B4;B1 B2;E5;E3 E2 D2 C2 B2;A2 E2 E6 A6 A2;'
        'B2 E2 E6 B6 B2;E6 E5 F5;D2;E1 D1 D2 C2 B2;A2 D2 D6 A6 A2;C6',
    'goalOrder':
        'B5 B6;B4 E4 E6 B6 B4;B2 B1;E5;A2 E2 E6 A6 A2;E3 F3 F2;F3 F2;D6;'
        'A4 A3 B3 B2 C2;C2;D5 D4 E4 E3 F3;B1 C1;F3;A2 F2 F4 A4 A2;'
        'C1 E3 C5 A3 C1',
    'reverseGoalOrder':
        'B5 B6;B4 E4 E6 B6 B4;B1 B2;E5;E3 E2 D2 C2 B2;A2 E2 E6 A6 A2;'
        'B2 E2 E6 B6 B2;D2;D1 D2 D3 D4 C4;A2 D2 D6 A6 A2;D2 F2 F3 D3 D2;'
        'C1 D1 D5 C5 C1;A2 D2 D4 A4 A2;C3',
  },
  '082': {
    'clear': 'B3 E3 E5 B5 B3;B3 C3 C4;B1 C1 C2;G1 G2 F2 F3;F3;E4 E3 F3 F2;F3',
    'alternate':
        'D3;F1 G1 G2 F2;F2;G1 G2 F2;D2 D1 C1;E5 E4 F4 G4;C1 D1;E2 E1;G4;'
        'G2 F2 F1;B3 E3 E5 B5 B3;B1 E1 E2 B2 B1',
    'recovery':
        'B3 E3 E5 B5 B3;B3 C3 C4;B1 C1 C2;G1 G2 F2 F3;F3;E4 E3 F3 F2;F3',
    'loss':
        'C5 D5 E5;E4 E3;E3 E2 D2;G2 G1 F1 F2;A6 A5;E2 D2;C1 B1;C1 C2;E5 E4;'
        'A4 A3;F4 G4;D1 C1;B4 A4 A3;C6 D6;E3 E2;B6 C6;A6 B6;A5 A4 A3;E2 E3;'
        'B5 C5 D5;B4 C4;C2 C3;B5 C5;C4 B4;A3 A4;E4 E3;E1 E2;C4 C3',
    'lastMove':
        'D4 E4;C4 B4;E3 E4 E5 E6;D3 C3;G2 G1 F1 F2;D3 E3;E1 D1;D4;E4 F4 G4 G3;'
        'G1 G2;C5 C4;D5 D4 E4;C1 D1 D6 C6 C1;G2 F2 E2 E3;B4 C4 D4 D5;D1 E1;'
        'C2 D2 E2 E1;E1 D1;E2 F2 F3;F4 F3 F2 G2;D3 D2 D1;C4;B1 E1 E6 B6 B1;'
        'B3 D3 D4 B4 B3;C4;A4 D4 D5 A5 A4;D2 D1;C5',
    'withoutDiamond':
        'B3 E3 E5 B5 B3;B3 C3 C4;B1 C1 C2;G1 G2 F2 F3;F3;E4 E3 F3 F2;F3',
    'goalOrder':
        'B3 E3 E5 B5 B3;C4 C3 B3;C2 C1 B1;C4 C3;B1 C1 C2;D2 D1 C1 B1;B1;'
        'F1 G1 G2 F2;F2',
    'reverseGoalOrder':
        'B3 E3 E5 B5 B3;C4 C3 C2;B3 C3 C2;E5 E4 F4 F3;F4;D3 D2 D1 E1;E1;'
        'B1 G1 G3 B3 B1',
  },
  '083': {
    'clear': 'B2 B3 C3;C7;A1 B1 C1 C2;B6 B5 B4 B3 C3;C3',
    'alternate': 'B2 B3 C3 C2;B1 C1 C2 C3;C2 C1 B1;C7;D3 C3 C2 C1 B1;B1',
    'recovery': 'B2 B3 C3;C7;A1 B1 C1 C2;B6 B5 B4 B3 C3;C3',
    'loss':
        'F3 G3;F7 G7 G6;A2 A1 B1;E3 F3;E4 D4;B5 B4;C3 B3 B4 B5;G7;A3 A2;F6 E6;'
        'G7 G6 F6 F5;B7 A7;C6 D6;G7 F7;A2 B2',
    'lastMove':
        'B2 B3 C3 C2;B1 C1 C2 C3;B5 B4 B3 A3;C1 B1;C6 D6 E6 F6;C7;G2 G1 F1 F2;'
        'D6 E6 F6;E2 F2 G2;D6 D7 C7;A1 B1 B2;C1 C2 B2;C1 B1 A1 A2 B2;B4 C4 D4;'
        'B3',
    'withoutDiamond': 'B2 B3 C3;C7;A1 B1 C1 C2;B6 B5 B4 B3 C3;C3',
    'goalOrder':
        'B2 B3 C3;C1 B1;D4 D3;C7;G2 G3 F3 E3 D3;D3;B3 C3;E1 G1 G2 E2 E1',
    'reverseGoalOrder':
        'B2 B3 C3 C2;C3 C2 C1 B1;C1 B1;C7;B3 B4 B5 B6 C6;B4 F4 F6 B6 B4',
  },
  '084': {
    'clear':
        'B4 C4;C1 F1 F8 C8 C1;D3 D2 D1 E1 F1;C8;C1 G1 G6 C6 C1;C1 D1 D2 D3 C3;'
        'C3;C1 G1 G7 C7 C1',
    'alternate':
        'C2 B2;B1 C1;F4;C3;B1 C1 C2;C4;C8 C7 C6 C5;D1 E1 F1 F2 F3;'
        'C1 G1 G6 C6 C1',
    'recovery':
        'B4 C4;C1 F1 F8 C8 C1;D3 D2 D1 E1 F1;C8;C1 G1 G6 C6 C1;C1 D1 D2 D3 C3;'
        'C3;C1 G1 G7 C7 C1',
    'loss':
        'B8 B7;C8 D8;F5 G5;G6 F6;E1 E2;E1 E2;D3 E3 F3;F2;D6 C6;B3 C3 C5 B5 B3;'
        'B2 B3;E8 E7;E2 E3 F3;G2 G1;B3 B2;H2 G2;E3 F3 F2;H3 H2;E2 F2 F3;'
        'D1 D2 C2;B4 B5 C5;C8 D8;F3 F4;F5 F4 G4;G5 F5;H1 H2;C1 D1 D2;G4 G3;'
        'F3 F4 G4;E6;D3 C3;C1 C2;C1 D1',
    'lastMove':
        'G1 F1;B4 C4;F4;E1 E2;F3 F2;G3 F3;F2;E2 F2 F1 G1;G2 G3;G2 G3;C8 D8 D7;'
        'C1 B1;D3 D2 D1 E1;D2 E2 E1;D1 E1 E2 D2;G2 F2 F1 G1;B7 B6 C6;'
        'B2 C2 C1 B1;A2 B2 C2;G1 F1;B4 A4;B1 C1 C2 B2;B2 G2 G8 B8 B2;G8 F8;'
        'G1 H1;F8;E6 F6 F7;E8 E7;A3 A4 B4 C4 C5;A3 G3 G6 A6 A3;C3 C2 C1 B1 B2;'
        'B2;B8 C8',
    'withoutDiamond':
        'B4 C4;C1 F1 F8 C8 C1;D3 D2 D1 E1 F1;C8;C1 G1 G6 C6 C1;C1 D1 D2 D3 C3;'
        'C3;C1 G1 G7 C7 C1',
    'goalOrder':
        'F4;C3;B4 C4 C5;F3 F2 E2 E1 F1;E1 H1 H3 E3 E1;E1 H1 H2 E2 E1;'
        'E3 E2 F2 F1 G1;G1;E1 H4 E7 B4 E1;B1 G1 G8 B8 B1;B7 C7 C8 B8 B7',
    'reverseGoalOrder':
        'C4 B4;C1 F1 F8 C8 C1;F2 G2;C8;C8 C7 D7;D1 C1;B2 C2 D2 E2 F2;'
        'B1 G1 G6 B6 B1;C5 B5 B6',
    'withPopess':
        'B4 C4;C1 F1 F8 C8 C1;D3 D2 D1 E1 F1;C8;C1 G1 G6 C6 C1;C1 D1 D2 D3 C3;'
        'C3;C1 G1 G7 C7 C1',
    'withoutPopess':
        'F4;F3 F2 E2 E1 F1;E1 G1 G3 E3 E1;F3 F2 G2 G1;C2 C1 D1 E1 F1;F1;'
        'D1 D2 E2;E1 H4 E7 B4 E1;A3 G3 G6 A6 A3',
  },
  '085': {
    'clear':
        'D5 C5 C4;D1 D2 D3 E3;B2 C2 D2 D3;E3;E3 F3 F2 E2;D1 D2 E2 F2;D1 D2;F2;'
        'D1 E1;E1 D1;E1 D1',
    'alternate':
        'C4 C5 D5 E5;D1 C1 C2;D1 C1;E5 D5 D4 E4;E5;C1 D1 D2;E4 E3 E2 D2;'
        'D1 F3 D5 B3 D1;F2 F3;A3 B3;B3 A3;C2 D2 D5 C5 C2;D3',
    'recovery':
        'D5 C5 C4;D1 D2 D3 E3;B2 C2 D2 D3;E3;E3 F3 F2 E2;D1 D2 E2 F2;D1 D2;F2;'
        'D1 E1;E1 D1;E1 D1',
    'loss':
        'C3 D3;D2 D3;C2 C1;C4 C5;D3 D2;D6 E6;D6 E6 E5;C2 C1;F5 E5;E4 F4;E1 D1;'
        'B2 C2 D2;F4 F5;E6;C2 D2 E2;E6 E5 E4 F4;F2 F3 E3;C2 B2;C2 B2;E5 E6;'
        'D2 E2;E2 E1;F4;F2 E2;E2 E1;D1 C1;F2 F3 F4;D2 D1;C4 C5;C1 D1;E2 E1',
    'lastMove':
        'E5 D5 C5 C4;E1 E2 D2 D1;D2 E2;D1 E1;A3 B3;A3 B3;D6 E6;A3 B3;A3 B3;'
        'C6 D6 E6 E5;E2 E1;E1 E2;D4 D3;E6;E1 D1;D5 C5 C4;C2 C1;D1 C1 C2;C5;'
        'C5 C4;C1 C2;E4 F4;E6 D6;E3 E4;A4 B4 B5;E1 E2;C6 D6 E6;D1 D2;'
        'D3 D2 E2 E3;D2 E2 E1 D1;B2 F2 F4 B4 B2',
    'withoutDiamond':
        'D5 C5 C4;D1 D2 D3 E3;B2 C2 D2 D3;E3;E3 F3 F2 E2;D1 D2 E2 F2;D1 D2;F2;'
        'D1 E1;E1 D1;E1 D1',
    'goalOrder':
        'D5 C5 C4;B2 C2;D2 D3 C3 B3;C1 D1;C1 D1;D1 C1;C1 D1;B3;E1;D1 E1;D1 E1;'
        'E1 D1;E2 E1;E1 E2;E2 E1;E6 D6;E1 D1;E1 D1 D2 C2;C2',
    'reverseGoalOrder':
        'D5 C5 C4;C4 C3 D3 E3;B4 C4;B3 B2;E5;B2;C2 C3 B3 B4;D2 C2 C3;'
        'B3 C3 C5 B5 B3;C1 C2;E4 E3 E2 E1;E4 E3;C2 B2;C1 E3 C5 A3 C1;D1 C1;E2;'
        'E3 E2 D2',
  },
  '086': {
    'clear':
        'A4 A3 B3 C3 C4 B4 B5;B5;D4 F4 F7 D7 D4;C1 C2 D2;B1 E1 E4 B4 B1;'
        'B4 B3 B2;D4 D5 E5 F5 F6 E6 E7;B3 B2 C2',
    'alternate':
        'A4 A3 B3 C3 C4 B4 B5;B5;A4 A5;E5 D5 D6;D4 E4 E3 D3;D3 D4;D5 D6;F6;'
        'B1 E1 E5 B5 B1;B5 B4 C4 C3 D3;C5;E2 E3 F3;D3 D4 D5 E5;A5 A4;B3 B2;'
        'A6 A7;D4 D3 D2 C2;A7 B7;C1 F1 F7 C7 C1;B3 A3 A4;C3 C4 B4;F4 E4 E3 E2;'
        'D6 D7 E7;B5 A5 A4;D1 D2 E2 E3 E4;F1 E1 D1;E3 E4 E5;'
        'F1 E1 D1 D2 E2 E3 D3;E7 D7 D6;D5',
    'recovery':
        'A4 A3 B3 C3 C4 B4 B5;B5;D4 F4 F7 D7 D4;C1 C2 D2;B1 E1 E4 B4 B1;'
        'B1 B2 B3 B4;B1 B2 B3;D1 F3 D5 B3 D1;E4 E3 D3 D4 D5 D6 C6;C5',
    'loss':
        'A4 A3 B3 C3 C4 B4 B5;B5;A5 A4 A3;C4 C3;E4 E3 D3;F4 E4 D4 D5;C4 C3 B3;'
        'D7 C7;B7 C7;B6 B5;D1 D2 E2 F2 F3;D5 D4 D3;A6 A7;E1 E2;F3 E3 D3;'
        'D4 D5 D6;C6 C5;D4 D3 D2 C2;F1 F2 E2;D5 D6;E3 D3 D2 C2;A4 A3;E4 E3;'
        'A6 A5 A4;A7 A6 A5 A4 A3;D4 D5 D6;B1 B2;E2 F2 F1;D3 D4 D5;C2 C3',
    'lastMove':
        'A4 A3 B3 C3 C4 B4 B5;B5;A4 A5;E5 D5 D6;D4 E4 E3 D3;D3 D4;D5 D6;F6;'
        'B1 E1 E5 B5 B1;B5 B4 C4 C3 D3;C5;E2 E3 F3;D3 D4 D5 E5;A5 A4;B3 B2;'
        'A6 A7;D4 D3 D2 C2;A7 B7;C1 F1 F7 C7 C1;B3 A3 A4;C3 C4 B4;F4 E4 E3 E2;'
        'D6 D7 E7;B5 A5 A4;D1 D2 E2 E3 E4;F1 E1 D1;E3 E4 E5;'
        'F1 E1 D1 D2 E2 E3 D3;E7 D7 D6;D5',
    'withoutDiamond':
        'A4 A3 B3 C3 C4 B4 B5;B5;D4 F4 F7 D7 D4;C1 C2 D2;B1 E1 E4 B4 B1;'
        'B4 B3 B2;D4 D5 E5 F5 F6 E6 E7;B3 B2 C2',
    'goalOrder':
        'A4 A3 B3 C3 C4 B4 B5;B5;D4 F4 F7 D7 D4;C1 C2 D2;C1 E1 E4 C4 C1;'
        'D1 F1 F5 D5 D1;D4 E4 E3 D3 D2 E2 F2;F3 F4;B2 E2 E4 B4 B2;B2 B1;F4',
    'reverseGoalOrder':
        'A4 A3 B3 C3 C4 B4 B5;B5;D4 F4 F7 D7 D4;E2 D2 C2 C1;D1 F1 F5 D5 D1;'
        'C2 E2 E4 C4 C2;A3 D3 D4 A4 A3;E2 D2 C2 C3 B3 A3 A4;A4;C6;B2 B1',
  },
  '087': {
    'clear':
        'A2 D2 D3 A3 A2;B2 A2;A1 B1 C1;A4 B4 C4 D4;C1 D1 D2;D2 D3;F2 E2 D2 D3;'
        'D2 D1 C1;A1 D1 D4 A4 A1',
    'alternate':
        'A1 D1 D3 A3 A1;A4 B4 C4 D4;A4 B4;C1 B1 B2;A1 B1 B2;A1 D1 D4 A4 A1;'
        'B1 B2 B3;D3 C3 B3 A3;A2',
    'recovery':
        'A2 D2 D3 A3 A2;B2 A2;A1 B1 C1;A4 B4 C4 D4;C1 D1 D2;D2 D3;F2 E2 D2 D3;'
        'D2 D1 C1;A1 D1 D4 A4 A1',
    'loss':
        'C4 B4;A2 A3;E1 D1 D2;F3 F4 F5;C4 B4;C3 B3;C6 B6;D2 D1;B3 C3 D3;A2 A3;'
        'A6 A5;A6 A5;A2 A1;D2 D1;D2 E2;B3;F4 F3;F4 F5 F6;A2 A3;C2;C2 B2 B1 C1;'
        'D6 D5;D4 D5 D6;B6 C6;E2;C3 B3;D5;C1 B1;E3 E4;D6 E6;E1 E2;F2 F3;C2 C3;'
        'D2 C2;E4 D4 C4',
    'lastMove':
        'B2 B3 C3 C2;C1 D1 D2;B2 B3;C2 B2;D1 D2 D3 D4;A3 A2;C2 C1;'
        'A1 E1 E3 A3 A1;F3 E3;F2 F3 E3;A6 A5;E5 E6;E5 E6 D6;C1 C2;D2 D1 C1 B1;'
        'D3 D4;C1 B1;D4 D3 D2 E2;F2 E2;C2 D2;E3 D3 C3;C2 C1;B1 C1 C2;C2 C1 B1;'
        'B2 A2;A3 A4 A5;F3;E3 E2;B1 A1 A2 A3;A3;B4;A1 E1 E6 A6 A1;'
        'A3 D3 D6 A6 A3;D4;A1 D1 D2 A2 A1',
    'withoutDiamond':
        'A2 D2 D3 A3 A2;B2 A2;A1 B1 C1;A4 B4 C4 D4;C1 D1 D2;D2 D3;F2 E2 D2 D3;'
        'D2 D1 C1;A1 D1 D4 A4 A1',
    'goalOrder':
        'C2 C3 B3 B2;B3 B2 C2;D1 D2 D3 D4;B3 B2;D1 D2;D2 D1;B6 C6 C5 D5;'
        'B1 C1 C2 D2;D5;D5;D1 C1',
    'reverseGoalOrder':
        'A1 D1 D3 A3 A1;D1 D2 D3 D4;D1 E1 E2 D2;D2;C1 C2 D2 D1;B3 C3;'
        'A1 E1 E2 A2 A1;B3 C3;C1 B1 A1 A2;B1 A1',
    'withMagician':
        'A2 D2 D3 A3 A2;A4 B4 C4 D4;A3 B3;D3 D4 D5 C5;C5;C2 C1 D1;C2 C1;'
        'A1 D1 D2 A2 A1;A1 B1;A2;A1 E1 E3 A3 A1;A1 C1 C4 A4 A1;D2 E2;C4;'
        'C1 E1 E4 C4 C1',
    'withoutMagician':
        'A2 D2 D3 A3 A2;B2 A2;A1 B1 C1;A4 B4 C4 D4;C1 D1 D2;D2 D3;F2 E2 D2 D3;'
        'D2 D1 C1;A1 D1 D4 A4 A1',
  },
  '088': {
    'clear': 'E5 D5 D6 C6;E3;F3;F5 F4 F3;B5 B6 C6;C6;F2 F1',
    'alternate':
        'C6 D6 D5 C5;F2;F1 F2 F3;E3;F4 F5 G5;F4 F5;E2 F2 F3 F4;D2 E2 F2;'
        'E1 F1 F3 E3 E1',
    'recovery': 'E5 D5 D6 C6;E3;F3;F5 F4 F3;B5 B6 C6;C6;F2 F1',
    'loss':
        'E3;B5 B6 C6 C5;F4;E3 E2 F2;F2;G6 F6 E6 E5;B6 B5 B4 A4;E7 D7;'
        'D5 E5 E6 D6 C6;C6;C1;D1 D2 E2 F2;F4 F3 G3;G3',
    'lastMove':
        'E5 D5 D6 C6;E5;F6 G6 G5;F5;E3 E2;E5 F5 F7 E7 E5;C1 C2 D2;'
        'E5 F6 E7 D6 E5;D5 C5 C6;E2 E3 F3;G5 G6 F6;C5;A3 A4 A5;F4',
    'withoutDiamond': 'E5 D5 D6 C6;E3;F3;F5 F4 F3;B5 B6 C6;C6;F2 F1',
    'goalOrder':
        'E5 D5 D6 C6;E5;F1 F2;E1 E2;B4 B5 B6;A3 B3 B4;D1 C1;F2 E2;E1 E2 D2;D2;'
        'D2 C2 C1;C2;B4 C5 B6 A5 B4',
    'reverseGoalOrder':
        'C6 D6 D5 C5;F2;F1 F2 F3;E3;F4 F5 G5 G6;F5 F4;F5;D5 D6 D7 C7;'
        'D6 D5 E5 F5;D7 E7 E6 F6;F2 F1 E1;F2 F3 F4;F4',
  },
  '089': {
    'clear': 'D5 E5 E4 D4;D2 E2 E3 E4 F4;F4;G1 H1 H2 G2 F2;F2;E1 E2 F2 G2',
    'alternate':
        'D2 E2 E6 D6 D2;C2 E2 E5 C5 C2;D2;A2 D2 D4 A4 A2;G7 G6 F6 F5 F4;F6;'
        'E2 E1 F1 F2 G2;G2',
    'recovery': 'D5 E5 E4 D4;D2 E2 E3 E4 F4;F4;G1 H1 H2 G2 F2;F2;E1 E2 F2 G2',
    'loss':
        'G6 F6 F5;F4 G4 H4;B1 C1;B3 C3;C4 C3 C2;A8 B8;E1 F1;E1 F1 F2 E2 E1;'
        'C1 C2;A1;A2 C2 C3 A3 A2;D6 C6 C7;F4 G4;G1 G2;C2 D2;E2 D2 D3;A1 B1;'
        'C1 B1;E6 F6;F2 G2 G1;G5 G4 H4;B6 C6;C5 B5 B6;A2 A1;F1 G1;A1 A2 A3;'
        'B4 A4;D7 D6;B2 A2;D3 D4;A2 A1;B2 B1',
    'lastMove':
        'D5 E5 E4 D4;B1 A1;E4 E3;F6 E6;A8 B8;C8 B8;D4 F4 F6 D6 D4;E5 E6;F2 E2;'
        'B1 C1 C2 B2;E1 E2;C5 C6;A4 A3;D4 D3 D2;C3 D3;E6 E5 E4;F2 E2 E1;'
        'E1 F1 F2 E2 E1;C3 D3 E3;H8 H7;B6 C6 C7 D7;C3 E3 E5 C5 C3;G8 G7;G2 H2;'
        'G1 H1 H2;E2 E3;C1 B1 A1 A2 B2;A1 C1 C2 A2 A1;C2 D2 D3 C3 C4;A4 A3 B3;'
        'E1 G1 G2 E2 E1;C4',
    'withoutDiamond':
        'D5 E5 E4 D4;D2 E2 E3 E4 F4;F4;G1 H1 H2 G2 F2;F2;E1 E2 F2 G2',
    'goalOrder':
        'D5 E5 E4 D4;A1 B1 B2;B2;B2 C2 C3;H6 G6 F6 F5 F4;F6;E5 E4 E3 D3 D2;'
        'B2 D2 D7 B7 B2;C6',
    'reverseGoalOrder':
        'D5 E5 E4 D4;B2 B1 A1;D6 E6 F6 F5 F4;E1 E2 F2 F1;E1 F1;F6;'
        'F1 E1 E2 F2 G2;G2',
    'withFool':
        'D5 E5 E4 D4;A1 B1 B2;B3;C2 E2 E6 C6 C2;C7 D7;C4 C5;D3 D2 C2 B2 B1;B2;'
        'B2 A2 A1 B1 C1;C1',
    'withoutFool':
        'D5 E5 E4 D4;D2 E2 E3 E4 F4;F4;G1 H1 H2 G2 F2;F2;E1 E2 F2 G2',
  },
  '090': {
    'clear':
        'B2 D2 D4 B4 B2;E5 D5;C5 C4;D1 C1 C2;C3 C2;D5 D4 D3 D2 D1 C1;C3 C2 D2',
    'alternate':
        'E3 E2;D3;F4 E4;C3;C2 B2;E5 F5 F4;E2 E1;D3 D2;E1 D1;E2 E1;F2 F1;C1 D1;'
        'F1 F2;E2 F2 F1;F2 G3 F4 E3 F2;D4 D3 D2 C2 B2;C2 B2;F3 F4;D3 D2;G3 G4;'
        'D3 D4 D5 C5;C3 D3;E2;E1 E2 E3;F2 E2;D3;E1 D1 D2 D3 C3 B3;'
        'F1 E1 E2 D2 D1;B3',
    'recovery':
        'B2 D2 D4 B4 B2;E5 D5;C5 C4;D1 C1 C2;C3 C2;D5 D4 D3 D2 D1 C1;C3 C2 D2',
    'loss':
        'B2 B3 C3;F1 E1;D1 D2;E2 E3;F5 F4;F5 E5;E2 E3;E5 F5;F2 E2;C1;B2;E4 F4;'
        'G2 F2;G3 G2;E4 D4;D2 D1;E3 E2 F2;F2;G2 G3;F2 F3;D2 D1;F3 E3 E2;F2 F1;'
        'E3 F3;D2 D1;E3 E2;G2 F2;G3 F3;C3',
    'lastMove':
        'E3 E2;D3;F4 E4;C3;C2 B2;E5 F5 F4;E2 E1;D3 D2;E1 D1;E2 E1;F2 F1;C1 D1;'
        'F1 F2;E2 F2 F1;F2 G3 F4 E3 F2;D4 D3 D2 C2 B2;C2 B2;F3 F4;D3 D2;G3 G4;'
        'D3 D4 D5 C5;C3 D3;E2;E1 E2 E3;F2 E2;D3;E1 D1 D2 D3 C3 B3;'
        'F1 E1 E2 D2 D1;B3',
    'withoutDiamond':
        'B2 D2 D4 B4 B2;E5 D5;C5 C4;D1 C1 C2;C3 C2;D5 D4 D3 D2 D1 C1;C3 C2 D2',
    'goalOrder':
        'B2 D2 D4 B4 B2;E5 D5;C4 C5;D1 C1 C2;C3 C2;C3 C2;C2 C1;'
        'D3 D4 D5 C5 C4 C3;C5',
    'reverseGoalOrder':
        'B2 D2 D4 B4 B2;D5 E5;C3 C4;C1 D1;F1 E1;F2 F1 E1 D1;C1 C2;B4;B4;'
        'D5 D4 D3 D2 D1 C1;C1;C5',
  },
  '091': {
    'clear': 'D4;E4;B2 B3 C3;C5 B5 B4 A4;C4;C2;C3 C2;C1 D1 D3 C3 C1;F5;D4',
    'alternate': 'C5;A4 B4 B3 C3;D4 C4;D3 F3 F4 D4 D3;B5 C5 C4 C3;G2;F6;F6',
    'recovery':
        'C5;D4 C4 C3 B3;B2;B2 B3 B4 A4;B3 B2;B5 B4 B3;G2;E3 E2 F2 G2;G2',
    'loss':
        'B4 A4;D4;E2 E3 D3;F3 F2 E2;C3 C4 D4 D3;B3 B2;D2 D3;B3 B4;E6 E5 F5;'
        'E4 D4;D4 E4;F5;D2;G4 F4;B4 B3 B2;F2 G2;G4;B3 B4;B4 C4;B2 B3;E4 F4;D3;'
        'F5 F6;C4 D4;F3 F2;E2 E1;B5 B4;E1;F6 F5;B3 C3',
    'lastMove':
        'C5;B3 B4 C4 C3;E2 E3 D3;E1 D1;B3;B3 C3 C2 B2;B2 C2;E3 E2;D2 D3 C3;'
        'D1 D2;D2 E2 E1;B2 C2 C6 B6 B2;E3 E2 E1;D3 D2;E2 D2 C2 C1;G2;E3 E2;'
        'B5 B4 B3;E1 D1 D2 D3;E1 D1;D1 D2;B3 B2 C2;E6 E5 F5;D4;F5;G4 F4 F3 F2;'
        'C6 C5 B5;E3 E4 F4 F3;B5;F5',
    'withoutDiamond':
        'C5;A4 B4 B3 C3;D4 C4;D3 F3 F4 D4 D3;B5 C5 C4 C3;G2;F6;F6',
    'goalOrder': 'C5;D4 C4 B4 B3;G2;G2 F2;A4;B4 B3 C3;D2;B2 B3;F2 E2 D2 C2;C2',
    'reverseGoalOrder':
        'C5;A4 B4 B3 C3;D4 C4;D3 F3 F4 D4 D3;B5 C5 C4 C3;G2;F6;F6',
    'growSix': 'D4;E4;B2 B3 C3;C5 B5 B4 A4;C4;C2;C3 C2;C1 D1 D3 C3 C1;F5;D4',
    'keepFive':
        'E4;B5;G2;A4 B4 B3 C3;B4 B3;E2 D2 D3 C3;C3;D3 C3 B3 B2;D3;B5;C3 B3 B4;'
        'D1;B2',
    'otherFiring':
        'C5;B3 B4 C4 C3;E2 E3 D3;E1 D1;B3;B3 C3 C2 B2;B2 C2;E3 E2;D2 D3 C3;'
        'D1 D2;D2 E2 E1;B2 C2 C6 B6 B2;E3 E2 E1;D3 D2;E2 D2 C2 C1;G2;E3 E2;'
        'B5 B4 B3;E1 D1 D2 D3;E1 D1;D1 D2;B3 B2 C2;E6 E5 F5;D4;F5;G4 F4 F3 F2;'
        'C6 C5 B5;E3 E4 F4 F3;B5;F5',
    'withEmpress': 'C5;D4 C4 C3 B3;D5;B2;C3;C4;B4 B3 B2 C2;G2;E1 E2 F2 F3;F3',
    'withoutEmpress':
        'C5;A4 B4 B3 C3;D4 C4;D3 F3 F4 D4 D3;B5 C5 C4 C3;G2;F6;F6',
  },
  '092': {
    'clear':
        'C3 F3 F6 C6 C3;E2 F2 F6 E6 E2;B1 F1 F6 B6 B1;B2 B3 C3 C4;B2 B1 C1 C2',
    'alternate': 'C4;B1 C1 C6 B6 B1;B2 F2 F6 B6 B2;B3;C5 C4 B4 B5;C2 D2',
    'recovery':
        'C3 F3 F6 C6 C3;E3 F3 F6 E6 E3;E2 F2 F1;D1 F1 F5 D5 D1;E5 F5 F6;'
        'E1 F1 F2 F3',
    'loss':
        'D6 C6 B6;E6 E5;F3 G3;D1 D2 C2 C1;F4 F3;D3 D2;E3 D3;F2 F3;C6;A4 B4;'
        'D4 E4;D2 D1 E1;A4 B4;B5 B4 C4;B5 C5 D5;D5 C5 B5;F2;D3 D2;D3 C3;E4 E3;'
        'C4 B4;A4 B4 B3;E3 E4;C1 D1',
    'lastMove':
        'D3 D2 C2;D2 F2 F6 D6 D2;D2 D1;E3 E4 E5;F1 E1 E2;F5 F6;C2 B2;F4;'
        'E3 E2 F2;C1 C2;C4 B4;B3 C3 C2;B4 A4;C2 D2;D1 E1 E2;D3 D2 E2;E2 E1;'
        'B6 C6 D6;D6;B2 D2 D6 B6 B2;B5;E2;E2 F2 F4 E4 E2;C1 F1 F5 C5 C1',
    'withoutDiamond':
        'C3 F3 F6 C6 C3;E2 F2 F6 E6 E2;B1 F1 F6 B6 B1;B2 B3 C3 C4;B2 B1 C1 C2',
    'goalOrder':
        'C3 F3 F6 C6 C3;E3 F3 F6 E6 E3;E2 F2 F6 E6 E2;F6;B1 F1 F6 B6 B1;C4;'
        'B3 B2;B2 F2 F3 B3 B2;B1 B2 B3 C3',
    'reverseGoalOrder':
        'C3 F3 F6 C6 C3;E3 F3 F6 E6 E3;E2 F2 F1;D1 F1 F5 D5 D1;E5 F5 F6;'
        'E1 F1 F2 F3',
    'withEmpress': 'C4;B1 C1 C6 B6 B1;B2 F2 F6 B6 B2;B3;C5 C4 B4 B5;C2 D2',
    'withoutEmpress':
        'C3 F3 F6 C6 C3;E2 F2 F6 E6 E2;B1 F1 F6 B6 B1;B2 B3 C3 C4;B2 B1 C1 C2',
  },
  '093': {
    'clear':
        'E5 E4 E3;F1 F2 E2;E5;H3 G3 G2 F2;B6;B3 B2 C2 C1;E5 E4 E3 E2 F2;'
        'E2 G2 G5 E5 E2;H3 G3 G2;F2 F3 G3;B2 C2 D2 E2 E1;G3 H3 H4;'
        'D2 G2 G5 D5 D2;A3 E3 E6 A6 A3',
    'alternate':
        'G4 G5;G2 G3;F7 F6;B6;F2 G2 G3;B2 B3 A3;B5 B4;B2 B3;C3 C2 B2;H6 H7;'
        'F6 E6;G2 G3;G3 H3 H7 G7 G3;F5 G5 G7 F7 F5;F3 F2 F1;A3 B3 B7 A7 A3;'
        'D3 E3;A7 A6;F7 F8;B2;E1 E2;H7 H6;D6;A4 B4;C2 C3;E2 E3 F3 F2;D1 E1 E2;'
        'C2 C3;E6;B6 C6 C7;A7 A6;F2 F3 E3;A5 A4 A3 B3 B4;B4;C2 B2 B3 A3 A4;A4',
    'recovery':
        'B6;B2 B3 A3;A5 B5 B4 A4 A3;A5;A6 B6 B5;B4 B3 C3;A5 A4 B4;'
        'A5 B5 B7 A7 A5;D3 C3 B3 B4 A4;A4',
    'loss':
        'A6 A5 B5;A7 B7 C7;F1 F2;E4 E5;G3 G2;A7 A6;G5 G4 H4;D1 E1;H6 H7;D5;'
        'F7 F6;F3 E3 D3;F6 E6;G4 H4 H3;A4 B4;E3;B4 B5;H3 H4;E2 F2;H4 G4;H3 G3;'
        'H3 H4 H5;G5 H5;G3 H3;E2 F2;H4 G4;B5 B4;G3 G2;E2 F2;E1 F1;G3 G2;G4 G3;'
        'E3;E1 E2;E1 E2;E5 F5',
    'lastMove':
        'G4 G5;G2 G3;F7 F6;B6;F2 G2 G3;B2 B3 A3;B5 B4;B2 B3;C3 C2 B2;H6 H7;'
        'F6 E6;G2 G3;G3 H3 H7 G7 G3;F5 G5 G7 F7 F5;F3 F2 F1;A3 B3 B7 A7 A3;'
        'D3 E3;A7 A6;F7 F8;B2;E1 E2;H7 H6;D6;A4 B4;C2 C3;E2 E3 F3 F2;D1 E1 E2;'
        'C2 C3;E6;B6 C6 C7;A7 A6;F2 F3 E3;A5 A4 A3 B3 B4;B4;C2 B2 B3 A3 A4;A4',
    'withoutDiamond':
        'B6;B2 B3 A3;A5 B5 B4 A4 A3;A5;A6 B6 B5;B4 B3 C3;A5 A4 B4;'
        'A5 B5 B7 A7 A5;D3 C3 B3 B4 A4;A4',
    'goalOrder':
        'B6;B2 B3 A3;E1 D1;A5 B5 B4 A4 A3;A5;A6 A5 B5;B5 B4 A4;B3 C3;E1;'
        'H3 G3 G2;D6;F3 E3 E4;E6;D1 C1 C2 B2 B3;B3',
    'reverseGoalOrder':
        'B6;B2 B3 A3;A5 B5 B4 A4 A3;A5;A6 B6 B5;B4 B3 C3;A5 A4 B4;'
        'A5 B5 B7 A7 A5;D3 C3 B3 B4 A4;A4',
    'withEmpress':
        'B6;B2 B3 A3;D1 E1;B4 B5 A5 A4 A3;A5;B4 B5 A5 A6;B2 B3 C3;A5 A4;G4 G5;'
        'B7 A7;C2;C2;F2 F1 E1 D1 C1;C1',
    'withoutEmpress':
        'B6;B2 B3 A3;A5 B5 B4 A4 A3;A5;A6 B6 B5;B4 B3 C3;A5 A4 B4;'
        'A5 B5 B7 A7 A5;D3 C3 B3 B4 A4;A4',
  },
  '094': {
    'clear':
        'D5;E6;C3 C4 D4 D3 D2 D1 C1;B3 E3 E5 B5 B3;C5 C4 C3 B3;D4 C4 C3;'
        'B1 D1 D4 B4 B1;A1 D1 D3 A3 A1;A1 B1',
    'alternate':
        'E4;F5 F6;E6;F5 F4 G4;F3 F4 F5;D1 D2 D3 E3 E4 D4 D5;B3 F3 F5 B5 B3;C3;'
        'B2 B3',
    'recovery':
        'E4;F5 F6;E6;F5 F4 G4;F3 F4 F5;D1 D2 D3 E3 E4 D4 D5;B3 F3 F5 B5 B3;C3;'
        'B2 B3',
    'loss':
        'D4;D1 D2 D3;D6 C6;E2 D2 C2 B2 A2;A3 A4;A2 A1;B5 B4;E2 E3;A3 A2;C2 D2;'
        'D2 C2;A2;F5 G5;G5 G4;A3;A1 A2;A3 A2;A1;A1 A2;A1 A2;A2 A3;A2 A1;A1 B1;'
        'B1 C1;A1 B1;C1 B1;B3 A3;A4 A3;A1 A2;A3 A2;A3 A4;B2',
    'lastMove':
        'F3 F4;E5;E5;F3 F4 G4;A3 F3 F4 A4 A3;C1 D1;D4 D3 E3 E2 D2;C3 D3 D2 D1;'
        'A2 B2;C2 D2 D3;B2 C2;E7 D7;D2 D3;C1 D1 D2;C1 C2 D2 E2;E3 E4;F7 G7;'
        'C1 B1;C1 B1;F5 F4;G6 F6;F7 F6 F5;F5 F6 F7;B5 C5;E4 G4 G6 E6 E4;F6 F7;'
        'F4 F3;E3 E4 E5 E6;G7 G6 G5 F5 F4;E5 E4 D4 D3 E3 E2 D2;F5;'
        'C5 F5 F6 C6 C5',
    'withoutDiamond':
        'D5;E6;C3 C4 D4 D3 D2 D1 C1;B3 E3 E5 B5 B3;C5 C4 C3 B3;D4 C4 C3;'
        'B1 D1 D4 B4 B1;A1 D1 D3 A3 A1;A1 B1',
    'goalOrder':
        'D5;E6;C3 C4 D4 D3 D2 D1 C1;B3 E3 E5 B5 B3;C5 C4 C3 B3;D4 C4 C3;'
        'B1 D1 D4 B4 B1;A1 D1 D3 A3 A1;A1 B1',
    'reverseGoalOrder':
        'E4;E6;C2 C1 B1;C2 C1 B1;F3 F4 G4;F4 G4;E3 D3 D4 E4 F4 F5 F6;F6;E2 D2;'
        'F6 F5;E3;F3 E3;B4 G4 G5 B5 B4;A1 D1 D2 A2 A1',
    'withEmpress':
        'D4;D4;G4;B3 D3 D5 B5 B3;C1 B1 B2 B3 C3;C2 B2 B1 A1;C1 B1 B2;'
        'D5 D4 D3 C3 C4 B4 B5;B5;A1 D1 D3 A3 A1',
    'withoutEmpress':
        'D5;E6;C3 C4 D4 D3 D2 D1 C1;B3 E3 E5 B5 B3;C5 C4 C3 B3;D4 C4 C3;'
        'B1 D1 D4 B4 B1;A1 D1 D3 A3 A1;A1 B1',
  },
  '095': {
    'clear':
        'C4 D4;B1 D1 D4 B4 B1;C1 D1 D6 C6 C1;B1 C1;D3 C3 C2 B2;B2;C5 D5 D4 E4;'
        'A3 D3 D5 A5 A3;A2 F2 F3 A3 A2;B3 B2;B2 F2 F5 B5 B2;C3 C4 C5 B5;B5',
    'alternate':
        'C3 D3 D6 C6 C3;A2 D2 D5 A5 A2;A2 A3 A4 B4;B3;B4;C2 B2 A2 A3;A3;'
        'A3 B3 B2 A2;B1 B2 B3 C3;B3 C3 C2;C2 C3 C4;C2 B2 A2;A2;C4;B4 C4 D4 D5;'
        'E4',
    'recovery':
        'B2 E2 E5 B5 B2;B3 E3 E5 B5 B3;E1 D1 C1 C2;B3;B1 B2 A2 A3;A3;'
        'A4 B4 B3 C3;A4',
    'loss':
        'C5 C6 D6;B3 B4;E2 E1;D1 C1;E4 F4;F4 F3 F2;B2 B3 A3;E3 D3;B4 C4;C2 C3;'
        'A3 B3;D1 E1 E2;C3 C2;A2 A3;B2 B3 B4;A4 A3 A2;D1 C1;D1 C1;D6;'
        'A3 B3 B2 C2 C1;C5 D5;B3 B2;B2 C2;D6 C6;A2 B2 B1 C1;C6 D6;D3 D4;'
        'D1 C1 C2',
    'lastMove':
        'D3 C3;C3 D3 D4 C4;C2 C1;D3 D2;C4 B4 B3;C5 B5;C2 C1;C3 C2 C1;A4 B4;'
        'B2 B1 C1 C2;C2 B2 A2 A3 B3;A4 A5;E3 E2;E2 E3;D6 C6;D1 E1 E2;D6 C6 B6;'
        'B2 C2;A5 B5;B4;B5;C1 C2 B2 A2;A2;C1 B1 B2 A2;A2;B3 E3 E6 B6 B3;'
        'B4 C4 C3 C2;B1 D1 D5 B5 B1',
    'goalOrder':
        'C3 D3 D6 C6 C3;A2 D2 D5 A5 A2;A2 A3 A4 B4;B3;B4;C2 B2 A2 A3;A3;'
        'A3 B3 B2 A2;B1 B2 B3 C3;B3 C3 C2;C2 C3 C4;C2 B2 A2;A2;C4;B4 C4 D4 D5;'
        'E4',
    'reverseGoalOrder':
        'B2 E2 E5 B5 B2;B3 E3 E5 B5 B3;B3;B1 B2 A2 A3;A3;B3 D3 D6 B6 B3;'
        'C4 B4 B3 B2;D1 C1 B1 B2;E1 E2 D2 C2',
  },
  '096': {
    'clear':
        'D6 E6 E5 D5 D4;D4;D2 F4 D6 B4 D2;E5;A4 B4 C4 C3;C1 F1 F2 C2 C1;'
        'E4 E3 D3 D2 C2;C2;C3 C2 B2;D1 D2 C2 C3 B3;A3 D3 D6 A6 A3',
    'alternate':
        'A3 B3 C3 D3 E3;B3 C3 C4 C5;B2 C2 C3 C4;C5 C6 D6 D5 D4;C1 D1 D5 C5 C1;'
        'A5 G5 G6 A6 A5;A3 D3 D5 A5 A3;C1 E1 E3 C3 C1;E2;D2 C2;D1 G1 G6 D6 D1',
    'recovery':
        'D6 E6 E5 D5 D4;D4;D2 F4 D6 B4 D2;E5;A4 B4 C4 C3;C1 F1 F2 C2 C1;'
        'E4 E3 D3 D2 C2;C2;C3 C2 B2;D1 D2 C2 C3 B3;A3 D3 D6 A6 A3',
    'loss':
        'D3 C3 B3;D5 D6 E6 E7;E1 D1;B6;C5 D5 E5;F1 F2;B5 C5 D5;B5 B6 C6;F1 G1;'
        'B5 B6;G5 G6;G3 G2 G1 F1;G1 G2;B2 B1;F1;G5 F5;F5 F6;G6 G5;D1 E1 F1 G1;'
        'B7 A7;C2;A5 A6;G5 G6;A7 A6 A5 A4;A4 A5;C2 D2 D1 C1;C2 C1 D1;A5 A4;'
        'A3 A4 A5;G2 G3;F1 F2 G2;G6 G7;E5;D5 E5;C1 D1;C2 C1',
    'lastMove':
        'D6 D5;C2 B2;A5 E5 E6 A6 A5;A5 B5;B2 B3 C3;C1 D1;C7 C6;C1 C2;B1 C1;'
        'D2 D3 C3;E2 E3 D3 D4;C3;C4 C5 B5;A4 A5;C2 C1;F4;E3 E2 E1 F1;'
        'C1 G1 G2 C2 C1;D3 D4;D1 E1 F1 F2;F2 F1;D3 D2;F2 F1 E1 D1;G2 F2 E2;'
        'E2 E1 F1;B4;D2 D3;E2 D2;D5 D4 C4;E2 D2 C2 B2;B3 A3 A4;D5 E5 E6;E5;'
        'E1 D1 D2 C2 C1;E2;F5',
    'withoutDiamond':
        'A3 B3 C3 D3 D4;C1 D1 D6 C6 C1;D5;B1 C1 C2;D3 E3 E2 E1 D1;'
        'E1 F1 F4 E4 E1;A5 G5 G6 A6 A5;C7 B7 B6;D2 E2 E1 F1 G1;B5 B4 C4;G2',
    'goalOrder':
        'B2 C2;A5 G5 G6 A6 A5;B2 B1 C1;G2 F2;F1 G1;A5 B5;C1 C2;C3 C2 B2;'
        'B1 C1 C7 B7 B1;D2;E2;F6 F5 F4 E4 D4;C1 G1 G3 C3 C1;F2 F1 E1 D1 C1;C1;'
        'A3 D3 D6 A6 A3',
    'reverseGoalOrder':
        'E7 E6 E5 D5 D4;D4;D3 D4 D5 D6 E6;A5 G5 G6 A6 A5;E3 E2 E1 F1 F2;F2;D3;'
        'E2 F2 F7 E7 E2;G3;D2 C2;A3 G3 G5 A5 A3;B1 D1 D6 B6 B1;B6 C6 C7 B7 B6;'
        'A3 D3 D5 A5 A3;A3 D3 D4 A4 A3',
    'looseFour':
        'A3 B3 C3 D3 E3;B3 C3 C4 C5;C4 C3 C2 B2;G1 F1;C2 C1;E7 E6 D6 D5 D4;'
        'C3 E5 C7 A5 C3;D1 D2 C2 C1 B1;C1;B3 A3;A4 A5;A3 A4;A3 D3 D6 A6 A3;'
        'A3 D3 D5 A5 A3;A4 D4 D6 A6 A4;D3;E2',
    'pressFour':
        'A3 B3 C3 D3 D4;C1 D1 D6 C6 C1;D5;B1 C1 C2;D3 E3 E2 E1 D1;'
        'E1 F1 F4 E4 E1;A5 G5 G6 A6 A5;C7 B7 B6;D2 E2 E1 F1 G1;B5 B4 C4;G2',
  },
  '097': {
    'clear': 'D2 D3 C3 C2;C1 C2;D4 D3 E3 E2 E1 D1;D3',
    'alternate':
        'D4;A2 D2 D3 A3 A2;B4;F3;A2 A3 A4;F6;F5 F4 F3 F2 F1 E1;D1 F1 F3 D3 D1',
    'recovery': 'D2 D3 C3 C2;C1 C2;D4 D3 E3 E2 E1 D1;D3',
    'loss':
        'F5 G5;B1 B2;E7 F7;E7 E6 E5 F5 G5;G6 G7;C2 C3;B6 B7;D2;E4 D4 C4;C4 C3;'
        'F6;B3 C3;E3 D3;A3 A2',
    'lastMove':
        'D2 D3 C3 C2;C2 D2;C2 B2;E3 D3;C2 D2;D1 E1;D5 G5 G7 D7 D5;C6 C7 B7;'
        'C6 D6;E2 E1;E2 E3 F3;D2 F2 F6 D6 D2;E1 D1 C1 C2 B2 A2;B3',
    'withoutDiamond': 'D2 D3 C3 C2;C1 C2;D4 D3 E3 E2 E1 D1;D3',
    'goalOrder': 'D2 D3 C3 C2;D4 D3 E3 E2 E1 D1;D3;C3 C4',
    'reverseGoalOrder': 'D2 D3 C3 C2;C1 C2;D4 D3 E3 E2 E1 D1;B1',
    'withMagician': 'D2 D3 C3 C2;A3;D2 F2 F6 D6 D2;D3 D2 D1 E1 F1 F2;B2 C2',
    'withoutMagician': 'D2 D3 C3 C2;C1 C2;D4 D3 E3 E2 E1 D1;D3',
  },
  '098': {
    'clear': 'D6;A1 B1 B2;A2 B2 C2 C3 D3;B1 B2 C2 C3;D3;G7;C3 D3 E3',
    'alternate': 'C6;A1 B1 B2;D6;B1 B2 C2;C1 B1 B2;F4;A6 B6 C6 C5 B5;B6',
    'recovery': 'D6;A1 B1 B2;A2 B2 C2 C3 D3;B1 B2 C2 C3;D3;G7;C3 D3 E3',
    'loss':
        'A6 B6;D2 C2 C1;B6 A6;E3 F3;G3 F3;F4;A2 A1;A6 B6;A1 B1 C1;B5 B4;A6 B6;'
        'E4 E3 D3;D4;D3;E3 D3 D2;E2 D2 D3 E3;D2 D3 E3;B6 B5;E4 D4;F3;A7 A6;'
        'A4 A5;F4 G4;F2 E2;G1 G2;A5 A4;G3;G4 F4;F3 F4 G4 G3;G4;A1 B1;G4 F4;'
        'F3 F4;F2 G2;G3 F3;A2 A1',
    'lastMove':
        'G7;D6;C6 C5;C1 C2;E2 D2 D3;E5 E6;E2;B1 C1 C2;C1 C2;C1 B1;E3 E2;E3;'
        'C6 B6;E4 E3 D3 D2;E3 E2;E2 D2 C2 B2;D3;D2 D3 C3 C2;D3 D4;C1 B1 A1;D6;'
        'E2 D2;G2 F2 E2;D3 E3;C1 B1;E6 E5;B4;B1 A1 A2;D4 E4 E3 E2 F2;F7;A2 A1;'
        'A1 C1 C2 A2 A1;A1 A2;C3 C2;A4;F3',
    'withoutDiamond': 'D6;A1 B1 B2;A2 B2 C2 C3 D3;B1 B2 C2 C3;D3;G7;C3 D3 E3',
    'goalOrder': 'D6;A1 B1 B2;A2 B2 C2 C3 D3;B1 B2 C2 C3;D3;G7;C3 D3 E3',
    'reverseGoalOrder':
        'C6;A1 B1 B2;D6;C2 B2 B1;B2 B1 C1;A2;D6 C6 B6;E6 E5 E4 E3 D3;D3',
    'withPopess':
        'D6;A1 B1 B2;D6;C1 B1 B2 C2;A4 B4 C4 C3 D3;D2 E2 E5 D5 D2;C3 C2',
    'withoutPopess': 'D6;A1 B1 B2;A2 B2 C2 C3 D3;B1 B2 C2 C3;D3;G7;C3 D3 E3',
  },
  '099': {
    'clear': 'D3;D1 E1;B1 C1 D1 E1 E2;E1 E2 E3;E3 D3 D2 C2 B2 B1 C1;C2',
    'alternate':
        'C2;B4 B3;B1 B2 C2;B3 B2 A2;A2 B2;A3 A2 B2 C2 D2 D3 D4;B3 E3 E5 B5 B3;'
        'C5 D5',
    'recovery':
        'C2;B4 B3;B1 B2 C2;B3 B2 A2;A2 B2;A3 A2 B2 C2 D2 D3 D4;B3 E3 E5 B5 B3;'
        'C5 D5',
    'loss':
        'D2 D1 E1 E2 E3 E4;E3 E4 E5;C6 D6;D6 C6;C1 C2;D1 C1;A3 A4;E4 E3;F2 E2;'
        'C4;E3 E4;D2 C2;A3 A2;F2 F3;D3 D2;F2 E2;C2 C1;A3 A2;E1 E2;F4 F3;D2 D3;'
        'A4 A3;C1 C2;E1 E2;C2 D2;D2 D1;B2;F3 F2;D6 C6;E5 D5 D4;E5 E4;E4;C6;'
        'D5 D6;A3 A2 B2;C3 C2',
    'lastMove':
        'E4 E3 E2 D2 D1;D3;D3 E3;B1 C1;D6 C6;D1 C1 B1 B2;B3 B2 B1;E2 F2;C5;'
        'E4 E5;B2 B3;B3 B2;A3 E3 E4 A4 A3;C2 B2;D5;F4 E4 E5;B5 B4 B3 A3 A2;'
        'C1 C2 C3 B3;D2 D1 C1 C2 C3 D3;F3 F2;B2 B3;B1 B2;B3 B2 C2;C5;B5;'
        'E3 D3 C3 C4 D4;D1 C1 C2;E1 E2 E3 E4 E5;D4;C4 D4;C1 E1 E2 C2 C1;'
        'D2 E2 E1 D1;B4 B5;D1 E1 E2 D2 C2 C3 C4;C6;C6',
    'withoutDiamond':
        'D3;D1 E1;B1 C1 D1 E1 E2;E1 E2 E3;E3 D3 D2 C2 B2 B1 C1;C2',
    'goalOrder':
        'D3;C1 B1;D1 E1;B1 C1;E1 E2;B2;B4 B3;A2 B2 B1;F2 E2 D2 C2 B2 B1 C1;C2',
    'reverseGoalOrder':
        'D3;D5 C5;D1 D2;E2 D2 C2;C1;B1 C1 C2;B1 C1;B1 E1 E3 B3 B1;'
        'C1 D1 D2 E2 E3 E4 D4;D4',
    'withEmpress':
        'D3;B1 C1;C1 B1;E1 D1;D1;C1;B2 B1;B2 B1;B1 B2;D3;D3;'
        'E1 E2 F2 F3 E3 E4 D4;D4',
    'withoutEmpress':
        'D3;D1 E1;B1 C1 D1 E1 E2;E1 E2 E3;E3 D3 D2 C2 B2 B1 C1;C2',
  },
  '100': {
    'clear':
        'D4;E4;C3 C2 D2;F1 F2 F3;F1 F2 F3 F4;B5;B7 C7 C6 C5 C4;C4;'
        'D2 D1 C1 C2 B2;D1 C1;B2',
    'alternate':
        'E4;G2;F2 F1 E1;B5;C1 C2 B2;B2 C2 C5 B5 B2;B2 B3;D1 D2 C2 B2 B3;B3;F6;'
        'F1 E1 E2 F2 F3;F3',
    'recovery':
        'D4;E4;C3 C2 D2;F1 F2 F3;F1 F2 F3 F4;B5;B7 C7 C6 C5 C4;C4;'
        'D2 D1 C1 C2 B2;D1 C1;B2',
    'loss':
        'C5 C6;D4;E5 E6 D6;E4 F4 G4;A4 B4 B3;F3 F4;H4 H3;A8 B8;C2 B2;A3 A4;'
        'H8 G8 G7;G5;F1 E1;H4;E4 D4;G8 F8;E3 F3;F8 F7;E3 D3;F8 G8;D1 C1;G4 G3;'
        'E1 E2;F5 E5;F7;A4 A3;G3 F3 E3 E4;D2 C2;A3 B3;F3 F4;E2 E3 E4;F4 G4;F7;'
        'C2 D2;H3 H4',
    'lastMove':
        'E4;D1 D2;G2;H4 G4 F4 F5;F2 F3 F4;E5 E6 D6;E3;E3;C2 D2;D3 D2 E2;F4 F3;'
        'E5 D5;F3 F2;B7 C7;D6;E6;D2 D1 E1;F7;D5 D4;E5;C6;D1 D2 D3 D4 C4;C4;'
        'D3 D2 C2;E5 E6;F2 F1 E1 E2;B5 C5 D5 D4;E6 D6 C6;G8 H8;E5 E4 D4;D1 E1;'
        'D6 E6;F2 E2 D2 D1 E1;D5;E5',
    'withoutDiamond':
        'D4;E4;C3 C2 D2;F1 F2 F3;F1 F2 F3 F4;B5;B7 C7 C6 C5 C4;C4;'
        'D2 D1 C1 C2 B2;D1 C1;B2',
    'goalOrder':
        'E4;G2;E1 F1 F2;F3 F2 F1;B5;B5 B4;B3 C3;F4 G4 H4;F2 F1;E1 F1 F5 E5 E1;'
        'D6 E6 E5 E4 E3;E6;D1 D2 D3 D4 C4;C4',
    'reverseGoalOrder':
        'E4;G2;F2 F1 E1;B5;C1 C2 B2;B2 C2 C5 B5 B2;B2 B3;D1 D2 C2 B2 B3;B3;F6;'
        'F1 E1 E2 F2 F3;F3',
    'grow':
        'D4;E4;C3 C2 D2;F1 F2 F3;F1 F2 F3 F4;B5;B7 C7 C6 C5 C4;C4;'
        'D2 D1 C1 C2 B2;D1 C1;B2',
    'harvest':
        'E4;G2;F2 F1 E1;B5;C1 C2 B2;B2 C2 C5 B5 B2;B3 B2;D1 D2 C2 B2 B3;B3;'
        'E1 F1 F5 E5 E1;D2 E2 E3 E4 F4;F4',
    'withEmpress':
        'D4;E4;C3 C2 D2;F1 F2 F3;F1 F2 F3 F4;B5;B7 C7 C6 C5 C4;C4;'
        'D2 D1 C1 C2 B2;D1 C1;B2',
    'withoutEmpress':
        'E4;G2;F2 F1 E1;B5;C1 C2 B2;B2 C2 C5 B5 B2;B2 B3;D1 D2 C2 B2 B3;B3;F6;'
        'F1 E1 E2 F2 F3;F3',
  },
};
