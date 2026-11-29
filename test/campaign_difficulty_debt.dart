import 'campaign_profile.dart';

const campaignDifficultyDebt = <String, Map<DifficultyCheck, num>>{
  '002': {
    DifficultyCheck.drought: 6,
    DifficultyCheck.outcomeSpread: 0.423,
    DifficultyCheck.supplySwing: 0.143,
  },
  '005': {DifficultyCheck.supplySwing: 0.083},
  '006': {DifficultyCheck.approaches: 1, DifficultyCheck.loopShare: 0.537},
  '007': {DifficultyCheck.approaches: 1, DifficultyCheck.loopShare: 0.550},
  '008': {DifficultyCheck.drought: 6},
  '009': {DifficultyCheck.approaches: 1, DifficultyCheck.loopShare: 0.525},
  '010': {DifficultyCheck.approaches: 1, DifficultyCheck.loopShare: 0.515},
  '011': {DifficultyCheck.threeStars: 0.667, DifficultyCheck.approaches: 1},
  '012': {DifficultyCheck.approaches: 1, DifficultyCheck.loopShare: 0.613},
  '014': {DifficultyCheck.approaches: 1, DifficultyCheck.loopShare: 0.580},
  '015': {DifficultyCheck.approaches: 1},
  '016': {DifficultyCheck.clears: 0.667, DifficultyCheck.approaches: 1},
  '021': {DifficultyCheck.approaches: 1},
  '022': {DifficultyCheck.approaches: 1},
  '023': {DifficultyCheck.loopShare: 0.691},
  '024': {DifficultyCheck.approaches: 1},
};

const campaignCurveDebt = <String, Map<DifficultyCheck, num>>{};

const rankedDifficultyDebt = <String, Map<DifficultyCheck, num>>{
  '001': {
    DifficultyCheck.threeStars: 1.00000,
    DifficultyCheck.pacing: 0.37500,
    DifficultyCheck.recurrence: 0.17188,
  },
  '002': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.33333},
  '003': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.16667},
  '004': {
    DifficultyCheck.clears: 1.00000,
    DifficultyCheck.threeStars: 1.00000,
    DifficultyCheck.pacing: 0.41667,
    DifficultyCheck.backToBack: 0.09725,
  },
  '005': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.25000},
  '006': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.46667},
  '007': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.16667},
  '008': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.23333},
  '009': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.26667},
  '010': {
    DifficultyCheck.threeStars: 0.91667,
    DifficultyCheck.pacing: 0.53333,
    DifficultyCheck.spareGap: 3,
  },
  '011': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.36667},
  '012': {DifficultyCheck.threeStars: 0.98333, DifficultyCheck.pacing: 0.33333},
  '013': {DifficultyCheck.threeStars: 0.98333, DifficultyCheck.pacing: 0.37500},
  '014': {DifficultyCheck.threeStars: 0.86667, DifficultyCheck.pacing: 0.50000},
  '015': {DifficultyCheck.threeStars: 0.98333, DifficultyCheck.pacing: 0.30769},
  '016': {
    DifficultyCheck.threeStars: 0.91667,
    DifficultyCheck.pacing: 0.33333,
    DifficultyCheck.spareGap: 2,
  },
  '017': {
    DifficultyCheck.threeStars: 0.95000,
    DifficultyCheck.pacing: 0.36667,
    DifficultyCheck.recurrence: 0.06784,
  },
  '018': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.40000},
  '019': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.23333},
  '020': {DifficultyCheck.threeStars: 0.98333, DifficultyCheck.pacing: 0.40000},
  '021': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.25000},
  '022': {DifficultyCheck.threeStars: 1.00000, DifficultyCheck.pacing: 0.29167},
  '023': {
    DifficultyCheck.threeStars: 0.98333,
    DifficultyCheck.pacing: 0.40000,
    DifficultyCheck.recurrence: 0.06162,
  },
  '024': {DifficultyCheck.clears: 0.93333},
};

const rankedCurveDebt = <String, Map<DifficultyCheck, num>>{
  '007': {DifficultyCheck.pacingStep: 0.30000},
  '010': {DifficultyCheck.pacingStep: 0.26667},
  '024': {DifficultyCheck.pacingStep: 0.39583},
};
