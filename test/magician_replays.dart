const magicianReplays = <String, Map<String, String>>{
  '025': {
    'clear':
        'A2 B2;D2 E2;F2 G2;A5 B5;B1 D1 D6 B6 B1;B6;A1 D1 D5 A5 A1;'
        'A1 F1 F4 A4 A1;A3 F3 F6 A6 A3;A1 D1 D6 A6 A1;A4 D4 D6 A6 A4',
    'alternate':
        'A2 B2;D2 E2;F2 G2;A5 B5;F1 G1;C3;F2 F1;A1 F1 F4 A4 A1;A3 D3 D4 A4 A3;'
        'A1 D1 D2 A2 A1;A1 C1 C4 A4 A1;B2 F2 F6 B6 B2;B6',
    'recovery':
        'A2 B2;D2 E2;F2 G2;A5 B5;B1 D1 D6 B6 B1;B6;A1 D1 D5 A5 A1;'
        'A1 F1 F4 A4 A1;A3 F3 F6 A6 A3;A1 D1 D6 A6 A1;A4 D4 D6 A6 A4',
    'loss':
        'A2 B2;D2 E2;F2 G2;A5 B5;E2 E3 F3;D3 D4 E4;E1;D2 D3;F1 F2;F2 E2;A1 A2;'
        'E3 E2;C4 C5;A2 A1;D2 D1;D2 E2 F2;E3 E4;C5 C4;A2 A1;A2 A1;D1 D2;E2 E1;'
        'E3 E2;D2 C2;D3 E3;D2 D1;C1 C2',
    'lastMove':
        'A2 B2;D2 E2;F2 G2;A5 B5;G1 F1;F2 F1;A1 A2;A2 B2;F2 F1;D4 E4;F3 E3 E4;'
        'B1 F1 F6 B6 B1;D4 D5 D6;E1 E2;B6;E2 E1;D2 C2 B2;B2;C5 C6;D2 D3 C3;'
        'A1 G1 G4 A4 A1;A3 D3 D4 A4 A3;E4 E3;G1 G2;D5;E1 E2 E3 F3;'
        'B3 F3 F6 B6 B3',
    'withoutDiamond':
        'A2 B2;D2 E2;F2 G2;A5 B5;B1 D1 D6 B6 B1;B6;A1 D1 D5 A5 A1;'
        'A1 F1 F4 A4 A1;A3 F3 F6 A6 A3;A1 D1 D6 A6 A1;A4 D4 D6 A6 A4',
    'goalOrder':
        'A2 B2;D2 E2;F2 G2;A5 B5;B1 D1 D6 B6 B1;B6;A2 D2 D5 A5 A2;'
        'A1 D1 D5 A5 A1;D1 C1;D1 C1;B3 D3 D6 B6 B3;A1 D1 D4 A4 A1;'
        'B3 D3 D6 B6 B3',
    'reverseGoalOrder':
        'A2 B2;D2 E2;F2 G2;A5 B5;B1 D1 D6 B6 B1;B6;A2 D2 D5 A5 A2;'
        'B2 D2 D6 B6 B2;A2 D2 D5 A5 A2;A1 D1 D3 A3 A1;A1 D1 D4 A4 A1',
  },
  '026': {
    'clear':
        'C2 D3 C4 B3 C2;A4 F4 F6 A6 A4;B3 D3 D7 B7 B3;D1 F1 F7 D7 D1;'
        'A3 D3 D7 A7 A3;E1 F1 F6 E6 E1;A4 F4 F7 A7 A4',
    'alternate':
        'C5 B5;C1 D1 D5 C5 C1;B1 D1 D7 B7 B1;A3 D3 D7 A7 A3;A3 D3 D7 A7 A3;'
        'A4 F4 F6 A6 A4;A4 D4 D7 A7 A4;D4',
    'recovery':
        'C2 D3 C4 B3 C2;A4 F4 F6 A6 A4;D3 D4 C4 C5;B2 D2 D7 B7 B2;'
        'A3 D3 D7 A7 A3;A3 D3 D7 A7 A3;A3 E3 E6 A6 A3',
    'loss':
        'C4 B4;E2 E1;F1 F2;C3 D3 D2;E5 E4 D4;D2 D1;F6 F5;E4 E5;C3 C2;A4 B4;'
        'E1 E2 E3;F5 F6;C6 C7;E4 E5;A3 C3 C6 A6 A3;D3 C3;E6 D6;C5 C6;E3 D3 C3;'
        'B3 A3 A4 A5 A6;C1 C2;D5 C5;F2 E2;B1 B2;E6 D6;F2 F1;A3 A4;B2 C2 C3;'
        'B2 B1;C2 B2',
    'lastMove':
        'C5 B5;F4 E4;C3 D3 D2;E5 E4 D4;C7 C6 B6;C2 C1;F6 F5;B6;B1 D1 D5 B5 B1;'
        'E3 D3;D3 D2;D1 D2 E2 E1;B2 C2 C1;B2 B3 B4 B5;E1 D1 D2;D4;D4 D5 D6;F1;'
        'B5;A3 F3 F6 A6 A3;A3 D3 D5 A5 A3;B4 A4 A3;D3 D4 C4;B1 D1 D5 B5 B1;'
        'F6 E6;B4 D4 D5 B5 B4;A4 D4 D5 A5 A4;E1;B4 C4 C7 B7 B4;B7 B6',
    'withoutDiamond':
        'C5 B5;C1 D1 D5 C5 C1;B1 D1 D7 B7 B1;A3 D3 D7 A7 A3;A3 D3 D7 A7 A3;'
        'A4 F4 F6 A6 A4;A4 D4 D7 A7 A4;D4',
    'goalOrder':
        'C2 D3 C4 B3 C2;A4 F4 F6 A6 A4;B3 D3 D7 B7 B3;D1 F1 F7 D7 D1;'
        'A3 D3 D7 A7 A3;E1 F1 F6 E6 E1;A4 F4 F7 A7 A4',
    'reverseGoalOrder':
        'C5 B5;C1 D1 D5 C5 C1;B1 D1 D7 B7 B1;A3 D3 D7 A7 A3;A3 D3 D7 A7 A3;'
        'A4 F4 F6 A6 A4;A4 D4 D7 A7 A4;D4',
    'reprise':
        'C2 D3 C4 B3 C2;A4 F4 F6 A6 A4;B3 D3 D7 B7 B3;D1 F1 F7 D7 D1;'
        'A3 D3 D7 A7 A3;A3 D3 D7 A7 A3;F2 E2 E3 F3;C1 F1 F7 C7 C1',
  },
  '027': {
    'clear':
        'G4;A3 A4 A5 A6 B6;A1 E1 E6 A6 A1;F5 F6 G6 G5 G4;A1 F1 F4 A4 A1;'
        'A3 D3 D6 A6 A3;A1 D1 D5 A5 A1;F2 G2 G7 F7 F2;A3 D3 D4 A4 A3',
    'alternate':
        'A3 B3 C3 D3 E3;E3;B4 C4;B1 C1;D3 G3 G5 D5 D3;D1 E1 E7 D7 D1;F2 F3;'
        'D6 D5 C5 C6 B6;B1 F1 F2 B2 B1;D2;A2 E2 E6 A6 A2;A1 D1 D3 A3 A1',
    'recovery':
        'G4;A3 A4 A5 A6 B6;A1 E1 E6 A6 A1;F5 F6 G6 G5 G4;A1 F1 F4 A4 A1;'
        'A3 D3 D6 A6 A3;A1 D1 D5 A5 A1;F2 G2 G7 F7 F2;A3 D3 D4 A4 A3',
    'loss':
        'D7 E7;A6 A5 A4 A3;C7 C6 C5;B1 C1;B3 B2;G7 F7;D7 E7 F7 F6;C7 B7;B1 A1;'
        'B5 A5;E2 E3;C5 B5;E3 E2 F2 F1;A5 A4;D4 C4;B1 B2;D4 E4;A5 A4;F7 E7;'
        'C6 C5 C4;F1 E1;D3 C3;C1 D1;F5 E5;G3 F3;D2 D1;B4 B3;G4 G3;E7 F7;E2 E1;'
        'B3 B4;C6;F1 E1;B2 A2;D3 E3;C2 B2 A2 A3',
    'lastMove':
        'C4 B4;D5 E5;E6 D6 D7;D2 E2;E4 D4;E2 D2;D7 C7 C6 B6;D2 G2 G5 D5 D2;'
        'D4 C4;A3 A4 B4;D3 E3 E4;G5 F5;E6 D6;D3 E3;E3 D3;F5 F6 E6;A1 B1;'
        'E1 E2 F2 G2;D2 G2 G7 D7 D2;C2 C3;E5 E6 E7 F7 F6;F7;E2 E1 D1 C1;'
        'A1 E1 E2 A2 A1;C2 C3 D3 D2;D7 D6 D5 D4 C4;A1 C1 C5 A5 A1;A5;'
        'A1 D1 D6 A6 A1;A1 D1 D5 A5 A1;D3 D4 D5;B4 C4;D7 D6 C6 C5;'
        'A1 D1 D6 A6 A1;B1 B2 C2;A2 E2 E6 A6 A2',
    'withoutDiamond':
        'G4;A3 A4 A5 A6 B6;A1 E1 E6 A6 A1;F5 F6 G6 G5 G4;A1 F1 F4 A4 A1;'
        'A3 D3 D6 A6 A3;A1 D1 D5 A5 A1;F2 G2 G7 F7 F2;A3 D3 D4 A4 A3',
    'goalOrder':
        'G4;G2 G3;G3 G2;C4 B4;A1 D1 D4 A4 A1;B1 F1 F7 B7 B1;B2 C2 C3 B3 B2;'
        'E1 E2;E1 E2;E1 E2;E2 E1;C2 D2 D3 D4 C4;D4;E5 E6 F6 G6 G5;G6;'
        'E2 G4 E6 C4 E2',
    'reverseGoalOrder':
        'G4;F5 F6 G6 G5 G4;G6;A3 A4 A5 A6 B6;A2 G2 G6 A6 A2;E6;A2 D2 D6 A6 A2;'
        'C5;C1 E1 E7 C7 C1;A1 D1 D4 A4 A1;A1 B1;B2 E2 E5 B5 B2',
    'reprise':
        'A3 B3 C3 D3 E3;E3;B4 C4;B1 C1;D3 G3 G5 D5 D3;D1 E1 E7 D7 D1;F2 F3;'
        'D6 D5 C5 C6 B6;B1 F1 F2 B2 B1;D2;A2 E2 E6 A6 A2;A1 D1 D3 A3 A1',
  },
  '028': {
    'clear':
        'B2 G2 G6 B6 B2;C2 C1 B1;H1 H2 G2 F2;F2;C1 G1 G2 C2 C1;B1 G1 G6 B6 B1;'
        'A7 A8 B8 B7;A5 F5 F8 A8 A5',
    'alternate':
        'B1 G1 G6 B6 B1;B1 B2 C2 C3;C1 B1;B1 G1 G8 B8 B1;C1 D1 D2 C2;C2;'
        'E7 E6 F6 F7;E6 F6 F8 E8 E6',
    'recovery':
        'B2 G2 G6 B6 B2;C2 C1 B1;H1 H2 G2 F2;F2;C1 G1 G2 C2 C1;B1 G1 G6 B6 B1;'
        'A7 A8 B8 B7;A5 F5 F8 A8 A5',
    'loss':
        'G4 G3 F3;D8 E8 E7;B6 A6;H5 H6;B3 B4 A4;E7 D7;C4 D4 D5 D6;A8 B8 B7;'
        'E8 E7;D4 C4;B8;G7 G8;F6 F7;A5 B5 B4;G8 F8;E7 D7;G4 G3;C5 C6;E5 E6;'
        'E2 E1;D2 D1;F8 F7 E7 D7;H7 G7 G6;B1 B2;C4 C3 C2 C1;C5 C6;D1 D2;'
        'F1 E1 E2 F2',
    'lastMove':
        'B2 G2 G6 B6 B2;B1 C1 C2;G2 H2;B6 A6;F1 G1;A8 B8;C5 C6;E1 F1;'
        'A5 A4 A3 B3;C3;A4 A3;A3 A2;D2 C2;H2 H3;C1 G1 G7 C7 C1;C8 C7 D7;'
        'E5 G5 G8 E8 E5;E5 H5 H7 E7 E5;F4 F3 F2 F1;F3 F2 E2 E1;H2 H3 H4 G4;'
        'F2 G2 H2;E5 F5;E2 E3;F1 F2 E2;E8 E7 E6 F6;A5 E5 E8 A8 A5;F6',
    'withoutDiamond':
        'B2 G2 G6 B6 B2;C2 C1 B1;H1 H2 G2 F2;F2;C1 G1 G2 C2 C1;B1 G1 G6 B6 B1;'
        'A7 A8 B8 B7;A5 F5 F8 A8 A5',
    'goalOrder':
        'A2 G2 G6 A6 A2;C2 C1 B1;C1 D1 D2 C2;C1;B1 C1 D1;C3 C4;C2 C1 B1;C1;'
        'D2 E2 F2 F3;F3',
    'reverseGoalOrder':
        'A2 G2 G6 A6 A2;C2 C1 B1;B8 A8 A7 B7;A3;B8;E1 E2 E3 F3;F3;'
        'A2 G2 G6 A6 A2;A4 D4 D7 A7 A4;A4 D4 D6 A6 A4;A2 B2 B8 A8 A2',
    'reprise':
        'B2 G2 G6 B6 B2;C2 C1 B1;C1 H1 H2 C2 C1;C2 H2 H7 C7 C2;A7 G7 G8 A8 A7;'
        'A4 D4 D8 A8 A4;H2 H3 H4 G4;E1 H1 H3 E3 E1;E1 E2 F2 G2;G2',
  },
  '029': {
    'clear':
        'B4;B2 E2 E7 B7 B2;A3 E3 E6 A6 A3;D2 D1 C1 C2;A2 D2 D6 A6 A2;B3 C3;'
        'D1 C1 C2 B2;B1 E1 E4 B4 B1',
    'alternate':
        'C5 D5;B4;B6 C6;C4 C3;C2 D2 D4 C4 C2;F4 F3;B4 C4 C3 D3;E3 E4;C1 C2;'
        'A2 F2 F4 A4 A2;E1 D1 D2;A1 D1 D3 A3 A1;F4 F5;A2 A3 A4;B4 B5;C2 C1;'
        'F5 F6;F4 F3 F2;C2 C1;C1 C2;F3 F4 F5 E5;E4;A2 E2 E6 A6 A2;'
        'A2 D2 D4 A4 A2;F5 E5;B2 B3;A3 B3 B4 A4 A3;A1 A2 B2 B3;E5 E4 E3;C4',
    'recovery':
        'B4;B2 E2 E7 B7 B2;A3 E3 E6 A6 A3;D2 D1 C1 C2;A2 D2 D6 A6 A2;B3 C3;'
        'D1 C1 C2 B2;B1 E1 E4 B4 B1',
    'loss':
        'F6 F5 F4;D3 E3 E2 F2;E2 E3 F3;A4 A5;B1 B2;D1 D2 D3 C3;D3 D4;F3 F2;'
        'E3 F3 F2;E7 F7;B6 A6 A5;A3 A2 A1;E4 E5 E6;D6 D7;F3 F2 E2;E6;D2 E2 E1;'
        'F2 E2 E3;D3 D2;D5 D4;A3 A2 A1;D3 D4;D1 D2 D3 D4;F5;D6 D5 D4 D3;'
        'F3 F2 E2;E6 E7;F7 F6;A4;B4 E4 E7 B7 B4',
    'lastMove':
        'C5 D5;B4;B6 C6;C4 C3;C2 D2 D4 C4 C2;F4 F3;B4 C4 C3 D3;E3 E4;C1 C2;'
        'A2 F2 F4 A4 A2;E1 D1 D2;A1 D1 D3 A3 A1;F4 F5;A2 A3 A4;B4 B5;C2 C1;'
        'F5 F6;F4 F3 F2;C2 C1;C1 C2;F3 F4 F5 E5;E4;A2 E2 E6 A6 A2;'
        'A2 D2 D4 A4 A2;F5 E5;B2 B3;A3 B3 B4 A4 A3;A1 A2 B2 B3;E5 E4 E3;C4',
    'withoutDiamond':
        'B4;B2 E2 E7 B7 B2;A3 E3 E6 A6 A3;D2 D1 C1 C2;A2 D2 D6 A6 A2;B3 C3;'
        'D1 C1 C2 B2;B1 E1 E4 B4 B1',
    'goalOrder':
        'B4;B2 E2 E7 B7 B2;A3 E3 E6 A6 A3;A2 D2 D6 A6 A2;A1 D1 D3 A3 A1;'
        'C1 B1 B2 C2;C2;A2 A3 A4 A5;B5;D7',
    'reverseGoalOrder':
        'B4;B2 E2 E7 B7 B2;A3 E3 E6 A6 A3;C1 D1 D2 C2;A2 D2 D6 A6 A2;'
        'E1 D1 C1 B1;B1;B1 E1 E4 B4 B1;B5',
    'withFool':
        'B4;B2 E2 E7 B7 B2;B1;A3 E3 E6 A6 A3;B5 B6 B7;B1 E1 E6 B6 B1;'
        'A2 E2 E5 A5 A2;A2 D2 D6 A6 A2;B2 C2 C7 B7 B2;B5 B4 B3 C3;'
        'A1 D1 D6 A6 A1',
    'withoutFool':
        'B4;B2 E2 E7 B7 B2;A3 E3 E6 A6 A3;D2 D1 C1 C2;A2 D2 D6 A6 A2;B3 C3;'
        'D1 C1 C2 B2;B1 E1 E4 B4 B1',
  },
  '030': {
    'clear': 'B2 D2 D5 B5 B2;C1 D1 D6 C6 C1;B3 D3 D6 B6 B3;B1 F1 F5 B5 B1',
    'alternate':
        'B1 F1 F3 B3 B1;D1 E1 E3 D3 D1;C1 D1 D5 C5 C1;C4 C3;B4 C4 C3;D4;'
        'E5 F5 F4;D2 F2 F5 D5 D2;E2 E1 F1;F1',
    'recovery':
        'B2 D2 D5 B5 B2;D4 D5 C5;C1 D1 D6 C6 C1;E3 E4;D4 D5 E5;E5;D3;'
        'C1 E1 E5 C5 C1;B3 C3 C6 B6 B3',
    'loss':
        'B5 C5 D5;F5 E5;E6 D6;E3 E4;D2 C2;E2 F2;C6 C5;F1 E1;C6 B6;D1 E1;D1 D2;'
        'E2 E1;A5 B5;B2 B1;C2 C1 B1;A6 B6 B5;D1;E2 E1;E2 D2;B2 B1;C3;A3 A4;'
        'E1 E2;C4',
    'lastMove':
        'B4 C4;F5 E5;B5 A5;E4 E3;D1 C1;F1 E1;E1 F1;C2 D2 D5 C5 C2;E1 F1;'
        'D1 C1 C2 D2;C2 C1 D1;A3 D3 D5 A5 A3;E4 E3;D6 E6;D2 E2;F2 E2 E3 D3;'
        'C2 D2 D1;C1 E1 E5 C5 C1;B6 B5;C5;E1 E2;F1;D1;B1 F1 F4 B4 B1',
    'withoutDiamond':
        'B2 D2 D5 B5 B2;C1 D1 D6 C6 C1;B3 D3 D6 B6 B3;B1 F1 F5 B5 B1',
    'goalOrder':
        'B4 C4;F5 E5;B5 A5;E4 E3;D1 C1;F1 E1;E1 F1;C2 D2 D5 C5 C2;E1 F1;'
        'D1 C1 C2 D2;C2 C1 D1;A3 D3 D5 A5 A3;E4 E3;D6 E6;D2 E2;F2 E2 E3 D3;'
        'C2 D2 D1;C1 E1 E5 C5 C1;B6 B5;C5;E1 E2;F1;D1;B1 F1 F4 B4 B1',
    'reverseGoalOrder':
        'B1 F1 F3 B3 B1;D1 E1 E3 D3 D1;C1 D1 D5 C5 C1;C4 C3;B4 C4 C3;D4;'
        'E5 F5 F4;D2 F2 F5 D5 D2;E2 E1 F1;F1',
    'reprise': 'B2 D2 D5 B5 B2;C1 D1 D6 C6 C1;B3 D3 D6 B6 B3;B1 F1 F5 B5 B1',
  },
  '031': {
    'clear':
        'E3;G5 F5;C5 D5 E5 E4 F4;F4;D4 E4 E3 F3 F4;F4;F2 F1;A1 E1 E2 A2 A1;'
        'A1 D1 D2 A2 A1',
    'alternate':
        'E3;A1 E1 E2 A2 A1;B2 B1;B2;A1 F1 F3 A3 A1;E3 E2 E1 D1 D2;B1 C1;D2;'
        'B1 E1 E3 B3 B1;A2 A3 B3 C3 C4;C4',
    'recovery':
        'E3;G5 F5;C5 D5 E5 E4 F4;F4;D4 E4 E3 F3 F4;F4;F2 F1;A1 E1 E2 A2 A1;'
        'A1 D1 D2 A2 A1',
    'loss':
        'E3;E2 E1 D1 D2;E1 D1;C5 D5;E5 E4;B6 B5;D6 D5;F3 E3 E4 F4;A4 A5;'
        'F2 F1 E1 D1;F5 G5;G5 F5 E5;D4 D3 C3;D6 C6 B6;D3 E3 E4;B6;F6 G6;'
        'F3 F2 F1;E2 E3;E2 D2 D3;A2 B2;F4 G4;A1 B1 B2;E3 D3 D4;B1 A1;D2 D3;'
        'D5 D4 C4;F2;D1 E1 F1 F2;E1 E2 D2 D1 C1;A2 A1 B1;F1 E1;F3 E3',
    'lastMove':
        'E3;A1 A2;F6 G6;E5 E4;G2 F2;D5 E5 E4;B6 B5;C1 D1;C2 G2 G4 C4 C2;E1 E2;'
        'E2 E3;C2 D2;A3 A4 A5;E6 D6 D5 E5;C6 C5 D5 D4;D2 C2;A1 C1 C2 A2 A1;'
        'A4 A3 A2;C4;C2 D2 D3 D4;C4 C3 D3 E3;C2 D2 D3 C3 C2;A2 A3;'
        'D3 D2 C2 C3 C4;A1 D1 D4 A4 A1;A1 D1 D3 A3 A1;A1 D1 D5 A5 A1;'
        'C2 G2 G5 C5 C2;D3 D2 C2;A4 A3;D2 D3 D4 E4 F4;B4;F4',
    'withoutDiamond':
        'E3;G5 F5;C5 D5 E5 E4 F4;F4;D4 E4 E3 F3 F4;F4;F2 F1;A1 E1 E2 A2 A1;'
        'A1 D1 D2 A2 A1',
    'goalOrder':
        'E3;G5 F5;F2 G2;F1 F2;A1 D1 D2 A2 A1;B1 C1;C6 C5 D5 E5 F5;C2;F5;'
        'E4 E3 E2 D2 D1;D2;A1',
    'reverseGoalOrder':
        'E3;F5 G5;C5 D5 E5 E4 F4;F4;E3 D3 D4 E4 F4;F4;A1 E1 E2 A2 A1;'
        'A2 G2 G5 A5 A2;G5 F5 F6;A1 D1 D5 A5 A1',
  },
  '032': {
    'clear':
        'C2 D3 C4 B3 C2;D1 G4 D7 A4 D1;C4;A4 G4 G5 A5 A4;D1 F1 F7 D7 D1;'
        'A2 D2 D6 A6 A2;A5 D5 D6 A6 A5;C4',
    'alternate':
        'F3 G3;C5 B5;F6;F2 F3;D3 E3 E4;D1 G4 D7 A4 D1;C2;B3 F3 F5 B5 B3;'
        'A3 F3 F7 A7 A3',
    'recovery':
        'C2 D3 C4 B3 C2;D1 G4 D7 A4 D1;C4;A4 G4 G5 A5 A4;D1 F1 F7 D7 D1;'
        'A2 D2 D6 A6 A2;A5 D5 D6 A6 A5;C4',
    'loss':
        'F4 G4;F2 F3;E5 F5;E3 D3;E2 D2 C2;E7 E6;D2 D1 E1;F4 F5;A5 A6 A7;B7 A7;'
        'A2 B2;A2 B2 B3;E4 E3;E1 F1;F2 E2;F2 E2;E3 E4;A5 A4;F2 E2;G2 G1;D2;'
        'D2 D1;E2 D2;G1 G2;E3 E4;A5 A4;F1 F2;D1 D2;E2 E3;F1 F2;A6 A5',
    'lastMove':
        'G1 F1;B5 C5;E5 F5 G5;F4 G4;B5 A5 A6 A7;A2 B2 B5 A5 A2;G5 F5;B7 A7;'
        'D3 E3 F3 F2;F3 F2;F1 F2 G2;A2 F2 F7 A7 A2;B4 B5;B2 A2 A3;'
        'A2 D2 D4 A4 A2;D3 D2 D1;E4 E5 F5;B4;E4 E5 E6;C2 D2;D7 D6;E4 D4;A4 A5;'
        'C5 C4;D4 D5 D6 D7;C1 D1 E1;C4 C5;D2 C2 C1 D1;A4 D4 D7 A7 A4;'
        'A2 D2 D5 A5 A2;C4',
    'withoutDiamond':
        'F6;F1 G1 G5 F5 F1;E5;G1 G2 F2;B2 F2 F7 B7 B2;B7;B6 B7;A6 A7 B7;A4 A3;'
        'A4 D4 D7 A7 A4;C2',
    'goalOrder':
        'F6;F1 G1 G5 F5 F1;E5;G1 G2 F2;B2 F2 F7 B7 B2;B7;B6 B7;A6 A7 B7;A4 A3;'
        'A4 D4 D7 A7 A4;C2',
    'reverseGoalOrder':
        'F1 G1 G5 F5 F1;F6;E1 F1 F6 E6 E1;G2 F2;D1 G1 G3 D3 D1;F3;F3 F2;F1 F2;'
        'D2;C1;C3;C1 F1 F3 C3 C1;E3',
    'reprise':
        'C2 D3 C4 B3 C2;D1 G4 D7 A4 D1;C4;A4 G4 G5 A5 A4;D1 F1 F7 D7 D1;'
        'A2 D2 D6 A6 A2;A5 D5 D6 A6 A5;C4',
  },
  '033': {
    'clear':
        'B2 D2 D5 B5 B2;C1 F1 F2 C2 C1;B7 A7 A6;E4 D4;F1;D2 C2 C1 B1;B1;'
        'B1 F1 F4 B4 B1;C2 D2 D6 C6 C2',
    'alternate':
        'F3 E3;B2 D2 D5 B5 B2;A4 B4 B3;D3 D2 D1 C1;D2 E2;E1 D1;D1 E1;'
        'F1 E1 E2 D2;E1;E2 E1 D1 C1;A4 A5 A6;A6;C1;B1 D1 D7 B7 B1;'
        'A4 D4 D7 A7 A4',
    'recovery':
        'B2 D2 D5 B5 B2;C1 F1 F2 C2 C1;B7 A7 A6;E4 D4;F1;D2 C2 C1 B1;B1;'
        'B1 F1 F4 B4 B1;C2 D2 D6 C6 C2',
    'loss':
        'A5 B5 B6;A4 B4 B3;B7 A7;D2 E2;C1 D1;C5 B5;D6 D5 D4;E2 D2 D3;C5 B5;'
        'E6 E7;E6 F6;F4 F3;F6 E6;C1 D1 D2;F3 F2;D1 D2;E3 F3;B5 B4;A2 B2;B2 A2;'
        'C2 C1;B2 B1;A1 B1;C5 B5;D6;E1 E2;E6 F6;D2 D1',
    'lastMove':
        'E5;D5;F4 E4;B1 D1 D6 B6 B1;E1;D5 D6 D7 C7;B2 B1;B6 B5 A5;A2 A1;A1 A2;'
        'D7 D6;F6 F7;B3 E3 E7 B7 B3;C7 B7 B6;B1 A1;C7 B7;A6 A5;B1 C1;F1 F2;'
        'A1 B1 B2 A2;D5 D4;A1 D1 D2 A2 A1;B7 B6 B5;D1 C1 B1 B2;E5 E4 E3;A1;D3;'
        'B3',
    'withoutDiamond':
        'B2 D2 D5 B5 B2;C1 F1 F2 C2 C1;B7 A7 A6;E4 D4;F1;D2 C2 C1 B1;B1;'
        'B1 F1 F4 B4 B1;C2 D2 D6 C6 C2',
    'goalOrder':
        'B2 D2 D5 B5 B2;C1 F1 F2 C2 C1;E4 D4;F2;B1 E1 E2 B2 B1;D2 E2;B7 A7 A6;'
        'A7;B2 B1 A1 A2;A2',
    'reverseGoalOrder':
        'B2 D2 D5 B5 B2;C1 F1 F2 C2 C1;B7 A7 A6;D4 E4;F1;C3 C2 C1 B1;D1 C1;A7;'
        'B2;C1 D1 D6 C6 C1',
    'reprise':
        'B2 D2 D6 B6 B2;B2 B1;D1 D2 C2;C1;E1 F1;E6;D1 D2;C7 B7 A7 A6;A7;'
        'A2 A1 B1 B2;B2;D1 E2 D3 C2 D1;A2;D5 D4 D3;A2 B2 B1 A1;F3;F3 E3 E2 D2;'
        'E1 F1 F2 E2;E1 F2 E3 D2 E1;B2 E2 E6 B6 B2;B5 C5 C7 B7 B5',
  },
  '034': {
    'clear':
        'C2;B3 D3 D6 B6 B3;A2 D2 D7 A7 A2;A2 D2 D6 A6 A2;C2 B2 A2 A3 B3;'
        'A3 H3 H5 A5 A3',
    'alternate':
        'D5;C5;E1 H1 H3 E3 E1;H1 G1 F1 F2 G2;E1 H1 H3 E3 E1;C2 G2 G3 C3 C2;'
        'C1 H1 H5 C5 C1',
    'recovery':
        'C2;B3 D3 D6 B6 B3;A2 D2 D7 A7 A2;A2 D2 D6 A6 A2;C2 B2 A2 A3 B3;'
        'A3 H3 H5 A5 A3',
    'loss':
        'D2 D1;D1 C1;B2 B3;E2 E1 F1;H3 H4 H5;G6 G5 G4;C1 D1;B6 A6;G5 G6;C6 B6;'
        'G1 G2 H2 H3;D2 D3;A7 B7;B3 B2 A2;F1 F2 G2;G5;D7 E7;D1 D2 D3;G1 F1;'
        'G2 G1 F1 E1;E1 E2 E3;E7 F7;F2 F3;G5 H5;H2 H1 G1 F1;G4;H1 H2',
    'lastMove':
        'C2;E2 D2 D1;B3 D3 D6 B6 B3;A3 D3 D7 A7 A3;B7 B6;B4 C4;A4 D4 D6 A6 A4;'
        'D3 H3 H5 D5 D3;C4 C3 D3 D4;D1 D2 C2;D5 E5 F5;D4 D3 D2;G3 H3 H2 H1 G1;'
        'G4 H4 H3 G3;D6 E6;G2;A2 A3 B3;G5 H5;G2 G3 F3 E3;E1 H1 H2 E2 E1;'
        'D2 D3 D4 D5;H3 G3 G2;A2 H2 H3 A3 A2;G5;D7;E2 E1 D1 D2;C6',
    'withoutDiamond':
        'C2;B3 D3 D6 B6 B3;A2 D2 D7 A7 A2;A2 D2 D6 A6 A2;C2 B2 A2 A3 B3;'
        'A3 H3 H5 A5 A3',
    'goalOrder':
        'D5;C5;E1 H1 H3 E3 E1;G6 F6;G1 G2 F2 F3 G3;G3;G2 G3 H3;G4;H1 G1;'
        'E2 H2 H3 E3 E2;E1 H1 H2 E2 E1',
    'reverseGoalOrder':
        'C2;B3 D3 D6 B6 B3;A2 D2 D7 A7 A2;A2 D2 D6 A6 A2;C2 B2 A2 A3 B3;'
        'A3 H3 H5 A5 A3',
  },
  '035': {
    'clear':
        'C4;B1 D1 D8 B8 B1;C6 B6 B5;E6 E5 F5 F4;C4;B2 G2 G5 B5 B2;'
        'D1 G4 D7 A4 D1',
    'alternate':
        'C2;C6 D6;D1 G1 G6 D6 D1;D1 F1 F6 D6 D1;B1 F1 F2 B2 B1;C6;G4 F4 F5 G5;'
        'G5',
    'recovery':
        'C4;B1 D1 D8 B8 B1;C6 B6 B5;E6 E5 F5 F4;C4;B2 G2 G5 B5 B2;'
        'D1 G4 D7 A4 D1',
    'loss':
        'E5 F5 F4;F7 F8;A5 B5 B6;G3 G4;G6 G5 G4 F4;E6 E5;A8 A7;E4 E5;A4 A3;'
        'D7 D6;D2 D1 E1;D7 C7;D1 D2;D7 D6 D5;B2 B3 C3 C2;F4 F3;E4 D4;A4 A5;'
        'A3 A4 A5;B6;E1 E2',
    'lastMove':
        'C4;B1 D1 D8 B8 B1;B5 B6;C3;C2 C3 B3;C1;D1 D2 D3;E5 E4 F4;F3;'
        'C3 D3 D4 E4;D3 F3 F8 D8 D3;E1 E2;E4 E5;E3 E4;D4 D5 D6 D7;B8;E4 D4;'
        'C4 B4;E3 G3 G6 E6 E3;B2 E2 E8 B8 B2;C7',
    'withoutDiamond':
        'C2;C6 D6;D1 G1 G6 D6 D1;D1 F1 F6 D6 D1;B1 F1 F2 B2 B1;C6;G4 F4 F5 G5;'
        'G5',
    'goalOrder':
        'C4;B1 D1 D8 B8 B1;C6 B6 B5;B3 B2;C4;B1 G1 G5 B5 B1;F8 F7 F6 F5;F8;E2',
    'reverseGoalOrder':
        'B1 G1 G2 B2 B1;D1 G1 G5 D5 D1;F2 G2 G6 F6 F2;D5 D6 C6;E1;C6;'
        'C1 D1 E1 F1;F2;C1 F1 F3 C3 C1;C3',
  },
  '036': {
    'clear':
        'B3 C3 C4;B4 E4 E7 B7 B4;A4 E4 E5 A5 A4;C1 B1 B2 A2;F4;C5 F5 F7 C7 C5',
    'alternate':
        'B3 C3 C4;F5 E5 D5;F5;C4 C5 B5 B6;G2 F2 F1;C1;E4 F4 F6 E6 E4;B6;'
        'A1 A2 A3 B3;B3;C4',
    'recovery':
        'B3 C3 C4;B4 E4 E7 B7 B4;A4 E4 E5 A5 A4;C1 B1 B2 A2;F4;C5 F5 F7 C7 C5',
    'loss':
        'B3 C3 C4;B4 C4 C3;B7 C7;F1 E1;A6 A5;E7 F7 F6 G6;D2 C2;C3 C4 B4;C3 C4;'
        'G1 G2;F1 F2 G2;D1 D2 C2 B2;D1 D2 C2;A1 A2 A3 B3;D5 C5;D1 D2;B2 C2;'
        'F1 F2;F1 F2 G2;F5 E5;A2 A1 B1;E7 D7;B5 B6 B7;D1 C1;E4 F4;G4 F4;F4 E4;'
        'D5 D4;A5 A6;E7 F7;E4 D4 D5;B2 B1;B7;A3;A2 A1;F1',
    'lastMove':
        'B3 C3 C4;F1 E1;F5 E5 D5;C2 B2;F5 E5;F2 F1;E7 F7;A6 A5;C7 B7;C5 C4;'
        'C1 C2 C3 C4;B2 B1 C1;F6;B2 C2;C3 B3;F1 E1 E2 F2;E4 E5;D1 C1;A3;F6 G6;'
        'B1 B2;F6 F5;B2 B1 C1;B1 B2 A2 A1;A2 C2 C4 A4 A2;C3 C2;D2 D1 C1 C2;'
        'A6 B6;D5 C5 C4;B4 B3;A2 A1 B1;F4;D1 C1 B1 B2;C2;D1;E6',
    'withoutDiamond':
        'B3 C3 C4;B4 E4 E7 B7 B4;A4 E4 E5 A5 A4;C1 B1 B2 A2;F4;C5 F5 F7 C7 C5',
    'goalOrder':
        'B3 C3 C4;F5 E5 D5;F5;E1 D1 C1 B1;G2 F2 F1;B1;C4 C5 B5 B6;'
        'E4 F4 F7 E7 E4;B6;A2 B2 C2;A1 D1 D2 A2 A1;A2 A3 B3 C3 C4;C4;A1;'
        'A1 C1 C6 A6 A1;C6',
    'reverseGoalOrder':
        'B3 C3 C4;F5 E5 D5;C2 B2;A1 B1 C1;B1 C1;F5;A4 A5 A6 B6;B5 F5 F7 B7 B5;'
        'A6 A5 A4 B4;C4;C5;E2;D2;D4',
  },
  '037': {
    'clear':
        'B2 B3 C3 C4;A1 C1 C5 A5 A1;B5 A5;A2 E2 E5 A5 A2;B1 A1;F3;A4 A5 B5 B6;'
        'A1 B1 B2',
    'alternate':
        'F3;C7 C6 C5 B5;C4 D4 E4;E1 D1;B5;A3 A2 A1 B1;C1;B2 A2;B1 A1;A1 B1;'
        'A1 B1;C5;A2 A3 A4 A5;C1;A4 E4 E6 A6 A4;A5 F5 F6 A6 A5;A1 D1 D5 A5 A1;'
        'A1 D1 D5 A5 A1;A4 D4 D5 A5 A4;A1 D1 D3 A3 A1;A1 D1 D2 A2 A1',
    'recovery':
        'B2 B3 C3 C4;A1 C1 C5 A5 A1;B5 A5;A2 E2 E5 A5 A2;B1 A1;F3;A4 A5 B5 B6;'
        'A1 B1 B2',
    'loss':
        'E5 F5 F6;F4 E4;A6 B6 B5;E4 D4;C5 C6 C7;C5 C4;A4 A5;C4 D4;F4 F3 F2;'
        'D1 D2 C2;F6 E6;E5 D5;F4 E4 E5 D5;A1 C1 C6 A6 A1;A3 A2;A4 A3;E4 E5;'
        'F3 F4 E4 D4;A4 A5;C1 C2;E1 D1 D2;C5 D5;A1 A2 A3;D2 D1;D1 E1 E2 D2 D1;'
        'D2 D3 D4 C4 C5;E6 E7;A1 A2;B4 B3;A3',
    'lastMove':
        'C4 C3 B3 B2;E5 F6 E7 D6 E5;B2 B3;B1 B2;C5 C4 D4;B1 B2 C2 C3;E6 E7;'
        'C2 B2 B1;B4 C4 C5;E2 F2;F4 F3;C4 C5 B5;A1 B1;F3 F4;C1 D1 D2 E2;F5;'
        'A3 A4 A5;A2 C2 C3 A3 A2;D6 D7;E5 E4;D4 D5 C5;D5;C2 B2 A2 A1;'
        'E6 E7 F7 F6;F5;E7 E6 E5;F7;C2 D2 E2 E1;D3 E4 D5 C4 D3;B2 F2 F4 B4 B2',
    'withoutDiamond':
        'B2 B3 C3 C4;A1 C1 C5 A5 A1;B5 A5;A2 E2 E5 A5 A2;B1 A1;F3;A4 A5 B5 B6;'
        'A1 B1 B2',
    'goalOrder':
        'B2 B3 C3 C4;A1 C1 C5 A5 A1;A5 B5;A2 E2 E5 A5 A2;B1 A1;F3;C4 C5 B5 B6;'
        'A1 B1 B2;A3 B3;A2 A1',
    'reverseGoalOrder':
        'C4 C3 B3 B2;C2 B2 B3;A2 A1 B1;A1 A2;F3;F2 E2 E1;A2 A3 B3 C3;'
        'C2 F2 F6 C6 C2;E1 E2 D2 C2;A1 D1 D4 A4 A1',
    'reprise':
        'B2 B3 C3 C4;C2 B2 B3;B3 B2 B1 A1;B3 B2 B1;B1 B2 B3;A2 C2 C5 A5 A2;F3;'
        'E4 F4 F3 F2;A2 F2 F5 A5 A2;D2 D3 C3 C4;B1 D1 D4 B4 B1',
  },
  '038': {
    'clear':
        'B3 C3 C4;G4;G1 H1 H7 G7 G1;F4 G4 G3 G2;E1 H1 H4 E4 E1;E1 H1 H3 E3 E1;'
        'D1 E1;E2 E3 F3;F2 H2 H4 F4 F2',
    'alternate':
        'E4 G6 E8 C6 E4;A6 F6 F8 A8 A6;A3 B3 C3;C1 H1 H3 C3 C1;F2 H2 H7 F7 F2;'
        'D2 G5 D8 A5 D2;D6;C2 H2 H7 C7 C2;C2 H2 H7 C7 C2;A3 G3 G6 A6 A3',
    'recovery':
        'B3 C3 C4;G4;G1 H1 H7 G7 G1;F4 G4 G3 G2;E1 H1 H4 E4 E1;E1 H1 H3 E3 E1;'
        'D1 E1;E2 E3 F3;F2 H2 H4 F4 F2',
    'loss':
        'C8 D8 D7 D6;D3 C3;G2 G1;H7 G7;B3 C3;E6 D6;D1 D2;C8;D2 D1;E4 E3;A6 A5;'
        'F1 F2;D8 D7;H4 H3;E3 E2;D2 D1;A3 B3 C3;D5 D6 E6;A6 A5;A4 A5;'
        'D3 E3 E2 E1;A2 B2;A5 B5;B2 B3;B2 B3 B4;E2 E1;A7 A6 A5;E1 F1 F2 E2 E1;'
        'D2 D3;A6;B2 B3 A3;F1 E1;B2 B3 B4;E1 E2;A3 A2;A4 A3',
    'lastMove':
        'B3 C3 C4;F5;G3 G4;E2 E1;G3 G2;B4 B3;B3 B2;H5 G5 G6 G7;D8 D7 D6;D8;'
        'D3 E3;E1 F1;A4 A5;F1 E1 D1;D3 D2 E2;A2 C2 C4 A4 A2;C1 H1 H2 C2 C1;'
        'B4 C4;C1 H1 H6 C6 C1;F2 F1;G3 G2 F2 F1 G1;G5;D3 C3;G3 H3 H2;D3 D2;'
        'C5 C4 B4;C1 D1 D2;H3 G3 G2;H6 H7;A2 D2 D3 A3 A2;D5 D6 C6;D5 D6;'
        'A3 B3 B2;G3;B2 H2 H3 B3 B2;B5 D5 D7 B7 B5',
    'withoutDiamond':
        'B3 C3 C4;G4;G1 H1 H7 G7 G1;F4 G4 G3 G2;E1 H1 H4 E4 E1;E1 H1 H3 E3 E1;'
        'D1 E1;E2 E3 F3;F2 H2 H4 F4 F2',
    'goalOrder':
        'B3 C3 C4;E4 G6 E8 C6 E4;A6 F6 F8 A8 A6;G1 H1 H7 G7 G1;A2 H2 H7 A7 A2;'
        'A5 D5 D6 A6 A5;G2;F2;C3 H3 H7 C7 C3;F2 H2 H7 F7 F2;A2 B2',
    'reverseGoalOrder':
        'B3 C3 C4;G4;D8 D7 D6;G1 H1 H7 G7 G1;A2 G2 G7 A7 A2;E1 H1 H4 E4 E1;F7;'
        'F3 H3 H6 F6 F3;H1;E1 H1 H4 E4 E1;F1 H1 H7 F7 F1',
  },
  '039': {
    'clear':
        'B3 D3 D5 B5 B3;D3 D2 D1;C1 D1 D4 C4 C1;C1 C2 D2 D3;B3 B2 B1;B3;'
        'D1 E1 E6 D6 D1;B1 B2',
    'alternate':
        'B2 C2 C3;C3 E3 E6 C6 C3;D1 C1 C2;C1 B1;B1 C1;B1 C1;B1 C1;E1 E2 D2;D2;'
        'D2 C2 C1 D1;B3 C3 D3;D3',
    'recovery':
        'B3 D3 D5 B5 B3;D3 D2 D1;C1 D1 D4 C4 C1;C1 C2 D2 D3;B3 B2 B1;B3;'
        'D1 E1 E6 D6 D1;B1 B2',
    'loss':
        'A3 B3;B6 B5;B2 B1;C3 B3;C6 C5;E6 E5;E2 F2;F2 E2;F3 E3 E4;C1;E1;'
        'F2 E2 D2;E1 E2;C2 C1;D2 C2 C3;D2 D3;D1 C1 C2;C1 B1;C2;D6 D5 D4 D3;'
        'F5 F4;D3 D2 D1;F5 E5 D5 D6;D1 D2 D3 C3;E3 E4 E5;C2 B2;C5 D5 E5 E4',
    'lastMove':
        'B2 C2 C3;C3 E3 E6 C6 C3;C2 C1 B1;B1 C1 D1;D4 D3 D2;E2 E3 E4;B3 C3 C4;'
        'B2 C2 C3;D4;D2 C2 B2;D4 C4;B2 A2;E3 E4;B1 C1 C4 B4 B1;B2 C2;A4 B4;'
        'B1 B2 B3;F2 E2;F2 F1;D2 E2;C3 D3 D2 D1 C1;E1 E2 D2;E2 E1 D1;'
        'D1 E1 E2 D2;B1 F1 F4 B4 B1;B4;B3 F3 F5 B5 B3',
    'withoutDiamond':
        'B3 D3 D5 B5 B3;D3 D2 D1;C1 D1 D4 C4 C1;C1 C2 D2 D3;B3 B2 B1;B3;'
        'D1 E1 E6 D6 D1;B1 B2',
    'goalOrder':
        'B3 D3 D5 B5 B3;D1 D2 D3;F4 E4 E3;E4;B2 E2 E3 B3 B2;D1 E1 E6 D6 D1;'
        'D1 F1 F4 D4 D1;F3 F4;C2 D2;C1;E1 D1',
    'reverseGoalOrder':
        'B3 D3 D5 B5 B3;D3 D2 D1;C1 D1 D4 C4 C1;C1 C2 D2 D3;D1 E1 E6 D6 D1;'
        'C1 E3 C5 A3 C1;C4 B4 B3;B4;B2 A2',
  },
  '040': {
    'clear':
        'C4 C3 D3 E3;D5;A4 A3 A2 B2;A2 D2 D6 A6 A2;A1 D1 D5 A5 A1;'
        'A1 D1 D5 A5 A1',
    'alternate':
        'B3 C3 D3 E3;D5;D2 D3 C3 B3;A3 E3 E4 A4 A3;A3 D3 D6 A6 A3;'
        'C1 E1 E6 C6 C1;D5 D6 D7 C7;D7;C4 E4 E7 C7 C4;C2 E2 E4 C4 C2',
    'recovery':
        'C4 C3 D3 E3;D5;A4 A3 A2 B2;A2 D2 D6 A6 A2;A1 D1 D5 A5 A1;'
        'A1 D1 D5 A5 A1',
    'loss':
        'G3 G2 F2;G5 G6;G6 F6;A2 A3;D2 D1;D7 E7 F7;E1 E2 D2 C2;G5 G4;F7 E7;'
        'D2 C2 B2;E2 E1 F1;G3 G4 G5;E5 D5;F5 E5;C3 D3 D2 D1 C1;D5 E5;D2 D1;'
        'D2 D3;E2 E1;D5;A1 E1 E4 A4 A1;A2 D2 D4 A4 A2;A1 D1 D5 A5 A1;G4;D3;'
        'B1 E1 E6 B6 B1;A3 A4 B4;E2 G2 G4 E4 E2;E2 G2 G4 E4 E2;C4 C3 C2 C1;'
        'C3 F3 F5 C5 C3;A2 D2 D5 A5 A2;B2 D2 D5 B5 B2;D5',
    'lastMove':
        'C4 C3 D3 E3;A3 A2;G3 G2 F2;A2 A1;G4 G3;A2 D2 D6 A6 A2;F2 F3 G3;B4;'
        'B6 B5;B5 B6;C2 C3 C4;A2 D2 D5 A5 A2;A1 D1 D2 A2 A1;B4 B5 A5;C7 B7 B6;'
        'B1 D1 D6 B6 B1;A1 B1;B2 A2 A3;A5;B5 C5 C6 C7;B4 A4 A3;C7;B1 A1;C2 C3;'
        'D6 D5 D4 C4 C3;A1 B1;C4;A1 A2;A3 B3 B4;C1 D1;B4;E1;B4 D4 D7 B7 B4;F2',
    'withoutDiamond':
        'C4 C3 D3 E3;D5;A4 A3 A2 B2;A2 D2 D6 A6 A2;A1 D1 D5 A5 A1;'
        'A1 D1 D5 A5 A1',
    'goalOrder':
        'D5;F1;F3 F2;F1 F2;F2;E2 F2 F7 E7 E2;A4 A3 A2 B2;A1 E1 E2 A2 A1;'
        'A1 D1 D6 A6 A1;A1 D1 D4 A4 A1;C6 B6 B5;A1;D1 D2 C2 C1;A1 F1 F6 A6 A1',
    'reverseGoalOrder':
        'B3 C3 D3 E3;D5;D2 D3 C3 B3;A3 E3 E4 A4 A3;A3 D3 D6 A6 A3;'
        'C1 E1 E6 C6 C1;D5 D6 D7 C7;D7;C4 E4 E7 C7 C4;C2 E2 E4 C4 C2',
    'withFool':
        'C4 C3 D3 E3;D5;E1;D6 F6 F7 D7 D6;D3 D2 D1;D3 D4;E5 E4 E3 E2;E5;'
        'E1 D1 D2;A1 B1;A1 B1;E2;E4 E3 F3 F2;E1 F1 F6 E6 E1;E2 G2 G7 E7 E2;'
        'E5 E6 E7 D7 C7;C7',
    'withoutFool':
        'C4 C3 D3 E3;D5;A4 A3 A2 B2;A2 D2 D6 A6 A2;A1 D1 D5 A5 A1;'
        'A1 D1 D5 A5 A1',
  },
  '041': {
    'clear':
        'D3 D2;C1 D1 E1;A4 A3 A2 B2;A2 D2 D5 A5 A2;A5 B5 C5 C4;B4 B3 A3 A4;'
        'C1 C2 B2 B3;A4',
    'alternate':
        'D3 D2 C2;C2 C1 D1;A4 A3 B3 B2;C2 B2 A2 A3;B2 D2 D5 B5 B2;'
        'A2 D2 D5 A5 A2;D3 D4 D5 C5;C5;D6 C6 B6 B5',
    'recovery':
        'D3 D2;C1 D1 E1;A4 A3 A2 B2;A2 D2 D5 A5 A2;A5 B5 C5 C4;B4 B3 A3 A4;'
        'C1 C2 B2 B3;A4',
    'loss':
        'A4 A3 B3;A6 B6;C2 D2;F1 F2;B6 A6;B3 A3;G3 G4;E4 F4;A2 A3 A4 B4;'
        'A2 B2 B3 A3 A2;E4 D4 D5 E5;A3 A2;G3 G4;F1 G1 G2;F4;E1 E2;D2;D2 C2;'
        'D1 E1 F1;C1 D1;F2 F1 G1 G2;E1 E2;E2 E1;G2;C1 D1;F2 G2 G3;D1 C1;G2 F2;'
        'E1 D1 C1 C2 B2;F3',
    'lastMove':
        'C4 B4;C3 D3;F2 F1;B5 A5;F2 F1;A4 A3 A2;F3;A2 B2 B5 A5 A2;'
        'A2 G2 G3 A3 A2;B4 A4;D2 E2 F2;B5;D1 F1 F4 D4 D1;E1 D1 C1;E2 F2 F1;'
        'D1 E1 F1 G1;D4 D3 D2 D1;E2 E1 D1 C1;A3 G3 G4 A4 A3;D3 E3 E2 E1;'
        'E2 E1 D1 D2;B4 B5;C1;E1 E2 E3 F3;E3 E4 D4 C4;E4 F4 G4;D3 D4;'
        'C1 E1 E4 C4 C1;C4;F5',
    'withoutDiamond':
        'D3 D2;C1 D1 E1;A4 A3 A2 B2;A2 D2 D5 A5 A2;A5 B5 C5 C4;B4 B3 A3 A4;'
        'C1 C2 B2 B3;A4',
    'goalOrder':
        'D3 D2 C2;D3 C3 B3 B2;A3 D3 D5 A5 A3;B5 C5 C4 C3;C1 D1 D4 C4 C1;'
        'D1 F1 F6 D6 D1;D1 D2 E2 F2;F2;F1 F2 G2;A4 G4 G5 A5 A4',
    'reverseGoalOrder':
        'D3 D2 C2;D1 C1 C2;A2 D2 D4 A4 A2;A2 D2 D4 A4 A2;A2 D2 D5 A5 A2;'
        'D3 D4 D5 E5;E5;C3 D3 D4 C4;C5',
    'reprise':
        'B5 C5 D5 E5;E5;D5 C5 B5;D1 G1 G2 D2 D1;D4;F2 G2;D2 G2 G3 D3 D2;'
        'E1 F1 F2;F2 G2;A4 A5 B5 B4;A4 E4 E5 A5 A4;B2 E2 E4 B4 B2;G1 F1;'
        'D1 G1 G3 D3 D1',
  },
  '042': {
    'clear':
        'D1 E1 E6 D6 D1;B4;C5;B2 A2;A1 E1 E5 A5 A1;A1 E1 E3 A3 A1;C7;'
        'C1 E1 E6 C6 C1;A1 B1 B2 A2;A2',
    'alternate':
        'E3 E2 D2;B4;D7 D6 D5 E5;E4;D1 E1 E6 D6 D1;B1 C1 D1 E1;E2 D2;E2;E2 D2;'
        'B2 E2 E5 B5 B2;A1 E1 E5 A5 A1;A1 D1 D5 A5 A1;A2 D2 D5 A5 A2',
    'recovery':
        'D1 E1 E6 D6 D1;B4;C5;B2 A2;A1 E1 E5 A5 A1;A1 E1 E3 A3 A1;C7;'
        'C1 E1 E6 C6 C1;A1 B1 B2 A2;A2',
    'loss':
        'E6 D6 D7;E2 E1 D1 D2;D3 D2;C1 D1;D4 E4 E3;B2 B3;E4 D4;D2 E2;F4 F5;'
        'F5 F6;E1 E2;D1 E1;E5;E2 E1;D1 E1;E3 E4;D2 D1;E3 E2;E1 D1;E3 E2 D2;'
        'E1 E2;E2 E1;D5 E5;E1 D1;B5 D5 D7 B7 B5;D2 D1;D1 E1 E2;E1 D1;E2 D2',
    'lastMove':
        'D1 E1 E6 D6 D1;C3 B3;F3 E3;D6 D7;D2;D1 E1 E5 D5 D1;B2 B1 C1;B1 B2 C2;'
        'F4 F3;B2 C2 C3;D1 C1 C2 B2;D1 D2 C2 B2;D2 D3 C3;E3 D3;E5;A5 B5 B4;'
        'C2 D2 D3 E3;B1 D1 D7 B7 B1;D5 D6 C6;D3 D4 D5 C5;D1 C1;D3 E3;A1 A2;'
        'E2 D2 D1 E1;D2 C2;D2 D1;C6;C1 B1 B2 B3;C3',
    'withoutDiamond':
        'D1 E1 E6 D6 D1;B4;C5;B2 A2;A1 E1 E5 A5 A1;A1 E1 E3 A3 A1;C7;'
        'C1 E1 E6 C6 C1;A1 B1 B2 A2;A2',
    'goalOrder':
        'D1 E1 E6 D6 D1;B4;B5 D5 D7 B7 B5;B1 C1;B1 C1;B1 C1;E6 E5 D5 C5;'
        'E1 D1 C1;B1;C5;A1 B1 B2 A2;B1 E1 E7 B7 B1;A2;C1;C3',
    'reverseGoalOrder':
        'D1 E1 E6 D6 D1;B4;B5 D5 D7 B7 B5;E4 E5 D5 C5;D1 E1 E7 D7 D1;E4;E2;D6;'
        'A1 B1 B2 A2;A2;C1 D1 D7 C7 C1;B1 C1 C5 B5 B1;A1;A3 E3 E5 A5 A3;D3;'
        'A1 D1 D3 A3 A1;A1 D1 D3 A3 A1;E1',
  },
  '043': {
    'clear':
        'B2 G2 G6 B6 B2;F1 F2 G2 G3;A3 D3 D6 A6 A3;A3 A4 B4 B5 B6;B4 B5;'
        'A1 C1 C6 A6 A1;A3 D3 D6 A6 A3;C5 D5 E5 E6 D6;E4 G4 G7 E7 E4',
    'alternate':
        'D6 E6 F6 G6 H6;H6;B2 G2 G6 B6 B2;A3 D3 D6 A6 A3;A2 D2 D5 A5 A2;'
        'A2 D2 D5 A5 A2;A4 D4 D5 A5 A4;B3 B4;B3 B2;C2 C1 B1 B2 B3;'
        'B2 E2 E4 B4 B2',
    'recovery':
        'B2 G2 G6 B6 B2;F1 F2 G2 G3;A3 D3 D6 A6 A3;A3 A4 B4 B5 B6;B4 B5;'
        'A1 C1 C6 A6 A1;A3 D3 D6 A6 A3;C5 D5 E5 E6 D6;E4 G4 G7 E7 E4',
    'loss':
        'D6 E6;F2 G2;G4 G3;H1 H2 G2;F6 G6 G7;B1 A1;B4 B5;A2 A1;C6 B6;H1 G1;'
        'G1 G2 H2;D5 F5 F7 D7 D5;G4;D4 D5;G2 G1 H1;A6 A5;G4 F4;E6 E5;F7 G7;'
        'D4 D3;B5 A5;F2 F1;A4 A3 A2;E5 E6;E5 E4;B1 B2 B3;A2 A1;A4 A3 B3;'
        'E5 D5 D4 C4;E5 E4 E3 D3;B2 B3 C3 D3',
    'lastMove':
        'C5;E5 F5 F4;A1 B1;C2 B2 A2;G4 G5;B1 C1;C1 B1 A1;B1 C1;D3 D2;A1 B1;'
        'G1 F1;C2;A1 B1 B2;B1 C1;E6 F6;F1 F2 E2;F2 F1;B2 C2 C5 B5 B2;D6 E6;'
        'C4 D4 D3 D2;H2 H1;A6 A5;F1 F2;D6 D7 C7;C1 C2 D2 E2;E2 E3 E4 E5;'
        'D4 C4 C3;E6 E5 D5 D4 C4;C5;C6 D6 D5 C5 C4;B6',
    'withoutDiamond':
        'B2 G2 G6 B6 B2;F1 F2 G2 G3;A3 D3 D6 A6 A3;A3 A4 B4 B5 B6;B4 B5;'
        'A1 C1 C6 A6 A1;A3 D3 D6 A6 A3;C5 D5 E5 E6 D6;E4 G4 G7 E7 E4',
    'goalOrder':
        'B2 G2 G6 B6 B2;F1 F2 G2 G3;A3 D3 D6 A6 A3;A3 A4 B4 B5 B6;B4 B5;'
        'A1 C1 C6 A6 A1;A3 D3 D6 A6 A3;C5 D5 E5 E6 D6;E4 G4 G7 E7 E4',
    'reverseGoalOrder':
        'B2 G2 G6 B6 B2;F1 F2 G2 G3;C3 G3 G6 C6 C3;E6 E5 E4 E3 E2;'
        'E5 F5 F7 E7 E5;G6 F6 F5 G5 G4;D2 F2 F5 D5 D2;G6;B2 E2 E4 B4 B2;F4',
    'reprise':
        'D6 E6 F6 G6 H6;H6;B2 G2 G6 B6 B2;A3 D3 D6 A6 A3;A2 D2 D5 A5 A2;'
        'A2 D2 D5 A5 A2;A4 D4 D5 A5 A4;B3 B4;B3 B2;C2 C1 B1 B2 B3;'
        'B2 E2 E4 B4 B2',
  },
  '044': {
    'clear':
        'E5 D5 D4;B1 C1;C1 B1;D5 D4 D3 E3;E3;B6;D1 C1 B1 B2;B1 D1 D6 B6 B1;'
        'A6 A5 B5 B6;B6;A2 D2 D6 A6 A2',
    'alternate':
        'D4 D3 C3 B3;C1 B1;C5;B1 B2;C2 C1 B1;C2 C1 B1;D3 C3;C1 C2 C3 B3;'
        'A2 F2 F5 A5 A2;F1 F2 E2;E1 F1 F4 E4 E1;D3 D2;C5;A3 A4 A5;F3 F2;D6 D5;'
        'B2 B1;A2 B2 B1;C1 D1 D3 C3 C1;D1 D2;B2 C2 D2 D1;E6 E7;E4 E3 E2;E5 E4;'
        'D1 E1 E2 E3;D1 E1;D7;E3 F3 F6 E6 E3;E3 E2 E1 F1;E2 E3 E4;'
        'D1 E1 E7 D7 D1;F5;B1 C1 D1 E1;A2 C2 C5 A5 A2;C1 F1 F3 C3 C1',
    'recovery':
        'E5 D5 D4;B1 C1;C1 B1;D5 D4 D3 E3;E3;B6;D1 C1 B1 B2;B1 D1 D6 B6 B1;'
        'A6 A5 B5 B6;B6;A2 D2 D6 A6 A2',
    'loss':
        'A5 A4 A3;F3 E3;F3 F4;A3 A4;E1 E2;C2 D2 E2;C2 C1;E7 E6 F6;E2 E3 E4 F4;'
        'F3 F2;E7;A2 A3;D3;C3 B3;E6 E5;C3 B3;E5 F5;A5 A6;F1 E1;B5 B6 B7 A7;'
        'D6 D7;C2 B2;B2 A2 A3;C1 B1;F1 E1;E2 D2;D1 E1 E2;E2 F2;F2 F1;A2;B7;'
        'E2 E1;B3 B2;E1 E2;E3 E2',
    'lastMove':
        'D4 D3 C3 B3;C1 B1;C5;B1 B2;C2 C1 B1;C2 C1 B1;D3 C3;C1 C2 C3 B3;'
        'A2 F2 F5 A5 A2;F1 F2 E2;E1 F1 F4 E4 E1;D3 D2;C5;A3 A4 A5;F3 F2;D6 D5;'
        'B2 B1;A2 B2 B1;C1 D1 D3 C3 C1;D1 D2;B2 C2 D2 D1;E6 E7;E4 E3 E2;E5 E4;'
        'D1 E1 E2 E3;D1 E1;D7;E3 F3 F6 E6 E3;E3 E2 E1 F1;E2 E3 E4;'
        'D1 E1 E7 D7 D1;F5;B1 C1 D1 E1;A2 C2 C5 A5 A2;C1 F1 F3 C3 C1',
    'withoutDiamond':
        'E5 D5 D4;B1 C1;C1 B1;D5 D4 D3 E3;E3;B6;D1 C1 B1 B2;B1 D1 D6 B6 B1;'
        'A6 A5 B5 B6;B6;A2 D2 D6 A6 A2',
    'goalOrder':
        'E5 D5 D4;C1 B1;B1 C1;D5 D4 D3 E3;E3;D2 F4 D6 B4 D2;C1 B1 B2;'
        'C1 D1 D2 C2;C2;B6;B5;B1 D1 D6 B6 B1;C5;A3 D3 D6 A6 A3;A4',
    'reverseGoalOrder':
        'E5 D5 D4;D5 D4 D3 E3;C1 B1;E3;D1 E1;D1 D2 D3 D4;F1 E1;D4;C1 C2;B6;'
        'A2 B2 B3;C1 B1;C1 B1;B1 E1 E6 B6 B1',
    'withFool':
        'D4 D3 C3 B3;C1 B1;C5;B1 B2;C2 C1 B1;C2 C1 B1;D3 C3;C1 C2 C3 B3;'
        'A2 F2 F5 A5 A2;F1 F2 E2;E1 F1 F4 E4 E1;D3 D2;C5;A3 A4 A5;F3 F2;D6 D5;'
        'B2 B1;A2 B2 B1;C1 D1 D3 C3 C1;D1 D2;B2 C2 D2 D1;E6 E7;E4 E3 E2;E5 E4;'
        'D1 E1 E2 E3;D1 E1;D7;E3 F3 F6 E6 E3;E3 E2 E1 F1;E2 E3 E4;'
        'D1 E1 E7 D7 D1;F5;B1 C1 D1 E1;A2 C2 C5 A5 A2;C1 F1 F3 C3 C1',
    'withoutFool':
        'E5 D5 D4;B1 C1;C1 B1;D5 D4 D3 E3;E3;B6;D1 C1 B1 B2;B1 D1 D6 B6 B1;'
        'A6 A5 B5 B6;B6;A2 D2 D6 A6 A2',
  },
  '045': {
    'clear':
        'B4 C4;A4 E4 E7 A7 A4;E5 D5 C5 B5;B1 G1 G5 B5 B1;B1 E1 E6 B6 B1;'
        'B2 G2 G5 B5 B2',
    'alternate':
        'E4;A4 E4 E7 A7 A4;D5;A4 D4 D7 A7 A4;B1;B3 A3 A4 A5;A3;B1 D1 D3 B3 B1;'
        'B1 G1 G3 B3 B1;E1 G1 G4 E4 E1;D1 G1 G2 D2 D1',
    'recovery':
        'B4 C4;A4 E4 E7 A7 A4;B5 C5 D5 E5;D7;B2 E2 E4 B4 B2;C2;C3 E3 E7 C7 C3;'
        'A3 D3 D6 A6 A3',
    'loss':
        'D6 E6;C5 B5;A6 A7;C1 E1 E2 C2 C1;D5 D4;B6 B5;A7 A6;B1 B2 C2 C1;'
        'G2 G3 F3 E3;D4 D5 D6;C5 C6;A6 A5 A4 B4;A6 A5 A4;F2 F1;E1 F1 G1;'
        'E1 F1 G1;A6 A7;A4 A5;C4 D4;B5 B6;F1 F2 G2;D5 D4;E2 E1 F1;E2 E1;C1 C2;'
        'E2 E1 F1;A6;E1 E2',
    'lastMove':
        'B4 C4;C5 B5;D1 E1;C6 B6 B5;C2;F4 E4 D4 D5;D1 C1;D5;C4 C3;D2;B2 B1 C1;'
        'E1 G1 G2 E2 E1;B1 C1;D6 D5;D3 D2 D1;F2;C2;B2 B1 C1 C2;D2 D1;D5 D6;'
        'A6 A5;A4 A3;C2;B2 B3;D2 D3;A3 B3 B2;E5;A4',
    'withoutDiamond':
        'B4 C4;A4 E4 E7 A7 A4;E5 D5 C5 B5;B1 G1 G5 B5 B1;B1 E1 E6 B6 B1;'
        'B2 G2 G5 B5 B2',
    'goalOrder':
        'B4 C4;A4 E4 E7 A7 A4;E5 D5 C5 B5;B1 G1 G5 B5 B1;B1 E1 E6 B6 B1;'
        'B2 G2 G5 B5 B2',
    'reverseGoalOrder':
        'B4 C4;A4 E4 E7 A7 A4;B5 C5 D5 E5;C1 D1;D7;B2 E2 E4 B4 B2;C2;'
        'A3 D3 D6 A6 A3',
  },
  '046': {
    'clear':
        'D3;F2 F6 D6 D2 F2;E2;G4 A4 A2 G2 G4;A2 G2 G5 A5 A2;A2 C2 C6 A6 A2;'
        'A2 D2 D4 A4 A2',
    'alternate':
        'D3;G4 D4 D2 G2 G4;C4 B4 B3;A6 A5 B5;F1 G1;B5;F5 E5 E6;E2 E1;A2 B2;'
        'D4 D3 D2;C1 D1;E5;F3 F6 A6 A3 F3;B5 C5;C1 E1 E6 C6 C1;B6 B5;A6;A2 A3;'
        'A2 A3',
    'recovery':
        'D3;F2 F6 D6 D2 F2;E2;G4 A4 A2 G2 G4;A2 G2 G5 A5 A2;A2 C2 C6 A6 A2;'
        'A2 D2 D4 A4 A2',
    'loss':
        'D3;C2 B2 B3;E3 D3 D2;D5 E5;D6 E6 F6;G3 G2 G1;G2 F2 E2;E5 D5 C5 B5;'
        'B1 C1 C2 C3;B4 A4;C3 C2;E1 F1;D4 D3;B3 D3 D4 B4 B3;B5;A3 A4;A4 A5;'
        'B5 B4;C2 B2;D1 E1;A6 A5;B3 B2;G1;A5 A6 B6',
    'lastMove':
        'D3;F2 F6 D6 D2 F2;F1 F2 G2;D4 D5 D6 C6;A4 B4;D3 E3 E5 D5 D3;F1 F2 E2;'
        'D2 C2 B2;E2 E3 E4;F3 F2;C6 B6;D2 D1;B1 D1 D2 B2 B1;B2 B1;'
        'D2 F2 F4 D4 D2;F1 F2;D4;E6 D6;G2 F2 E2;E4 E3 E2 E1;C2 C3;'
        'D1 G1 G5 D5 D1;A5 A6;B6',
    'withoutDiamond':
        'D3;F2 F6 D6 D2 F2;E2;G4 A4 A2 G2 G4;A2 G2 G5 A5 A2;A2 C2 C6 A6 A2;'
        'A2 D2 D4 A4 A2',
    'goalOrder':
        'D3;F2 F6 D6 D2 F2;F1 F2 G2;C4 B4 B3;E1 G3 E5 C3 E1;D2 G2 G5 D5 D2;'
        'G1 G2 G3;D4 D3 C3;C3;C3 C2;F1 G1;G1 F1',
    'reverseGoalOrder':
        'D3;F2 F6 D6 D2 F2;F1 F2 G2;C4 B4 B3;A6 A5 B5;B2 A2 A3;B5;B3 B2 B1 C1;'
        'B3 B2 B1;B1 D1 D5 B5 B1',
    'otherFiring':
        'D3;F2 F6 D6 D2 F2;E2;G4 A4 A2 G2 G4;A2 G2 G5 A5 A2;A2 C2 C6 A6 A2;'
        'A2 D2 D4 A4 A2',
    'withMagician':
        'D3;G4 D4 D2 G2 G4;C4 B4 B3;A6 A5 B5;F1 G1;B5;F5 E5 E6;E2 E1;A2 B2;'
        'D4 D3 D2;C1 D1;E5;F3 F6 A6 A3 F3;B5 C5;C1 E1 E6 C6 C1;B6 B5;A6;A2 A3;'
        'A2 A3',
    'withoutMagician':
        'D3;F2 F6 D6 D2 F2;F1 F2 G2;D1;B1 E1 E3 B3 B1;B2 E2 E4 B4 B2;'
        'B4 B3 C3 C2;B2 B1',
  },
  '047': {
    'clear':
        'D5;C1 D1;D2 C2 C1;A2 D2 D3 A3 A2;A1 C1 C5 A5 A1;B1 C1 C7 B7 B1;'
        'A1 D1 D4 A4 A1;A2 F2 F3 A3 A2',
    'alternate':
        'B5 C5;B1 C1;D5;A2 F2 F3 A3 A2;A1 E1 E3 A3 A1;C1 B1 B2 C2;A3 B3 B4;B4;'
        'B2 B1 A1;A1',
    'recovery':
        'B5 C5;B1 C1;D5;A2 F2 F3 A3 A2;A1 E1 E3 A3 A1;C1 B1 B2 C2;A3 B3 B4;B4;'
        'B2 B1 A1;A1',
    'loss':
        'C6 C7;D2 E2 E3;D1 E1 E2;C2 C1;F2 F3;A3 A2 B2;B6 C6;B7 B6 B5;E2;'
        'D6 E6 E7 D7;F2 F3;D6 E6 E5;B5 A5 A4 B4;C1 C2;A2 A3 B3 B2;D2 D3 C3 C2;'
        'B3 B2;A6 B6;C3;D3 D2;B2 C2 C1;D3 D2;D3 C3 C2;E3 E2;A1 A2;B1 B2;D3 D2;'
        'B2 B1;A4 A3;F2 E2;B3 A3',
    'lastMove':
        'D3 C3;D1 C1;B5 C5;C2 C1 D1;B6 A6;A1 B1 C1;D5;B1 A1;A1 D1 D4 A4 A1;B3;'
        'B7 C7 C6 B6;A3 A4;B1 D1 D5 B5 B1;E5 D5 D4;A1 B1 C1;C2 C3 C4;'
        'D4 D3 D2 D1;C4 C5 B5;E7 E6;C4 D4;D2 C2;E2 E3;D2 D1 E1 E2;C5 C4;F6 F7;'
        'C1 C2 B2 B1;C2 C1 D1 D2;B1 A1;A2;C3;B5',
    'withoutDiamond':
        'D5;C1 D1;D2 C2 C1;A2 D2 D3 A3 A2;A1 C1 C5 A5 A1;B1 C1 C7 B7 B1;'
        'A1 D1 D4 A4 A1;A2 F2 F3 A3 A2',
    'goalOrder':
        'D5;D1 C1;D2 D1 C1;C1;A2 F2 F3 A3 A2;A1 C1 C4 A4 A1;B3;B3;B1 A1 A2;'
        'C1 D1 D2 C2 C1;B2 C2 C7 B7 B2;C4;A2 D2 D3 A3 A2;A2 D2 D5 A5 A2;B5;C5;'
        'B7;A1 D1 D2 A2 A1;A5 A4 B4 B5;A3 D3 D4 A4 A3',
    'reverseGoalOrder':
        'D5;A2 A3 B3;D1 C1;B3;B2 C2 C7 B7 B2;C3 C2 C1;B4 B5;B2 B1;'
        'B1 C1 C4 B4 B1;C1 C2;B3 B4;B1 B2;B2 B1',
    'withMagician':
        'D5;A2 A3 B3;C1 D1;D1;C2 B2 B1;C1 D1;B4;B1 D1 D6 B6 B1;B6 C6 D6 D7;'
        'B1 D1 D6 B6 B1;C3 B3 B2;B1 C1 C7 B7 B1',
    'withoutMagician':
        'D5;C1 D1;D2 C2 C1;A2 D2 D3 A3 A2;A1 C1 C5 A5 A1;B1 C1 C7 B7 B1;'
        'A1 D1 D4 A4 A1;A2 F2 F3 A3 A2',
  },
  '048': {
    'clear':
        'E6;A5 E5 E7 A7 A5;A5 B5;B2 B3;A2 B2 B8 A8 A2;A2 H2 H7 A7 A2;'
        'D2 D1 C1 C2 B2;C2',
    'alternate':
        'C4;C1 C2 B2;A7 A6;B2 C2;B4 A4;E6;F2 F3 E3;F1 E1;A5 B5 B6;F2 F3;A3;'
        'B3 B4;B6 C6;B5 B4;H7 G7 G6;D5 D6;G1 F1 F2 G2 G3;F6 G6;D2 D3;A2 A3;'
        'A6 A5 B5 C5;G3 F3 F2;F1 G1;A2 A3 B3 B4;A2 A3;A4 A5;A5 A4;D2 D3;H5 H4;'
        'A5 A6;A5 B5 B4;D8 C8;A2 A3 B3 B2;E1 H1 H3 E3 E1;C1 F1 F7 C7 C1;G4',
    'recovery':
        'E6;A5 E5 E7 A7 A5;A5 B5;B2 B3;A2 B2 B8 A8 A2;A2 H2 H7 A7 A2;'
        'D2 D1 C1 C2 B2;C2',
    'loss':
        'F4 G4;C6 B6 B5;G3 F3;B8 A8;E5 D5 D6 D7;F5 G5 H5;F3 F4;F7 G7;G3 H3;'
        'H6 H5;C6 C7;D5 D6;G1 G2 H2;H5 G5;A8 A7;A3;B4 A4;D3 E3 F3;H3 H2;B4;'
        'A6 B6;C6 B6 B7;E5 D5;E3 D3;A5 B5 B4;G5 F5;D2 D3;F1 F2;B5;A3 A4 B4;'
        'B5 B4 B3 B2;F1 H1 H2 F2 F1;H3 H2 H1;H3 H2;A3 A4 A5;A4 A3',
    'lastMove':
        'C4;C1 C2 B2;A7 A6;B2 C2;B4 A4;E6;F2 F3 E3;F1 E1;A5 B5 B6;F2 F3;A3;'
        'B3 B4;B6 C6;B5 B4;H7 G7 G6;D5 D6;G1 F1 F2 G2 G3;F6 G6;D2 D3;A2 A3;'
        'A6 A5 B5 C5;G3 F3 F2;F1 G1;A2 A3 B3 B4;A2 A3;A4 A5;A5 A4;D2 D3;H5 H4;'
        'A5 A6;A5 B5 B4;D8 C8;A2 A3 B3 B2;E1 H1 H3 E3 E1;C1 F1 F7 C7 C1;G4',
    'withoutDiamond':
        'E6;A5 E5 E7 A7 A5;A5 B5;B2 B3;A2 B2 B8 A8 A2;A2 H2 H7 A7 A2;'
        'D2 D1 C1 C2 B2;C2',
    'goalOrder':
        'E6;A5 E5 E7 A7 A5;B4;B2;C1 H1 H7 C7 C1;A3 H3 H7 A7 A3;G2 F2 F3;'
        'H7 H6 H5 G5 G6;E5 H5 H7 E7 E5',
    'reverseGoalOrder':
        'E6;A5 E5 E7 A7 A5;E3 E2 E1 D1 C1;C1;C1 H1 H7 C7 C1;E6 H6 H7 E7 E6;'
        'D1 E1 F1;E1 H1 H3 E3 E1;F2 H2 H5 F5 F2;G4',
    'withMagician':
        'E6;G2;G3 F3 F2 E2;D5 D8 A8 A5 D5;C5 C6 B6 A6;A2 B2;C1 D1;'
        'A4 A5 A6 B6 B5;A2 B2 B7 A7 A2',
    'withoutMagician':
        'E6;A5 E5 E7 A7 A5;A5 B5;B2 B3;A2 B2 B8 A8 A2;A2 H2 H7 A7 A2;'
        'D2 D1 C1 C2 B2;C2',
  },
  '049': {
    'clear': 'B5 C5 C4 D4;B5;A2 F2 F6 A6 A2;A2 D2 D6 A6 A2;D3;D1 G1 G4 D4 D1',
    'alternate':
        'B4;D4 C4 C5 B5;C3 G3 G6 C6 C3;A4 B4 C4 C3;A2 E2 E6 A6 A2;B4 B3 C3 C4;'
        'A3 D3 D4 A4 A3;A3 G3 G5 A5 A3',
    'recovery':
        'D4 C4 C5 B5;B5;A2 F2 F6 A6 A2;A2 D2 D6 A6 A2;A4 A5 A6 A7;A7;D3',
    'loss':
        'D4 C4 C5 B5;B1 C1;B5;F3 E3;C1;C5 C4 B4 B3;B4;A2 D2 D7 A7 A2;'
        'A4 A5 A6 B6;A2 D2 D6 A6 A2;A2 D2 D6 A6 A2;A2 D2 D6 A6 A2;'
        'A3 D3 D6 A6 A3;A2 D2 D6 A6 A2;B1 F1 F6 B6 B1',
    'lastMove':
        'B5 C5 C4 D4;B5;A2 F2 F6 A6 A2;B5 A5;D2 D1;A7;C2 B2 A2;A5 A4 A3;'
        'A7 A6 B6;B3 B2 A2 A3;D1;C1 E1 E3 C3 C1;A4 D4 D6 A6 A4;A2 D2 D3 A3 A2;'
        'A6',
    'withoutDiamond':
        'B5 C5 C4 D4;B5;A2 F2 F6 A6 A2;A2 D2 D6 A6 A2;D3;D1 G1 G4 D4 D1',
    'goalOrder':
        'D3;B4;B5 C5 C4;B1 C1 C2;B1 F1 F6 B6 B1;E6;D4 D5 C5 C4;E5;C4 B4 B5 B6;'
        'B2 F2 F7 B7 B2',
    'reverseGoalOrder':
        'D4 C4 C5 B5;B5;A2 F2 F6 A6 A2;A2 D2 D6 A6 A2;A4 A5 A6 A7;A7;D3',
    'withMagician':
        'D4 C4 C5 B5;B5;C2;A2 F2 F7 A7 A2;A5 B5;A2 D2 D6 A6 A2;E4 E3 F3 F2;'
        'D1 G4 D7 A4 D1;F4;B3;C4 F4 F7 C7 C4;D5',
    'withoutMagician':
        'B5 C5 C4 D4;B5;A2 F2 F6 A6 A2;A2 D2 D6 A6 A2;D3;D1 G1 G4 D4 D1',
  },
  '050': {
    'clear':
        'B6;E5;C4 E6 C8 A6 C4;A5 D5 D7 A7 A5;A2 G2 G7 A7 A2;B8 A8 A7 A6 B6;B7',
    'alternate':
        'B3 C3 C4;B6;D1;C1 C2 B2 A2;A2 G2 G7 A7 A2;C3 D3 D2 D1 E1;E1;'
        'A3 F3 F7 A7 A3',
    'recovery':
        'B6;E5;C4 E6 C8 A6 C4;A5 D5 D7 A7 A5;A2 G2 G7 A7 A2;B8 A8 A7 A6 B6;B7',
    'loss':
        'B8 C8;E8 F8 G8;H2 H3 H4;C4 B4;A4 A3;F8;E1 E2;B4 C4;F7 G7;B2 B3;'
        'F8 G8 H8;F1 E1 E2;F8 E8;E8 F8;G2 H2 H3 G3;B2 B3;F2 E2;B2 A2;A2 A3;'
        'G3 G4;B6 A6;E1;H6 H5;D1 D2 C2;G6;H4 G4 G3 G2;H7 H6 G6;G2 H2;'
        'B3 C3 C4 B4;D1 D2;G2 G3;G2 F2;H7 G7;D1 D2 C2 C1;D2 D3 C3;E2',
    'lastMove':
        'B6;B7 C7 C6;C3 C2;C1 C2;A2 G2 G7 A7 A2;F2 F3 F4;H4 H3;G5 H5;C6 C7 B7;'
        'C3 C2 D2;A2 A3 A4;B2 B3;G4 F4;E2 E3 F3 F2;F2 G2 G3;B2 B3;D6 D5;'
        'E1 F1 F2;D6 C6 B6 B5;G4 F4;B2 B3 B4;G3 G2 F2 E2;G3 F3 E3;F2 G2 G3 G4;'
        'A2 G2 G7 A7 A2;B7 C7 C8 B8 B7;C4 B4 B5 C5;E1 E2 F2 F1;D2 D1 E1;C7 C8;'
        'A5 B5 B4;F4 G4 G3;B5 C5 D5;C2 B2 B3 B4 B5;F3 H3 H6 F6 F3;'
        'A2 F2 F7 A7 A2',
    'withoutDiamond':
        'B6;E5;C7 C6 C5 B5;B2 C2 C7 B7 B2;A2 G2 G7 A7 A2;B4 A4 A3 B3 B2;'
        'A2 C2 C8 A8 A2',
    'goalOrder':
        'B6;B7 C7 C6;C3 C2 B2;E6;C1 F1 F5 C5 C1;E2 E3 D3 C3 B3;B3;'
        'A2 G2 G7 A7 A2',
    'reverseGoalOrder':
        'B6;E5;C7 C6 C5 B5;B2 C2 C7 B7 B2;A2 G2 G7 A7 A2;A5 A4 A3 B3 B2;B3;'
        'A2 B2 B8 A8 A2',
    'withMagician':
        'B3 C3 C4;B6;D1;C1 C2 B2 A2;A2 G2 G7 A7 A2;C3 D3 D2 D1 E1;E1;'
        'A3 F3 F7 A7 A3',
    'withoutMagician':
        'B6;E5;C4 E6 C8 A6 C4;A5 D5 D7 A7 A5;A2 G2 G7 A7 A2;B8 A8 A7 A6 B6;B7',
  },
};
