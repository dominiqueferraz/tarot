class Calibration {
  const Calibration(
    this.minimumClear,
    this.approvedPar,
    this.approvedLimit,
    this.recovery, {
    this.lastMoveWin = false,
    this.maximumRepeatedEnclosurePercent = const {},
  });

  final int minimumClear;
  final int approvedPar;
  final int approvedLimit;
  final Recovery recovery;
  final bool lastMoveWin;
  final Map<String, int> maximumRepeatedEnclosurePercent;
}

class Recovery {
  const Recovery(this.move, this.trace, {required this.finishBy});

  final int move;
  final String trace;
  final int finishBy;
}

const campaignCalibration = <String, Calibration>{
  '001': Calibration(
    15,
    19,
    24,
    Recovery(7, 'A1 B1 C1 C2 D2 D1 E1', finishBy: 19),
    lastMoveWin: true,
  ),
  '002': Calibration(
    10,
    21,
    26,
    Recovery(3, 'D4 E4', finishBy: 21),
    lastMoveWin: true,
  ),
  '003': Calibration(
    11,
    19,
    24,
    Recovery(1, 'C6 C7', finishBy: 19),
    lastMoveWin: true,
  ),
  '004': Calibration(
    9,
    19,
    24,
    Recovery(1, 'D5 C5 C4 C3 D3 E3 E4 F4 F5', finishBy: 19),
    lastMoveWin: true,
  ),
  '005': Calibration(
    9,
    19,
    24,
    Recovery(1, 'E1 E2', finishBy: 19),
    lastMoveWin: true,
  ),
  '006': Calibration(
    17,
    24,
    30,
    Recovery(5, 'C2 B2', finishBy: 23),
    lastMoveWin: true,
  ),
  '007': Calibration(
    19,
    25,
    31,
    Recovery(1, 'H4 G4', finishBy: 25),
    lastMoveWin: true,
  ),
  '008': Calibration(
    20,
    26,
    33,
    Recovery(1, 'A2 B2 B3 A3 A2', finishBy: 26),
    lastMoveWin: true,
  ),
  '009': Calibration(
    18,
    21,
    26,
    Recovery(4, 'C4 C3 D3', finishBy: 21),
    lastMoveWin: true,
  ),
  '010': Calibration(
    21,
    23,
    29,
    Recovery(1, 'C8 B8 B7 B6', finishBy: 22),
    lastMoveWin: true,
  ),
  '011': Calibration(
    16,
    20,
    25,
    Recovery(2, 'E1 G1 G3 E3 E1', finishBy: 20),
    lastMoveWin: true,
  ),
  '012': Calibration(
    18,
    19,
    24,
    Recovery(1, 'C2 C1', finishBy: 19),
    lastMoveWin: true,
  ),
  '013': Calibration(
    19,
    25,
    31,
    Recovery(1, 'B1 B2 C2 C3 C4 C5 B5', finishBy: 25),
    lastMoveWin: true,
  ),
  '014': Calibration(
    20,
    21,
    26,
    Recovery(1, 'D2 C2 B2 B3', finishBy: 21),
    lastMoveWin: true,
  ),
  '015': Calibration(
    18,
    22,
    28,
    Recovery(1, 'C3 C4 C5 D5', finishBy: 22),
    lastMoveWin: true,
  ),
  '016': Calibration(
    17,
    22,
    28,
    Recovery(3, 'D5 D6 E6 E7 D7', finishBy: 22),
    lastMoveWin: true,
  ),
  '017': Calibration(
    9,
    21,
    26,
    Recovery(1, 'B4 B5 C5 D5', finishBy: 21),
    lastMoveWin: true,
  ),
  '018': Calibration(
    14,
    26,
    32,
    Recovery(1, 'B5 C5 C6 B6 B5', finishBy: 26),
    lastMoveWin: true,
  ),
  '019': Calibration(
    16,
    23,
    29,
    Recovery(1, 'A6 B6 B7 A7 A6', finishBy: 23),
    lastMoveWin: true,
  ),
  '020': Calibration(
    13,
    19,
    24,
    Recovery(1, 'A4 B4 C4', finishBy: 19),
    lastMoveWin: true,
  ),
  '021': Calibration(
    17,
    26,
    33,
    Recovery(1, 'D1 D2 C2', finishBy: 26),
    lastMoveWin: true,
  ),
  '022': Calibration(
    14,
    21,
    26,
    Recovery(1, 'B2 E2 E5 B5 B2', finishBy: 21),
    lastMoveWin: true,
  ),
  '023': Calibration(
    21,
    29,
    36,
    Recovery(1, 'E2 E3 F3 F2', finishBy: 29),
    lastMoveWin: true,
  ),
  '024': Calibration(
    10,
    17,
    22,
    Recovery(3, 'D5 D6 D7 E7 E8 E9 F9', finishBy: 17),
    lastMoveWin: true,
  ),
  '025': Calibration(
    13,
    17,
    22,
    Recovery(1, 'F3 G3 G4 F4 F3', finishBy: 17),
    lastMoveWin: true,
  ),
};

const formerCampaignShortcuts = <String, List<String>>{
  '005': [
    'B4 F4 F5 B5 B4',
    'A2 C2 C4 A4 A2',
    'B4 C4 C5 B5 B4',
    'G5 F5 F6',
    'F4 F5 E5',
    'B4 E4 E5 B5 B4',
    'B3 C3 C4 B4 B3',
    'E2 F2 F5 E5 E2',
    'A2 B2 B4 A4 A2',
    'C6 C5 B5 A5',
    'A4 G4 G6 A6 A4',
    'A1 C1 C5 A5 A1',
    'B5 C5 D5 E5 E4',
    'A4 E4 E6 A6 A4',
    'A1 C1 C5 A5 A1',
    'B4 F4 F5 B5 B4',
  ],
  '007': [
    'A2 H2 H7 A7 A2',
    'E6 E5 E4 E3 D3',
    'E1 H1 H8 E8 E1',
    'A4 F4 F6 A6 A4',
    'B7 E7 E8 B8 B7',
    'B1 G1 G7 B7 B1',
  ],
  '008': [
    'B3 F3 F6 B6 B3',
    'B3 G3 G7 B7 B3',
    'D1 G4 D7 A4 D1',
    'A2 G2 G7 A7 A2',
    'B5 E5 E7 B7 B5',
    'B2 C2 C7 B7 B2',
  ],
  '010': [
    'D4 H4 H9 D9 D4',
    'A1 H1 H9 A9 A1',
    'B4 H4 H7 B7 B4',
    'B3 H3 H9 B9 B3',
    'B5 G5 G9 B9 B5',
    'A2 F2 F3 A3 A2',
  ],
  '018': [
    'A1 D1 D5 A5 A1',
    'E4 G4 G8 E8 E4',
    'A1 E1 E4 A4 A1',
    'B4 F4 F6 B6 B4',
    'D1 F3 D5 B3 D1',
    'A1 F1 F6 A6 A1',
  ],
  '020': [
    'B4 G4 G7 B7 B4',
    'A1 G1 G7 A7 A1',
    'A2 G2 G7 A7 A2',
    'A2 G2 G6 A6 A2',
    'B2 D2 D5 B5 B2',
    'B5 D5 D7 B7 B5',
  ],
  '021': [
    'E2 D2 C2 C1 D1',
    'D1 C1 C2 D2',
    'D5 E5',
    'C1 E3 C5 A3 C1',
    'B4 C4 D4 D3 D2 C2 B2 B1 C1 D1',
    'E4 E3',
  ],
  '024': [
    'A4 B4 C4 D4',
    'G2 F2 F3 E3 E4',
    'A1 F1 F9 A9 A1',
    'A4 B4 C4 D4 E4',
    'A2 D2 D7 A7 A2',
    'B1 E1 E8 B8 B1',
    'B3 C3 C4 D4 E4 E3 F3 F4',
    'A1 F1 F9 A9 A1',
    'D2 E2 E3',
    'G5 F5',
  ],
};
