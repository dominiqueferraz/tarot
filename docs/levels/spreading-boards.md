# Spreading boards and direct hits

The [version 93 Gilding review](campaign-checklist.md#gilding-review--version-93) covers 14 deals. The evidence below belongs to the earlier catalog.
These results predate [falling Scrolls](campaign-checklist.md#scrolls--version-94).

Board version 90 revises only [The Crossing](00-the-fool.md#011--the-crossing). Campaign pace and practice carry over, so the new simulation also changes some later results. The [schedule](../campaign.md#schedule) lists the debuts. The [board plan](mechanic-plan.csv) includes opening and refill opportunities. Saved boards retain their previous definitions until restart. Version 89 changed 57 openings, 12 sets of quotas, 14 move limits and 151 refill pools across 168 levels. These groups overlap. Level 092 allows six Salt pieces at once to reduce late shortages.

Each of the 120 spreading boards has an 8 × 8 grid and one spreading mechanic. Mercury appears on 48 boards, Vines on 42, Ink on 22 and Flowers on 8.

## Calibration

Run `dart test/blind_difficulty.dart --check --choices` after both blind-player suites pass. Each group plays 256 seeded campaigns with persistent practice and adaptive pace. The groups use separate seed ranges. The combined clear rates meet their [targets](../product-requirements.md#level-validation) on 260 of 260 levels. Both groups cleared the onboarding floor on each of the first ten levels. The two-group Wilson check found no confirmed misses.

Across 133,120 simulated first attempts, 102,873 won. Of these wins, 29,932 earned three stars and 23 took four moves or fewer. These estimates describe the blind player. Human first attempts remain the measure of actual difficulty. See the [refill audit](campaign-checklist.md#goal-supply-and-adaptive-calibration). All 260 three-star reference routes passed the phone-sized widget replay, including individual reruns. Level 038 also passed on the iOS test simulator. The full campaign has not been replayed on physical devices.

Fastest counts moves in the shortest win in the main replay sets. The reference opening gives the first two gestures of a three-star clear. A companion counts as one goal.

| Deal | Spreader | Target group | Limit | Fastest | Reference opening | First | Holdout | Clear rate | Outside band |
|---|---|---|---:|---:|---|---:|---:|---:|---|
| 001 | — | onboarding | 27 | 15 | `A4 B4;A2 C2 C4 A4 A2` | 253 | 253 | 98.83% | — |
| 002 | — | onboarding | 25 | 14 | `B2 D2 D4 B4 B2;D5 E5 E6 D6` | 253 | 254 | 99.02% | — |
| 003 | — | onboarding | 30 | 17 | `B1 B2 A2 A3;A3 A4 B4 B5 B6` | 254 | 256 | 99.61% | — |
| 004 | — | onboarding | 28 | 11 | `C3 D3;C3 F3 F4 C4 C3` | 254 | 254 | 99.22% | — |
| 005 | — | onboarding | 35 | 19 | `A4 B4 B3;B4` | 243 | 245 | 95.31% | — |
| 006 | — | onboarding | 33 | 15 | `E2 G2 G4 E4 E2;B5 B4 C4 D4` | 255 | 253 | 99.22% | — |
| 007 | — | onboarding | 35 | 22 | `D2 D1;E2 G2 G6 E6 E2` | 250 | 251 | 97.85% | — |
| 008 | — | onboarding | 24 | 10 | `B3 D3 D6 B6 B3;F2 F3 F4 E4` | 254 | 253 | 99.02% | — |
| 009 | — | onboarding | 36 | 12 | `B4 B5 C5 D5 E5;E5 E6` | 253 | 252 | 98.63% | — |
| 010 | — | onboarding | 24 | 9 | `H7 G7;B2 C2 C4 B4 B2` | 235 | 239 | 92.58% | — |
| 011 | — | tutorial | 36 | 11 | `C1 C2;A2 B2` | 254 | 254 | 99.22% | — |
| 012 | — | normal | 36 | 18 | `B1 C1 D1 E1;C1 B1 A1` | 200 | 197 | 77.54% | — |
| 013 | — | normal | 33 | 18 | `C2 E2 E3 C3 C2;D6 D5 E5 E4` | 199 | 201 | 78.13% | — |
| 014 | — | normal | 26 | 15 | `F2 F3;E3` | 206 | 208 | 80.86% | — |
| 015 | — | normal | 34 | 16 | `C3 F3 F4 C4 C3;E3 F3 G3 G4 F4` | 204 | 184 | 75.78% | — |
| 016 | — | tutorial | 36 | 6 | `C1 D2 C3 B2 C1;E5 D5 D6` | 256 | 256 | 100.00% | — |
| 017 | — | hard | 20 | 12 | `G1 F1 E1 E2 D2;F3 F2` | 132 | 125 | 50.20% | — |
| 018 | — | normal | 34 | 15 | `C6 H6 H7 C7 C6;E1 H4 E7 B4 E1` | 209 | 213 | 82.42% | — |
| 019 | — | tutorial | 36 | 4 | `A2;C3 D4 C5 B4 C3` | 256 | 256 | 100.00% | — |
| 020 | — | normal | 36 | 22 | `A2 B2 B3;D3 D2 D1` | 197 | 196 | 76.76% | — |
| 021 | — | normal | 36 | 9 | `E2 D2 D3 C3 C2;B3 G3 G4 B4 B3` | 209 | 204 | 80.66% | — |
| 022 | — | normal | 25 | 7 | `E3 E2 D2 D3 C3;B4 C5 B6 A5 B4` | 206 | 218 | 82.81% | — |
| 023 | — | normal | 24 | 9 | `F5 E5 D5;E5` | 204 | 195 | 77.93% | — |
| 024 | — | hard | 18 | 7 | `E2;D1 E1 F1 F2 F3` | 133 | 139 | 53.13% | — |
| 025 | — | normal | 28 | 15 | `A4 A3 B3;B3 B4 C4 C5 D5` | 210 | 178 | 75.78% | — |
| 026 | — | tutorial | 36 | 10 | `A2 B2;C4 D4` | 256 | 256 | 100.00% | — |
| 027 | — | normal | 30 | 13 | `D5 E5 E4;A4 A3 B3 C3 C2` | 206 | 204 | 80.08% | — |
| 028 | — | normal | 30 | 8 | `A5 A4 B4;B2 G2 G6 B6 B2` | 204 | 214 | 81.64% | — |
| 029 | — | normal | 28 | 16 | `B6 C6 C5 D5;F3 F4 F5 E5` | 207 | 202 | 79.88% | — |
| 030 | — | normal | 24 | 14 | `D3;D6 E6` | 201 | 199 | 78.13% | — |
| 031 | — | normal | 28 | 10 | `B2 C2 C3 D3 D2;D5 E5 E6 F6 F7` | 205 | 217 | 82.42% | — |
| 032 | — | normal | 24 | 12 | `C2 D3 C4 B3 C2;D6 C6 C5` | 202 | 202 | 78.91% | — |
| 033 | — | normal | 25 | 13 | `E2 D2 D3 D4;D4` | 207 | 192 | 77.93% | — |
| 034 | — | tutorial | 36 | 13 | `A5 B5 C5 D5 E5;E5` | 256 | 256 | 100.00% | — |
| 035 | — | hard | 23 | 11 | `C5 C4 B4 B3;D2 C2 C3 B3` | 129 | 128 | 50.20% | — |
| 036 | — | tutorial | 36 | 7 | `E3;F5 F4` | 256 | 256 | 100.00% | — |
| 037 | — | normal | 36 | 10 | `E5 E4 D4 C4;C7 C6 C5 C4` | 207 | 206 | 80.66% | — |
| 038 | — | normal | 32 | 9 | `G6 F6;C4 E6 C8 A6 C4` | 203 | 183 | 75.39% | — |
| 039 | — | normal | 25 | 13 | `A4 A5 B5 C5 C4;A5 A4 B4 C4` | 202 | 201 | 78.71% | — |
| 040 | — | normal | 29 | 11 | `G3 G2;E3` | 204 | 218 | 82.42% | — |
| 041 | — | normal | 25 | 14 | `E1;F2 F1` | 205 | 194 | 77.93% | — |
| 042 | — | hard | 21 | 14 | `C2;D1 D2 D3` | 129 | 124 | 49.41% | — |
| 043 | — | tutorial | 36 | 5 | `A4 B4 B3 C3 D3 D4;D4` | 255 | 256 | 99.80% | — |
| 044 | — | normal | 25 | 12 | `B5 C5 C6;E5 D5` | 205 | 210 | 81.05% | — |
| 045 | — | tutorial | 36 | 13 | `D3;G4 D4 D2 G2 G4` | 254 | 256 | 99.61% | — |
| 046 | — | normal | 29 | 16 | `D4;F3` | 203 | 212 | 81.05% | — |
| 047 | — | normal | 24 | 15 | `E1 D1 C1 B1;B1 B2` | 198 | 199 | 77.54% | — |
| 048 | — | normal | 31 | 15 | `C6 G6 G7 C7 C6;C5 C6` | 201 | 218 | 81.84% | — |
| 049 | — | extraHard | 9 | 6 | `D3;D3 D4 C4` | 64 | 51 | 22.46% | — |
| 050 | — | normal | 36 | 18 | `G7 F7 E7 D7 C7;C4 C5 B5 A5` | 199 | 203 | 78.52% | — |
| 051 | — | normal | 24 | 14 | `F2;B4 C5 B6 A5 B4` | 210 | 211 | 82.23% | — |
| 052 | Mercury | tutorial | 36 | 8 | `A1 A2;B6 C6 D6 E6` | 255 | 256 | 99.80% | — |
| 053 | Mercury | normal | 25 | 9 | `B6 G6 G8 B8 B6;A2` | 208 | 205 | 80.66% | — |
| 054 | Mercury | hard | 17 | 9 | `A7 B7 C7 C6 C5 B5;C6 C5 B5` | 137 | 124 | 50.98% | — |
| 055 | Mercury | normal | 31 | 12 | `F3 E3 D3 C3;A8 B8 B7 C7` | 203 | 213 | 81.25% | — |
| 056 | — | normal | 24 | 14 | `B4 B3 C3 D3;C3 C4 B4` | 215 | 212 | 83.40% | — |
| 057 | Mercury | normal | 25 | 10 | `D6 C6 C7;C3 C2 D2 D1` | 206 | 203 | 79.88% | — |
| 058 | — | normal | 28 | 13 | `G1 F1 F2;G3 G2 F2` | 199 | 199 | 77.73% | — |
| 059 | Mercury | normal | 24 | 8 | `A6;G4 H4 H5 G5 G4` | 210 | 201 | 80.27% | — |
| 060 | Mercury | normal | 31 | 11 | `E2;D2 D1 C1` | 211 | 223 | 84.77% | — |
| 061 | — | hard | 24 | 10 | `D2 H2 H3 D3 D2;A4` | 119 | 130 | 48.63% | — |
| 062 | — | normal | 25 | 14 | `E1 D1 D2 D3 D4;F2 G3 F4 E3 F2` | 199 | 189 | 75.78% | — |
| 063 | — | normal | 35 | 9 | `E5;E7` | 204 | 222 | 83.20% | — |
| 064 | Mercury | normal | 25 | 13 | `A8 B8 B7;B7 A7 A6` | 200 | 200 | 78.13% | — |
| 065 | — | normal | 35 | 21 | `B7 B6;C3 D3 E3` | 214 | 207 | 82.23% | — |
| 066 | Mercury | extraHard | 11 | 6 | `A7 G7 G8 A8 A7;C3 B3 B4 B5` | 67 | 69 | 26.56% | — |
| 067 | — | tutorial | 36 | 14 | `A4 A3 B3 C3 C4 B4 B5;B5` | 256 | 252 | 99.22% | — |
| 068 | — | normal | 30 | 6 | `C4;F2` | 202 | 196 | 77.73% | — |
| 069 | — | normal | 25 | 12 | `F3 G4 F5 E4 F3;B3 A3 A2` | 209 | 218 | 83.40% | — |
| 070 | Mercury | normal | 34 | 12 | `D1 C1 C2;C4` | 205 | 213 | 81.64% | — |
| 071 | Mercury | normal | 29 | 9 | `A5 B5 B8 A8 A5;E3` | 203 | 192 | 77.15% | — |
| 072 | Mercury | normal | 30 | 16 | `A6 C6 C7 A7 A6;B3 C3 C2 D2` | 209 | 216 | 83.01% | — |
| 073 | Mercury | normal | 28 | 14 | `B4 D4 D6 B6 B4;D3 D2 D1` | 207 | 204 | 80.27% | — |
| 074 | — | normal | 28 | 5 | `H3 G3 F3 F2 G2;G4` | 203 | 196 | 77.93% | — |
| 075 | Mercury | hard | 20 | 11 | `A2 B2 B4 A4 A2;D4 D5 E5 E6 E7` | 125 | 128 | 49.41% | — |
| 076 | — | normal | 25 | 14 | `A2 B2 B4 A4 A2;C4 D4 D3` | 205 | 209 | 80.86% | — |
| 077 | — | normal | 24 | 16 | `C4 D4 D5 C5;A2 B2 B3` | 207 | 215 | 82.42% | — |
| 078 | — | normal | 31 | 10 | `A3 C3 C4 A4 A3;D5` | 211 | 222 | 84.57% | — |
| 079 | — | normal | 24 | 12 | `B4 A4 A5 B5;G6 G5 G4` | 201 | 219 | 82.03% | — |
| 080 | Mercury | normal | 24 | 8 | `B1;H4 H6 E6 E4 H4` | 201 | 203 | 78.91% | — |
| 081 | — | normal | 29 | 9 | `E2 H2 H3 E3 E2;D2 G2 G3 D3 D2` | 203 | 213 | 81.25% | — |
| 082 | — | normal | 32 | 19 | `F1 F2 E2 E3;A5 D5 D6 A6 A5` | 201 | 212 | 80.66% | — |
| 083 | — | extraHard | 14 | 8 | `F2 F3 G3;H3 H2 G2 F2` | 58 | 57 | 22.46% | — |
| 084 | — | normal | 28 | 16 | `B8 C8 D8 E8 F8;F8 F7 F6` | 206 | 199 | 79.10% | — |
| 085 | — | normal | 36 | 14 | `F3 G4 F5 E4 F3;G5 F5 F4` | 209 | 207 | 81.25% | — |
| 086 | — | normal | 27 | 6 | `B1 C2 B3 A2 B1;A6 D6 D7 A7 A6` | 208 | 212 | 82.03% | — |
| 087 | Mercury | normal | 24 | 12 | `D2;A4` | 197 | 207 | 78.91% | — |
| 088 | — | extraHard | 14 | 9 | `F2 F3 F4;E7` | 57 | 61 | 23.05% | — |
| 089 | Mercury | normal | 32 | 15 | `E5;C5 D5` | 199 | 188 | 75.59% | — |
| 090 | — | normal | 30 | 10 | `E3;A6 B6 C6 D6 D5` | 208 | 214 | 82.42% | — |
| 091 | — | normal | 25 | 14 | `A3 B3 B4;C3 B3 B2 A2` | 197 | 191 | 75.78% | — |
| 092 | Vine | tutorial | 36 | 10 | `B6 B5 B4;B4 E4 E6 B6 B4` | 256 | 253 | 99.41% | — |
| 093 | Vine | normal | 34 | 8 | `E4 E5 E6;A6 A5 A4` | 206 | 205 | 80.27% | — |
| 094 | — | normal | 24 | 12 | `B4 A4 A3;A1 B1` | 210 | 215 | 83.01% | — |
| 095 | — | normal | 24 | 10 | `C5;C3 C4 B4 A4` | 195 | 204 | 77.93% | — |
| 096 | Mercury | normal | 29 | 12 | `B7 H7 H8 B8 B7;F4 F3 F2` | 205 | 199 | 78.91% | — |
| 097 | Vine | extraHard | 13 | 5 | `G5 H5 H7 G7 G5;D5` | 59 | 62 | 23.63% | — |
| 098 | Vine | normal | 27 | 7 | `C5;B1 B2 A2` | 206 | 214 | 82.03% | — |
| 099 | Mercury | normal | 27 | 6 | `A2;E5 E4` | 198 | 191 | 75.98% | — |
| 100 | Vine | normal | 26 | 15 | `F2 E2 D2;A3 B3 B4` | 207 | 213 | 82.03% | — |
| 101 | Mercury | normal | 26 | 14 | `A1 A2;G3` | 200 | 206 | 79.30% | — |
| 102 | — | tutorial | 36 | 15 | `C4;E4` | 255 | 255 | 99.61% | — |
| 103 | — | hard | 16 | 8 | `C5 E5 E7 C7 C5;F5 G6 F7 E6 F5` | 138 | 120 | 50.39% | — |
| 104 | Mercury | normal | 27 | 11 | `H3 G3 G2 F2;F1 G1` | 198 | 186 | 75.00% | — |
| 105 | Mercury | normal | 26 | 15 | `D2 G2 G3 D3 D2;H4 G4` | 206 | 211 | 81.45% | — |
| 106 | — | normal | 28 | 14 | `D5 D6;D3 D2` | 209 | 210 | 81.84% | — |
| 107 | Mercury | normal | 30 | 11 | `A4 B4 B5 A5 A4;B3` | 203 | 204 | 79.49% | — |
| 108 | Vine | hard | 24 | 15 | `F3 E3 E2;C3 D3 E3 E2` | 135 | 138 | 53.32% | — |
| 109 | — | normal | 35 | 7 | `F6 G7 F8 E7 F6;D4` | 202 | 194 | 77.34% | — |
| 110 | Mercury | normal | 35 | 10 | `F6 H6 H7 F7 F6;F6` | 207 | 215 | 82.42% | — |
| 111 | — | normal | 34 | 10 | `E5;E4 E5 F5` | 198 | 188 | 75.39% | — |
| 112 | Vine | normal | 28 | 11 | `G1 H1 H2 G2 G1;D3` | 200 | 210 | 80.08% | — |
| 113 | — | hard | 24 | 13 | `A5 B5;B5 C5` | 131 | 110 | 47.07% | — |
| 114 | Vine | normal | 27 | 15 | `C3 C2 D2 D3;E5` | 206 | 203 | 79.88% | — |
| 115 | — | normal | 27 | 12 | `A2 D2 D5 A5 A2;D4 D3 E3 F3 F4` | 207 | 209 | 81.25% | — |
| 116 | — | normal | 31 | 17 | `C4;D4` | 210 | 210 | 82.03% | — |
| 117 | — | normal | 24 | 7 | `B3;F1 G2 F3 E2 F1` | 200 | 195 | 77.15% | — |
| 118 | — | normal | 24 | 11 | `B4 B5;B5 B6 A6` | 200 | 188 | 75.78% | — |
| 119 | Vine | normal | 25 | 13 | `G2 F2 E2;B2 B3 C3 D3 D2` | 208 | 213 | 82.23% | — |
| 120 | Vine | normal | 36 | 15 | `B6 C6 C7;A3 F3 F4 A4 A3` | 203 | 206 | 79.88% | — |
| 121 | — | hard | 19 | 12 | `C5 D5 D6;D6 C6` | 130 | 134 | 51.56% | — |
| 122 | — | tutorial | 34 | 7 | `C3;F6 F5 G5` | 255 | 256 | 99.80% | — |
| 123 | — | normal | 28 | 11 | `C3 D3 D2;E5 E6 F6` | 212 | 210 | 82.42% | — |
| 124 | Mercury | normal | 34 | 14 | `B1;A5 D5 D8 A8 A5` | 201 | 194 | 77.15% | — |
| 125 | Vine | normal | 33 | 6 | `E5 F5 F4 G4;C4 C5` | 197 | 194 | 76.37% | — |
| 126 | — | hard | 16 | 9 | `B1 E1 E3 B3 B1;C3 B3 A3` | 133 | 139 | 53.13% | — |
| 127 | Vine | normal | 24 | 13 | `C1 D2 C3 B2 C1;D6` | 206 | 216 | 82.42% | — |
| 128 | — | normal | 24 | 10 | `A6 B6 B7 A7 A6;B7` | 196 | 201 | 77.54% | — |
| 129 | Mercury | normal | 24 | 11 | `D7 D6 E6 E5 E4;H2 H1 G1` | 197 | 205 | 78.52% | — |
| 130 | Vine | normal | 26 | 10 | `A3 E3 E5 A5 A3;E5 E4 D4` | 202 | 215 | 81.45% | — |
| 131 | Mercury | normal | 24 | 11 | `E5 F5 F6 E6 E5;D6 D5 C5` | 206 | 216 | 82.42% | — |
| 132 | Mercury | extraHard | 15 | 8 | `A7 A6 B6;C7 B7 B6` | 68 | 59 | 24.80% | — |
| 133 | — | normal | 25 | 9 | `E6 F7 E8 D7 E6;F3` | 199 | 212 | 80.27% | — |
| 134 | Vine | normal | 36 | 19 | `E6;C5` | 205 | 194 | 77.93% | — |
| 135 | — | normal | 24 | 13 | `E4;E6` | 198 | 203 | 78.32% | — |
| 136 | Vine | normal | 29 | 14 | `D1 E2 D3 C2 D1;D5 E6 D7 C6 D5` | 207 | 197 | 78.91% | — |
| 137 | — | normal | 24 | 3 | `C7 B7 B6 C6;E6 D6` | 194 | 211 | 79.10% | — |
| 138 | Vine | normal | 24 | 7 | `H8 G8 G7 F7;G3 H4 G5 F4 G3` | 203 | 210 | 80.66% | — |
| 139 | — | normal | 28 | 11 | `D3 C3;C4 D5 C6 B5 C4` | 201 | 222 | 82.62% | — |
| 140 | — | normal | 24 | 9 | `D2 E2 F2 F3 F4;C7` | 201 | 225 | 83.20% | — |
| 141 | — | hard | 22 | 11 | `C5 B5 B6 C6 D6 E6 E7;F4` | 131 | 140 | 52.93% | — |
| 142 | — | tutorial | 36 | 12 | `C3;E2` | 255 | 254 | 99.41% | — |
| 143 | Vine | normal | 32 | 11 | `C2 E2 E8 C8 C2;F6 E6 E5 D5` | 204 | 199 | 78.71% | — |
| 144 | Mercury | normal | 35 | 15 | `E4;F5 F6 E6 E7` | 209 | 215 | 82.81% | — |
| 145 | Vine | normal | 24 | 7 | `E6 E5 D5 D4 C4;A2` | 202 | 204 | 79.30% | — |
| 146 | Mercury | normal | 24 | 11 | `B2 B1 A1;B2 B1 A1` | 206 | 210 | 81.25% | — |
| 147 | Vine | normal | 29 | 16 | `A4 B4 B3 C3;B4` | 204 | 205 | 79.88% | — |
| 148 | Vine | hard | 22 | 13 | `F3 E3 D3 D4;D5` | 122 | 135 | 50.20% | — |
| 149 | — | normal | 26 | 12 | `C6 E6 E8 C8 C6;D3` | 205 | 212 | 81.45% | — |
| 150 | — | normal | 25 | 13 | `E7;G5 G4 F4 F3` | 206 | 216 | 82.42% | — |
| 151 | — | normal | 24 | 9 | `C5 D6 C7 B6 C5;D2` | 201 | 208 | 79.88% | — |
| 152 | Ink | normal | 29 | 6 | `A3 B3 B4;C3` | 207 | 201 | 79.69% | — |
| 153 | Ink | normal | 24 | 5 | `A4 A3 B3;C5 C4 B4` | 208 | 207 | 81.05% | — |
| 154 | — | normal | 29 | 18 | `C5 D6 C7 B6 C5;G6 G7 F7` | 208 | 216 | 82.81% | — |
| 155 | — | normal | 27 | 8 | `E4 B2;B7 B6 B5 C5` | 196 | 194 | 76.17% | — |
| 156 | — | normal | 24 | 6 | `G5 H6 G7 F6 G5;D2 D3 D4` | 203 | 197 | 78.13% | — |
| 157 | Ink | hard | 16 | 8 | `F5 G5 G6 F6 F5;D7 D2` | 136 | 126 | 51.17% | — |
| 158 | — | normal | 29 | 11 | `B6 C6 C5 C4;C4 D4 E4` | 198 | 194 | 76.56% | — |
| 159 | Ink | normal | 27 | 18 | `A5 B5 C5 C6 B6;D2 F2 F5 D5 D2` | 200 | 200 | 78.13% | — |
| 160 | Mercury | normal | 26 | 11 | `B1 G1 G4 B4 B1;B2 G2 G6 B6 B2` | 201 | 217 | 81.64% | — |
| 161 | — | normal | 24 | 13 | `C2 C3 C4 D4 D5;B2 B3 A3` | 201 | 198 | 77.93% | — |
| 162 | Ink | tutorial | 36 | 6 | `D4;G4` | 255 | 256 | 99.80% | — |
| 163 | Vine | hard | 22 | 8 | `E8 E7 E6 E5;B2 B3 C3 D3` | 121 | 110 | 45.12% | — |
| 164 | Ink | normal | 24 | 13 | `B5 C5 C7 B7 B5;B6 C6` | 206 | 205 | 80.27% | — |
| 165 | Vine | normal | 26 | 14 | `D4 D5 C5 C6;F5 E5 E4 E3 D3 D2` | 207 | 205 | 80.47% | — |
| 166 | — | normal | 36 | 17 | `G6;H2 H3 G3` | 199 | 192 | 76.37% | — |
| 167 | — | normal | 24 | 12 | `C1 F1 F6 C6 C1;E2 D2 D3` | 210 | 206 | 81.25% | — |
| 168 | Mercury | hard | 17 | 11 | `F7;B3 C3` | 128 | 131 | 50.59% | — |
| 169 | — | normal | 29 | 15 | `A3 C3 C6 A6 A3;C4` | 203 | 199 | 78.52% | — |
| 170 | — | normal | 27 | 11 | `D4 G3;B5 B4 B3 C3 D3` | 212 | 216 | 83.59% | — |
| 171 | Mercury | normal | 34 | 18 | `G2 H2 H3 G3 F3;E2 F2 F3` | 210 | 202 | 80.47% | — |
| 172 | — | normal | 24 | 11 | `D1 E2 D3 C2 D1;F7` | 214 | 208 | 82.42% | — |
| 173 | Ink | hard | 17 | 6 | `C2 D2 D1;E2 G4 E6 C4 E2` | 144 | 126 | 52.73% | — |
| 174 | Vine | normal | 36 | 18 | `E6 F6 F7 E7 E6;E4 D4 D3 D2` | 203 | 209 | 80.47% | — |
| 175 | — | normal | 30 | 11 | `D4;F5` | 209 | 200 | 79.88% | — |
| 176 | — | normal | 24 | 12 | `C5;C7` | 214 | 201 | 81.05% | — |
| 177 | — | normal | 24 | 7 | `E6 F6 F7 E7 E6;D4` | 204 | 214 | 81.64% | — |
| 178 | — | normal | 24 | 15 | `B4 C4 C5;F2 F3` | 211 | 208 | 81.84% | — |
| 179 | — | normal | 24 | 6 | `G1;D3 E4 D5 C4 D3` | 207 | 205 | 80.47% | — |
| 180 | Ink | normal | 36 | 12 | `F2 G3 F4 E3 F2;A5 A6 B6 B5` | 203 | 215 | 81.64% | — |
| 181 | Ink | hard | 23 | 8 | `B3 C3 C2 D3 E4;F4` | 122 | 138 | 50.78% | — |
| 182 | — | tutorial | 28 | 7 | `D4;G4` | 256 | 256 | 100.00% | — |
| 183 | — | normal | 25 | 11 | `G2 H2 H5 G5 G2;E2` | 199 | 197 | 77.34% | — |
| 184 | Mercury | normal | 30 | 12 | `D4 G4 G6 D6 D4;E3 E4 D4 D3` | 208 | 206 | 80.86% | — |
| 185 | Vine | normal | 36 | 17 | `F5 F4 F3 G3 G2;C6 C5 D5 E5 E6` | 198 | 206 | 78.91% | — |
| 186 | Mercury | normal | 32 | 11 | `A2 B2 B1;G3 H3 H6 G6 G3` | 204 | 203 | 79.49% | — |
| 187 | Ink | normal | 26 | 13 | `C2 E2 E4 C4 C2;F6` | 213 | 211 | 82.81% | — |
| 188 | Ink | hard | 17 | 5 | `C6 D6 D5 E5 E6;G3 F3 E3` | 135 | 140 | 53.71% | — |
| 189 | Vine | normal | 25 | 9 | `G6 G7 F7;D2 E2 F2 G2` | 199 | 198 | 77.54% | — |
| 190 | Vine | normal | 26 | 14 | `C4;G7 H7 H8 G8 G7` | 196 | 191 | 75.59% | — |
| 191 | — | normal | 29 | 13 | `E2 F2 F4 E4 E2;F5 G5 G4` | 207 | 214 | 82.23% | — |
| 192 | — | normal | 29 | 16 | `F3 E3 D3;D7 D6 D5` | 209 | 188 | 77.54% | — |
| 193 | Vine | normal | 31 | 13 | `B4;B5 B4 C4 D4` | 206 | 200 | 79.30% | — |
| 194 | — | hard | 18 | 10 | `B3 C4 D5 C5 D4 E5 F4 E4;H3` | 125 | 144 | 52.54% | — |
| 195 | Ink | normal | 27 | 7 | `C4;F2 H4 F6 D4 F2` | 200 | 205 | 79.10% | — |
| 196 | Vine | normal | 24 | 12 | `D7 E7 E8 D8 D7;G6 G7 G8` | 204 | 194 | 77.73% | — |
| 197 | — | normal | 28 | 9 | `F4 G4 G3;F2 H4 F6 D4 F2` | 210 | 205 | 81.05% | — |
| 198 | Vine | normal | 36 | 12 | `G7;D6 E6 E7 F7 F6` | 203 | 190 | 76.76% | — |
| 199 | — | normal | 29 | 15 | `C4 E4 E6 C6 C4;C2 B2 A2` | 199 | 203 | 78.52% | — |
| 200 | Vine | normal | 36 | 11 | `E1 E2 D2;B2 B3 A3 A4` | 198 | 210 | 79.69% | — |
| 201 | Mercury | hard | 19 | 12 | `B3 C3 D3 E3 F3 G3 G4 G5;G2` | 139 | 127 | 51.95% | — |
| 202 | — | normal | 28 | 10 | `F1 H3 F5 D3 F1;C4` | 210 | 213 | 82.62% | — |
| 203 | — | normal | 27 | 11 | `F1;F3 G3 G5 F5 F3` | 205 | 215 | 82.03% | — |
| 204 | — | normal | 28 | 8 | `D5;F2 E2 D2 D3 D4` | 205 | 199 | 78.91% | — |
| 205 | Vine | normal | 24 | 8 | `A1 C1 C4 A4 A1;D7` | 211 | 212 | 82.62% | — |
| 206 | — | normal | 24 | 4 | `B1 E1 E7 B7 B1;E3` | 200 | 210 | 80.08% | — |
| 207 | — | hard | 20 | 8 | `F5 F4 E4 E3;B2 C3 B4 A3 B2` | 127 | 139 | 51.95% | — |
| 208 | Vine | normal | 36 | 18 | `F6 E6 E5 E4;G4 F4 E4 D4` | 208 | 205 | 80.66% | — |
| 209 | Vine | normal | 31 | 14 | `C2 C3 D3;D3 D4 E4 F4 F5` | 208 | 215 | 82.62% | — |
| 210 | — | normal | 27 | 15 | `D2;B3 E3 E7 B7 B3` | 206 | 222 | 83.59% | — |
| 211 | — | normal | 35 | 12 | `B3;D2 F2 F6 D6 D2` | 200 | 207 | 79.49% | — |
| 212 | Flower | normal | 26 | 9 | `C5;E6` | 204 | 207 | 80.27% | — |
| 213 | Flower | hard | 16 | 9 | `B6 B5 C5 D5;G3 F3` | 129 | 115 | 47.66% | — |
| 214 | Ink | normal | 30 | 18 | `G4 G3 F3;B3 B4 C4 D4 E4` | 207 | 201 | 79.69% | — |
| 215 | Mercury | normal | 36 | 19 | `E4;D6 D7 C7 C6` | 215 | 215 | 83.98% | — |
| 216 | — | normal | 24 | 11 | `G5 F5 E5;D1 D2 E2` | 210 | 201 | 80.27% | — |
| 217 | Flower | normal | 25 | 11 | `C4;B5 F5 F8 B8 B5` | 205 | 197 | 78.52% | — |
| 218 | Vine | normal | 31 | 13 | `D4;D7` | 209 | 216 | 83.01% | — |
| 219 | Vine | normal | 28 | 9 | `B1 F1 F6 B6 B1;C3` | 203 | 206 | 79.88% | — |
| 220 | Ink | normal | 34 | 14 | `B4 B3 B2;E4` | 200 | 205 | 79.10% | — |
| 221 | Mercury | hard | 24 | 11 | `D1 F1 F3 D3 D1;E6` | 127 | 119 | 48.05% | — |
| 222 | — | normal | 24 | 13 | `B6;C5 C4 B4 B3 A3` | 210 | 209 | 81.84% | — |
| 223 | Vine | normal | 35 | 7 | `B4 B3 B2;G2 H3 G4 F3 G2` | 205 | 215 | 82.03% | — |
| 224 | Mercury | normal | 29 | 11 | `C4;D3` | 207 | 200 | 79.49% | — |
| 225 | Flower | normal | 25 | 16 | `E4;C3 D4 C5 B4 C3` | 203 | 194 | 77.54% | — |
| 226 | Flower | hard | 16 | 5 | `D6 C6 C5;G6 H7 G8 F7 G6` | 125 | 136 | 50.98% | — |
| 227 | Mercury | normal | 28 | 14 | `D1 E1 E2 D2 D1;C2 C3 C4 D4` | 203 | 210 | 80.66% | — |
| 228 | Ink | normal | 24 | 11 | `B3 C3 C2 C1;D1 F1 F8 D8 D1` | 206 | 207 | 80.66% | — |
| 229 | — | normal | 30 | 10 | `G2 H3 G4 F3 G2;E4` | 210 | 203 | 80.66% | — |
| 230 | — | normal | 24 | 9 | `B5 E5 E7 B7 B5;E5 D5 C5` | 203 | 210 | 80.66% | — |
| 231 | — | normal | 29 | 12 | `E4;E5 E4 F4 F3` | 205 | 212 | 81.45% | — |
| 232 | Flower | normal | 33 | 7 | `D2 C2 C1;G3 H3 H5 G5 G3` | 210 | 220 | 83.98% | — |
| 233 | Mercury | normal | 31 | 11 | `G4;D6 F6 F8 D8 D6` | 211 | 220 | 84.18% | — |
| 234 | Vine | normal | 36 | 13 | `F5 E5 E4;E8 D8 C8 C7 C6 C5 D5 E5` | 206 | 195 | 78.32% | — |
| 235 | Ink | normal | 36 | 20 | `B2 B2;E5` | 207 | 204 | 80.27% | — |
| 236 | Ink | normal | 36 | 13 | `E4 F4 F5;F6` | 200 | 190 | 76.17% | — |
| 237 | Mercury | hard | 18 | 12 | `E3;C2` | 128 | 109 | 46.29% | — |
| 238 | Vine | normal | 28 | 10 | `F3;D4` | 210 | 209 | 81.84% | — |
| 239 | Ink | normal | 28 | 8 | `F5 G6 F7 E6 F5;D2 G2 G3 D3 D2` | 209 | 213 | 82.42% | — |
| 240 | Flower | normal | 28 | 7 | `C6 D7 C8 B7 C6;F2` | 205 | 222 | 83.40% | — |
| 241 | Mercury | normal | 33 | 15 | `B4 C4 D4 E4 F4;C4 D4 D8 C8 C4` | 210 | 211 | 82.23% | — |
| 242 | Mercury | normal | 26 | 15 | `B4 C4;D5` | 205 | 205 | 80.08% | — |
| 243 | Vine | hard | 24 | 5 | `H4 G4 F4;D5` | 133 | 120 | 49.41% | — |
| 244 | Vine | normal | 36 | 15 | `D1 C1 C2 C3 B3;C6` | 210 | 208 | 81.64% | — |
| 245 | Mercury | normal | 31 | 17 | `G2 H2 H5 G5 G2;F1 E1 D1 D2 D3` | 209 | 198 | 79.49% | — |
| 246 | — | normal | 24 | 16 | `A3 H3 H5 A5 A3;E7 D7 C7 C6` | 206 | 206 | 80.47% | — |
| 247 | Ink | normal | 30 | 14 | `C5 D5 D4;D6 D5 D4` | 198 | 200 | 77.73% | — |
| 248 | Mercury | hard | 21 | 10 | `C5 D5 D6 D7;B2 B3 B4 B5` | 128 | 130 | 50.39% | — |
| 249 | — | normal | 25 | 11 | `C6 C5 D5;E7 E6 E5 E4 E3` | 200 | 204 | 78.91% | — |
| 250 | Flower | normal | 36 | 14 | `D7 F7 F8 D8 D7;C4 C3 D3 D4` | 199 | 208 | 79.49% | — |
| 251 | Vine | normal | 28 | 10 | `E4;C8 C7 D7 E7 F7 F6` | 206 | 209 | 81.05% | — |
| 252 | Ink | normal | 30 | 10 | `F5;C5 F5 F6 C6 C5` | 198 | 200 | 77.73% | — |
| 253 | Vine | normal | 36 | 10 | `E5;G5` | 209 | 214 | 82.62% | — |
| 254 | — | hard | 24 | 14 | `F3 H3 H4 F4 F3;B4` | 122 | 116 | 46.48% | — |
| 255 | — | normal | 25 | 9 | `D4;A5 A4 B4 B5` | 212 | 218 | 83.98% | — |
| 256 | Ink | normal | 24 | 8 | `C4;C4 F4 F7 C7 C4` | 204 | 210 | 80.86% | — |
| 257 | Mercury | normal | 30 | 11 | `D4 E4 E3 D3 C3 C4;C1 C2 D2` | 205 | 205 | 80.08% | — |
| 258 | — | normal | 32 | 18 | `B2 C2 D2 E2;E5 D5 D4` | 211 | 213 | 82.81% | — |
| 259 | Ink | normal | 28 | 12 | `F4;C4` | 205 | 203 | 79.69% | — |
| 260 | Mercury | normal | 29 | 6 | `D4 F6 D8 B6 D4;D5 E6 D7 C6 D5` | 204 | 208 | 80.47% | — |
