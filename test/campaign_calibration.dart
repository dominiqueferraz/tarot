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

  int get maximumSpare => approvedLimit - minimumClear;
  int get maximumUnderPar => approvedPar - minimumClear;
}

class Recovery {
  const Recovery(this.move, this.trace, {required this.finishBy});

  final int move;
  final String trace;
  final int finishBy;
}

const campaignCalibration = <String, Calibration>{
  '001': Calibration(
    19,
    19,
    24,
    Recovery(7, 'E2 E1', finishBy: 20),
    lastMoveWin: true,
  ),
  '002': Calibration(
    21,
    21,
    26,
    Recovery(3, 'D4 E4 E5', finishBy: 26),
    lastMoveWin: true,
    maximumRepeatedEnclosurePercent: {'D3': 25},
  ),
  '003': Calibration(
    19,
    19,
    24,
    Recovery(1, 'E7 E6', finishBy: 19),
    lastMoveWin: true,
  ),
  '004': Calibration(
    19,
    19,
    24,
    Recovery(11, 'C2 E2 E5 C5 C2', finishBy: 21),
    lastMoveWin: true,
    maximumRepeatedEnclosurePercent: {'B4': 20},
  ),
  '005': Calibration(
    19,
    19,
    24,
    Recovery(17, 'A6 B6 B5 C5', finishBy: 19),
    lastMoveWin: true,
    maximumRepeatedEnclosurePercent: {'C4': 25},
  ),
  '006': Calibration(
    24,
    25,
    30,
    Recovery(5, 'E1 G1 G3 E3 E1', finishBy: 24),
    lastMoveWin: true,
  ),
  '007': Calibration(
    25,
    25,
    31,
    Recovery(1, 'E5 H5 H8 E8 E5', finishBy: 30),
    lastMoveWin: true,
    maximumRepeatedEnclosurePercent: {'C4': 60, 'F4': 60},
  ),
  '008': Calibration(
    26,
    26,
    33,
    Recovery(1, 'A5 C5 C7 A7 A5', finishBy: 33),
    lastMoveWin: true,
    maximumRepeatedEnclosurePercent: {'B3': 55, 'E6': 35},
  ),
  '009': Calibration(
    21,
    22,
    26,
    Recovery(1, 'D1 G1 G4 D4 D1', finishBy: 23),
    lastMoveWin: true,
  ),
  '010': Calibration(
    23,
    24,
    29,
    Recovery(1, 'C4 F4 F7 C7 C4', finishBy: 23),
    lastMoveWin: true,
  ),
  '011': Calibration(
    20,
    20,
    25,
    Recovery(2, 'F1 G1 G2 F2 F1', finishBy: 25),
    lastMoveWin: true,
  ),
  '012': Calibration(
    19,
    19,
    24,
    Recovery(1, 'E2 E3', finishBy: 24),
    lastMoveWin: true,
  ),
  '013': Calibration(
    25,
    25,
    31,
    Recovery(1, 'B4 B3', finishBy: 31),
    lastMoveWin: true,
  ),
  '014': Calibration(
    21,
    21,
    26,
    Recovery(1, 'A1 A2', finishBy: 26),
    lastMoveWin: true,
  ),
  '015': Calibration(
    22,
    22,
    28,
    Recovery(1, 'E1 F1 F2 E2 E1', finishBy: 28),
    lastMoveWin: true,
  ),
  '016': Calibration(
    22,
    22,
    28,
    Recovery(5, 'B2 E2 E5 B5 B2', finishBy: 22),
    lastMoveWin: true,
  ),
  '017': Calibration(
    21,
    21,
    26,
    Recovery(5, 'D4 F4 F6 D6 D4', finishBy: 21),
    lastMoveWin: true,
  ),
  '018': Calibration(
    26,
    26,
    32,
    Recovery(4, 'D3 H3 H7 D7 D3', finishBy: 26),
    lastMoveWin: true,
  ),
  '019': Calibration(
    23,
    24,
    29,
    Recovery(12, 'B4 E4 E7 B7 B4', finishBy: 24),
    lastMoveWin: true,
  ),
  '020': Calibration(
    19,
    22,
    24,
    Recovery(4, 'A1 F1 F6 A6 A1', finishBy: 22),
    lastMoveWin: true,
  ),
  '021': Calibration(
    26,
    26,
    33,
    Recovery(3, 'A1 F1 F6 A6 A1', finishBy: 26),
    lastMoveWin: true,
  ),
  '022': Calibration(
    21,
    21,
    26,
    Recovery(2, 'A1 E1 E5 A5 A1', finishBy: 21),
    lastMoveWin: true,
  ),
  '023': Calibration(
    29,
    29,
    36,
    Recovery(1, 'E2 F2', finishBy: 31),
    lastMoveWin: true,
  ),
  '024': Calibration(
    11,
    13,
    22,
    Recovery(1, 'E5 D5', finishBy: 20),
    lastMoveWin: true,
  ),
  '025': Calibration(
    10,
    13,
    22,
    Recovery(1, 'A1 B1', finishBy: 11),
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
