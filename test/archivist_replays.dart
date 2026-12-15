const archivistReplays = <String, Map<String, String>>{
  '051': {
    'clear':
        'A1 A2;B6 C6 D6 E6;C5 D5;A1 D1 D3 A3 A1;A1 D1 D3 A3 A1;C3 C4 C5;'
        'C2 C1 B1;F4',
    'alternate':
        'A1 A2;B6 C6 D6 E6;F4;F2 F3;A1 D1 D3 A3 A1;C1 C2 D2;C1 B1;B4;D1 D2 E2;'
        'B3 F3 F6 B6 B3',
    'recovery':
        'A1 A2;B6 C6 D6 E6;C5 D5;A1 D1 D3 A3 A1;A1 D1 D3 A3 A1;C5 C4 C3;F4;'
        'F2 F3;F1 F2',
    'loss':
        'A1 A2;B6 C6 D6 E6;C6 B6;A4 B4;B2 C2 C3;C6 D6 E6;F5 F6;C5 D5;C3 B3;'
        'B3 B2;D4 D5 D6 E6;A2 B2;B6 C6;A3 A4 A5 A6;B5 B4 A4;A5 B5 C5;'
        'D5 D4 D3 E3;D5 D6;C2 D2 D3;A4 A3 B3 B4;D2 D3 E3;B2 B3 C3;D5 D4;D2 E2;'
        'C1 B1 B2 B3;C2 B2 B3 C3;D2 E2 F2 F1',
    'lastMove':
        'A1 A2;B6 C6 D6 E6;B6 C6 D6;B1 C1 C2;C1 B1 B2 A2;C1 B1 B2 B3;B1 A1;'
        'A2 D2 D4 A4 A2;B4 C4;F3 F2;C3 D3;A2 D2 D4 A4 A2;D6 D5;E1 D1 C1;'
        'D6 D5 D4;C5 D5;E1 E2 E3;E2 D2 D1;D1 D2 C2;D5 D6;B3 A3;D1 D2 E2;'
        'D3 D2 E2;D6 C6;D1 D2 D3;D3 D2 D1;A1 D1 D4 A4 A1',
    'withoutDiamond':
        'A1 A2;B6 C6 D6 E6;C5 D5;A1 D1 D3 A3 A1;A1 D1 D3 A3 A1;C3 C4 C5;'
        'C2 C1 B1;F4',
    'goalOrder':
        'A1 A2;B6 C6 D6 E6;C5 D5;A1 D1 D3 A3 A1;A1 D1 D3 A3 A1;C3 C4 C5;'
        'C2 C1 B1;F4',
    'reverseGoalOrder':
        'A1 A2;B6 C6 D6 E6;D5 C5;A1 D1 D3 A3 A1;A1 D1 D3 A3 A1;C5 C4 C3;'
        'C3 C2 D2;F4;A1',
  },
  '052': {
    'clear':
        'A1 E1 E2 A2 A1;A2 B2 B1 C1;B1 B2 B3;A1 B1 B2 C2;A1 C1 C5 A5 A1;'
        'D3 C3 B3 B2;B3 B4;B2 B1',
    'alternate':
        'B2 C2 D2 D3;C2;F3 E3 D3;A3 B3 B4 C4;G1 F1 F2;F1 E1;C4;C1 D1 D2;C1 D1;'
        'A3 E3 E5 A5 A3;A1 D1 D3 A3 A1',
    'recovery':
        'A1 E1 E2 A2 A1;A2 B2 B1 C1;B1 B2 B3;A1 B1 B2 C2;A1 C1 C5 A5 A1;'
        'D3 C3 B3 B2;B3 B4;B2 B1',
    'loss':
        'B6 A6;A2 A3;E4 D4 C4;C5 C6;C6;E1 F1;B5 A5;A3 A2;C3 B3;B3 C3 C4 B4 B3;'
        'C4 C3 D3 E3;B5 B6;B1 C1 D1 E1;C2 D2 D3 E3;A4 B4 B6 A6 A4;C4 B4 A4 A3;'
        'A2 A1 B1;D2 C2;B6 B5 B4;B2 C2 C3;C6 B6 A6;A4 A5;B1 C1 D1 D2;B3 B2 A2;'
        'A6 A5 A4;A6 A5 B5 B4;A3 B3 B2 B1;E4 E3',
    'lastMove':
        'A1 E1 E2 A2 A1;A2 B2 B1;B1 B2;G5 G4;E4 E3 F3;C6 C5;F2 F1 G1;'
        'C2 C3 B3 A3;G1 F1;E4 E5 D5 D4;A2 F2 F3 A3 A2;B2 B1;A6 A5 B5 C5;'
        'B3 E3 E4 B4 B3;B6 B5 A5 A6;E4 E3 F3;F2 F1 E1;E2 E3 E4 D4;C1 C2 D2 D1;'
        'E2 E3 D3 C3;F3 E3 E2;B4 B5;B6 B5 B4 C4;B5 B6 A6;E1 F1 F2;F4;C6;'
        'B3 D3 D6 B6 B3',
    'withoutDiamond':
        'A1 E1 E2 A2 A1;A2 B2 B1 C1;B1 B2 B3;A1 B1 B2 C2;A1 C1 C5 A5 A1;'
        'D3 C3 B3 B2;B3 B4;B2 B1',
    'goalOrder':
        'A1 E1 E2 A2 A1;A2 B2 B1 C1;B1 B2 B3;A1 B1 B2 C2;A1 C1 C5 A5 A1;'
        'D3 C3 B3 B2;B3 B4;B2 B1',
    'reverseGoalOrder':
        'A1 E1 E2 A2 A1;A2 B2 B1 C1;B1 B2 B3;F3 E3 D3;G1 F1 F2;E1 F1;F1 E1;'
        'F1 E1;A1 B1 B2 C2;C2;F1 E1 D1',
    'spillRecovery':
        'A1 E1 E2 A2 A1;A2 B2 B1 C1;G1 F1;F4;F1 E1 D1;E1 D1 C1 C2;B1 C1 D1 E1;'
        'B2 E2 E5 B5 B2',
  },
  '053': {
    'clear':
        'E2;B3;B1 B2 B3 C3 C4;C4;A1 C1 C6 A6 A1;A2 D2 D6 A6 A2;A2 D2 D6 A6 A2;'
        'B1 D1 D6 B6 B1',
    'alternate':
        'B3;C3 D3;E1 D1 C1;B1 E1 E6 B6 B1;C3;B1 A1;A2 D2 D5 A5 A2;'
        'A2 C2 C6 A6 A2;C3 D3 D2 C2 C1;C1 E1 E7 C7 C1',
    'recovery':
        'E2;B3;B1 B2 B3 C3 C4;C4;A1 C1 C6 A6 A1;A2 D2 D6 A6 A2;A2 D2 D6 A6 A2;'
        'B1 D1 D6 B6 B1',
    'loss':
        'F2 F1 E1;E5 E4 F4;A3 A4 B4 C4;F2 F1;F6 F7;E1 E2;C7 D7;F1 F2;B2 B1 C1;'
        'C3 B3;B5 A5;A1 A2 A3;E7 D7;C6 B6;F1 E1;D7 C7;E7 D7;C5 B5;A3;'
        'B1 B2 B3 B4;A4 A3;B2 B1 A1;E1 E2;A6 A5;B2 A2;C3;A2 A1;A1 A2;A1 A2;'
        'E2 E1;C1 C2 C3 B3;C1 C2',
    'lastMove':
        'B3;D1 E1;D1 E1;F4 E4;C7 D7;F6 F7;E1 E2;B1 E1 E6 B6 B1;A2 D2 D5 A5 A2;'
        'B2 B1;B2 A2 A1;A4 D4 D6 A6 A4;D3 D4;C7 B7 B6;B1 C1 C6 B6 B1;C4 B4 B5;'
        'B5;B6 B7;A3 A2 A1;D3 E3 E2;D1 C1;B1 C1;D1 C1;B2 B3 A3 A4;B5 B6 A6;'
        'B5 A5 A6;B5 B4 A4;E1 E2;C3 C4 C5 D5;A2 A3 A4 B4 C4;C1 E1 E2 C2 C1;'
        'A2 D2 D6 A6 A2',
    'withoutDiamond':
        'E2;B3;B1 B2 B3 C3 C4;C4;A1 C1 C6 A6 A1;A2 D2 D6 A6 A2;A2 D2 D6 A6 A2;'
        'B1 D1 D6 B6 B1',
    'goalOrder':
        'E2;B3;B1 B2 B3 C3 C4;C4;C4 C5;C1 C2;C7 C6 C5;C3 C4;E3 E4 D4;D1;D2 D1;'
        'A1 C1 C6 A6 A1;A3 D3 D6 A6 A3;A1 D1 D5 A5 A1',
    'reverseGoalOrder':
        'E2;B3;B4 B5;B5 B4 B3 C3 C4;C1 B1 B2;B2 C2 C3;C1 B1;B1 A1;E2 E3 E4 D4;'
        'E1 F2 E3 D2 E1;B1 A1;B1 A1',
  },
  '054': {
    'clear':
        'D3 D2 C2 C3;D1 G1 G3 D3 D1;G3 G2 F2 F3;B4 C4 C3;C3 C2 B2 B1;C1 B1 B2;'
        'B2 D2 D8 B8 B2;B1 F1 F8 B8 B1',
    'alternate':
        'C3 B3 B2 C2;B1 D1 D8 B8 B1;C1 C2 B2 B3;C8;B2 D2 D5 B5 B2;'
        'B1 E1 E3 B3 B1;C5;C1 B1;B1 C1',
    'recovery':
        'D3 D2 C2 C3;D1 G1 G3 D3 D1;G3 G2 F2 F3;B4 C4 C3;C3 C2 B2 B1;C1 B1 B2;'
        'B2 D2 D8 B8 B2;B1 F1 F8 B8 B1',
    'loss':
        'B5 A5;E4 E5 E6;A7 B7 B8;G8 G7;C4 C3;E8 E7;C1 C2 D2;C3 C4;C7 C6;E2 E1;'
        'D1 C1;H7 G7;E7 F7;D7 E7;H8 G8;D1 C1 C2;F2 F1',
    'lastMove':
        'B2 C2 C3 D3;C1 C2;G2;F1 G1;E2 E1 F1;F1;F1 E1;F1 E1;D3 D4 C4;C4;'
        'B1 D1 D6 B6 B1;B5 B4 B3;B2 B1;C3;E2 E3 E4 E5;D1 F1 F4 D4 D1;'
        'B2 D2 D8 B8 B2',
    'withoutDiamond':
        'D3 D2 C2 C3;D1 G1 G3 D3 D1;G3 G2 F2 F3;B4 C4 C3;C3 C2 B2 B1;C1 B1 B2;'
        'B2 D2 D8 B8 B2;B1 F1 F8 B8 B1',
    'goalOrder':
        'B2 C2 C3 D3;B1 C1 C2;G2;B1 C1;G2 G1;G2 G1;G2 G1;G1 G2;D5 C5 C4;'
        'C3 G3 G6 C6 C3;E1 G3 E5 C3 E1;B1 D1 D5 B5 B1;C1 F1 F7 C7 C1',
    'reverseGoalOrder':
        'B2 C2 C3 D3;B1 C1 C2;B1 C1;G2;G2 G1 F1;E3 F3 G3;G1 F1 F2;'
        'D1 G1 G5 D5 D1;D5 C5 C4;C5;D1 G1 G2 D2 D1;E2 D2 C2 C3',
    'withFool':
        'D3 D2 C2 C3;C2 C1 B1;D1 G1 G3 D3 D1;D1;F4 F5 F6 F7;G3 F3 F4 F5;E1 F1;'
        'C1 C2 B2;B2;C1 C2;B3 C3 C2;G3 F3 F2;F3',
    'withoutFool':
        'D3 D2 C2 C3;D1 G1 G3 D3 D1;G3 G2 F2 F3;B4 C4 C3;C3 C2 B2 B1;C1 B1 B2;'
        'B2 D2 D8 B8 B2;B1 F1 F8 B8 B1',
  },
  '055': {
    'clear': 'D1 F3 D5 B3 D1;E3 E2 D2 C2;D2;A1 B1 B2 C2;C1 B1 B2;B2;B5 B4 C4',
    'alternate':
        'C2 D2;E2 E1 D1 C1;F2 F1 E1;E2 E3 D3 D2;D3;B1 F1 F4 B4 B1;B1 C1 C2;'
        'F4 F3',
    'recovery':
        'D1 F3 D5 B3 D1;E3 E2 D2 C2;D2;A1 B1 B2 C2;C1 B1 B2;B2;B5 B4 C4',
    'loss':
        'B5 A5;F3 E3;B5 C5;D6 D5;E5 D5;C3 D3;C3 B3;B3 B4 C4;B3 B4 C4;F4 F3;'
        'D6 D5 D4;D3 D4;D1 E1;B6 B5;C3 D3;D5 E5;D2 D3;D1 E1 E2;E1 F1;F3 E3;'
        'D4 D5;D2 D3;D3 D2;F2 F1;E1 F1 F2 E2 E1;F3 E3;C1 D1;E2 E1;E2 D2;F1',
    'lastMove':
        'C2 D2;D2 C2 C1;E2 E1;E5 D5 D6;C2 D2 E2 F2;E3 E2 D2;B6 B5 A5;A1 B1 B2;'
        'D1;F1 E1 D1 D2;B2 B1;B2 B1;B3 F3 F4 B4 B3;E5 E4 E3 E2;C1 D1;'
        'E1 E2 D2 D1;B4 B5;D2 C2;E5 D5 C5;E4 E3;B2 B3;F3 F4;B2;E2 D2;B1 A1;'
        'E5 D5;C2 C3;C5;E2 D2 D3 D4;B5 C5',
    'withoutDiamond':
        'C2 D2;E2 E1 D1 C1;F2 F1 E1;E2 E3 D3 D2;D3;B1 F1 F4 B4 B1;B1 C1 C2;'
        'F4 F3',
    'goalOrder':
        'D1 F3 D5 B3 D1;D1;F2 F3;A1 B1;A1 B1;A1 B1;A1 B1;E3 E2 D2 C2;C2;'
        'D1 D2 C2 B2;B2',
    'reverseGoalOrder':
        'C2 D2;E2 E1 D1 C1;F2 F1 E1;E2 E3 D3 D2;D3;B1 F1 F4 B4 B1;B1 C1 C2;'
        'F4 F3',
  },
  '056': {
    'clear':
        'A5 B5;B3 E3 E5 B5 B3;E5;B1 C1 C6 B6 B1;A5 E5 E6 A6 A5;A1 D1 D3 A3 A1;'
        'A1 B1 B2;D6 D5 D4 D3 C3;A2 D2 D3 A3 A2;A3 A2 A1 B1 C1;A1 E1 E3 A3 A1',
    'alternate':
        'A5 B5;B3 E3 E5 B5 B3;B1 C1 C6 B6 B1;E5;A5 E5 E6 A6 A5;B2 B1;'
        'E1 E2 D2 C2 C1;A1 E1 E4 A4 A1;A3 D3 D6 A6 A3;D4 C4 C5 B5 A5;'
        'A1 C1 C6 A6 A1',
    'recovery':
        'A5 B5;B3 E3 E5 B5 B3;E5;B1 C1 C6 B6 B1;A5 E5 E6 A6 A5;A1 D1 D3 A3 A1;'
        'A1 B1 B2;D6 D5 D4 D3 C3;A2 D2 D3 A3 A2;A3 A2 A1 B1 C1;A1 E1 E3 A3 A1',
    'loss':
        'A5 B5;B3 E3 E5 B5 B3;A3 A2;D1 C1 B1;D2 D1;D3 D4;A6 A5;D4 E4;B1 B2;'
        'F4 E4 E3;D4 D3 D2;D3 D4;E4 E3;E3 D3;F2 E2 E1;E2 E1 D1 D2;A5 A4 A3;'
        'E2 E3;F2 E2;F2;B1 B2;D1 D2;E4 F4;B1 B2;C6 B6;A6 A5;A3 A2;E2 E3 E4;'
        'B6 C6;A5 A4 A3;C2 C1;D2 D1;A1 A2;E4 E3',
    'lastMove':
        'A5 B5;B3 E3 E5 B5 B3;E5;B1 C1 C6 B6 B1;B5 B6;F4 F5;A5 E5 E6 A6 A5;'
        'E6 D6 D5 D4;B1 B2 B3;C1 C2 D2;D1 D2 D3;E2;B2 B1;E4 E3 E2;'
        'B1 E1 E4 B4 B1;D1 D2;E1 D1 D2 C2;C2 C1 D1;D2 C2 C1;D4 D5;D1 D2 D3 E3;'
        'D1 C1 C2 B2;D1 D2;C4 C3 C2;C6 B6;C1 C2 D2;B1 C1 C4 B4 B1;D5 D6;'
        'C5 D5 D4 D3 D2;D5;A1 B1 B2 B3 A3;A3;B3;A1 D1 D4 A4 A1',
    'withoutDiamond':
        'A5 B5;B3 E3 E5 B5 B3;E5;B1 C1 C6 B6 B1;A5 E5 E6 A6 A5;A1 D1 D3 A3 A1;'
        'A1 B1 B2;D6 D5 D4 D3 C3;A2 D2 D3 A3 A2;A3 A2 A1 B1 C1;A1 E1 E3 A3 A1',
    'goalOrder':
        'A5 B5;B3 E3 E5 B5 B3;E5;B1 C1 C6 B6 B1;A5 E5 E6 A6 A5;B3 B2;'
        'A1 D1 D3 A3 A1;A6 A5 B5 C5 C6;C6;E1 D1 C1 B1 A1;A1',
    'reverseGoalOrder':
        'A5 B5;B3 E3 E5 B5 B3;E5;B1 C1 C6 B6 B1;A5 E5 E6 A6 A5;A1 D1 D3 A3 A1;'
        'A1 B1 B2;D6 D5 D4 D3 C3;A2 D2 D3 A3 A2;A3 A2 A1 B1 C1;A1 E1 E3 A3 A1',
  },
  '057': {
    'clear':
        'C2 B2;B3;A1 B1 B2 B3;B3 B4 A4 A5 B5;A3 E3 E5 A5 A3;E4 D4 D3 C3 C2;C3;'
        'A4 B4',
    'alternate':
        'C2 D2;B3;B2 B1 C1;C2 C3 B3 B4 C4;A1 B1 C1 C2;C1 D1 D5 C5 C1;'
        'E1 D1 C1 B1 A1;C1 E1 E7 C7 C1;A1',
    'recovery':
        'C2 B2;B3;A1 B1 B2 B3;B3 B4 A4 A5 B5;A3 E3 E5 A5 A3;E4 D4 D3 C3 C2;C3;'
        'A4 B4',
    'loss':
        'A5 A4;A4 A5;C5 D5;C6 D6;B4 A4;A4 A5 A6;D7 E7;G6 G5;D7 C7 C6;G3 F3;'
        'A6 A5 A4 A3;D2 C2 C3;D3 D4;D4 D3;C7;D6 D7;A4 A5;F5;G1 G2;F5;A5 A4;'
        'A5 B5;A6 A5 A4;A6 A5;F2 F1;D2;D1 C1 C2 C3;A5 A4;A3 A4;E3;D3 D4 E4;'
        'D2 E2;E4 F4;D2 D1;D1 C1 B1;G1 F1 F2',
    'lastMove':
        'D2 C2 B2;B1 C1;B3;C2 B2;B3 B4;B2 B1 C1;C1 B1 A1;D7 E7;G5 G6;D2 D3 D4;'
        'C1 C2 B2 B1;B1 B2 B3;D1 D2 D3;C3 C2 B2 B1;F2;C2 B2;F3 E3;B3;E2 E1 F1;'
        'C2 C3 C4;D7 C7 C6;C3 C2;C1 C2 B2 B3;D2;F4 F3;B1 B2;F1 F2 E2;D2 D1 C1;'
        'F1 F2;B1 B2 B3;D1 D2 C2;B1 C1 D1;D3 D2 D1 C1 B1;C2;E4 D4 D3 C3 C2;'
        'B1 E1 E5 B5 B1',
    'withoutDiamond':
        'C2 B2;B3;A1 B1 B2 B3;B3 B4 A4 A5 B5;A3 E3 E5 A5 A3;E4 D4 D3 C3 C2;C3;'
        'A4 B4',
    'goalOrder':
        'B3;B2 B1 A1;B2 B1;B1 B2;B1 B2;F5;F2 F1 G1;F2 F1;F2 F1;F4;'
        'F1 F2 F3 F4 F5;F5;G2 G1 F1 E1 D1;D1',
    'reverseGoalOrder':
        'B3;B2 B1 A1;B2 B1;B2 B1;B2 B1;F2;F3 F2;F1 G1;G1 F1;G1 F1;'
        'D1 E1 F1 F2 F3;F3;G1 G2 F2 F1 E1;E1',
    'spillRecovery':
        'B3;A1 B1 B2;F2;C1 D1 D5 C5 C1;B2 D2 D4 B4 B2;C2 D2 D1 E1 F1;D1 C1 B1;'
        'F1;F2 F1 E1 D1 C1;C1;C4;C4 B4;F5;G2 F2;C4 D4;B1;C1 C2;C2 C1',
  },
  '058': {
    'clear':
        'C2 G2 G5 C5 C2;B1 D1 D5 B5 B1;G3;A2 F2 F5 A5 A2;A3 G3 G4 A4 A3;'
        'C3 F3 F7 C7 C3;B1 D1 D6 B6 B1;A2 D2 D4 A4 A2;G5',
    'alternate':
        'C3;D2 G2 G5 D5 D2;F4;E3 F4 E5 D4 E3;B1 F1 F6 B6 B1;A2 D2 D5 A5 A2;'
        'A4 F4 F5 A5 A4;A3 E3 E5 A5 A3;A2 E2 E5 A5 A2;B1 E1 E6 B6 B1',
    'recovery':
        'C2 G2 G5 C5 C2;B1 D1 D5 B5 B1;G3;A2 F2 F5 A5 A2;A3 G3 G4 A4 A3;'
        'C3 F3 F7 C7 C3;B1 D1 D6 B6 B1;A2 D2 D4 A4 A2;G5',
    'loss':
        'E6 D6;B6 A6;C5 C4 D4;G2 G3;C6 F6 F7 C7 C6;D1;C5 B5 B6;B6 C6;C2 D2 E2;'
        'D2 D1 E1 E2;E3 E4;E7 D7;D4 E4 E5;B3 C3 C2;G2 G1;E5 F5;E4 E5;C2;'
        'B4 C4 C5;E1 D1 D2;B3 B2;E7 E6;E6 F6;F8 G8;E3 E2 E1 D1;D1 C1;D1 C1;'
        'D4 D3;A5 B5',
    'lastMove':
        'C2 G2 G5 C5 C2;B1 D1 D5 B5 B1;D4 D5 D6;C3 E3 E6 C6 C3;D7 C7;G5 F5;'
        'F1 F2 G2 G3;F1 E1;F1 E1;E1 F1;G3 G4;F1 G1;C4 B4;C3 D3 D4;E6 D6 D7;'
        'C5 C4 B4;E4 E5 E6;D3 C3 C2;D3 C3 B3;C1 D1;D6 D5 D4 D3;A5 A6;G4 F4;'
        'B4 C4 C5;E1 F1;G5;G2 G1 F1 E1;C1 E1 E3 C3 C1;A3 D3 D6 A6 A3',
    'withoutDiamond':
        'C2 G2 G5 C5 C2;B1 D1 D5 B5 B1;G3;A2 F2 F5 A5 A2;A3 G3 G4 A4 A3;'
        'C3 F3 F7 C7 C3;B1 D1 D6 B6 B1;A2 D2 D4 A4 A2;G5',
    'goalOrder':
        'C2 G2 G5 C5 C2;B1 D1 D5 B5 B1;G1 G2;C3 E3 E6 C6 C3;D3 D4;E1;G2 G1 F1;'
        'F1 G1 G2;G2 G1;C1;G2 G1;G1 G2',
    'reverseGoalOrder':
        'C2 G2 G5 C5 C2;B1 D1 D5 B5 B1;E3 D3 C3 B3;B3;B1 E1 E3 B3 B1;'
        'B4 B3 A3 A2;A2 B2;E2;G1 F1 F2 E2;B1 C1;B1 C1;G3;G1 F1;F1 G1',
    'withMagician':
        'C3;D2 G2 G5 D5 D2;F4;E3 F4 E5 D4 E3;B1 F1 F6 B6 B1;A2 D2 D5 A5 A2;'
        'A4 F4 F5 A5 A4;A3 E3 E5 A5 A3;A2 E2 E5 A5 A2;B1 E1 E6 B6 B1',
    'withoutMagician':
        'C2 G2 G5 C5 C2;B1 D1 D5 B5 B1;G3;A2 F2 F5 A5 A2;A3 G3 G4 A4 A3;'
        'C3 F3 F7 C7 C3;B1 D1 D6 B6 B1;A2 D2 D4 A4 A2;G5',
  },
  '059': {
    'clear':
        'B2 C2 D2 D3;B1 C1;B1 C1;F1 E1 D1 D2 C2;E2 D2 D1;D3 D2 C2 C1 B1;'
        'D3 C3 C4;B3;B1 E1 E4 B4 B1;A4 E4 E5 A5 A4',
    'alternate':
        'B2 C2 D2;B1 C1;B1 C1;C1 B1;B1 C1;E1 D1 D2 D3 C3;C2;C1 E1 E5 C5 C1;'
        'B3 E3 E6 B6 B3;E3 E2 D2 C2 C3;A4 E4 E5 A5 A4;A4 D4 D6 A6 A4',
    'recovery':
        'B2 C2 D2 D3;B1 C1;B1 C1;F1 E1 D1 D2 C2;E2 D2 D1;D3 D2 C2 C1 B1;'
        'D3 C3 C4;B3;B1 E1 E4 B4 B1;A4 E4 E5 A5 A4',
    'loss':
        'D6 C6 C5;F1 F2;D1 E1 F1;C5 B5;A5 A4;C5 D5;E6 E7;B6 B5 C5;F7 E7;B6 A6;'
        'A3 A4 A5;C5;F2;D4 C4;C2 D2;E1;A5 A6;D4 E4;B1 C1;A5 A4;A4 B4 C4;'
        'A4 A3 B3;E4 D4;B4 B5;D1 D2;E1 F2 E3 D2 E1;E1 E2 E3;D2 D1;D2 E2;F1 E1;'
        'A7 A6;D2 D3;A5 A6 A7;E1 D1',
    'lastMove':
        'D2 C2;D2 D1 C1;F1 E1;F6 E6 E7;C1 B1;B1 C1;F6 E6;E2 E1;E1 E2 E3;'
        'C5 F5 F6 C6 C5;B2 E2 E3 B3 B2;B1 E1 E6 B6 B1;C2 C3 B3 B4;'
        'D2 D3 D4 C4 B4;D1 E1;A3 E3 E5 A5 A3;B2 C2 D2 D3 C3;C2 B2 B3;C2 D2;'
        'F5 E5 E6;E3 E2 E1 F1;E1 E2 F2 F1;F6 F7;E6 E5;D4 D5;D2 E2;D1 D2 E2 F2;'
        'D1 D2 E2;B7 B6;E4 E5 F5;D1;E3 E2 F2 F1;E1 E2 D2 D1;C3',
    'withoutDiamond':
        'B2 C2 D2 D3;B1 C1;B1 C1;F1 E1 D1 D2 C2;E2 D2 D1;D3 D2 C2 C1 B1;'
        'D3 C3 C4;B3;B1 E1 E4 B4 B1;A4 E4 E5 A5 A4',
    'goalOrder':
        'B2 C2 D2 D3;B1 C1;F1 E1 D1 D2 C2;C2;C1 B1 B2;B2 B3;C1 B1;C1 B1;C1 B1;'
        'D1 E1 F1 F2 E2;D2;F1 F2;C2',
    'reverseGoalOrder':
        'B2 C2 D2 D3;F1 E1 D1 D2 C2;C2;E4 E3 E2 E1 F1;F1;D2;C1 C2 D2;C3 C4;B1;'
        'B2 B1;B1 B2;B2 B3;E2;D1 D2;D2 D1;D2 D1;D1 D2',
  },
  '060': {
    'clear':
        'C3 C2 D2 D3;A1 E1 E4 A4 A1;B3;C5 C4;A2 D2 D3 A3 A2;B1 D1 D5 B5 B1;B3',
    'alternate':
        'D2 D3 C3;D1 D2;D2 D1;D2 D1;F2;A1 B1 C1;C1;B5 A5;D3 D4;D2 D1;F3 F4;'
        'D5 E5;G2 F2;F1 E1 D1 D2;G4 F4 F5 F6;E4 F4 F3;F4;F5;A1 E1 E4 A4 A1;'
        'A2 F2 F3 A3 A2;C3 C4 B4;C1 B1;B1 C1;B1 C1',
    'recovery':
        'C3 C2 D2 D3;A1 E1 E4 A4 A1;B3;C5 C4;A2 D2 D3 A3 A2;B1 D1 D5 B5 B1;B3',
    'loss':
        'B5 A5;A2 B2;C4 B4;C1 D1;D2 D3;B1 A1;C3 B3;E2 D2 C2;E2 E3;F4 F3;F5 F6;'
        'B3 C3;E3 E2;D1 E1;E5 D5;F5 F4;E2 D2;F5 G5;F1 E1 D1 C1;E1 F1;G2 F2;'
        'F4 G4 G5;F4 F3 F2;C1;G5;E5 D5;D2 E2',
    'lastMove':
        'C2 C3 B3 B2;B1 C1;B1 A1;D2 D3;F2;C1 B1;D1 C1 B1 A1;E3 E2;E1 D1;'
        'D2 C2 C3;C1 B1;G2 G1;B5 A5;D5 E5;C3;D1 E1;D2;G2 F2;E3 E2;E1 E2 D2 D3;'
        'F1 E1 E2 E3 F3;D1;C2 D2 D3;A1 A2;D1 D2 C2;F2 E2;A1 D1 D4 A4 A1',
    'withoutDiamond':
        'C3 C2 D2 D3;A1 E1 E4 A4 A1;B3;C5 C4;A2 D2 D3 A3 A2;B1 D1 D5 B5 B1;B3',
    'goalOrder':
        'D3 D2 C2 C3;C2 C1 B1;B1 A1;F2;B1 A1;B2 C2 C3;C1 B1 B2 B3;C1 B1 B2;'
        'C1 F1 F4 C4 C1',
    'reverseGoalOrder':
        'D3 D2 C2 C3;B1 C1 C2;F2;C2 C3 C4;C2 C3;B1 C1;E3 E2 F2;B2 B1 C1;F3;'
        'E1 E2;A1 E1 E4 A4 A1;A2 F2 F4 A4 A2',
  },
  '061': {
    'clear':
        'A4 B4 B3 C3 D3 D4;D4;D1 C1;E1;E3 E2 F2 G2 G1 F1;E1 G1 G4 E4 E1;'
        'D3 D2 C2 C1 B1 A1;C1 G1 G5 C5 C1;A2 F2 F4 A4 A2;A1 D1 D5 A5 A1;'
        'A1 D1 D4 A4 A1;B1 C1 C6 B6 B1',
    'alternate':
        'A4 B4 B3 C3 D3 D4;D4;E1;D5 D4 D3 D2 D1 C1;A2 D2 D4 A4 A2;'
        'A2 D2 D4 A4 A2;B5 B4 B3 A3;A2 D2 D4 A4 A2;C2 B2 B1;D4 D3 C3 B3 B4 B5;'
        'B5',
    'recovery':
        'A4 B4 B3 C3 D3 D4;D4;E1;D5 D4 D3 D2 D1 C1;A2 D2 D4 A4 A2;'
        'A2 D2 D4 A4 A2;B5 B4 B3 A3;A2 D2 D4 A4 A2;C2 B2 B1;D4 D3 C3 B3 B4 B5;'
        'B5',
    'loss':
        'A4 B4 B3 C3 D3 D4;D4;E3 D3;D3 E3;G2 F2 E2 D2;B6 B5;D2 E2;E4 E5;D5 D4;'
        'D4 D3;B5 C5;D3 D2 D1 E1 F1;F1;G1 F1;F2 G2;G4 G3;D3 D4 E4;'
        'E1 D1 D2 D3 E3;G2 F2;B2;B1 C1 D1 E1;A4 A3;F6 F7;E1 D1 D2;A3 A4 B4;'
        'D2 D1 E1 F1 F2;G2 F2 F3 F4 G4;C5 C4;D1 C1 C2 C3;D2 D1;B6 B5 C5;A1 B1;'
        'B5 B6;F2 E2;D1 E1 F1 F2 G2;F1 F2',
    'lastMove':
        'A4 B4 B3 C3 D3 D4;D4;C1 D1;C5 D5 D4 D3 D2 D1;E4 E5;A2 D2 D4 A4 A2;'
        'C5 B5;A3 D3 D6 A6 A3;A1 D1 D4 A4 A1;A1 D1 D6 A6 A1;A2 D2 D5 A5 A2;'
        'F1 E1 E2;E5 D5 D4;E2 E3;E1 E2 D2;B6 A6 A5;E2 E3 E4 E5;E3 E2 D2 D1 E1;'
        'E1 F1 F2 G2 G3;A2 A3;D5 D4;F5 F4;A1 E1 E2 A2 A1;F4 F3 G3 G2 G1;E2 F2;'
        'B6 B7 C7 C6;E2 E1;F1 E1;F2 F3 F4;C2 C1;A4 A3 A2;D1 C1 B1 A1;'
        'B1 A1 A2 A3 A4;C1 D1 D2 D3 E3 F3;A2 D2 D6 A6 A2;B1 G1 G4 B4 B1',
    'withoutDiamond':
        'A4 B4 B3 C3 D3 D4;D4;E1;D5 D4 D3 D2 D1 C1;A2 D2 D4 A4 A2;'
        'A2 D2 D4 A4 A2;B5 B4 B3 A3;A2 D2 D4 A4 A2;C2 B2 B1;D4 D3 C3 B3 B4 B5;'
        'B5',
    'goalOrder':
        'A4 B4 B3 C3 D3 D4;D4;D1 C1;E1;E3 E2 F2 G2 G1 F1;E1 G1 G4 E4 E1;'
        'D3 D2 C2 C1 B1 A1;C1 G1 G5 C5 C1;A2 F2 F4 A4 A2;A1 D1 D5 A5 A1;'
        'A1 D1 D4 A4 A1;B1 C1 C6 B6 B1',
    'reverseGoalOrder':
        'A4 B4 B3 C3 D3 D4;D4;E1;E2 E3 D3 D2 D1 C1;E2 E3;C1;A1 B1 C1 D1 D2 D3;'
        'D3;C1 C2 D2;E1 G1 G4 E4 E1;A2 G2 G4 A4 A2;B1 E1 E5 B5 B1;'
        'A1 D1 D6 A6 A1;A3 D3 D6 A6 A3;D1 G4 D7 A4 D1',
  },
  '062': {
    'clear':
        'D4;E2 D2 D3 D4 C4 C3;E1;B1 E1 E4 B4 B1;F2;A2 E2 E3 A3 A2;'
        'B1 B2 A2 A3 A4 B4;B4;C5',
    'alternate':
        'F2;D4;C3 C4 D4 D3 E3 F3;F3;F1 F2 E2 E1 D1 C1;E3 F3;F1 E1;A3 B3 B4;'
        'A3 B3;G1;E1 E2 E3;B1 E1 E2 B2 B1;A2 A3;D1 D2 D3 D4;D1;A2 D2 D3 A3 A2;'
        'A2 E2 E3 A3 A2;F2 E2;C2 B2 B1 C1 D1;C1;E2 E3 D3 D2 D1;A2 E2 E4 A4 A2;'
        'A2 D2 D3 A3 A2;C2 C1 B1',
    'recovery':
        'D4;E2 D2 D3 D4 C4 C3;E1;B1 E1 E4 B4 B1;F2;A2 E2 E3 A3 A2;'
        'B1 B2 A2 A3 A4 B4;B4;C5',
    'loss':
        'C3 B3 A3 A2;C4 B4;C2 C1 B1;C4 B4;D2 E2;E3;F2 F1;F2 F1;D3 D2;B2 C2 C3;'
        'C3 C2 B2;F1 F2;E2 E1;E2 D2;F1 G1;D1 D2;B1;B2 B3;E1 F1 G1;E1 E2;G1;'
        'B3 C3;C2 C1;B1 B2;D1 E1 F1;C1 D1;B2 A2 A3;C2 C3;B3 C3;A3;C3 B3;C3 D3;'
        'B3 B4;B4 B5;B1;B4 B3',
    'lastMove':
        'D3 D2;G5 G4;D4;B2 C2;F1 F2;D1 E1 E2 D2 D1;F1 F2 E2 E3;B2 B3 C3;E2 E1;'
        'A2 A3;F2 F1 E1;C4 D4 D5;D3 D2 D1;E4 E3 E2 E1 D1;C2 C1;E1 E2 D2;'
        'B1 E1 E4 B4 B1;F2 E2 E1;D1;F2 F1;E4 E3 E2 F2 F3;E1 E2 F2 F1;'
        'F2 E2 D2 D1;C3 B3;B3 B2;E1 D1;D1 E1 E5 D5 D1;D3 D4 D5;F1 E1 E2 E3 D3;'
        'E1 E2 E3 E4 D4;E1 E2 E3 E4;E1 E2 D2 C2;C2 D2 E2 E1 D1 C1;D3;'
        'C2 D2 D3 D4 D5 C5;C5',
    'withoutDiamond':
        'D4;E2 D2 D3 D4 C4 C3;E1;B1 E1 E4 B4 B1;F2;A2 E2 E3 A3 A2;'
        'B1 B2 A2 A3 A4 B4;B4;C5',
    'goalOrder':
        'D4;E2 D2 D3 D4 C4 C3;E1;B1 E1 E4 B4 B1;F2;A2 E2 E3 A3 A2;'
        'B1 B2 A2 A3 A4 B4;B4;C5',
    'reverseGoalOrder':
        'D4;E2 D2 D3 D4 C4 C3;F2;E4 D4;E4;D1 E1 E4 D4 D1;F1 F2 E2;'
        'D3 D4 C4 C3 C2 B2;A2 E2 E3 A3 A2;B1 C1 C5 B5 B1',
  },
  '063': {
    'clear':
        'B3;C3 D3;E2 D2 D3 D4 C4;C4;A2 D2 D4 A4 A2;A3 B3 B2 A2;D2 D3 C3 C2 B2;'
        'A3 B3 C3 C2;B3',
    'alternate':
        'B5 A5;D2 C2;A2 B2 B3;F2;C6 C5 D5 D6;E4 E3;F3 F2 E2;B4 B3;D1 D2;D3 D2;'
        'B4 C4;C6 C5 C4;C4;F6;B5 C5 D5;D5 D6 C6;B4 B3;C6 D6 D5;E2 F2;C3;'
        'D1 D2 D3 D4;B3 A3;B6 A6;D4 D3 D2;B4;A2 A3 B3 B2;A2 A3;D2 D1;'
        'D3 D2 C2 B2 B3;C2 E4 C6 A4 C2;B6;A2 D2 D3 A3 A2;A2 D2 D4 A4 A2;'
        'A2 D2 D3 A3 A2;D1 D2 E2 E3;A6',
    'recovery':
        'B3;C3 D3;E2 D2 D3 D4 C4;C4;A2 D2 D4 A4 A2;A3 B3 B2 A2;D2 D3 C3 C2 B2;'
        'A3 B3 C3 C2;B3',
    'loss':
        'E5;F5 F6;B5 A5;E1 E2;D5 D4;D4 D5;A3 A4;A3;D1 E1;D2 E2 E1;B6 B5;'
        'D2 E2 E1 D1;E2 D2;E1 E2;E1;D1 D2 E2 F2;E2 F2;A4 A3;E2 E1;D4;A3 A4;'
        'F2 E2 D2;D5;D4 D5 E5;C5 C6;A3;C5 C6;E7;E2 F2;A6 A5;A6 A5;A4 B4;D2 D1;'
        'F2 E2;D6 D5;D1 E1',
    'lastMove':
        'B5 A5;D2 C2;A2 B2 B3;F2;C6 C5 D5 D6;E4 E3;F3 F2 E2;B4 B3;D1 D2;D3 D2;'
        'B4 C4;C6 C5 C4;C4;F6;B5 C5 D5;D5 D6 C6;B4 B3;C6 D6 D5;E2 F2;C3;'
        'D1 D2 D3 D4;B3 A3;B6 A6;D4 D3 D2;B4;A2 A3 B3 B2;A2 A3;D2 D1;'
        'D3 D2 C2 B2 B3;C2 E4 C6 A4 C2;B6;A2 D2 D3 A3 A2;A2 D2 D4 A4 A2;'
        'A2 D2 D3 A3 A2;D1 D2 E2 E3;A6',
    'withoutDiamond':
        'B3;C3 D3;E2 D2 D3 D4 C4;C4;A2 D2 D4 A4 A2;A3 B3 B2 A2;D2 D3 C3 C2 B2;'
        'A3 B3 C3 C2;B3',
    'goalOrder':
        'B3;C3 D3;D2 E2 E4 D4 D2;D2;E2 D2 D1;D1 D2;D1 D2;D2 D1;A5 A4 B4 B3 B2;'
        'A3 D3 D5 A5 A3;B2 C2 C3 B3 B4;A5',
    'reverseGoalOrder':
        'B3;C3 D3;E2 D2 D3 C3 C4;C4;C5 C4 D4;D4 D3 D2 D1 E1;F2 E2 D2 C2;E2;'
        'E4 E3;F2 E2',
    'withFool':
        'B5 A5;D2 C2;A2 B2 B3;F2;C6 C5 D5 D6;E4 E3;F3 F2 E2;B4 B3;D1 D2;D3 D2;'
        'B4 C4;C6 C5 C4;C4;F6;B5 C5 D5;D5 D6 C6;B4 B3;C6 D6 D5;E2 F2;C3;'
        'D1 D2 D3 D4;B3 A3;B6 A6;D4 D3 D2;B4;A2 A3 B3 B2;A2 A3;D2 D1;'
        'D3 D2 C2 B2 B3;C2 E4 C6 A4 C2;B6;A2 D2 D3 A3 A2;A2 D2 D4 A4 A2;'
        'A2 D2 D3 A3 A2;D1 D2 E2 E3;A6',
    'withoutFool':
        'B3;C3 D3;E2 D2 D3 D4 C4;C4;A2 D2 D4 A4 A2;A3 B3 B2 A2;D2 D3 C3 C2 B2;'
        'A3 B3 C3 C2;B3',
  },
  '064': {
    'clear':
        'D2 C2;B3;B3 B4;A1 B1 B2 C2;A1 H1 H3 A3 A1;B1 E1 E7 B7 B1;'
        'A1 D1 D7 A7 A1',
    'alternate':
        'B3;B1 D1 D7 B7 B1;A3 D3 D7 A7 A3;A3 D3 D5 A5 A3;C2 B2 A2 A3 B3;'
        'A3 A2 A1;A2;B2 E2 E6 B6 B2',
    'recovery':
        'D2 C2;B3;B3 B4;A1 B1 B2 C2;A1 H1 H3 A3 A1;B1 E1 E7 B7 B1;'
        'A1 D1 D7 A7 A1',
    'loss':
        'G4 G3;H2 H1;A5 A6;G2 G3;C8 B8 B7;H6 H7;C7 C6 D6;A8 A7;A3 B3 C3;A6 A7;'
        'F5 G5;H3 G3;A8 B8;A4 A3;A4 A3;C3;A6 A5;D4 C4;B2 C2 C1;A6 A5 A4;B5 B4;'
        'E4 D4 D5;B8 C8;D2 D3;D2 D3;F2 E2 D2 D1;F2 F3;E2 F2 F1',
    'lastMove':
        'D2 C2 B2;D4 E4;B3;C1 B1 A1;D1 D2 D3;A1 D1 D3 A3 A1;C7 C8;C1 C2 B2;C1;'
        'A2 D2 D3 A3 A2;D1 C1 C2;E3 E4 D4;E2 E3;C1 D1 D5 C5 C1;G1 H1;A7 A6 A5;'
        'A4 A3 A2;B4 C4 C3;D5 D4;E4 E3;C1 C2 C3;A4 A5;H3 G3 G4;B6;H7 H6;D6;G4;'
        'E1 H1 H4 E4 E1',
    'withoutDiamond':
        'D2 C2;B3;B3 B4;A1 B1 B2 C2;A1 H1 H3 A3 A1;B1 E1 E7 B7 B1;'
        'A1 D1 D7 A7 A1',
    'goalOrder':
        'B3;B1 D1 D7 B7 B1;A3 D3 D7 A7 A3;A2 A1;A4 D4 D5 A5 A4;A4 A5;A1 A2;'
        'A2 A1;A2 A1;B2 B3 A3 A4 A5;A5;A2 A3 A4 A5 A6;A1 D1 D7 A7 A1',
    'reverseGoalOrder':
        'B3;B1 D1 D7 B7 B1;A3 D3 D7 A7 A3;A4 D4 D5 A5 A4;A1 F1 F5 A5 A1;'
        'D1 D2 D3 C3 B3;A2 D2 D4 A4 A2;B2 B3 B4 C4 C3;B1 D1 D7 B7 B1',
    'spillRecovery':
        'B2 C2;C1 G1 G5 C5 C1;E6 F6 F5 G5;E1 E2;A2 G2 G3 A3 A2;A2 D2 D3 A3 A2;'
        'F1 F2;D3 D2 C2 C3 B3;B3;C3 C2 C1 B1;B3 A3 A4 B4 B5;B4 C5 B6 A5 B4',
  },
  '065': {
    'clear':
        'B2 C2 D2 D3;E4 E3 D3 D2 D1;C2;D2 C2;B2;A3 A2 B2;B2 D2 D4 B4 B2;A3 A2;'
        'B5 B6;A2 A1 B1;A2 A1',
    'alternate':
        'E2;E2 E1 D1;D1 E1;D1 E1;E2 F2 F3 E3 E4;E2;E1 F1 F2 F3;E4;'
        'D1 D2 D3 D4 C4;C4;C4 C3 B3;B3 C3 C2;D4;E1 D1',
    'recovery':
        'B2 C2 D2 D3;E4 E3 D3 D2 D1;C2;D2 C2;B2;A3 A2 B2;B2 D2 D4 B4 B2;A3 A2;'
        'B5 B6;A2 A1 B1;A2 A1',
    'loss':
        'E5 E4 E3;F2 E2 E1;F5 F6;A5 B5 B6;D1 D2;A4 C4 C5 A5 A4;C5 B5;'
        'F1 E1 E2 F2;F1 E1;B4 A4;C2 C3;A3 B3;B3 A3;B2 C2 D2;B2 A2;C2 D2;B6 C6;'
        'B5 A5;A4 B4;D5 C5 C4;F2 E2;F4 F5;B2 C2;D4 E4;B1 A1 A2 A3;A4 A3;A1 B1;'
        'C3 C2 D2;D1 D2 C2;A4 A3',
    'lastMove':
        'D3 D2 C2 B2;A3 A2 B2;A2 B2;C3 D3;A1 B1;D3 D2 D1;C3 C2 D2 D3;'
        'A3 A2 B2 B3;B3 C3 C2 D2;B3 A3 A2 B2;B3 A3;A2 B2 B3;F2 E2 E1;'
        'D2 D3 C3 B3;E1 E2 D2 D1;D2 D3 D4;B3;F1 E1;D3 D2 D1;D2 D3 D4;D1 D2 D3;'
        'E1 D1 D2 C2;E3 E4 F4;F1 F2 E2 D2 D1;D2;A2 D2 D4 A4 A2;C4 C3 D3 D4;'
        'D1 D2 C2 C3 C4;E4;C3',
    'withoutDiamond':
        'B2 C2 D2 D3;E4 E3 D3 D2 D1;C2;D2 C2;B2;A3 A2 B2;B2 D2 D4 B4 B2;A3 A2;'
        'B5 B6;A2 A1 B1;A2 A1',
    'goalOrder':
        'B2 C2 D2 D3;E4 E3 D3 D2 D1;C2;D5;D3 C3 C4;B2;B3;B5 B6;B2 B1;B1 B2;'
        'A3 A4 B4 C4;C2 B2 A2;B1 A1',
    'reverseGoalOrder':
        'B2 C2 D2 D3;E4 E3 D3 D2 D1;C2;F3 E3 D3 C3 B3;B3;A3 B3 B4 C4;B3 C3 D3;'
        'B2 C2;E1;F1 E1;D1 E1;E1 D1;D1 E1',
  },
  '066': {
    'clear': 'C2 D2 D3;C5;B1 E1 E4 B4 B1;C4;A1 D1 D4 A4 A1;A1 E1 E5 A5 A1',
    'alternate':
        'B2 C2 D2 D3;C1 B1;E4;F1 E1 D1;C1;C5;B2 B1 A1;C3 C2 B2 B1;'
        'A1 C1 C4 A4 A1',
    'recovery': 'C2 D2 D3;C5;B1 E1 E4 B4 B1;C4;A1 D1 D4 A4 A1;A1 E1 E5 A5 A1',
    'loss':
        'E1 F1;E2 E1;E4 E5 E6;A2 A3;A3 B3;F2 E2 E3 D3;A1 D1 D2 A2 A1;'
        'B2 E2 E4 B4 B2;A2 A3;E3 E2 E1;E3 E2 F2;A3 A2 A1;D1 C1 C2 D2;B2 B3 A3;'
        'B1 B2;E3;D4 D3;C2 D2;C4;A5 A4;A5 B5;E2 E1;C1 D1 D2;A1 A2 A3;A2 A3;'
        'F2 F3;E2 E1',
    'lastMove':
        'C5;E4;A5 B5;E2 E1 D1;B1 B2 C2;C6;A3 A4;E2 D2;D1 E1;D5 D4 C4;'
        'A4 D4 D5 A5 A4;A3 D3 D4 A4 A3;B5 C5 D5;D4 D5;E5 D5;F2 E2;C3 C2 C1;'
        'E3 E4 E5;E1 D1;E5;F1 F2;A1 D1 D5 A5 A1;A2 D2 D3 A3 A2;D5 D4;C5;'
        'A4 A3 A2 A1;A1 D1 D3 A3 A1',
    'withoutDiamond':
        'C2 D2 D3;C5;B1 E1 E4 B4 B1;C4;A1 D1 D4 A4 A1;A1 E1 E5 A5 A1',
    'goalOrder': 'C2 D2 D3;C5;B1 E1 E4 B4 B1;C4;A1 D1 D4 A4 A1;A1 E1 E5 A5 A1',
    'reverseGoalOrder':
        'C2 D2 D3;B1 E1 E4 B4 B1;A1 E1 E4 A4 A1;B2 B3 C3;A1 D1 D3 A3 A1;C6;'
        'A1 D1 D2 A2 A1',
    'otherFiring':
        'C2 D2 D3;C5;B1 E1 E4 B4 B1;C4;A1 D1 D4 A4 A1;A1 E1 E5 A5 A1',
    'waitForColumn':
        'A2 A3;D3 D2 C2 B2 A2;E3;C4;C5;C6;C2 B2;D1 E1 F1;E1 D1;E1 D1;E6 E5 E4;'
        'E1 F2 E3 D2 E1;B1 E1 E5 B5 B1;B1 F1 F2 B2 B1;D4;D1 E2 D3 C2 D1;'
        'A1 D1 D5 A5 A1',
    'withPopess': 'C2 D2 D3;B1 E1 E4 B4 B1;A1 E1 E4 A4 A1;B2 B3 C3;B4 B3;C4',
    'withoutPopess':
        'C2 D2 D3;B1 E1 E4 B4 B1;A1 E1 E4 A4 A1;B2 B3 C3;A1 D1 D3 A3 A1;C6;'
        'A1 D1 D2 A2 A1',
  },
  '067': {
    'clear': 'A2 E2 E3 A3 A2;F2;A3 B3 B2 C2;C2;A1 D1 D5 A5 A1;A2 D2 D4 A4 A2',
    'alternate':
        'B2 C2 D2 D3;F2 E2;B2 F2 F4 B4 B2;E1 D1 C1 C2;A2 E2 E4 A4 A2;C4;'
        'A1 D1 D3 A3 A1',
    'recovery':
        'A2 E2 E3 A3 A2;F2;A3 B3 B2 C2;C2;A1 D1 D5 A5 A1;A2 D2 D4 A4 A2',
    'loss':
        'D5 D6;E3 E4;B3 A3 A2;A5 B5 B6;G5 G6;D6 D5 C5;E1 D1 C1;B3 A3 A4;A3 A4;'
        'E3 F3;E4 D4;B2 A2;B6 A6;B2 B3',
    'lastMove':
        'A2 E2 E3 A3 A2;F2;A3 B3 B2 C2;A1 D1 D5 A5 A1;D3;C1 E1 E7 C7 C1;D2;A5;'
        'A3 D3 D6 A6 A3;A1 D1 D4 A4 A1;A1 D1 D5 A5 A1;A2 D2 D6 A6 A2;'
        'A1 D1 D4 A4 A1;B1 E1 E5 B5 B1',
    'withoutDiamond':
        'A2 E2 E3 A3 A2;F2;A3 B3 B2 C2;C2;A1 D1 D5 A5 A1;A2 D2 D4 A4 A2',
    'goalOrder':
        'B2 C2;F2;F5;C4;D1 D2 D3 C3;B1 C1 C4 B4 B1;E4 E5 F5 F4;A2 E2 E3 A3 A2;'
        'C1 B1;B1 C1;B2 A2;D3 E4 D5 C4 D3;A1 D1 D6 A6 A1',
    'reverseGoalOrder':
        'D2 D3;F2;E1 D1;F5;A2 A3 B3;C3;A1 A2 A3 B3;B3;C1 E1 E7 C7 C1;'
        'A1 D1 D5 A5 A1;B2 D2 D6 B6 B2;A1 D1 D4 A4 A1;C3 C2',
    'spillRecovery':
        'B2 C2;F2;F5;C4;D1 D2 D3 C3;B1 C1 C4 B4 B1;E4 E5 F5 F4;A2 E2 E3 A3 A2;'
        'C1 B1;B1 C1;B2 A2;D3 E4 D5 C4 D3;A1 D1 D6 A6 A1',
    'withPopess': 'A2 E2 E3 A3 A2;F2;A3 B3 B2 C2;C4;B4 C4;A1 C1 C6 A6 A1;A1',
    'withoutPopess':
        'A2 E2 E3 A3 A2;F2;A3 B3 B2 C2;C2;A1 D1 D5 A5 A1;A2 D2 D4 A4 A2',
  },
  '068': {
    'clear':
        'F3;A2 E2 E3 A3 A2;A2 B2 B3 B4 C4;C4;A1 C1 C7 A7 A1;A1 C1 C8 A8 A1;'
        'C7 C8 B8;B2',
    'alternate':
        'B3;F3;B1 C1 C7 B7 B1;A3 C3 C8 A8 A3;A6 D6 D7 A7 A6;C2 E2 E8 C8 C2;'
        'B2 C2 C6 B6 B2;A1 C1 C5 A5 A1;A4;D5',
    'recovery':
        'F3;A2 E2 E3 A3 A2;A2 B2 B3 B4 C4;C4;A1 C1 C7 A7 A1;A1 C1 C8 A8 A1;'
        'C7 C8 B8;B2',
    'loss':
        'F2 F1 E1;A7 B7 C7;A4 A5;D6 D7;D2 E2 E1 D1;C1 B1;F6;F2 F1 G1;G6 F6;'
        'C3 B3;G6 G7;D2 C2;C7 C6;A3 A2 B2 C2;F8 E8;C6 B6 B5;A2 B2 B1;C3 C4;'
        'F3 F4 F5;E5 E4;D2 D1;G3 F3;E1 F1 F2 E2 E1;B1 A1;C3 C2;G2 G3 F3 F4;'
        'F1 G1 G2 F2 F1;E6 D6;B1 C1;F5;E1 F1;E5 F5 F6;D6 D5;E2 F2;E5 F5;D2 D1',
    'lastMove':
        'C2 D2;C5 D5;F3;A2 E2 E3 A3 A2;A1 C1 C7 A7 A1;A1 D1 D6 A6 A1;D3 D2;'
        'E1 E2 E3;A5 D5 D6 A6 A5;F8 E8;A4 A5 A6 A7;A6 A5;A5 A4 A3;D5 D6 E6 E5;'
        'F5 F6 E6 E5;A4 B4;E6 E5 D5;D8 C8 C7 D7;E6 F6;E7 E6 E5 F5;A4 B4;'
        'D7 D6 E6 F6;A4 A5 B5;B4 C4 D4;C5 E5 E8 C8 C5;B1 E1 E2 B2 B1;'
        'C4 D4 D5 D6;F4 F5;C2 B2 A2;E4 F4 F6 E6 E4;D1 G1 G2 D2 D1;B4 C4 D4 D3;'
        'D8 D7 C7;A1 F1 F6 A6 A1;D6 D5 D4 C4;A1 D1 D7 A7 A1',
    'withoutDiamond':
        'F3;A2 E2 E3 A3 A2;A2 B2 B3 B4 C4;C4;A1 C1 C7 A7 A1;A1 C1 C8 A8 A1;'
        'C7 C8 B8;B2',
    'goalOrder':
        'F3;A2 E2 E3 A3 A2;E1;E2 F2;E1 F1;E1 F1;A1 D1 D3 A3 A1;A1 D1 D3 A3 A1;'
        'F1 E1;F1 E1;F1 E1;C2 B2 A2 A3 B3;B3',
    'reverseGoalOrder':
        'B3;F3;F4 F3 F2 G2 G1;F3;G4 G3;G2 G1;B1 C1 C7 B7 B1;C4;B1 D1 D6 B6 B1;'
        'A1 D1 D6 A6 A1;A1 D1 D4 A4 A1',
    'spillRecovery':
        'C2 D2;C5 D5;F3;A2 E2 E3 A3 A2;A1 C1 C7 A7 A1;A1 D1 D6 A6 A1;D3 D2;'
        'E1 E2 E3;A5 D5 D6 A6 A5;F8 E8;A4 A5 A6 A7;A6 A5;A5 A4 A3;D5 D6 E6 E5;'
        'F5 F6 E6 E5;A4 B4;E6 E5 D5;D8 C8 C7 D7;E6 F6;E7 E6 E5 F5;A4 B4;'
        'D7 D6 E6 F6;A4 A5 B5;B4 C4 D4;C5 E5 E8 C8 C5;B1 E1 E2 B2 B1;'
        'C4 D4 D5 D6;F4 F5;C2 B2 A2;E4 F4 F6 E6 E4;D1 G1 G2 D2 D1;B4 C4 D4 D3;'
        'D8 D7 C7;A1 F1 F6 A6 A1;D6 D5 D4 C4;A1 D1 D7 A7 A1',
  },
  '069': {
    'clear':
        'B2 C2 D2;E1 E2 E3 D3;C2 F2 F5 C5 C2;F4 F3;B2 E2 E6 B6 B2;'
        'B1 D1 D7 B7 B1',
    'alternate':
        'C2 D2 D3;E3 E2 F2;B1 E1 E6 B6 B1;C6;C2 E2 E5 C5 C2;A2 D2 D7 A7 A2;'
        'B1 E1 E6 B6 B1',
    'recovery':
        'B2 C2 D2;C2 F2 F5 C5 C2;A2 F2 F5 A5 A2;C4 E4 E6 C6 C4;E3 E2 F2;'
        'D4 F4 F5 D5 D4;F4 F3 F2;F2 F3 F4',
    'loss':
        'B6 C6;D6 C6;D6 E6;E6 D6;C6 C7;B7 B6;C4 C3;A5 D5 D7 A7 A5;D2 D3 D4 C4;'
        'B2 C2 D2;D3 D4;D7 D6 E6;B4;E6 D6 D5;A3 B3 C3;D3 E3 F3;E4 F4;D5 D6;'
        'E4 E3;F4 E4 E3;D3 D4;E2 E3;F5 F4;B7 C7;C2 C1;D3 D2;E4',
    'lastMove':
        'D3 D2 C2 B2;D1 E1;D2 D3;E2;E2 F2;A5 B5;D1 D2 D3 C3;D1 C1 C2;B4 A4;'
        'C3 C2;A7 B7;A4 A3 A2 B2;A4 A3 B3;A3;A4 A3;B3 C3;D3 D2;A2 D2 D3 A3 A2;'
        'C1 E1 E6 C6 C1;E5 E4 F4;E5 E4 E3 F3;D5 D4 D3 D2;D2 D1;E2 E3 E4;E4;'
        'E3 D3 D4 C4;A2 E2 E4 A4 A2',
    'withoutDiamond':
        'B2 C2 D2;E1 E2 E3 D3;C2 F2 F5 C5 C2;F4 F3;B2 E2 E6 B6 B2;'
        'B1 D1 D7 B7 B1',
    'goalOrder':
        'C2 D2 D3;F2 E2 E1;C2 F2 F5 C5 C2;D6 C6 C5;D1 E1 E6 D6 D1;'
        'B2 E2 E6 B6 B2;C6;F5 F6;C1 E1 E4 C4 C1;B1 E1 E4 B4 B1;B1 C1 C2 C3;'
        'B3 C3 C4;B5;B1 B2 B3;B1 C1 C5 B5 B1;E3 E2 E1;A3 E3 E4 A4 A3;'
        'A2 C2 C4 A4 A2;B2 D2 D6 B6 B2',
    'reverseGoalOrder':
        'C2 D2 D3;F2 E2 E1;C2 F2 F5 C5 C2;D6 D5 C5;A2 D2 D7 A7 A2;'
        'A4 D4 D5 A5 A4;E2 F2;B2 A2;D3 E4 D5 C4 D3;B2 E2 E3 B3 B2;'
        'A2 D2 D3 A3 A2;C1;A2 D2 D5 A5 A2;A3 D3 D4 A4 A3;B1 D1 D2 B2 B1',
    'withMagician':
        'D3 D2 C2 B2;E2;B2 E2 E6 B6 B2;B2;A2 C2 C5 A5 A2;A2 D2 D5 A5 A2;'
        'A2 D2 D4 A4 A2;B5 B6 C6;B1 D1 D6 B6 B1',
    'withoutMagician':
        'B2 C2 D2;E1 E2 E3 D3;C2 F2 F5 C5 C2;F4 F3;B2 E2 E6 B6 B2;'
        'B1 D1 D7 B7 B1',
  },
  '070': {
    'clear':
        'C2 D3 C4 B3 C2;B1 E1 E5 B5 B1;B1 D1 D5 B5 B1;C4 C3 C2 B2;'
        'C1 E1 E4 C4 C1;A1 E1 E3 A3 A1;F5',
    'alternate':
        'C3;C1 D1;D1 C1;F2;C1 D1 E1 F1;F4 F3 G3 G2;D1 E1 F1 F2;G2 G3 F3',
    'recovery':
        'C2 D3 C4 B3 C2;B1 E1 E5 B5 B1;B1 D1 D5 B5 B1;C1 D1 D5 C5 C1;'
        'C1 C2 B2 B3;E5 E4 E3 E2;E5;D1 F3 D5 B3 D1',
    'loss':
        'E3 F3 F4;G3 G4;E3 E4;C1 B1;G5 G4 G3;C5 D5;C3 B3;E2 E1 D1 C1;E2 D2;'
        'E5 E6;E1 E2 F2;F1 E1 E2 E3;F6 F5;C1 C2 C3;E3 F3;B3 B2;G4 G5;'
        'E1 F1 F2 E2;B5 B4;A5 A4;B2 A2;B5 B4;F4 E4;D1 D2;A1 B1;D3 E3 F3;'
        'E3 E2 E1',
    'lastMove':
        'F2;G3 G2;E6 E5;F3 F4 E4;B1 E1 E5 B5 B1;F3 G3;C2 C1 D1;E4 E3 F3 F2;F3;'
        'G2 G3 G4;G4 G5;F2 F3 F4;D3 D4 C4 C5;F1 F2 G2 G3;E3 F3 G3;E1 F1 F2 E2;'
        'A4 A5;D2 G2 G6 D6 D2;F3 F4;E2 E3 E4 E5 F5;G3 G4 F4;F4 E4 E5 E6;'
        'E3 D3 D2 E2;E3 F3;D4 D3 C3;D1 F1 F2 D2 D1;C5',
    'withoutDiamond':
        'C3;C1 D1;D1 C1;F2;C1 D1 E1 F1;F4 F3 G3 G2;D1 E1 F1 F2;G2 G3 F3',
    'goalOrder':
        'C2 D3 C4 B3 C2;B1 E1 E5 B5 B1;B1 D1 D5 B5 B1;C3 C2 B2 B1;B2 C2;'
        'E3 F3 F6 E6 E3;C2 C3 B3 B4;C2 D2 D5 C5 C2',
    'reverseGoalOrder':
        'C2 D3 C4 B3 C2;B1 E1 E5 B5 B1;B1 D1 D5 B5 B1;C1 D1 D5 C5 C1;'
        'C1 C2 B2 B3;E5 E4 E3 E2;E5;D1 F3 D5 B3 D1',
  },
  '071': {
    'clear':
        'E1 D1 D2 D3 D4;A1 D1 D6 A6 A1;B2 F2 F6 B6 B2;A2 G2 G4 A4 A2;B4;'
        'A1 E1 E4 A4 A1;A3 D3 D5 A5 A3;A2 D2 D6 A6 A2',
    'alternate':
        'A1 D1 D3 A3 A1;A1 B1 B5 A5 A1;A2 C2 C4 A4 A2;A2 D2 D5 A5 A2;'
        'A1 D1 D7 A7 A1;A2 E2 E7 A7 A2;A1 D1 D6 A6 A1;F2;A4 A5 A6 B6 B7;'
        'F5 E5 E6 E7 D7',
    'recovery':
        'B2 C2;F2;E2 G2 G4 E4 E2;E2 F2;E4 E3 F3 F4 G4;G4;E3 E2 D2 D3 D4;'
        'B1 F1 F4 B4 B1;A1 D1 D6 A6 A1;A1 D1 D4 A4 A1',
    'loss':
        'C4 B4 A4;B5 C5;F3 G3;D1 D2 C2 C1;D2 E2 E5 D5 D2;E4 E5 F5;F1 F2 E2 E3;'
        'D6 D7;C5 C6 B6;D6 D5;B4 A4;G4 G3 G2;E1 E2 F2 G2;B4 B5;E4;B5 B4;'
        'B1 E1 E2 B2 B1;D2 D3;B2 B3;G2 F2;E5 D5;B2 A2;F1 F2;E4 D4;A1 B1 C1 C2;'
        'E2 D2 D1 C1 C2;A1 A2;B2 B1;D3 D2 D1;E2 E1;D1 D2 D3;A1 A2;B7 B6;C4;'
        'B5 C5 C4 D4',
    'lastMove':
        'B3 B4 C4 D4;B1 E1 E6 B6 B1;B5 B4;B1 E1 E4 B4 B1;A1 D1 D7 A7 A1;D2 D3;'
        'D6 D7;A1 A2 A3 B3;D5 D6 D7 E7;E5 F5;E2 D2;C6 C7 D7;C5 E5 E6 C6 C5;'
        'D1 E1 F1;C4 B4 A4;F3;D5 E5;D5 D6;D2 E2 E5 D5 D2;A2 A1;A2 A3;E5 D5;'
        'D2 D1 E1;F2 E2 D2;D1 E1;D2 E2 F2;D5 C5;E3 D3 D2 E2;E3 E2 D2;'
        'D4 E4 E3 E2;E2 E3 E4 E5;G3 G4;F4 E4 E3 D3 D4;C1;A2 D2 D6 A6 A2',
    'withoutDiamond':
        'E1 D1 D2 D3 D4;A1 D1 D6 A6 A1;B2 F2 F6 B6 B2;A2 G2 G4 A4 A2;B4;'
        'A1 E1 E4 A4 A1;A3 D3 D5 A5 A3;A2 D2 D6 A6 A2',
    'goalOrder':
        'A1 D1 D3 A3 A1;A3 B3;F2;C2 C3 C4 B4 B3;A5 B5 C5 C4 D4;A3 D3 D5 A5 A3;'
        'A3 G3 G4 A4 A3;E1 F1;B1 F1 F6 B6 B1;A2 D2 D5 A5 A2;B2 D2 D7 B7 B2;'
        'A1 D1 D4 A4 A1',
    'reverseGoalOrder':
        'A1 D1 D3 A3 A1;A1 C1 C5 A5 A1;A2 D2 D5 A5 A2;C2 C3 D3 D4 D5;'
        'A1 D1 D3 A3 A1;A3 B3;D5 D4 D3 D2 D1;B3 E3 E5 B5 B3;A2 D2 D6 A6 A2;'
        'A4 C4 C6 A6 A4;A2 D2 D6 A6 A2',
    'longFill':
        'E1 D1 D2 D3 D4;A1 D1 D6 A6 A1;B2 F2 F6 B6 B2;A2 G2 G4 A4 A2;B4;'
        'A1 E1 E4 A4 A1;A3 D3 D5 A5 A3;A2 D2 D6 A6 A2',
  },
  '072': {
    'clear':
        'B4 C4 D4;B3 C3 D3 D2;B2 C2 D2;E1 F1 F2 F3;D2 C2 C3;F2 F3 F4;'
        'B2 F2 F6 B6 B2;B2 B3 C3 C4;B2;F6 F5 F4',
    'alternate':
        'B2 C2;F2;E2 D2 D3 D4;F3 E3 E2;D3 E3 F3;E1 F1 F2;E1 D1 D2;'
        'D1 E1 E6 D6 D1;B5 F5 F6 B6 B5;E6 F6;E1 F1 F2',
    'recovery':
        'B4 C4 D4;B3 C3 D3 D2;B2 C2 D2;E1 F1 F2 F3;D2 C2 C3;F2 F3 F4;'
        'B2 F2 F6 B6 B2;B2 B3 C3 C4;B2;F6 F5 F4',
    'loss':
        'C4 C5;G4 G3;B5 C5;D1 E1;D3 D2 E2;E5 E6 D6;D1 D2;E1 F1;G6 F6 F5;D3 E3;'
        'E2 E1 D1 D2;D3 D2 E2;D1 E1 F1;A4 C4 C6 A6 A4;G3 F3 F2;A5 A4;A2 A3 A4;'
        'B2 B1 A1;E6 E5;B3 C3;A1 A2 B2 B3;A3 B3;A2 A3;E3 E2 E1;A2 A1;B6 C6',
    'lastMove':
        'C2 B2;F2;D2 E2 F2;F2;E2 F2 F3;C5 C4 D4;C2 C3;F3 F4;C2 D2;D5 D6 E6 E5;'
        'C2 D2 D1 E1;F3;F1 F2;G6 F6 F5 E5;D6 C6;E4 D4 D3 D2;D1 E1 E3 D3 D1;'
        'B5 B6;F2 E2;A2 A1;E2 E3 F3 F4;E6 E5 F5;G4 F4;B5 A5;F5;A3 G3 G6 A6 A3',
    'withoutDiamond':
        'B4 C4 D4;B3 C3 D3 D2;B2 C2 D2;E1 F1 F2 F3;D2 C2 C3;F2 F3 F4;'
        'B2 F2 F6 B6 B2;B2 B3 C3 C4;B2;F6 F5 F4',
    'goalOrder':
        'C2 B2;D1 E1 E6 D6 D1;F2;E3 F3 F2;D1 E1 F1;D1 E1 E4 D4 D1;F1 E1 D1;'
        'F1 E1;D1 E1;F3;D1 E1 E2;C5 C6 D6;C3 D3',
    'reverseGoalOrder':
        'B2 C2;F2;E1 F1;E1 F1;E2 E1 F1;F1 E1;E1 F1;D3 E3 F3;F3;F2 F1 G1;'
        'B4 C4 D4;F2 F1 E1;E1 D1',
  },
  '073': {
    'clear':
        'D1 D2 D3 D4;A2 D2 D3 A3 A2;C2 E2 E6 C6 C2;A3 D3 D6 A6 A3;C6 C5 B5 A5;'
        'A1 B1 B2;C2 E2 E7 C7 C2;A2 D2 D5 A5 A2',
    'alternate':
        'C4 C5 D5 D4;B2 C2 C3;C2 C3 C4;C2 E2 E7 C7 C2;A2 E2 E7 A7 A2;A1 B1 B2;'
        'B2 A2 A1 B1;B2',
    'recovery':
        'D1 D2 D3 D4;A2 D2 D3 A3 A2;C2 E2 E6 C6 C2;A3 D3 D6 A6 A3;C6 C5 B5 A5;'
        'A1 B1 B2;C2 E2 E7 C7 C2;A2 D2 D5 A5 A2',
    'loss':
        'C4 C5;A6 B6 B5 A5;D3 D2 D1;C3 D3 D2;B6 A6;F5 E5;A7 A6 A5;A3 A4;F2 F3;'
        'F2 F3;D3 D2;D5 E5;B7 A7;A6 A7;A7 B7;A1 B1;B1 A1;B6 A6;A5 A6 A7;A3 A2;'
        'D2 D3;C3 D3;A6 A5;B4 A4;A1 A2 A3;A1 A2 B2 C2;B2 B1;B7 B6;A5 A6 A7;'
        'B7 B6;D2',
    'lastMove':
        'A4 B4 C4 D4;D4 D3 D2;D1 D2 D3 D4 C4;E1 E2 D2 D1;E4;A5 B5 B6 A6 A5;'
        'E2 E1;B2 A2;B1 A1;F3 E3 E2 D2;A6 A5;B6 A6;A3 D3 D5 A5 A3;B4 B5 B6;'
        'B3 B4;A3 A4 A5;D3 C3 C4;A4 A3;D1 E1 E2;B3 A3;C7 C6;D3 D2 E2 F2;F2;'
        'D2 D3;D5;A4 D4 D6 A6 A4;B6;B2 B3;A3 D3 D5 A5 A3;A2 C2 C3 A3 A2;'
        'A3 D3 D5 A5 A3',
    'withoutDiamond':
        'D1 D2 D3 D4;A2 D2 D3 A3 A2;C2 E2 E6 C6 C2;A3 D3 D6 A6 A3;C6 C5 B5 A5;'
        'A1 B1 B2;C2 E2 E7 C7 C2;A2 D2 D5 A5 A2',
    'goalOrder':
        'A4 B4 C4 D4;E4;E3 D3 D2 C2;C2;B3 C3;B2 B1;B2 B1;D3 F5 D7 B5 D3;'
        'A3 E3 E6 A6 A3;A2 D2 D4 A4 A2;A2 B2 B7 A7 A2;B4;B1 A1',
    'reverseGoalOrder':
        'C4 C5 D5 D4;B2 C2 C3;C2 C3 C4;C2 E2 E7 C7 C2;A2 E2 E7 A7 A2;A1 B1 B2;'
        'B2 A2 A1 B1;B2',
    'withPopess':
        'A4 B4 C4 D4;A1 B1;E4;A5 B5 B4 C4;B3 D3 D7 B7 B3;B6;C7 B7 B6;'
        'A2 D2 D7 A7 A2;A2 D2 D6 A6 A2;D7',
    'withoutPopess':
        'D1 D2 D3 D4;A2 D2 D3 A3 A2;C2 E2 E6 C6 C2;A3 D3 D6 A6 A3;C6 C5 B5 A5;'
        'A1 B1 B2;C2 E2 E7 C7 C2;A2 D2 D5 A5 A2',
  },
  '074': {
    'clear':
        'E1 D1 D2 D3 D4;B2 H2 H4 B4 B2;D2 G2 G6 D6 D2;B1 C1 C2 C3;C2 C1 B1;'
        'G2 G3 H3 H4 G4;G4',
    'alternate':
        'A5 A4 B4 C4 D4;B2 H2 H4 B4 B2;B1 C1 C2;C3 F3 F8 C8 C3;C1 D1 E1 E2 F2;'
        'D3 G3 G4 D4 D3;C1 E1 E5 C5 C1',
    'recovery':
        'E1 D1 D2 D3 D4;B2 H2 H4 B4 B2;D2 G2 G6 D6 D2;B1 C1 C2 C3;C2 C1 B1;'
        'G2 G3 H3 H4 G4;G4',
    'loss':
        'C3 D3 D4;B3 B4;A7 A8;B7 B6 B5;G3 H3;A7 A6;H7 H6;B7 B8;C6 C7;E8 E7;'
        'A6 A5 B5;C2 B2 B1;C8 D8;D6 D5 C5;F3 F2;D6 D5;B2 B3;A3 A4;C3 B3 A3;'
        'B3 B2 C2 C1;A4 A3;G5 F5;G2 H2 H3;F6 F5;B3 A3;A5;D2 C2 B2;G3 F3;H1 H2',
    'lastMove':
        'A5 A4 B4 C4 D4;B2 H2 H4 B4 B2;F5 F6;C2 C1 B1;F4 F3;E7 E8;'
        'D1 E1 E6 D6 D1;F5 E5;E5;C2 E2 E5 C5 C2;D4 E4;C2 D2;A4 D4 D6 A6 A4;'
        'C1 B1;B4 C4 D4 E4;D2 D3 D4;D6 E6 E5;E1 E2 F2;D1 C1 B1;B7 B8;C2 D2;'
        'B1 C1 D1 E1;E1 E2 D2 C2;G5 G4;A4 B4;F2 E2;G2 F2 E2 E3 E4;H2;'
        'B2 G2 G6 B6 B2',
    'withoutDiamond':
        'E1 D1 D2 D3 D4;B2 H2 H4 B4 B2;D2 G2 G6 D6 D2;B1 C1 C2 C3;C2 C1 B1;'
        'G2 G3 H3 H4 G4;G4',
    'goalOrder':
        'F2 H2 H3 F3 F2;C2 B2;G3 G4;G3 G2 H2;D2 H2 H3 D3 D2;F2 G2 G3 F3 F2;'
        'A5 A4 B4 C4 D4;C2 F2 F8 C8 C2;D4 D3 D2 D1 C1;C1',
    'reverseGoalOrder':
        'F2 H2 H3 F3 F2;B2 C2;G3 G4;H2 G2 G3;G4 G3 G2;G4 G3 G2;E1 D1 D2 D3 D4;'
        'E2 E1 D1 C1 B1;B1',
    'spillRecovery':
        'B7 B6 B5;A6 E6 E7 A7 A6;F2 H2 H3 F3 F2;B1 C1;G3 G4;B1 C1;C1 B1 A1;'
        'D4 D3 D2 C2 B2;B2;F2 E2 E3 F3 G3;G3;G6;B5 C6 B7 A6 B5;C1 D1 D8 C8 C1;'
        'D4 D5 D6 D7 D8;A3 D3 D8 A8 A3',
  },
  '075': {
    'clear': 'B2 B3 C3 C2;E2 D2 D3 D4;D7 E7 F7;D1 C1 C2;D1 C1 C2 C3;F2 F1',
    'alternate':
        'A4 B4 C4 D4;F5;E2;F2 F1 G1;F2 F1;C5 D6 C7 B6 C5;A1 D1 D5 A5 A1;C4',
    'recovery': 'B2 B3 C3 C2;F5;E7 F7;F3 F2;E1 E2 E3 F3;E2 F2 F3 E3;G3 G2 F2',
    'loss':
        'A3 A4 B4;D7 D6;D3 D4;B5 B4;A5 A4;E1 E2;D4 C4;D2 D1;C2 B2;C1;B1 A1;'
        'C7 D7;B3 C3 D3;D2 D3 E3;A6 A5 B5 B4;B4 B3;C2 C3;D3 D4;B3 C3 C4 B4',
    'lastMove':
        'C2 B2 B3 C3;G5 G6;F5;F2 G2 G1 F1;F3 F4 E4 D4;F4 F3 G3;F1 F2;'
        'F7 E7 D7 C7;D2 C2 C1;B5 B4;B4 A4 A3 B3;B6 C6 C7 D7;B6 C6 D6 D5;'
        'F4 E4 E3 D3;A4 B4 C4 C5;E3 E2 F2;F5 G6 F7 E6 F5;E1 G1 G3 E3 E1;'
        'A1 E1 E6 A6 A1',
    'withoutDiamond':
        'B2 B3 C3 C2;E2 D2 D3 D4;D7 E7 F7;D1 C1 C2;D1 C1 C2 C3;F2 F1',
    'goalOrder': 'B2 B3 C3 C2;F5;E7 D7;F2 F1;C3 D3 D4 D5;C2 C1 D1;C1 C2;C2 C1',
    'reverseGoalOrder':
        'B2 B3 C3 C2;F5;B7;F1 E1 D1 C1;G1;D1 C1;A1 B1 C1;A1;A2 A1',
    'containment':
        'G5 G6;E1 D1 D2 D3 D4;F3 F2 E2 E1;E4;B7;G1 F1 E1 D1;G2 G1;D6 C6 B6 B7;'
        'C1 B1 B2;A1 B1;B1 A1',
    'mapFill':
        'A4 B4 C4 D4;F5;E2;F2 F1 G1;F2 F1;C5 D6 C7 B6 C5;A1 D1 D5 A5 A1;C4',
    'spillRecovery':
        'B2 B3 C3 C2;F5;E6 E7;F2 F1;F2 E2 E3 E4 D4;D2 D3;E1 D1 C1 C2;C2;'
        'B1 F1 F2 B2 B1',
    'withPopess':
        'A4 B4 C4 D4;F5;E2;F2 F1 G1;F2 F1;C5 D6 C7 B6 C5;A1 D1 D5 A5 A1;C4',
    'withoutPopess':
        'B2 B3 C3 C2;E2 D2 D3 D4;D7 E7 F7;D1 C1 C2;D1 C1 C2 C3;F2 F1',
  },
};
