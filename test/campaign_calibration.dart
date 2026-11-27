class Calibration {
  const Calibration(
    this.minimumClear,
    this.approvedPar,
    this.approvedLimit,
    this.recovery, {
    this.lastMoveWin = false,
  });

  final int minimumClear;
  final int approvedPar;
  final int approvedLimit;
  final Recovery recovery;
  final bool lastMoveWin;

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
  '001': Calibration(7, 14, 25, Recovery(7, 'E2 E1', finishBy: 8)),
  '002': Calibration(5, 12, 22, Recovery(3, 'D2 D1', finishBy: 8)),
  '003': Calibration(
    6,
    9,
    18,
    Recovery(1, 'E7 E6', finishBy: 7),
    lastMoveWin: true,
  ),
  '004': Calibration(
    6,
    9,
    18,
    Recovery(1, 'D3 E3 F3', finishBy: 7),
    lastMoveWin: true,
  ),
  '005': Calibration(
    8,
    11,
    20,
    Recovery(1, 'D4 E4 F4', finishBy: 9),
    lastMoveWin: true,
  ),
  '006': Calibration(
    6,
    10,
    20,
    Recovery(2, 'B3 B4 C4 C5', finishBy: 13),
    lastMoveWin: true,
  ),
  '007': Calibration(
    7,
    10,
    21,
    Recovery(1, 'B3 C3', finishBy: 10),
    lastMoveWin: true,
  ),
  '008': Calibration(9, 15, 24, Recovery(6, 'E2 E3 E4 E5', finishBy: 10)),
  '009': Calibration(
    6,
    12,
    21,
    Recovery(1, 'D5 E5', finishBy: 7),
    lastMoveWin: true,
  ),
  '010': Calibration(
    8,
    16,
    24,
    Recovery(1, 'E9 F9', finishBy: 13),
    lastMoveWin: true,
  ),
  '011': Calibration(3, 4, 12, Recovery(3, 'B3 B4', finishBy: 4)),
  '012': Calibration(
    7,
    11,
    20,
    Recovery(1, 'A5 B5 C5 D5 E5', finishBy: 12),
    lastMoveWin: true,
  ),
  '013': Calibration(
    10,
    11,
    20,
    Recovery(1, 'F2 F3', finishBy: 11),
    lastMoveWin: true,
  ),
  '014': Calibration(
    7,
    11,
    20,
    Recovery(1, 'E3 F3', finishBy: 9),
    lastMoveWin: true,
  ),
  '015': Calibration(
    7,
    15,
    24,
    Recovery(1, 'F2 G2', finishBy: 8),
    lastMoveWin: true,
  ),
  '016': Calibration(
    7,
    10,
    18,
    Recovery(1, 'A5 A6', finishBy: 9),
    lastMoveWin: true,
  ),
  '017': Calibration(
    7,
    11,
    19,
    Recovery(1, 'A6 B6', finishBy: 8),
    lastMoveWin: true,
  ),
  '018': Calibration(
    11,
    13,
    22,
    Recovery(1, 'E5 D5', finishBy: 21),
    lastMoveWin: true,
  ),
  '019': Calibration(
    12,
    13,
    22,
    Recovery(1, 'A1 B1', finishBy: 12),
    lastMoveWin: true,
  ),
};
