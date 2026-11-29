const marksReplays =
    <String, ({String clear, String alternate, String recover, String loss})>{
      '001': (
        clear:
            'RANK F2 F1/E6 E5 E4/B4 C4 E4/D1 F1 F3 D3 D1/C1 D1 D3 C3 C1/'
            'B4 C4 C2 D2 E2 E3 E4/F2 F3 F4 F6 E6 E5 E4/E1 F1 F2 E2 E3 E4/'
            'F5 F4 F2 E2 E3 E4/F4 F3 F1 E1 E2 E4/F1 E1 E2 E4/B1 F1 F5 B5 B1/'
            'B4 B3 B2 B1 E1 E3 E4/B5 B4 B2 B1 E1 E2 E4/B3 B2 C2 C4 D4 E4',
        alternate:
            'RANK F2 F1/E6 E5 E4/B4 C4 E4/D1 F1 F3 D3 D1/C1 D1 D3 C3 C1/'
            'F4 F3 E3 B3 B4 C4 E4/F4 F3 F2 F1 E1 E3 E4/F1 F2 F4 F6 E6 E5 E4/'
            'F4 F3 F1 E1 E2 E3 E4/F3 F2 F1 E1 E2 E3 E4/B1 B2 D2 E2 E3 E4/'
            'D1 E1 E2 E4/A3 F3 F6 A6 A3/A4 A3 A2 B2 E2 E3 E4/'
            'C1 B1 B2 B4 C4 D4 E4',
        recover:
            'RANK F2 F1/E6 E5 E4/B4 C4 E4/D1 F1 F3 D3 D1/C1 D1 D3 C3 C1/'
            'RANK B1 A1/D2 E2 E3 B3 B4 C4 E4/F2 F3 F4 F6 E6 E5 E4/'
            'B2 B3 C3 C1 E1 E2 E4/A1 E1 E5 A5 A1/C5 B5 A5 A4 B4 D4 E4/'
            'D3 D2 D1 E1 E2 E3 E4/A2 B2 B3 C3 C4 D4 E4/E5 D5 D3 D2 E2 E3 E4/'
            'C2 C3 D3 D2 E2 E3 E4',
        loss:
            'RANK F2 F1/E6 E5 E4/B4 C4 E4/D1 F1 F3 D3 D1/C1 D1 D3 C3 C1/'
            'A1 B1 B2 A2 A1/A1 D1 D2 A2 A1/A1 B1 B2 A2 A1/A1 D1 D2 A2 A1/'
            'A1 F1 F5 A5 A1/B1 C1 C2 B2 B1/B1 E1 E3 B3 B1/C1 F1 F4 C4 C1/'
            'C1 F1 F2 C2 C1/E1 F1 F3 E3 E1/A1 F1 F2 A2 A1/E1 F1 F3 E3 E1/'
            'D1 E1 E2 D2 D1/A1 B1 B5 A5 A1/B1 D1 D4 B4 B1/A1 D1 D2 A2 A1/'
            'C1 D1 D2 C2 C1/B1 C1 C2 B2 B1/C1 D1 D2 C2 C1',
      ),
      '002': (
        clear:
            'A3 B3 D3/A2 D2 D4 A4 A2/A1 A2 B2 B1 D1 D2 D3/A1 D1 D5 A5 A1/'
            'D5 E5 E4 E1 D1 D2 D3/D1 D2 D3/A5 D5 D6 A6 A5/B2 E2 E6 B6 B2/'
            'B3 B4 C4 C5 D5 D4 D3/B6 B5 B1 D1 D2 D3/E3 E4 E6 D6 D5 D3/'
            'A3 B3 B2 B1 D1 D2 D3',
        alternate:
            'A3 B3 D3/A2 D2 D4 A4 A2/A1 A2 B2 B1 D1 D2 D3/B2 E2 E6 B6 B2/'
            'D1 E1 E4 E6 D6 D4 D3/B5 B3 B1 C1 D1 D2 D3/C1 D1 D2 D3/D1 D2 D3/'
            'D2 D1 C1 B1 B3/C1 B1 B2 A2 A3 B3 D3/A1 E1 E4 A4 A1/'
            'C5 C4 C2 C1 D1 D2 D3/C1 D1 D2 D3/A2 E2 E4 A4 A2/C2 C1 D1 D2 D3',
        recover:
            'A3 B3 D3/A2 D2 D4 A4 A2/A3 A2 B2 D2/E1 D1 D2 D3/D1 D2 D3/'
            'E5 E4 C4 C6 B6/A3 B3 D3/B2 E2 E5 B5 B2/C2 C1 D1 D2 D3/D5 D4 D3/'
            'B1 C1 D1 D2 D3/C1 C4 E4 E6 D6 A6/D5 D4 D3/B4 B5 C5 C2 D2 D5/'
            'B3 B2 C2 C1 D1 D2 D3/A3 B3 D3/B1 E1 E5 B5 B1/E4 E5 D5 D4 D3/'
            'B3 B2 B1 D1 D2 D3',
        loss:
            'A3 B3 D3/A2 D2 D4 A4 A2/A1 B1 B2 A2 A1/B1 C1 C2 B2 B1/'
            'A1 D1 D5 A5 A1/B1 D1 D2 B2 B1/A1 B1 B4 A4 A1/B1 E1 E4 B4 B1/'
            'A1 C1 C2 A2 A1/A1 B1 B2 A2 A1/B1 D1 D2 B2 B1/B1 E1 E2 B2 B1/'
            'A2 E2 E4 A4 A2/A1 D1 D2 A2 A1/B1 C1 C2 B2 B1/D1 E1 E2 D2 D1/'
            'A1 D1 D2 A2 A1/A1 B1 B2 A2 A1/B1 C1 C2 B2 B1/A1 E1 E5 A5 A1/'
            'A1 C1 C2 A2 A1/D1 E1 E2 D2 D1/B1 D1 D2 B2 B1/A1 E1 E4 A4 A1',
      ),
      '003': (
        clear:
            'C1 D1 D3 D4 D5 C5 B5/F1 F2 E2 C2 B2 B3 B5/A2 F2 F5 A5 A2/'
            'A4 F4 F7 A7 A4/F4 F3 E3 E6 C6 B6/D5 C5 B5/A2 E2 E7 A7 A2/'
            'E2 E3 B3 B4 B5/B1 F1 F7 B7 B1/B7 B6 B5/A2 F2 F6 A6 A2/B2 B3 B5/'
            'B3 C3 C5 E5 E7 F7/F5 E5 C5 B5/B1 E1 E7 B7 B1/A2 D2 D7 A7 A2/'
            'B1 C1 C3 B3 B4 B5/B1 B2 B5/B2 F2 F7 B7 B2/B2 B3 B5',
        alternate:
            'A7 A6 C6 D6 D5 C5 B5/A3 B3 C3 D3 D5 C5 B5/B1 E1 E6 B6 B1/'
            'F2 F1 E1 B1 B2 B5/D5 C5 B5/A2 F2 F6 A6 A2/F5 E5 D5 B5/'
            'B3 E3 E7 B7 B3/E3 F3 F4 D4 C4 C5/B2 C2 C3 D3 D5 C5 B5/'
            'D4 D5 C5 C6 B6 B4/E5 D5 B5/E3 F3 F4 F5 E5 D5/E4 E5 D5 B5/'
            'C1 F1 F7 C7 C1/E5 D5 B5/A4 F4 F7 A7 A4/C2 C3 D3 D5 C5 B5',
        recover:
            'C6 C5 C3/F1 F2 E2 B2 B3 B5/B1 C1 C2 C5 C7 B7/A7 A6 C6 D6 D5 C5 B5/'
            'B2 B3 B5/A2 F2 F6 A6 A2/A3 A2 B2 B4 B5/A2 F2 F7 A7 A2/'
            'A2 E2 E7 A7 A2/F5 D5 B5/A3 E3 E6 A6 A3/D7 D5 C5 B5/A2 E2 E7 A7 A2/'
            'A4 C4 D4 E4 E5 C5 B5/C1 F1 F6 C6 C1/A3 B3 B4 B7 C7 C6/D7 D5 C5 B5/'
            'C1 E1 E5 C5 C1/E4 E5 D5 B5/A2 D2 D6 A6 A2/C3 B3 B4 B5',
        loss:
            'C1 D1 D3 C3 C1/B1 D1 D2 B2 B1/C1 E1 E2 C2 C1/B1 E1 E3 B3 B1/'
            'C1 F1 F2 C2 C1/B1 C1 C2 B2 B1/D1 E1 E2 D2 D1/B1 E1 E2 B2 B1/'
            'E1 F1 F2 E2 E1/D1 F1 F3 D3 D1/B1 E1 E2 B2 B1/B1 D1 D2 B2 B1/'
            'B1 C1 C2 B2 B1/E1 F1 F2 E2 E1/B1 F1 F2 B2 B1/C1 F1 F2 C2 C1/'
            'B1 E1 E7 B7 B1/B1 D1 D2 B2 B1/B1 E1 E2 B2 B1/C1 F1 F2 C2 C1/'
            'B1 F1 F3 B3 B1/B1 C1 C3 B3 B1/B1 D1 D3 B3 B1/C1 D1 D3 C3 C1',
      ),
      '004': (
        clear:
            'B1 B2 B4/C6 B6 B5 B4/C1 B1 B2 B4/E5 E4 D4 B4/B1 B2 B4/B1 B2 B4/'
            'D2 F2 F5 D5 D2/F3 F4 D4 B4/B1 E1 E2 B2 B1/C1 B1 B2 B4/C1 B1 B2 B4/'
            'B1 B2 B4',
        alternate:
            'E5 F5 F3 F1 B1 B2 B4/D2 C2 C6 B6 B5 B4/B1 B2 B4/B1 B2 B4/'
            'B2 A2 A4 A5 C5 C3/D4 C4 B4/C1 E1 E5 C5 C1/A2 A1 B1 D1 D4 C4 B4/'
            'C1 D1 E1 E4 C4 B4',
        recover:
            'RANK B2 C2/C6 B6 B5 B4/B6 B5 B4/B6 B5 B4/E5 E4 D4 B4/B6 B5 B4/'
            'B6 B5 B4/B1 B2 B4/B6 B5 B4/B1 B2 B4/B1 B2 B4/D4 F4 F6 D6 D4/'
            'F4 E4 D4 B4/E1 E4 D4 B4',
        loss:
            'A1 F1 F2 A2 A1/D2 E2 E6 D6 D2/C2 E2 E5 C5 C2/C2 F2 F5 C5 C2/'
            'E1 F1 F6 E6 E1/A4 F4 F6 A6 A4/C1 E1 E6 C6 C1/C1 F1 F4 C4 C1/'
            'C2 F2 F6 C6 C2/C1 F1 F4 C4 C1/C1 E1 E5 C5 C1/C1 D1 D6 C6 C1/'
            'C3 F3 F6 C6 C3/C1 F1 F6 C6 C1/A4 F4 F6 A6 A4/C2 F2 F6 C6 C2/'
            'C3 F3 F6 C6 C3/D2 F2 F6 D6 D2/B5 F5 F6 B6 B5/C1 E1 E5 C5 C1/'
            'E1 F1 F6 E6 E1/C1 F1 F4 C4 C1/C3 F3 F6 C6 C3/A5 F5 F6 A6 A5',
      ),
      '005': (
        clear:
            'B6 D6 E6 E5 E4 D4 C4/B5 B4 B3 B2 C2 C3 C4/D4 F4 F6 D6 D4/'
            'F2 F4 F5 E5 E4 D4 C4/A4 B4 C4/B1 C1 C5 B5 B1/C5 G5 G6 C6 C5/'
            'F4 G4 G1 E1 C1 C3 C4/E1 G1 G4 E4 E1/C2 F2 F4 E4 C4/C5 G5 G6 C6 C5/'
            'G5 G4 F4 C4',
        alternate:
            'B6 D6 E6 E5 E4 D4 C4/B5 B4 B3 B2 C2 C3 C4/A4 B4 C4/D4 F4 F6 D6 D4/'
            'E5 F5 F4 E4 C4/A4 F4 F6 A6 A4/A4 G4 G6 A6 A4/E2 E4 E6 C6 C5 C4/'
            'A1 C1 C6 A6 A1/A1 C1 C5 A5 A1/A6 B6 B4 B1 C1 C2 C4/'
            'A1 A2 B2 B1 C1 C2 C4',
        recover:
            'B3 B2 A2 A4 B4 B6/D6 E6 E5 E4 D4 C4/B5 B4 B3 B2 C2 C3 C4/'
            'A2 C2 C6 A6 A2/F1 F2 E2 E1 C1 C2 C4/A4 G4 G6 A6 A4/'
            'C1 F1 F2 F4 E4 C4/A4 F4 F6 A6 A4/G1 F1 E1 E4 D4 C4/E1 G1 G4 E4 E1/'
            'E2 E1 F1 F4 E4 C4/D4 F4 F6 D6 D4/E6 E5 F5 F4 E4 C4',
        loss:
            'B1 C1 C5 B5 B1/A1 C1 C5 A5 A1/B1 C1 C2 B2 B1/A1 B1 B4 A4 A1/'
            'B1 C1 C2 B2 B1/A2 C2 C3 A3 A2/A1 B1 B6 A6 A1/E2 G2 G3 E3 E2/'
            'E1 F1 F6 E6 E1/E1 F1 F4 E4 E1/E1 F1 F3 E3 E1/F1 G1 G2 F2 F1/'
            'E1 G1 G4 E4 E1/F1 G1 G6 F6 F1/E1 G1 G3 E3 E1/E1 F1 F3 E3 E1/'
            'E1 F1 F2 E2 E1/F1 G1 G3 F3 F1/E1 G1 G2 E2 E1/E1 G1 G5 E5 E1/'
            'E1 F1 F2 E2 E1/E1 F1 F4 E4 E1/A2 B2 B4 A4 A2/B1 C1 C5 B5 B1',
      ),
      '006': (
        clear:
            'A4 B4 C4/E4 D4 C4/A3 A4 B4 B3 C3 F3/G4 F4 F5 E5 E4 D4 C4/'
            'E5 E3 E2 C2 C3 C4/C1 B1 B2 C2 C3 C4/A2 A1 C1 E1 F1 F2 F3/'
            'A1 A2 A3 D3 E3 F3/A3 E3 F3/B2 H2 H4 B4 B2/G1 G4 F4 C4/'
            'F1 F2 G2 H2 H3 G3 F3/F1 F2 E2 E3 E4 D4 C4/H3 G3 F3/D3 E3 F3/'
            'E2 D2 D3 E3 F3/H3 G3 F3/B4 B5 B6 E6 G6 G5/G5 G4 G3 E3 E4 D4 C4/'
            'G1 G2 G3 H3 H4 E4 C4',
        alternate:
            'A4 B4 C4/E4 D4 C4/A6 A4 A3 B3 C3 F3/B1 A1 A4 B4 C4/A1 A2 C2 C3 C4/'
            'E5 E4 D4 D2 C2 C3 C4/E1 E2 C2 C3 D3 E3 F3/C6 D6 D3 E3 F3/'
            'D2 H2 H4 D4 D2/F1 F2 F3/C1 B1 B2 C2 C3 D3 F3/D2 C2 A2 A3 C3 E3 F3/'
            'H5 H3 H2 F2 C2 C3 C4/F1 E1 E2 D2 D3 E3 F3/G1 G2 G3 E3 E4 D4 C4/'
            'E1 E2 D2 D3 E3 F3/F2 E2 D2 A2 A3 D3 F3/A3 E3 E6 A6 A3/'
            'H1 G1 C1 C3 C4/H5 F5 E5 E4 D4 C4',
        recover:
            'A4 B4 C4/E4 D4 C4/C3 B3 A3 A4/G4 F4 F5 E5 E4 D4 C4/D2 C2 C3 C4/'
            'E1 E2 D2 C2 C3 C4/D2 C2 C3 C4/D6 C6 A6 A3 D3 F3/D2 C2 C3 C4/'
            'E3 D3 D2 C2 C3 C4/A4 B4 C4/E1 H1 H4 E4 E1/B1 C1 E1 F1 G1 G3/'
            'G1 G2 H2 H3 G3 F3/H4 G4 F4 D4 D3 E3 F3/B3 B2 C2 C5 G5 G6/'
            'H5 H3 G3 F3/C1 C2 D2 D3 E3 F3/B3 C3 C2 G2 G1 H1/'
            'E4 E2 D2 B2 B3 D3 F3/B1 C1 C2 D2 D3 E3 F3/B2 H2 H4 B4 B2/'
            'H2 H3 G3 F3/F4 E4 D4 D3 E3 F3',
        loss:
            'A4 B4 C4/E4 D4 C4/A1 B1 B2 A2 A1/G1 H1 H2 G2 G1/E1 H1 H2 E2 E1/'
            'F1 G1 G2 F2 F1/F1 H1 H2 F2 F1/E1 G1 G2 E2 E1/A1 B1 B5 A5 A1/'
            'A1 B1 B2 A2 A1/B1 C1 C2 B2 B1/B2 C2 C3 B3 B2/A1 B1 B2 A2 A1/'
            'A1 B1 B3 A3 A1/A1 C1 C5 A5 A1/A1 B1 B2 A2 A1/B1 C1 C6 B6 B1/'
            'A1 B1 B2 A2 A1/B2 E2 E3 B3 B2/E2 G2 G3 E3 E2/E1 F1 F4 E4 E1/'
            'E1 H1 H3 E3 E1/E1 H1 H4 E4 E1/E1 G1 G2 E2 E1',
      ),
      '007': (
        clear:
            'D3 D2 C2 C4 C5 D5 E5/B4 B6 E6 E4 E3 D3 C3/E1 F1 G1 G4 G5 F5 E5/'
            'F5 D5 B5 B1 C1 C2 C3/B1 C1 C2 D2 E2 E3 E5/A1 B1 C1 D1 E1 E3 E5/'
            'A2 A1 C1 G1 G3 D3 C3/C2 D2 D3 D4 B4 B3/D2 G2 G6 D6 D2/'
            'G2 G3 G4 G5 F5 E5/G1 F1 F2 G2 G5 F5 E5/G5 G4 G3 F3 C3/'
            'B3 G3 G6 B6 B3/D3 D5 C5 C4 C3/C1 C2 C3',
        alternate:
            'F1 G1 G4 C4 C5 D5 E5/E1 F1 G1 G3 F3 E3 C3/G3 G2 F2 F1 E1 E2 E5/'
            'E1 E2 D2 D1 C1 C2 C3/D4 D3 D1 E1 E2 E5/G5 F5 E5/D3 G3 G6 D6 D3/'
            'F3 G3 G2 C2 C5 D5 E5/F1 G1 G2 G3 G5 F5 E5/C5 G5 G6 C6 C5/'
            'A1 C1 C4 G4 G5 F5 E5/B5 C5 E5/A4 B4 B5 B6 C6 C4 C3/'
            'F2 G2 G1 C1 C2 C3/C2 C1 A1 A2 A3 B3 C3/C1 C2 C3',
        recover:
            'E1 D1 D4 B4 B6/G5 G4 D4 C4 C5 D5 E5/A1 B1 C1 C2 C5 D5 E5/F3 E3 C3/'
            'C1 C2 D2 D1 E1 E2 E5/B1 C1 E1 E2 E5/A2 A1 C1 C2 C3/'
            'C5 D5 D6 F6 F3 B3/E6 E4 G4 G1 C1 C2 C3/C2 A2 A1 D1 E1 E2 E5/'
            'A1 A2 D2 D1 E1 E2 E5/G2 F2 F3 D3 C3/C5 D5 E5/A1 F1 F3 A3 A1/'
            'B5 G5 G6 B6 B5/C4 A4 A3 B3 C3/E3 D3 C3/A1 F1 F3 A3 A1/'
            'F2 G2 G3 G6 F6 D6/G2 F2 F1 E1 E3 D3 C3/A3 B3 C3/C2 E2 E6 C6 C2/'
            'B5 C5 C4 C3/D1 C1 C2 C3',
        loss:
            'C1 E1 E2 C2 C1/C1 D1 D2 C2 C1/C2 D2 D6 C6 C2/D1 G1 G5 D5 D1/'
            'F1 G1 G2 F2 F1/C1 E1 E6 C6 C1/C1 D1 D5 C5 C1/D1 E1 E2 D2 D1/'
            'E1 G1 G2 E2 E1/B3 G3 G5 B5 B3/D1 G1 G3 D3 D1/C1 G1 G2 C2 C1/'
            'D1 G1 G6 D6 D1/E1 G1 G2 E2 E1/D2 F2 F3 D3 D2/E1 F1 F3 E3 E1/'
            'D1 F1 F3 D3 D1/D2 G2 G5 D5 D2/D1 E1 E2 D2 D1/C1 E1 E2 C2 C1/'
            'C2 D2 D4 C4 C2/C1 E1 E4 C4 C1/D1 G1 G2 D2 D1/D1 E1 E2 D2 D1/'
            'D1 E1 E2 D2 D1',
      ),
      '008': (
        clear:
            'F6 F7 E7 E3 B3 B4 B5/E3 F3 F4 F7 B7 B6 B5/E7 E5 F5 F4 F3 E3 D3/'
            'E6 F6 F5 F2 B2 B3/C6 C7 F7 F4 F3 E3 D3/D2 C2 B2 B3 B5/'
            'C5 C4 B4 B1 D1 D2 D3/F1 E1 C1 B1 B2 B5/A1 D1 D7 A7 A1/'
            'F7 F6 F4 F3 B3 B4 B5/B7 A7 A6 A3 C3 D3/C4 D4 E4 F4 F3 E3 D3/'
            'D2 D1 C1 B1 B2 B5/E4 E3 E1 D1 D2 D3/D1 D2 D3/A5 D5 D7 A7 A5/'
            'A5 A4 A2 B2 B4 B5',
        alternate:
            'F6 F7 E7 E3 B3 B4 B5/F3 F4 F7 B7 B6 B5/B4 D4 F4 F5 E5/'
            'E7 F7 F5 F1 D1 D2 D3/A2 B2 B3 B5/B2 B1 F1 F5 E5 B5/'
            'C1 C2 B2 B3 C3 D3/A4 F4 F7 A7 A4/C6 C5 C3 C1 D1 D2 D3/'
            'B1 C1 C2 B2 B3 B5/C1 D1 D2 D3/F5 E5 C5 B5/F3 E3 D3/C1 D1 D2 D3/'
            'A1 D1 D5 A5 A1/C3 C4 D4 D2 B2 B3 B5/C3 C4 B4 B1 D1 D2 D3/'
            'A4 A3 A2 B2 B3 B5/D6 C6 C7 B7 B4/D5 D4 D3',
        recover:
            'B3 E3 E7 B7 B6 A6/D1 C1 C2 B2 B3 C3 D3/F1 F2 D2 C2 B2 B3 B5/'
            'C7 E7 E5 E1 D1 D2 D3/A2 A5 E5 E6 E7 D7/A1 A2 A3 C3 D3/'
            'F7 F6 F5 E5 B5/A4 E4 E6 A6 A4/C7 E7 E4 E1 D1 D2 D3/B1 B2 B5/'
            'B3 B2 D2 D6 D7 C7/D2 D1 B1 B2 B5/A1 A2 B2 B3 C3 D3/A1 B1 B2 B5/'
            'A1 F1 F7 A7 A1/E7 E6 E5 E1 B1 B2 B5/F1 E1 B1 B2 B5/'
            'A4 A5 A7 B7 B6 B5/A1 B1 B2 B5',
        loss:
            'B1 D1 D2 B2 B1/B1 C1 C4 B4 B1/A1 D1 D6 A6 A1/D1 F1 F6 D6 D1/'
            'C1 D1 D2 C2 C1/A1 F1 F4 A4 A1/A1 D1 D2 A2 A1/B1 C1 C2 B2 B1/'
            'C1 D1 D2 C2 C1/B1 F1 F3 B3 B1/A1 C1 C3 A3 A1/A1 C1 C2 A2 A1/'
            'A1 B1 B2 A2 A1/B1 C1 C4 B4 B1/B1 F1 F3 B3 B1/B1 C1 C2 B2 B1/'
            'B1 D1 D2 B2 B1/A1 B1 B3 A3 A1/B1 C1 C3 B3 B1/B1 D1 D2 B2 B1/'
            'A1 B1 B2 A2 A1/A1 F1 F3 A3 A1/D1 F1 F5 D5 D1/B1 D1 D2 B2 B1/'
            'B1 D1 D4 B4 B1',
      ),
      '009': (
        clear:
            'G4 G3 G1 H1 H5 G5 F5/D4 D5 D6 D7 C7 C6 C5/F2 F1 G1 H1 H5 E5 C5/'
            'G3 G2 F2 F3 F5/A8 B8 C8 C7 C5/C2 C3 C5/A1 C1 C2 C5/C1 C2 C5/'
            'C1 C2 F2 F3 F5/B2 G2 G7 B7 B2/F3 E3 D3 D2 C2 C3 C5/'
            'C3 E3 E4 E8 F8 F7 F5/D3 D2 E2 E4 E5 D5 C5/A2 B2 C2 D2 F2 F3 F5/'
            'E3 D3 D1 C1 C2 C5/B4 F4 F7 B7 B4/D3 D5 E5 E3 F3 F4 F5',
        alternate:
            'G4 G3 G1 H1 H5 G5 F5/D4 D5 D6 D7 C7 C6 C5/F2 F1 G1 H1 H5 E5 C5/'
            'G3 G2 F2 F3 F5/B7 B8 C8 C7 C5/E2 G2 G7 E7 E2/D8 E8 E4 E3 F3 F4 F5/'
            'F2 E2 C2 C3 C5/B1 C1 C2 C5/B3 G3 G7 B7 B3/G4 G6 D6 D3 F3 F4 F5/'
            'G3 G5 G6 E6 E5 D5 C5/E2 E3 G3 G1 F1 F2 F5/A1 B1 D1 F1 F2 F5/'
            'D3 B3 B1 A1 A5 B5 C5/A1 A2 B2 C2 C4 C5/F8 F7 F5/E2 F2 F4 F5',
        recover:
            'C3 C2 C1 B1 B2 B4/G4 G3 G1 H1 H5 G5 F5/D4 D5 D6 D7 C7 C6 C5/'
            'A8 B8 C8 C7 C6 C5/F6 F4 F2 F1 C1 C2 C5/C8 D8 E8 F8 F6 F5/'
            'B2 B3 D3 D2 F2 F4 F5/E1 F1 F2 F5/D4 D5 E5 F5/C1 G1 G7 C7 C1/'
            'F2 E2 E3 D3 D5 E5 F5/E1 D1 C1 C3 C5/B8 C8 C7 C5/C2 C3 C5/'
            'C8 D8 D7 D5 D4 B4/E5 D5 C5/C2 C1 D1 D3 D5 E5 F5/E3 D3 D1 C1 C2 C5/'
            'B3 G3 G8 B8 B3/F6 E6 D6 D7 C7 C6 C5',
        loss:
            'B1 C1 C2 B2 B1/B1 C1 C3 B3 B1/C1 F1 F2 C2 C1/E1 F1 F2 E2 E1/'
            'B1 D1 D3 B3 B1/B1 E1 E4 B4 B1/D1 E1 E2 D2 D1/C1 G1 G3 C3 C1/'
            'A1 G1 G2 A2 A1/A1 H1 H2 A2 A1/B1 E1 E2 B2 B1/A1 B1 B2 A2 A1/'
            'C1 F1 F2 C2 C1/B1 F1 F2 B2 B1/A1 C1 C2 A2 A1/A1 F1 F2 A2 A1/'
            'B1 F1 F2 B2 B1/A1 D1 D2 A2 A1/F1 G1 G2 F2 F1/A1 F1 F2 A2 A1/'
            'B1 D1 D3 B3 B1/B1 E1 E6 B6 B1/D1 G1 G2 D2 D1/B1 C1 C3 B3 B1/'
            'C1 D1 D3 C3 C1',
      ),
      '010': (
        clear:
            'D5 B5 B4 C4 D4/D1 C1 C4 F4 F5 E5 C5/B2 A2 A3 B3 C3/'
            'B2 B3 A3 A4 B4 C4 D4/D3 D2 C2 C4 C5/C2 C1 F1 F2 D2 D3 D4/'
            'F4 F3 F1 E1 C1 C2 C3/C2 D2 F2 F4 E4 D4/D2 D1 C1 C2 C5/'
            'C2 C1 D1 D2 D4/D2 F2 F7 D7 D2/B2 B1 E1 E2 E3 D3 C3/'
            'F3 F2 E2 E1 C1 C2 C5/D7 B7 B5 B1 C1 C2 C3/G5 F5 F2 F1 C1 C2 C5/'
            'E3 F3 F5 F6 D6 D5 D4',
        alternate:
            'D5 B5 B4 C4 D4/D1 C1 C4 F4 F5 E5 C5/F2 F1 D1 B1 B4 C4 D4/'
            'D3 D2 C2 C4 C5/D3 D5 E5 E1 C1 C2 C3/B2 A2 A3 B3 C3/'
            'A3 A2 B2 C2 D2 D3 D4/D3 F3 F6 D6 D3/F6 F4 F3 D3 C3/'
            'D3 E3 E2 F2 F4 E4 D4/E1 F1 F3 F5 E5 D5 C5/B4 B5 D5 F5 F3 E3 C3/'
            'D3 B3 B4 B6 D6 D5 D4/D3 E3 G3 G5 D5 C5/B3 A3 A4 B4 B5 D5/'
            'E1 D1 D2 A2 A5 B5 C5/B1 F1 F7 B7 B1/E1 F1 F3 E3 C3/A4 B4 B6 C6 G6/'
            'D2 B2 B3 B7 C7 C4 C3',
        recover:
            'F2 G2 G4 F4 F2/C2 D2 D1 F1 F5 E5 C5/F1 F2 C2 B2 B4 C4 D4/'
            'D3 D2 C2 A2 A3 B3 C3/F3 F2 F1 D1 D3 D4/F3 D3 D2 D1 C1 C2 C3/'
            'F3 F1 C1 C2 D2 D3 D4/F3 D3 D2 D1 C1 C2 C5/C1 C2 D2 D3 D4/'
            'A3 A4 C4 D4/G5 G4 G3 G2 C2 C4 C5/F5 F4 F2 G2 G3 D3 C3/'
            'A3 A4 B4 F4 F3 D3 C3/B1 C1 C2 C5/D1 D2 D3 G3 G4 E4 D4/'
            'E1 E5 G5 G3 F3 C3/B2 F2 F5 B5 B2/A5 A4 B4 F4 F5 E5 C5',
        loss:
            'D1 E1 E3 D3 D1/B1 E1 E7 B7 B1/B1 D1 D2 B2 B1/D1 E1 E3 D3 D1/'
            'D1 E1 E2 D2 D1/D1 E1 E3 D3 D1/D1 E1 E2 D2 D1/C1 D1 D2 C2 C1/'
            'C1 E1 E2 C2 C1/D1 E1 E2 D2 D1/C1 D1 D2 C2 C1/D1 E1 E2 D2 D1/'
            'B1 F1 F4 B4 B1/E1 F1 F4 E4 E1/B1 F1 F2 B2 B1/C1 F1 F4 C4 C1/'
            'E1 F1 F2 E2 E1/C1 F1 F4 C4 C1/A2 F2 F3 A3 A2/B1 C1 C2 B2 B1/'
            'C1 F1 F2 C2 C1/C1 E1 E2 C2 C1/B1 F1 F3 B3 B1/B1 C1 C2 B2 B1/'
            'B1 F1 F4 B4 B1/C1 E1 E4 C4 C1/D1 E1 E2 D2 D1',
      ),
      '011': (
        clear:
            'B3 C4 B5 A4 B3/A1 B1 B2 B4 C4 C3 C2/F5 E5 A5 A4 C4 C3 C2/'
            'C1 D1 E1 F1 F2 E2 C2/C3 C4 C6 C7 D7 D6 D5/C1 B1 B2 B4 B5 C5 D5/'
            'B1 B2 A2 A3 D3 D4 D5/D3 C3 C4 A4 A2 B2 C2/B1 C1 D1 G1 G2 F2 C2/'
            'F4 G4 G2 F2 D2 D3 D5/F1 G1 G3 G6 C6 C4 C2/C6 C5 C4 C1 D1 D2 D5/'
            'A1 D1 D6 A6 A1/D3 D4 C4 A4 A5 B5 D5/B1 C1 D1 D2 D5',
        alternate:
            'B3 C4 B5 A4 B3/A1 A2 B2 B4 C4 C3 C2/F5 E5 A5 A4 C4 C3 C2/'
            'C3 C4 C6 C7 D7 D6 D5/D2 D4 C4 B4 B5 C5 D5/B6 B4 B3 B1 D1 D2 D5/'
            'G2 F2 F1 E1 E2 D2 C2/D4 D3 D1 G1 G2 F2 C2/A4 E4 E6 A6 A4/'
            'A2 A1 B1 D1 D4 D5/A1 B1 D1 E1 E2 D2 C2/E7 D7 B7 B6 C6 C4 C2/'
            'E1 D1 D2 D5/B2 C3 B4 A3 B2/A5 B5 D5/A2 F2 F7 A7 A2/'
            'B4 B3 C3 C1 D1 D3 D5',
        recover:
            'B3 C4 B5 A4 B3/A1 B1 B2 B4 B7/F1 E1 D1 D4 C4 C3 C2/'
            'B7 C7 C6 C3 D3 D4 D5/D3 B3 B6 B7 D7 D6 D5/F1 E1 D1 D2 D3 D4 D5/'
            'A6 A5 A4 A2 B2 C2/D2 D3 B3 A3 A5 C5 D5/D3 C3 A3 A2 B2 C2/'
            'B1 A1 A2 B2 C2/A5 A6 B6 E6 F6 F7/F7 E7 B7 B6 C6 C3 C2/'
            'C4 B4 B5 B7 D7 D6 D5/B3 A3 A4 E4 E2 D2 C2/F1 G1 G2 E2 D2 C2/'
            'A5 B5 D5/E6 D6 D2 A2 A5 A7/A2 A3 A5 B5 D5/A4 F4 F7 A7 A4/'
            'A4 A3 D3 F3 F5 E5 D5',
        loss:
            'B3 C4 B5 A4 B3/A1 B1 B2 A2 A1/A1 E1 E2 A2 A1/A1 B1 B2 A2 A1/'
            'B1 F1 F2 B2 B1/B1 D1 D2 B2 B1/E1 G1 G2 E2 E1/A1 F1 F2 A2 A1/'
            'B1 D1 D2 B2 B1/C1 D1 D6 C6 C1/B1 D1 D4 B4 B1/D1 G1 G2 D2 D1/'
            'B1 C1 C3 B3 B1/B1 C1 C4 B4 B1/B1 C1 C3 B3 B1/C1 D1 D4 C4 C1/'
            'D2 F2 F4 D4 D2/C1 D1 D3 C3 C1/C1 D1 D7 C7 C1/C1 D1 D3 C3 C1/'
            'D1 E1 E2 D2 D1/C1 D1 D3 C3 C1/B1 D1 D7 B7 B1/A1 D1 D3 A3 A1/'
            'C1 D1 D3 C3 C1',
      ),
      '012': (
        clear:
            'B2 C2 C3 C5 B5 B4 B3/C2 E2 E3 C3 C5 F5/D5 D4 D1 E1 E3 C3 B3/'
            'D5 C5 B5 B4 B3/E2 C2 C4 D4 E4 E5/F5 F3 C3 B3/D1 E1 E3 D3 B3/'
            'F2 F3 E3 C3 B3/E5 D5 B5 A5 A1 B1/D3 D2 C2 C1 B1 B2 B3/D3 C3 B3/'
            'F3 E3 C3 B3/D5 A5 A3 E3 E4 C4/C1 E3 C5 A3 C1/D3 C3 B3/D4 D3 C3 B3',
        alternate:
            'C2 C1 B1 B2 B3/E2 E3/F2 F3 E3 B3/D3 C3 C5 B5 B4 B3/B1 B2 B3/'
            'F2 F1 E1 D1 B1 B2 B3/C1 E1 E5 C5 C1/B2 E2 E5 B5 B2/'
            'B2 C2 E2 E3 D3 B3/B5 D5 D1 C1 B1 B2 B3/E3 D3 B3/F5 E5 D5 D4 C4 A4/'
            'E4 E3 D3 B3/E3 D3 B3/F3 F5 B5 B4/F3 E3 E2 E1 B1 B2 B3',
        recover:
            'D5 D4 D1 E1/D2 D3 D5 C5 B5 B4 B3/F3 D3 B3/D1 C1 C2 D2 D3 C3 B3/'
            'C2 D2 D5 E5 E4/E1 F1 F3 E3 D3 B3/B5 B4 B3/B2 D2 D4 B4 B2/B1 B2 B3/'
            'D5 D3 C3 B3/B2 E2 E5 B5 B2/B2 E2 E4 B4 B2/C1 F1 F3 C3 C1/'
            'A3 E3 E5 A5 A3/B1 E1 E5 B5 B1/B5 B4 B3/B1 B2 B3/B2 D2 D4 B4 B2/'
            'B4 D4 D3 C3 B3/B2 D2 D4 B4 B2/B5 B4 B3',
        loss:
            'B1 C1 C2 B2 B1/C2 D2 D4 C4 C2/C1 D1 D4 C4 C1/C1 F1 F3 C3 C1/'
            'B1 E1 E2 B2 B1/C1 E1 E2 C2 C1/B1 C1 C4 B4 B1/B1 F1 F2 B2 B1/'
            'B1 D1 D2 B2 B1/C1 E1 E3 C3 C1/B1 C1 C2 B2 B1/B1 D1 D2 B2 B1/'
            'C1 F1 F2 C2 C1/D1 F1 F2 D2 D1/C1 D1 D3 C3 C1/D1 F1 F3 D3 D1/'
            'C1 F1 F2 C2 C1/B1 C1 C2 B2 B1/C1 E1 E2 C2 C1/B1 E1 E4 B4 B1/'
            'B1 C1 C5 B5 B1/C1 D1 D3 C3 C1/B1 D1 D4 B4 B1/C1 E1 E3 C3 C1',
      ),
      '013': (
        clear:
            'F4 F5 D5 C5 C4 D4 E4/C3 C4 D4 D2 C2 B2 A2/B2 F2 F4 B4 B2/'
            'B4 B3 B2 D2 E2 E3 E4/B3 B2 B1 D1 E1 E2 E4/C5 C4 B4 B1 E1 E2 E4/'
            'A1 B1 E1 E2 D2 A2/E1 E2 E4/E1 E2 E4/B1 F1 F4 B4 B1/'
            'C3 D3 E3 E2 D2 B2 A2/F3 F5 C5 C4 D4 E4/B4 F4 F5 B5 B4/'
            'F3 E3 E1 D1 D2 C2 A2/C1 D1 E1 F1 F2 E2 A2/F3 F2 E2 A2',
        alternate:
            'F4 F5 D5 C5 C4 D4 E4/D1 D2 C2 C3 C4 D4 E4/C2 B2 A2/B1 F1 F3 B3 B1/'
            'C5 B5 B3 C3 C2 B2 A2/D3 C3 C2 C1 E1 E2 E4/B3 B4 C4 E4/'
            'B1 F1 F5 B5 B1/B5 B2 C2 C3 C4 D4 E4/F4 F3 F2 D2 C2 B2 A2/'
            'F3 F2 C2 A2/B1 E1 E5 B5 B1/D5 F5 F3 F2 E2 B2 A2/'
            'E2 D2 B2 B3 B4 C4 E4/D1 E1 E2 B2 A2/B1 F1 F5 B5 B1/'
            'F4 F5 D5 D2 C2 B2 A2',
        recover:
            'C4 C3 F3/F5 F4 F3 C3 C2 B2 A2/E1 F1 F3 C3 C4 D4 E4/F4 F2 C2 A2/'
            'D3 D5 C5 B5/C1 C2 B2 A2/B2 D2 D4 B4 B2/C4 B4 B3 D3 D2 B2 A2/'
            'C2 F2 F5 C5 C2/F1 E1 E2 E3 E4/B4 C4 E4/A4 A5 B5 C5 D5/'
            'B1 C1 C2 B2 A2/C3 C2 B2 A2/A5 A4 A2/C2 E2 E5 C5 C2/'
            'C4 C3 C1 D1 E1 E2 E4/C3 C2 C1 D1 E1 E2 E4/C1 D1 E1 E2 E4/E1 E2 E4/'
            'B1 E1 E3 B3 B1/E3 E2 D2 A2/E1 E2 E4',
        loss:
            'B1 F1 F3 B3 B1/C1 D1 D3 C3 C1/B1 C1 C5 B5 B1/C1 E1 E2 C2 C1/'
            'B1 D1 D2 B2 B1/B1 E1 E2 B2 B1/B1 F1 F2 B2 B1/C1 E1 E3 C3 C1/'
            'C1 F1 F3 C3 C1/C1 D1 D2 C2 C1/D1 F1 F4 D4 D1/D1 E1 E2 D2 D1/'
            'D1 F1 F2 D2 D1/B1 F1 F3 B3 B1/B1 C1 C3 B3 B1/B2 D2 D3 B3 B2/'
            'D1 F1 F2 D2 D1/C1 F1 F2 C2 C1/D1 E1 E2 D2 D1/D1 F1 F2 D2 D1/'
            'E1 F1 F2 E2 E1/D1 F1 F3 D3 D1/B1 E1 E2 B2 B1/D1 E1 E5 D5 D1/'
            'B1 D1 D2 B2 B1/B1 C1 C2 B2 B1',
      ),
      '014': (
        clear:
            'D4 D5 F5 F2 E2 E3 E4/D1 A1 A2 E2 E3 E4/C2 B2 A2 A3 B3 D3/D5 D4 D3/'
            'A4 A3 B3 B5/B1 C1 C4 A4 A3 B3 D3/A1 C1 C2 E2 E3 E4/'
            'D1 C1 A1 A2 A3 B3 D3/B3 B2 D2/A1 B1 B2 A2 A3 B3 D3/D1 D2 E2 E3 E4/'
            'B2 C2 E2 E3 E4/A4 A3 B3 D3/E2 E3 E4/E2 E3 E4/C1 D1 D4 C4 B4/'
            'A1 B1 B2 A2 A3 C3 D3/A2 E2 E5 A5 A2/E2 D2 B2 B3 B4 D4 E4',
        alternate:
            'D4 D5 F5 F2 E2 E3 E4/D1 A1 A2 E2 E3 E4/C2 B2 A2 A3 B3 D3/B1 C1 F1/'
            'A2 F2 F3 A3 A2/B1 C1 C2 E2 E3 E4/A3 B3 C3 D3/D1 C1 C2 E2 E3 E4/'
            'D4 C4 C3 C2 C1 F1/C3 C1 D1 D2 E2 E3 E4/B3 C4 B5 A4 B3/'
            'D1 D2 A2 A3 B3 D3/B2 C3 B4 A3 B2/D5 D4 C4 A4 A3 C3 D3/'
            'C4 A4 A1 D1 D2 D3/E2 E3 F3 F1 D1 D2 D3',
        recover:
            'C1 D1 D5 C5 C1/C3 C2 E2 E3 E4/A3 B3 C3 C1 D1 D2 D3/A1 B1 D1 D2 D3/'
            'A4 C4 C5 D5 E5 E3/A2 A1 B1 B4 C4 D4 E4/A1 A3 A4 D4 E4/'
            'C2 D2 D5 C5 C2/C3 C4 B4 B1 D1 D2 D3/C2 C1 D1 D2 D3/'
            'A2 A3 C3 C4 D4 E4/B2 C2 C3 B3 B4 B5/D1 C1 B1 A1 A3 C3 D3/'
            'D2 D1 C1 C3 C4 D4 E4/A3 E3 E5 A5 A3/A1 B1 C1 C2 C4 D4 E4/'
            'D5 C5 C4 B4 B3 C3 D3',
        loss:
            'C1 D1 D5 C5 C1/C2 E2 E3 C3 C2/A1 D1 D4 A4 A1/A1 B1 B2 A2 A1/'
            'B1 D1 D2 B2 B1/B1 C1 C2 B2 B1/A1 D1 D4 A4 A1/A1 B1 B4 A4 A1/'
            'B2 E2 E3 B3 B2/B1 C1 C3 B3 B1/A1 C1 C2 A2 A1/B1 D1 D2 B2 B1/'
            'A1 D1 D2 A2 A1/A1 C1 C2 A2 A1/A1 B1 B2 A2 A1/A1 D1 D2 A2 A1/'
            'A2 E2 E3 A3 A2/C1 D1 D2 C2 C1/C1 D1 D2 C2 C1/B1 C1 C2 B2 B1/'
            'B2 F2 F3 B3 B2/B1 D1 D2 B2 B1/B1 D1 D4 B4 B1/B2 C2 C3 B3 B2/'
            'A1 C1 C3 A3 A1',
      ),
      '015': (
        clear:
            'C4 C5 D5 D4 D3/A1 F1 F4 A4 A1/B4 C4 E4 F4 F3 E3 D3/'
            'C5 C4 C1 A1 A3 B3 D3/A4 A3 B3 C3 D3/C2 B2 B4 A4 A3 C3 D3/'
            'A2 A4 D4 D1 E1 E3/D2 C2 A2 A3 B3 D3/B3 C3 D3/B1 A1 A3 C3 D3/'
            'A3 E3 E4 A4 A3/F2 E2 D2 B2 B3 C3 D3/B4 A4 A3 C3 D3/'
            'C1 B1 B2 A2 A3 B3 D3/A2 A1 C1 D1 D2 D3/E2 D2 C2 A2 A3 B3 D3/'
            'E2 E1 D1 D2 D3/A1 B1 D1 D2 D3',
        alternate:
            'F3 E3 D3/B3 E3 E5 B5 B3/C1 E1 E4 C4 C1/B1 D1 D5 B5 B1/E1 D1 D2 D3/'
            'C1 D1 D2 D3/D5 D4 D3/B1 C1 C3 C5 D5 D4 D3/C3 C4 C5 D5 D4 D3/'
            'D1 D2 D3/D5 D4 D3/D1 D2 D3/C1 D1 D2 D3/E1 F1 F4 E4 E1/F3 E3 D3/'
            'C1 C2 E2 F2 F3 E3 D3/D1 D2 D3/C4 B4 B2 F2 F3 E3 D3/'
            'F1 F2 E2 E1 D1 D2 D3',
        recover:
            'B2 B3 C3 C4 D4 D5/C1 D1 D2 D3/D1 D2 D3/F3 E3 D3/C1 C2 E2 F2 F4/'
            'F3 E3 D3/F1 F2 F3 E3 D3/A2 F2 F4 A4 A2/A3 B3 B1 C1 D1 D2 D3/'
            'A1 A2 A3 B3 C3 D3/C3 C2 C1 D1 D2 D3/D1 D2 D3/D2 E2 E4 D4 C4 B4/'
            'B3 C3 D3/D1 D2 D3/A3 E3 E4 A4 A3/B1 B2 B3 C3 D3/E2 E1 D1 C1 C3/'
            'B2 C2 C1 D1 D2 D3/E2 E3 C3 B3/D2 C2 B2 B3 C3 D3/C1 D1 D2 D3',
        loss:
            'A1 C1 C3 A3 A1/B1 D1 D2 B2 B1/A1 D1 D2 A2 A1/B1 F1 F2 B2 B1/'
            'A1 D1 D4 A4 A1/C1 D1 D2 C2 C1/B1 D1 D2 B2 B1/D1 F1 F4 D4 D1/'
            'C1 F1 F2 C2 C1/A1 C1 C2 A2 A1/A1 B1 B2 A2 A1/A1 F1 F2 A2 A1/'
            'B1 D1 D2 B2 B1/B1 E1 E2 B2 B1/C1 E1 E2 C2 C1/A1 C1 C2 A2 A1/'
            'A1 F1 F2 A2 A1/D1 E1 E2 D2 D1/C1 E1 E3 C3 C1/C1 F1 F3 C3 C1/'
            'A1 D1 D2 A2 A1/A1 E1 E2 A2 A1/A1 F1 F2 A2 A1/B1 C1 C2 B2 B1/'
            'B1 E1 E2 B2 B1/D1 F1 F2 D2 D1',
      ),
      '016': (
        clear:
            'A3 B3 C3 D3/B5 A5/D6 E6 E5 F5 F3 E3 D3/D1 C1 B1 B2 B3 C3 D3/'
            'E5 E4 C4 A4 A3 B3 D3/A4 A3 A2 B2 B3 C3 D3/A2 A3 C3 D3/'
            'B4 A4 A5 C5 E5 E2/B3 A3 A4 A5 B5 D5/E1 D1 D2 C2 C3 C5/'
            'B2 A2 A3 A4 A5 C5 D5/B1 E1 E2 B2 B1/B2 E2 E6 B6 B2/A4 E4 E5 A5 A4/'
            'C2 C3 C4 B4 B5 C5 D5/C4 C3 A3 A5 B5 C5 D5/C4 E4 E6 C6 C4/B5 C5 D5/'
            'B2 B3 B4 B5 F5/B4 C4 D4 F4 F5 E5 D5',
        alternate:
            'A3 B3 C3 D3/B5 A5/D6 E6 E5 F5 F3 E3 D3/D1 C1 B1 B2 B3 C3 D3/'
            'E5 E4 C4 A4 A3 B3 D3/C2 B2 A2 A3 B3 C3 D3/C4 D4 D6 C6 C4/D1 D2 D3/'
            'B5 C5 D5/B2 F2 F5 B5 B2/C4 F4 F5 C5 C4/C2 B2 B3 B4 B5 C5 D5/'
            'C2 F2 F5 C5 C2/B3 C3 C4 B4 B5 C5 D5/F5 E5 D5/E1 F2 E3 D2 E1/'
            'B1 C1 C6 B6 B1/B2 E2 E5 B5 B2/B6 B5 C5 D5/A3 B3 B5 A5 A3/'
            'B2 A2 A4 A5 B5 C5 D5',
        recover:
            'A3 B3 C3 D3/B5 A5/B3 A3 A2 C2 E2/E2 E3 F3 F5 E5 D5/'
            'B2 C2 E2 F2 F3 E3 D3/E1 E2 F2 F3 E3 D3/E3 E4 D4 B4 B6 D6/'
            'A3 E3 E5 A5 A3/E1 D1 B1 B3 C3 D3/D4 A4 A3 C3 D3/A2 E2 E4 A4 A2/'
            'A2 A3 A4 B4 B5 C5 D5/A2 E2 E5 A5 A2/C1 C2 B2 B3 B5 C5 D5/'
            'E1 D1 D2 F2 F5 E5 D5/C1 B1 B2 B3 B5 A5/C1 B1 B3 B4 B5 C5 D5',
        loss:
            'A3 B3 C3 D3/B5 A5/C1 E1 E2 C2 C1/B1 E1 E4 B4 B1/B1 E1 E2 B2 B1/'
            'C1 E1 E3 C3 C1/D1 E1 E4 D4 D1/C1 D1 D4 C4 C1/D1 E1 E4 D4 D1/'
            'D1 E1 E2 D2 D1/B1 E1 E2 B2 B1/B1 D1 D2 B2 B1/B1 C1 C2 B2 B1/'
            'B1 D1 D2 B2 B1/B1 E1 E4 B4 B1/C1 E1 E2 C2 C1/C1 D1 D4 C4 C1/'
            'B1 C1 C5 B5 B1/A2 F2 F3 A3 A2/B1 C1 C2 B2 B1/B1 D1 D2 B2 B1/'
            'C1 D1 D2 C2 C1/B1 D1 D4 B4 B1/B1 E1 E3 B3 B1/C1 E1 E3 C3 C1/'
            'B1 E1 E3 B3 B1/B1 C1 C2 B2 B1',
      ),
      '017': (
        clear:
            'E6 E5 D5 D4 C4 C5 C6/B5 C5 D5 E5 E6 D6 C6/B1 B3 B5 B6/F6 F5 E5 E6/'
            'A4 B4 C4 E4/F6 E6 C6/D1 E1 E3 E4/F1 F2 E2 E3 E4/E2 D2 D5 C5 A5 A3/'
            'A1 A2 E2 E3 E5/E6 E5 E4/E3 E2 A2 A3 A4 B4 E4/A4 F4 F6 A6 A4/'
            'D4 D3 E3 E5 E6 D6 C6/D1 E1 E3 E4/E1 E2 E4/A6 A5 B5 C5 E5 E1/'
            'F2 E2 D2 A2 A5/E1 E2 E4/E2 E3 E4',
        alternate:
            'C4 D4 D5 E5 E6 D6 C6/A5 B5 C5 E5 E6 D6 C6/A4 B4 B5 A5 A4/E6 E5 E4/'
            'A5 A4 C4 F4 F5 E5/D6 E6 E5 E4/A3 A4 C4 C5 C6/F1 E1 E2 E3 E4/'
            'C4 D4 E4/A1 B1 D1 D2 E2 E3 E4/D5 C5 C4 B4 B6/A4 B4 E4/'
            'E2 D2 B2 B4 C4 C5 C6/A4 F4 F6 A6 A4/E1 E2 E4/E1 E2 E4/'
            'D1 F1 F6 D6 D1/D6 E6 E5 A5 A4 D4 E4',
        recover:
            'E5 D5 D4 D3 A3/A5 B5 C5 E5 E6 D6 C6/E6 E5 E4/E1 E2 E4/E1 E2 E4/'
            'C4 C5 C6/C4 D4 E4/D4 D5 B5 B4 A4 A3/A2 B2 B4 C4 E4/'
            'B4 B3 B2 B1 E1 E2 E4/B4 C4 E4/D2 D1 B1 B4 C4 C5 C6/C4 C5 C6/'
            'B2 A2 A4 C4 E4/D1 D2 D3 D4 F4 F3/D5 D4 D1 E1 E3 E4/'
            'D1 D2 D3 E3 E5 E6/D1 D2 E2 F2 F6 E6 C6/D2 F2 F6 D6 D2/'
            'C4 D4 D5 F5 F6/C4 D4 D5 F5 F6 E6 C6',
        loss:
            'A1 B1 B4 A4 A1/A4 B4 B5 A5 A4/A1 B1 B2 A2 A1/A2 B2 B6 A6 A2/'
            'A2 B2 B4 A4 A2/A1 B1 B2 A2 A1/B4 C4 C5 B5 B4/C4 D4 D5 C5 C4/'
            'A4 F4 F6 A6 A4/A1 B1 B3 A3 A1/A1 B1 B5 A5 A1/A4 D4 D6 A6 A4/'
            'D1 E1 E2 D2 D1/B4 D4 D6 B6 B4/D2 E2 E6 D6 D2/E1 F1 F2 E2 E1/'
            'D2 E2 E3 D3 D2/D1 F1 F2 D2 D1/D1 F1 F3 D3 D1/D1 F1 F2 D2 D1/'
            'D3 F3 F4 D4 D3/D2 F2 F4 D4 D2/E1 F1 F3 E3 E1/A3 B3 B6 A6 A3/'
            'A1 B1 B3 A3 A1',
      ),
      '018': (
        clear:
            'C7 B7 B6 B5 B4 C4 D4/A5 B5 C5 G5 G4 E4 D4/D1 E1 E3 E7 C7 B7 A7/'
            'B5 C5 C4 C2 D2 D3 D4/F5 G6 F7 E6 F5/D6 C6 C5 B5 B4 C4 D4/'
            'E2 E1 C1 B1 B4 C4 D4/C4 F4 F8 C8 C4/G5 G4 F4 F7 E7 D7 A7/'
            'C8 D8 D6 D4/C4 H4 H8 C8 C4/D5 C5 C6 F6 F7 D7 A7/E2 H2 H7 E7 E2/'
            'G4 G3 F3 F6 F7 E7 A7/D3 G3 G7 D7 D3/H2 G2 G3 G7 F7 E7 A7',
        alternate:
            'C7 C6 B6 B5 B4 C4 D4/B4 B1 C1 D1 D2 D3 D4/E2 E4 E7 E8 D8 D6 D4/'
            'D6 C6 C5 C2 D2 D3 D4/C4 C5 D5 G5 G4 E4 D4/D1 D2 D4/F5 G6 F7 E6 F5/'
            'F1 D1 C1 B1 A1 A5 A7/B7 B6 C6 D6 D5 D4/F5 G6 F7 E6 F5/'
            'C4 C2 A2 A3 A4 A7/E2 F3 E4 D3 E2/G5 G6 G8 F8 F7 E7 A7/'
            'B6 H6 H7 B7 B6/G4 G3 E3 E2 A2 A3 A7/H5 G5 F5 F7 D7 C7 A7',
        recover:
            'D3 D2 C2 C4 B4/C7 B7 B6 B5 B4 C4 D4/D8 E8 G8 G5 G4 E4 D4/'
            'H2 G2 G3 G4 E4 D4/D5 D7 C7 A7/C5 H5 H8 C8 C5/D2 E2 E3 G3 G4 F4 D4/'
            'G2 H2 H3 E3 E7 D7 A7/G5 G4 G2 D2 D3 D4/A1 F1 F6 A6 A1/'
            'E5 E4 E3 E2 A2 A6 A7/D7 D6 D4/D6 E6 E7 D7 C7 B7/C6 C7 B7 A7/'
            'B4 C4 D4/A1 B1 B3 D3 D7 H7/E2 E1 C1 B1 A1 A3 A7/F5 F6 D6 D5 D4/'
            'C2 C1 D1 F1 F4 E4 D4/D2 H2 H7 D7 D2/C6 H6 H8 C8 C6/'
            'G4 F4 F5 F7 E7 C7 A7/D7 D5 D3 D2 C2 A2/D7 C7 A7/C4 H4 H8 C8 C4/'
            'E5 F5 G5 G7 C7 A7',
        loss:
            'C1 D1 D2 C2 C1/D1 E1 E3 D3 D1/G2 H2 H3 G3 G2/F2 G2 G3 F3 F2/'
            'D1 F1 F7 D7 D1/D1 F1 F3 D3 D1/D1 E1 E5 D5 D1/D1 F1 F2 D2 D1/'
            'D1 E1 E2 D2 D1/D2 F2 F3 D3 D2/D1 F1 F2 D2 D1/D1 F1 F5 D5 D1/'
            'D1 F1 F2 D2 D1/E1 F1 F4 E4 E1/A1 F1 F5 A5 A1/E1 F1 F5 E5 E1/'
            'G2 H2 H3 G3 G2/E2 G2 G8 E8 E2/A1 E1 E4 A4 A1/D1 E1 E3 D3 D1/'
            'D2 F2 F5 D5 D2/E1 F1 F2 E2 E1/D1 F1 F5 D5 D1/D1 E1 E2 D2 D1/'
            'A1 F1 F4 A4 A1/D2 E2 E3 D3 D2',
      ),
      '019': (
        clear:
            'C5 D5 D7 C7 B7 B6 B5/F6 F5 E5 E3 C3/B3 B4 A4 A5 D5 D4 D3/'
            'E7 E6 E4 E1 D1 D2 D3/E7 E6 E4 E1 B1 B4 B5/F5 E5 E6 E7 D7 D5 D3/'
            'F2 F3 E3 E1 B1 B2 B5/C3 C2 D2 F2 F3 E3 D3/A1 B1 B2 B5/A7 A6 B6 E6/'
            'F5 E5 B5/C5 D5 D6 C6 A6/A4 A3 C3 D3/A3 F3 F6 A6 A3/'
            'F4 E4 E6 D6 D5 C5 B5/C6 C7 E7 E5 D5 D4 D3/E1 D1 D4 F4 F5 D5 B5/'
            'B1 C1 D1 F1 F3 E3 D3',
        alternate:
            'B7 B6 E6 E5 D5 C5 B5/B2 B3 C3 C5 E5/E3 E4 F4 F6 D6 D4 D3/'
            'B7 B6 C6 C5 D5 D4 D3/F6 F5 F2 D2 B2 B3 B5/A3 F3 F6 A6 A3/'
            'A6 A5 A3 A2 B2 B4 B5/D4 C4 C3 C1 B1 B2 B5/D1 B1 B2 B5/'
            'B2 C2 C1 D1 D2 D3/C1 B1 B2 B5/E5 D5 D4 D3/C1 D1 D2 D3/C6 D6 D4 D3/'
            'A3 C3 C6 A6 A3/B3 A3 A6 A7 B7 B6 B5/B2 B3 A3 A5 D5 D4 D3/'
            'C3 D4 C5 B4 C3/C5 C6 A6 A4 A3 B3 D3',
        recover:
            'RANK D5 D4/C5 D5 D7 C7 B7 B6 B5/E6 E7 D7/A1 C1 C5 F5 F3 E3 D3/'
            'B1 C1 C2 B2 B3 B4 B5/A3 A2 C2 C3 B3 B4 B5/B4 C4 C6 C7 D7 E7/'
            'F4 F5 C5 B5/A4 A3 B3 D3/D5 D6 E6 F6 F7 C7/A2 B2 C2 C1 D1 D2 D3/'
            'D1 D2 D3/B3 C3 D3/A4 C4 C7 A7 A4/A2 C2 C5 C7 D7 D5 D3/'
            'C3 C4 A4 A2 B2 B3 B5/B1 A1 A2 B2 B3 B5/B2 B3 B5/C4 C5 E5 E3 E1/'
            'B1 C1 C2 F2 F3 E3 D3/B3 F3 F7 B7 B3/E4 D4 D6 E6 E5 C5 B5',
        loss:
            'A1 C1 C2 A2 A1/B1 D1 D2 B2 B1/C1 F1 F3 C3 C1/A1 C1 C4 A4 A1/'
            'C1 D1 D6 C6 C1/D1 F1 F4 D4 D1/B2 C2 C6 B6 B2/B1 D1 D4 B4 B1/'
            'C1 D1 D6 C6 C1/B1 D1 D6 B6 B1/B1 D1 D2 B2 B1/C1 D1 D2 C2 C1/'
            'B1 D1 D4 B4 B1/A2 D2 D5 A5 A2/A1 D1 D2 A2 A1/A1 C1 C3 A3 A1/'
            'C1 D1 D2 C2 C1/C1 D1 D2 C2 C1/A1 B1 B3 A3 A1/A1 B1 B2 A2 A1/'
            'A1 C1 C6 A6 A1/C1 D1 D4 C4 C1/A1 D1 D2 A2 A1/A1 B1 B4 A4 A1/'
            'A1 B1 B2 A2 A1',
      ),
      '020': (
        clear:
            'C1 C2 D2 D3 E3 E4 E5/D1 E1 E4 G4 G5 F5 E5/D6 C6 C4 B4 B5 D5 E5/'
            'E1 F2 E3 D2 E1/D5 D4 D1 E1 E3 E4 E5/F3 E3 D3 C3/'
            'B5 C5 C4 C2 E2 E3 E5/D4 D2 G2 G3 F3 C3/G2 F2 F1 E1 E3 D3 C3/'
            'F1 E1 C1 C2 C3/E3 F3 G3 G4 G5 D5/G2 G3 E3 D3 C3/G1 G2 G3 F3 C3/'
            'A3 E3 E4 A4 A3/B4 C4 D4 E4 E3 D3 C3/C4 D4 E4 E3 D3 C3/'
            'F3 G4 F5 E4 F3/F3 G3 G4 E4 E3 D3 C3/B6 C6 C4 C3/'
            'C2 D2 D1 E1 E3 D3 C3/B5 F5 F6 B6 B5/D3 D4 B4 B1 C1 C2 C3',
        alternate:
            'C1 C2 D2 D3 E3 E4 E5/D1 E1 E4 G4 G5 F5 E5/D6 C6 C4 B4 B5 D5 E5/'
            'E1 F2 E3 D2 E1/D5 D4 D1 E1 E3 E4 E5/F3 E3 D3 C3/'
            'B5 C5 C4 C2 E2 E3 E5/D4 D2 G2 G3 F3 C3/G2 F2 F1 E1 E3 D3 C3/'
            'F1 E1 C1 C2 C3/D1 F3 D5 B3 D1/B5 G5 G6 B6 B5/D2 E2 G2 G3 D3 C3/'
            'F6 G6 G4 G3 E3 D3 C3/D4 D5 B5 B6 C6 C4 C3/C6 C5 C3/'
            'E1 F1 G1 G3 E3 C3/B5 D5 G5 G3 F3 E3 C3/B4 B5 C5 C4 C3/'
            'F1 G1 G2 G3 E3 C3',
        recover:
            'E2 D2 D3 D5 B5 B4/C1 C2 D2 D3 E3 E4 E5/C6 D6 D4 G4 G5 F5 E5/'
            'C5 C4 C3/F1 F2 G2 G3 D3 C3/C5 C4 C3/C5 C4 C3/F3 F2 F1 C1 C2 C3/'
            'C5 C4 C3/C1 C2 C3/F2 G2 G4 D4 D6 E6/E3 D3 C3/E1 D1 D2 G2 G3 D3 C3/'
            'B1 B3 B4 B6 C6 C5/A3 B3 C3/G2 G3 D3 C3/C6 C5 C3/A1 F1 F3 A3 A1/'
            'D1 D2 E2 E3 E5/F1 E1 E2 E5/C1 G1 G6 C6 C1/G2 G1 F1 E1 E2 E3 E5/'
            'E6 D6 B6 B5 C5 E5',
        loss:
            'C1 D1 D2 C2 C1/E1 F1 F3 E3 E1/E1 G1 G2 E2 E1/D1 G1 G2 D2 D1/'
            'C1 E1 E2 C2 C1/D1 G1 G2 D2 D1/F1 G1 G2 F2 F1/A1 D1 D3 A3 A1/'
            'E1 F1 F3 E3 E1/D2 G2 G5 D5 D2/D1 G1 G2 D2 D1/A1 F1 F3 A3 A1/'
            'C1 D1 D5 C5 C1/D1 E1 E2 D2 D1/E2 F2 F3 E3 E2/C1 F1 F2 C2 C1/'
            'D1 E1 E2 D2 D1/E1 F1 F3 E3 E1/A1 E1 E4 A4 A1/E1 F1 F3 E3 E1/'
            'B3 D3 D4 B4 B3/C1 D1 D5 C5 C1/C1 F1 F2 C2 C1/D2 E2 E3 D3 D2/'
            'A1 D1 D4 A4 A1/C1 D1 D4 C4 C1',
      ),
      '021': (
        clear:
            'C1 D1 E1/C2 D2 E2/E1 D1 C1 C2 C3 D3 E3/A2 D2 D5 A5 A2/E4 F4 F3 F2/'
            'A1 E1 E5 A5 A1/A2 F2 F5 A5 A2/C2 D2 E2/A2 E2 E6 A6 A2/'
            'E2 E3 D3 D6 F6 F5 F3/A1 E1 E5 A5 A1/D2 B2 B1 D1 F1/C2 F2 F6 C6 C2/'
            'E5 E3 E2/C4 C3 D3 D1 E1 E2 E3',
        alternate:
            'C1 D1 E1/C2 D2 E2/E1 D1 C1 C2 C3 D3 E3/A2 D2 D5 A5 A2/E4 F4 F3 F2/'
            'A1 E1 E5 A5 A1/D1 E2 D3 C2 D1/A1 E1 E6 A6 A1/A4 A3 C3 D3 E3/'
            'A2 F2 F4 A4 A2/B2 E2 F2/B1 E1 F1/A1 F1 F6 A6 A1/F6 E6 E4 E2/'
            'A5 E5 E6 A6 A5/B4 A4 A3 C3 E3 F3',
        recover:
            'C1 D1 E1/C2 D2 E2/C1 D1 D2 C2/C3 D3 F3/D4 D1 E1 E4 F4 F3 F2/'
            'B1 C1 D1 F1/A1 F1 F5 A5 A1/E5 E4 E2/E1 E2 E3/A1 D1 D6 A6 A1/'
            'C2 D2 F2/A2 F2 F6 A6 A2/B2 A2 A1 C1 E1/C1 E1 E6 C6 C1/'
            'E2 B2 B5 E5 F5 F3/D2 D3 E3 F3/C4 F4 F6 C6 C4/C1 D1 F1',
        loss:
            'C1 D1 E1/C2 D2 E2/A1 B1 B2 A2 A1/C1 D1 D2 C2 C1/B1 C1 C2 B2 B1/'
            'A1 B1 B2 A2 A1/A1 C1 C2 A2 A1/A1 F1 F2 A2 A1/A1 B1 B2 A2 A1/'
            'A1 D1 D2 A2 A1/A1 B1 B2 A2 A1/A1 C1 C2 A2 A1/A1 B1 B2 A2 A1/'
            'A1 F1 F4 A4 A1/B1 C1 C2 B2 B1/B1 F1 F2 B2 B1/A1 C1 C2 A2 A1/'
            'B1 C1 C2 B2 B1/C1 F1 F3 C3 C1/C1 F1 F4 C4 C1/A1 D1 D4 A4 A1/'
            'D1 E1 E3 D3 D1/A1 D1 D2 A2 A1/A1 C1 C2 A2 A1/B1 C1 C2 B2 B1/'
            'B1 D1 D2 B2 B1/D1 F1 F3 D3 D1',
      ),
      '022': (
        clear:
            'E1 E2 C2 B2 B3 C3 D3/E1 D1 D3 F3 F4 E4 D4/E1 D1 D4 D5/'
            'D6 C6 B6 B5 D5 E5/B1 E1 E6 B6 B1/B1 F1 F5 B5 B1/B1 E1 E5 B5 B1/'
            'F2 E2 D2 D1 B1 B5/B1 B3 B4 B5 C5 D5/B1 F1 F3 B3 B1/A2 F2 F5 A5 A2/'
            'A3 F3 F5 A5 A3/B3 F3 F5 B5 B3/B1 E1 E5 B5 B1/A1 B1 B4 B5 C5 D5/'
            'B6 C6 C5 D5 D2/C3 B3 A3 A4 B4 E4',
        alternate:
            'E1 E2 C2 B2 B3 C3 D3/E1 D1 D3 F3 F4 E4 D4/E1 D1 D4 D5/'
            'D6 C6 B6 B5 D5 E5/B1 E1 E6 B6 B1/C3 D4 C5 B4 C3/A1 E1 E3 A3 A1/'
            'A1 F1 F3 A3 A1/F5 E5 E3 E2 E1 C1/C2 C3 C5 D5 E5/B4 C5 B6 A5 B4/'
            'C5 C6 B6 A6 A3 C3 E3/E1 F2 E3 D2 E1/B2 F2 F5 B5 B2/D2 D4 D6 C6 B6/'
            'B5 C5 D5 E5/A1 F1 F3 A3 A1/E1 E2 E3',
        recover:
            'B2 C2 E2 E4 E5 D5/B4 B3 C3 F3 F4 E4 D4/B6 B5 B3 B2 D2 D4 D5/'
            'A1 E1 E6 A6 A1/E6 E5 E4/C3 D3 E3/A1 E1 E6 A6 A1/D2 D3 D4/'
            'C1 D1 D4 D5/B1 F1 F5 B5 B1/E6 E5 E4/B1 F1 F5 B5 B1/A1 D1 D5 A5 A1/'
            'B4 B3 A3 A1/A1 B1 B3 D3 D4 D5/E3 E4 E5/A3 D3 D6 A6 A3/'
            'A2 E2 E5 A5 A2/A3 C3 D3/A2 D2 D6 A6 A2/A5 B5 D5',
        loss:
            'A1 B1 B2 A2 A1/A1 B1 B3 A3 A1/A1 C1 C3 A3 A1/B1 C1 C2 B2 B1/'
            'A1 E1 E3 A3 A1/B1 F1 F2 B2 B1/E1 F1 F2 E2 E1/C1 E1 E2 C2 C1/'
            'B1 E1 E3 B3 B1/A1 E1 E2 A2 A1/A1 C1 C2 A2 A1/A1 F1 F3 A3 A1/'
            'A1 E1 E2 A2 A1/A1 E1 E3 A3 A1/B1 C1 C2 B2 B1/D3 F3 F4 D4 D3/'
            'C1 D1 D2 C2 C1/D1 E1 E2 D2 D1/B1 F1 F5 B5 B1/A1 F1 F2 A2 A1/'
            'B1 D1 D2 B2 B1/C1 E1 E3 C3 C1/C1 E1 E2 C2 C1/B1 C1 C2 B2 B1/'
            'B1 F1 F2 B2 B1/A1 E1 E5 A5 A1',
      ),
      '023': (
        clear:
            'F5 F4 E4 E3 F3 G3/E4 F4 F3 F1 G1 G2 G4/G1 F1 B1 B2 B3 C3 D3/'
            'F1 B1 B2 E2 F2 F3 F5/G1 F1 F2 F4/F1 F2 F3/C3 F3 F5 C5 C3/'
            'G5 G6 E6 B6 B3 C3 D3/G3 E3 E4 E5 D5 D4 D3/B2 C2 F2 F4 E4 E3/'
            'G3 F3 D3/G3 E3 D3/C5 D5 F5 F6 B6 A6/F3 E3 D3/F3 G4 F5 E4 F3/'
            'B3 C3 D3/E4 E2 F2 G2 G3 F3 D3/A4 A2 B2 B1 C1 E1/'
            'E3 E2 B2 A2 A3 B3 D3/E5 E6 A6 A3 C3 D3',
        alternate:
            'F5 F4 E4 E3 F3 G3/F3 F1 E1 E2 E4 F4 G4/E2 E1 G1 G2 G5/'
            'G1 F1 B1 B2 B3 C3 D3/A1 C1 C4 A4 A1/A1 A2 B2 B3 C3 D3/D5 D4 D3/'
            'D5 C5 C4 D4 G4/D5 D4 D3/B2 B3 C3 D3/A3 G3 G4 A4 A3/B2 C2 G2 G3/'
            'B1 A1 A2 E2 E3 F3 G3/F4 F3 B3 B5 D5 E5/F4 F3 E3 D3/G1 G3 F3 E3 D3/'
            'E1 F1 F2 G2 G3 F3 D3/F1 E1 E4 E5 C5 B5/B2 B3 C3 D3/'
            'E1 E3 F3 F5 D5 D4 D3',
        recover:
            'F3 F4/E2 F2 F3 E3 E4 F4 G4/E2 F2 F1 G1 G2 G5/G1 F1 F2 F5/'
            'E3 E2 C2 B2 B3 C3 D3/C2 C1 E1 F1 F2 F3/G6 G5 G3/E1 G1 G6 E6 E1/'
            'G3 F3 E3 D3/F3 E3 E4 E5 D5 D4 D3/E2 C2 C5 D5 D4 D3/'
            'G2 E2 C2 B2 B3 C3 D3/B4 F4 F5 B5 B4/G3 F3 D3/B4 C4 D4 E4 G4/'
            'B3 C3 D3/D5 D4 D3/C5 D5 D4 D3/D5 D4 D3',
        loss:
            'F1 G1 G2 F2 F1/A1 B1 B4 A4 A1/A1 C1 C5 A5 A1/B1 C1 C3 B3 B1/'
            'B1 C1 C5 B5 B1/A1 B1 B2 A2 A1/A1 C1 C6 A6 A1/A1 B1 B2 A2 A1/'
            'B1 C1 C3 B3 B1/A1 C1 C4 A4 A1/B1 C1 C4 B4 B1/A2 C2 C3 A3 A2/'
            'A1 B1 B4 A4 A1/A1 B1 B3 A3 A1/E2 G2 G3 E3 E2/E1 G1 G4 E4 E1/'
            'E1 G1 G5 E5 E1/E2 G2 G3 E3 E2/F2 G2 G4 F4 F2/E1 G1 G2 E2 E1/'
            'F1 G1 G2 F2 F1/E1 F1 F4 E4 E1/E2 F2 F3 E3 E2/E1 F1 F2 E2 E1',
      ),
      '024': (
        clear:
            'D3 C3 B3/C1 B1 B2 B3/C1 B1 B2 B3/A4 G4 G8 A8 A4/D5 D7 D8 D9 G9 G7/'
            'E1 D1 C1 A1 A5 D5 E5/A9 A8 B8 B4 E4 E5 E6/D7 D6 E6 E9 F9 F8 F6/'
            'F1 F2 F5/D2 D1 E1 E4 E5 B5/F2 E2 E3 G3 G4 F4 E4',
        alternate:
            'D3 C3 B3/C1 B1 B2 B3/A4 G4 G8 A8 A4/A3 A2 B2 D2 D3 C3 B3/'
            'E6 D6 D7 F7 F4 B4/F4 C4 B4 B2 E2 E3 E5/C4 C7 D7 G7 G6 F6 E6/'
            'C1 F1 F3 F6/G1 F1 F2 F5/F1 F2 F4/G8 G9 F9 E9 E8 E4',
        recover:
            'B9 B8 A8 A7 D7 E7/B5 B4 D4 D1 B1 B2 B3/E6 E5 D5 D6 D7 G7/'
            'E7 D7 D6 D3 C3 B3/G3 F3 F1 E1 E2 E4 E5/G2 E2 E4 G4/A3 G3 G8 A8 A3/'
            'D3 D1 E1 F1 F2 F3 F5/A7 A8 A9 E9 F9 F7 F4/D2 F2 F3 G3 G4 F4 E4',
        loss:
            'B2 G2 G9 B9 B2/A1 F1 F8 A8 A1/A2 G2 G8 A8 A2/A1 F1 F8 A8 A1/'
            'A4 G4 G9 A9 A4/B1 F1 F9 B9 B1/A1 F1 F7 A7 A1/A2 G2 G9 A9 A2/'
            'A1 F1 F9 A9 A1/A3 G3 G8 A8 A3/A1 F1 F9 A9 A1/A1 G1 G9 A9 A1/'
            'A1 F1 F7 A7 A1/A2 G2 G9 A9 A2/A2 F2 F9 A9 A2/B1 G1 G8 B8 B1',
      ),
    };

const marksClearsWithoutFiringFool = <String, String>{
  '017':
      'E2 E3 D3 D4 C4 C5 C6/B5 C5 D5 E5 E6 D6 C6/E6 E5 E4/D1 F1 F6 D6 D1/'
      'D6 D4 D2 E2 E3 E4/D4 D5 F5 F6 E6 D6 C6/C4 A4/A5 A4 C4 D4 E4/'
      'D2 F2 F5 D5 D2/C5 C4 D4 E4/F2 E2 E3 E4/E1 E2 E3 E4/C4 D4 E4/'
      'D1 E1 F1 F2 F5 F6/E1 E2 E4/F1 E1 E2 E4/E3 F4 E5 D4 E3/'
      'A5 A6 B6 D6 E6 E5/A4 F4 F5 A5 A4/E5 D5 D4 C4 C5 C6/A6 A5 A4 C4 C5 C6',
  '019':
      'D4 D5 D7 C7 B7 B6 B5/A4 B4 C4 F4 F3 E3 D3/B6 A6 A4 A2 B2 B3 B5/'
      'A6 A7 B7 C7 D7 D5 D3/B4 B3 A3 A1 D1 D2 D3/F4 E4 E5 D5 B5/'
      'B1 F1 F6 B6 B1/C2 D2 F2 F3 E3 D3/F3 F1 E1 C1 B1 B2 B5/'
      'D1 C1 C4 C5 D5 D4 D3/B1 C1 C6 B6 B1/E1 D1 D2 B2 B3 B4 B5/'
      'A3 F3 F6 A6 A3/A7 A6 C6 D6 D4 D3/F5 E5 D5 D4 D3/C3 A3 A6 B6 C6 D6/'
      'C1 B1 B2 F2 F5 C5 B5/B1 B2 B5/B4 B2 C2 C1 D1 D2 D3/A1 F1 F5 A5 A1/'
      'B1 A1 A2 B2 B3 B4 B5',
  '024':
      'B1 B2 B3/D3 C3 B3/B2 G2 G9 B9 B2/F4 F5 E5 E6 B6 B5 B3/'
      'C2 D2 F2 G2 G3 E3 B3/F7 F6 F3 F2 E2 E3 E5/D7 D6 D5 D3 E3 E5 E6/'
      'D1 D2 E2 E3 F3 F5 F6/F1 F2 F4 F5/D1 G1 G9 D9 D1/D7 C7 C9 E9 E7 E5 E4',
};
