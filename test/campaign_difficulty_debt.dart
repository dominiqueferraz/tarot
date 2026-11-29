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
  '001': {DifficultyCheck.recurrence: 0.02383, DifficultyCheck.spareGap: 4},
  '002': {DifficultyCheck.threeStars: 0.66667, DifficultyCheck.spareGap: 8},
  '003': {DifficultyCheck.spareGap: 8},
  '004': {
    DifficultyCheck.clears: 1.00000,
    DifficultyCheck.threeStars: 1.00000,
    DifficultyCheck.pacing: 0.41667,
    DifficultyCheck.backToBack: 0.09725,
  },
  '005': {
    DifficultyCheck.outcomeSpread: 0.37500,
    DifficultyCheck.supplySwing: 0.08514,
    DifficultyCheck.spareGap: 7,
  },
  '006': {DifficultyCheck.spareGap: 1},
  '007': {DifficultyCheck.spareGap: 5},
  '008': {DifficultyCheck.spareGap: 5},
  '009': {DifficultyCheck.spareGap: 4},
  '010': {DifficultyCheck.spareGap: 6},
  '011': {DifficultyCheck.threeStars: 0.66667, DifficultyCheck.spareGap: 5},
  '012': {DifficultyCheck.spareGap: 4},
  '013': {DifficultyCheck.spareGap: 6},
  '014': {DifficultyCheck.clears: 0.66667, DifficultyCheck.spareGap: 7},
  '015': {DifficultyCheck.clears: 0.66667, DifficultyCheck.spareGap: 4},
  '016': {DifficultyCheck.clears: 0.66667, DifficultyCheck.spareGap: 7},
  '017': {DifficultyCheck.spareGap: 5},
  '018': {DifficultyCheck.threeStars: 0.66667, DifficultyCheck.spareGap: 5},
  '019': {DifficultyCheck.threeStars: 0.70000, DifficultyCheck.spareGap: 6},
  '020': {DifficultyCheck.spareGap: 4},
  '021': {
    DifficultyCheck.threeStars: 0.31667,
    DifficultyCheck.supplySwing: 0.08129,
    DifficultyCheck.spareGap: 8,
  },
  '022': {
    DifficultyCheck.clears: 0.68333,
    DifficultyCheck.drought: 6,
    DifficultyCheck.outcomeSpread: 0.38462,
    DifficultyCheck.supplySwing: 0.08646,
    DifficultyCheck.spareGap: 10,
  },
  '023': {DifficultyCheck.spareGap: 3},
  '024': {DifficultyCheck.clears: 1.00000},
};

const rankedCurveDebt = <String, Map<DifficultyCheck, num>>{
  '004': {DifficultyCheck.tierGap: 0.45833},
  '024': {
    DifficultyCheck.pacingStep: 0.33333,
    DifficultyCheck.tierGap: 0.12500,
  },
};
