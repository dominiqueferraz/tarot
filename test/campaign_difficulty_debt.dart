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
  '024': {
    DifficultyCheck.clears: 0.56667,
    DifficultyCheck.approaches: 1,
    DifficultyCheck.drought: 6,
    DifficultyCheck.outcomeSpread: 0.59091,
  },
  '025': {
    DifficultyCheck.clears: 0.51667,
    DifficultyCheck.supplySwing: 0.17094,
  },
};

const campaignCurveDebt = <String, Map<DifficultyCheck, num>>{};

const rankedDifficultyDebt = <String, Map<DifficultyCheck, num>>{
  '001': {DifficultyCheck.spareGap: 5},
  '002': {DifficultyCheck.threeStars: 0.70000, DifficultyCheck.spareGap: 7},
  '003': {DifficultyCheck.spareGap: 7},
  '004': {
    DifficultyCheck.clears: 1.00000,
    DifficultyCheck.threeStars: 1.00000,
    DifficultyCheck.pacing: 0.41667,
  },
  '005': {DifficultyCheck.spareGap: 7},
  '006': {DifficultyCheck.spareGap: 1},
  '007': {DifficultyCheck.spareGap: 6},
  '008': {DifficultyCheck.spareGap: 6},
  '009': {DifficultyCheck.spareGap: 3},
  '010': {DifficultyCheck.spareGap: 6},
  '011': {DifficultyCheck.threeStars: 0.66667, DifficultyCheck.spareGap: 5},
  '012': {DifficultyCheck.spareGap: 6},
  '013': {DifficultyCheck.threeStars: 0.66667, DifficultyCheck.spareGap: 6},
  '014': {DifficultyCheck.clears: 0.66667, DifficultyCheck.spareGap: 7},
  '015': {DifficultyCheck.spareGap: 3},
  '016': {DifficultyCheck.spareGap: 6},
  '017': {DifficultyCheck.spareGap: 6},
  '018': {DifficultyCheck.spareGap: 5},
  '019': {DifficultyCheck.spareGap: 5},
  '020': {DifficultyCheck.spareGap: 1},
  '021': {
    DifficultyCheck.threeStars: 0.36667,
    DifficultyCheck.drought: 6,
    DifficultyCheck.spareGap: 7,
  },
  '022': {DifficultyCheck.supplySwing: 0.11907, DifficultyCheck.spareGap: 10},
  '023': {DifficultyCheck.threeStars: 0.68333, DifficultyCheck.spareGap: 3},
};

const rankedCurveDebt = <String, Map<DifficultyCheck, num>>{
  '004': {DifficultyCheck.tierGap: 0.41667},
  '024': {DifficultyCheck.pacingStep: 0.49242},
};
