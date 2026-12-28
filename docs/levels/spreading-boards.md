# Spreading boards and direct hits

Board version 88 covers all 260 playable levels. The [schedule](../campaign.md#schedule) lists the debuts. The [board plan](mechanic-plan.csv) includes opening and refill opportunities. Saved boards retain their previous definitions until restart.

Each of the 120 spreading boards has an 8 × 8 grid and one spreading mechanic. Mercury appears on 48 boards, Vines on 42, Ink on 22 and Flowers on 8.

## Calibration

Run `dart test/blind_difficulty.dart --check --choices` after both blind-player suites pass. Each group plays 256 seeded campaigns with persistent practice and adaptive pace. The groups use separate seed ranges. All 260 combined clear rates meet their [targets](../product-requirements.md#level-validation). The unchanged opening ten range from 95.31% to 99.61%, above the 75% floor. The two-group Wilson check found no confirmed misses.

The sustained-use audit found no gaps in levels 221–260. The [checklist](campaign-checklist.md) tracks unresolved checks.

Fastest counts moves in the shortest stored win. The reference opening gives the first two gestures of a three-star clear. A companion counts as one goal.

| Deal | Spreader | Target group | Limit | Fastest | Reference opening | First | Holdout | Clear rate | Outside band |
|---|---|---|---:|---:|---|---:|---:|---:|---|
| 001 | — | onboarding | 27 | 15 | `A4 B4;A2 C2 C4 A4 A2` | 253 | 253 | 98.83% | — |
| 002 | — | onboarding | 25 | 14 | `B2 D2 D4 B4 B2;D5 E5 E6 D6` | 253 | 254 | 99.02% | — |
| 003 | — | onboarding | 30 | 12 | `B1 B2 A2 A3;A3 A4 B4 B5 B6` | 254 | 256 | 99.61% | — |
| 004 | — | onboarding | 28 | 11 | `C3 D3;C3 F3 F4 C4 C3` | 254 | 254 | 99.22% | — |
| 005 | — | onboarding | 35 | 19 | `A4 B4 B3;B4` | 243 | 245 | 95.31% | — |
| 006 | — | onboarding | 33 | 15 | `E2 G2 G4 E4 E2;B5 B4 C4 D4` | 255 | 253 | 99.22% | — |
| 007 | — | onboarding | 35 | 22 | `D2 D1;E2 G2 G6 E6 E2` | 250 | 251 | 97.85% | — |
| 008 | — | onboarding | 24 | 10 | `B3 D3 D6 B6 B3;F2 F3 F4 E4` | 254 | 253 | 99.02% | — |
| 009 | — | onboarding | 36 | 10 | `B4 B5 C5 D5 E5;E5 E6` | 253 | 252 | 98.63% | — |
| 010 | — | onboarding | 24 | 9 | `H7 G7;B2 C2 C4 B4 B2` | 251 | 253 | 98.44% | — |
| 011 | — | tutorial | 36 | 15 | `C1 C2;A2 B2` | 253 | 254 | 99.02% | — |
| 012 | — | normal | 36 | 18 | `B1 C1 D1 E1;C1 B1 A1` | 204 | 184 | 75.78% | — |
| 013 | — | normal | 33 | 18 | `C2 E2 E3 C3 C2;D6 D5 E5 E4` | 212 | 204 | 81.25% | — |
| 014 | — | normal | 26 | 15 | `F2 F3;E3` | 204 | 213 | 81.45% | — |
| 015 | — | normal | 34 | 15 | `C3 C4 B4 B5 C5;G1 F1 F2` | 213 | 214 | 83.40% | — |
| 016 | — | tutorial | 36 | 6 | `C1 D2 C3 B2 C1;E5 D5 D6` | 256 | 256 | 100.00% | — |
| 017 | — | hard | 20 | 12 | `G1 F1 E1 E2 D2;F3 F2` | 141 | 125 | 51.95% | — |
| 018 | — | normal | 34 | 12 | `C6 H6 H7 C7 C6;D1 D2 D3` | 207 | 211 | 81.64% | — |
| 019 | — | tutorial | 36 | 4 | `A2;C3 D4 C5 B4 C3` | 256 | 256 | 100.00% | — |
| 020 | — | normal | 36 | 7 | `D2 F4 D6 B4 D2;D3 D4 D5 C5 C4` | 199 | 204 | 78.71% | — |
| 021 | — | normal | 36 | 9 | `E2 D2 D3 C3 C2;B3 G3 G4 B4 B3` | 208 | 205 | 80.66% | — |
| 022 | — | normal | 25 | 3 | `E3 E2 D2 D3 C3;B4 C5 B6 A5 B4` | 217 | 206 | 82.62% | — |
| 023 | — | normal | 24 | 9 | `F5 E5 D5;E5` | 204 | 202 | 79.30% | — |
| 024 | — | hard | 18 | 7 | `E2;D1 E1 F1 F2 F3` | 124 | 140 | 51.56% | — |
| 025 | — | normal | 28 | 11 | `A4 A3 B3;B4 C4 C5 D5 D6` | 220 | 215 | 84.96% | — |
| 026 | — | tutorial | 36 | 10 | `A2 B2;C4 D4` | 256 | 256 | 100.00% | — |
| 027 | — | normal | 30 | 12 | `D5 E5 E4;A4 A3 B3 C3 C2` | 187 | 202 | 75.98% | — |
| 028 | — | normal | 30 | 8 | `A5 A4 B4;B2 G2 G6 B6 B2` | 210 | 203 | 80.66% | — |
| 029 | — | normal | 28 | 16 | `B6 C6 C5 D5;F3 F4 F5 E5` | 199 | 205 | 78.91% | — |
| 030 | — | normal | 24 | 14 | `D3;D6 E6` | 197 | 200 | 77.54% | — |
| 031 | — | normal | 28 | 10 | `B2 C2 C3 D3 D2;D5 E5 E6 F6 F7` | 199 | 198 | 77.54% | — |
| 032 | — | normal | 24 | 12 | `C2 D3 C4 B3 C2;D6 C6 C5` | 199 | 205 | 78.91% | — |
| 033 | — | normal | 25 | 10 | `E2 D2 D3 D4;D4` | 203 | 196 | 77.93% | — |
| 034 | — | tutorial | 36 | 13 | `A5 B5 C5 D5 E5;E5` | 255 | 256 | 99.80% | — |
| 035 | — | hard | 23 | 11 | `C5 C4 B4 B3;D2 C2 C3 B3` | 145 | 136 | 54.88% | — |
| 036 | — | tutorial | 36 | 7 | `E3;F5 F4` | 256 | 256 | 100.00% | — |
| 037 | — | normal | 36 | 10 | `E5 E4 D4 C4;C7 C6 C5 C4` | 203 | 194 | 77.54% | — |
| 038 | — | normal | 32 | 9 | `E4 G6 E8 C6 E4;F3 F2` | 209 | 213 | 82.42% | — |
| 039 | — | normal | 25 | 13 | `A4 A5 B5 C5 C4;A5 A4 B4 C4` | 194 | 193 | 75.59% | — |
| 040 | — | normal | 29 | 11 | `G3 G2;E3` | 214 | 217 | 84.18% | — |
| 041 | — | normal | 25 | 14 | `E1;F2 F1` | 193 | 209 | 78.52% | — |
| 042 | — | hard | 21 | 14 | `C2;D1 D2 D3` | 137 | 139 | 53.91% | — |
| 043 | — | tutorial | 36 | 5 | `A4 B4 B3 C3 D3 D4;D4` | 255 | 256 | 99.80% | — |
| 044 | — | normal | 25 | 12 | `B5 C5 C6;E5 D5` | 208 | 201 | 79.88% | — |
| 045 | — | tutorial | 36 | 13 | `D3;G4 D4 D2 G2 G4` | 254 | 255 | 99.41% | — |
| 046 | — | normal | 29 | 16 | `D4;F3` | 203 | 211 | 80.86% | — |
| 047 | — | normal | 24 | 10 | `E1 D1 C1 B1;B1 B2` | 214 | 204 | 81.64% | — |
| 048 | — | normal | 27 | 12 | `C6 G6 G7 C7 C6;G4 G5 F5` | 211 | 208 | 81.84% | — |
| 049 | — | extraHard | 9 | 6 | `D3;D3 D4 C4` | 58 | 57 | 22.46% | — |
| 050 | — | normal | 36 | 18 | `G7 F7 E7 D7 C7;C4 C5 B5 A5` | 212 | 203 | 81.05% | — |
| 051 | — | normal | 24 | 14 | `F2;B4 C5 B6 A5 B4` | 220 | 210 | 83.98% | — |
| 052 | Mercury | tutorial | 36 | 8 | `A1 A2;B6 C6 D6 E6` | 255 | 256 | 99.80% | — |
| 053 | Mercury | normal | 25 | 9 | `B6 G6 G8 B8 B6;A2` | 208 | 205 | 80.66% | — |
| 054 | Mercury | hard | 17 | 10 | `C2 D3 C4 B3 C2;D5 C5 B5` | 130 | 133 | 51.37% | — |
| 055 | Mercury | normal | 31 | 12 | `F3 E3 D3 C3;A8 B8 B7 C7` | 203 | 215 | 81.64% | — |
| 056 | — | normal | 24 | 14 | `B4 B3 C3 D3;C3 C4 B4` | 212 | 216 | 83.59% | — |
| 057 | Mercury | normal | 25 | 10 | `D6 C6 C7;C3 C2 D2 D1` | 188 | 204 | 76.56% | — |
| 058 | — | normal | 28 | 9 | `G1 F1 F2;G3 G2 F2` | 203 | 204 | 79.49% | — |
| 059 | Mercury | normal | 24 | 8 | `A6;G4 H4 H5 G5 G4` | 189 | 201 | 76.17% | — |
| 060 | Mercury | normal | 31 | 11 | `E2;D2 D1 C1` | 216 | 217 | 84.57% | — |
| 061 | — | hard | 24 | 10 | `D2 H2 H3 D3 D2;A4` | 141 | 135 | 53.91% | — |
| 062 | — | normal | 25 | 13 | `A1 D1 D3 A3 A1;D1 D2 D3 D4 D5` | 207 | 191 | 77.73% | — |
| 063 | — | normal | 35 | 9 | `E5;E7` | 211 | 208 | 81.84% | — |
| 064 | Mercury | normal | 25 | 13 | `A8 B8 B7;B7 B6` | 199 | 199 | 77.73% | — |
| 065 | — | normal | 35 | 21 | `B7 B6;C3 D3 E3` | 208 | 207 | 81.05% | — |
| 066 | Mercury | extraHard | 11 | 6 | `A7 G7 G8 A8 A7;C3 B3 B4 B5` | 54 | 63 | 22.85% | — |
| 067 | — | tutorial | 36 | 11 | `A4 A3 B3 C3 C4 B4 B5;B5` | 255 | 256 | 99.80% | — |
| 068 | — | normal | 26 | 8 | `F3 F4 E4 E5 F5;F4` | 201 | 208 | 79.88% | — |
| 069 | — | normal | 25 | 10 | `F3 G4 F5 E4 F3;B3 A3 A2` | 210 | 214 | 82.81% | — |
| 070 | Mercury | normal | 34 | 12 | `D1 C1 C2;C4` | 211 | 216 | 83.40% | — |
| 071 | Mercury | normal | 29 | 9 | `A5 B5 B8 A8 A5;E3` | 205 | 193 | 77.73% | — |
| 072 | Mercury | normal | 30 | 16 | `A6 C6 C7 A7 A6;B3 C3 C2 D2` | 213 | 215 | 83.59% | — |
| 073 | Mercury | normal | 28 | 14 | `B4 D4 D6 B6 B4;D3 D2 D1` | 219 | 202 | 82.23% | — |
| 074 | — | normal | 28 | 5 | `H3 G3 F3 F2 G2;G4` | 194 | 193 | 75.59% | — |
| 075 | Mercury | hard | 20 | 11 | `A2 B2 B4 A4 A2;D4 D5 E5 E6 E7` | 122 | 129 | 49.02% | — |
| 076 | — | normal | 25 | 14 | `A2 B2 B4 A4 A2;C4 D4 D3` | 215 | 209 | 82.81% | — |
| 077 | — | normal | 24 | 16 | `C4 D4 D5 C5;A2 B2 B3` | 183 | 207 | 76.17% | — |
| 078 | — | normal | 31 | 10 | `A3 C3 C4 A4 A3;D5` | 213 | 219 | 84.38% | — |
| 079 | — | normal | 24 | 12 | `B4 A4 A5 B5;G6 G5 G4` | 214 | 214 | 83.59% | — |
| 080 | Mercury | normal | 24 | 5 | `B1;F4 F7 E7 E4 F4` | 217 | 213 | 83.98% | — |
| 081 | — | normal | 29 | 9 | `E2 H2 H3 E3 E2;D2 G2 G3 D3 D2` | 198 | 215 | 80.66% | — |
| 082 | — | normal | 32 | 16 | `A5 G5 G6 A6 A5;C1 C2 B2` | 203 | 207 | 80.08% | — |
| 083 | — | extraHard | 14 | 8 | `F2 F3 G3;H3 H2 G2 F2` | 52 | 71 | 24.02% | — |
| 084 | — | normal | 28 | 16 | `B8 C8 D8 E8 F8;F8 F7 F6` | 207 | 204 | 80.27% | — |
| 085 | — | normal | 36 | 14 | `F3 G4 F5 E4 F3;G5 F5 F4` | 192 | 205 | 77.54% | — |
| 086 | — | normal | 27 | 6 | `B1 C2 B3 A2 B1;A6 D6 D7 A7 A6` | 206 | 221 | 83.40% | — |
| 087 | Mercury | normal | 24 | 12 | `D2;A4` | 202 | 195 | 77.54% | — |
| 088 | — | extraHard | 14 | 9 | `F2 F3 F4;E7` | 62 | 75 | 26.76% | — |
| 089 | Mercury | normal | 32 | 10 | `E5;C5 D5` | 200 | 187 | 75.59% | — |
| 090 | — | normal | 30 | 10 | `E3;A6 B6 C6 D6 D5` | 206 | 210 | 81.25% | — |
| 091 | — | normal | 25 | 14 | `A3 B3 B4;C3 B3 B2 A2` | 198 | 189 | 75.59% | — |
| 092 | Vine | tutorial | 36 | 19 | `B6 B5 B4;B4 E4 E6 B6 B4` | 256 | 252 | 99.22% | — |
| 093 | Vine | normal | 34 | 11 | `F7 F6 E6;B3 B4 B5 A5 A4` | 211 | 213 | 82.81% | — |
| 094 | — | normal | 24 | 12 | `B4 A4 A3;A1 B1` | 194 | 218 | 80.47% | — |
| 095 | — | normal | 24 | 10 | `C5;C3 C4 B4 A4` | 201 | 206 | 79.49% | — |
| 096 | Mercury | normal | 29 | 12 | `B7 H7 H8 B8 B7;F4 F3 F2` | 213 | 204 | 81.45% | — |
| 097 | Vine | extraHard | 13 | 5 | `G5 H5 H7 G7 G5;D5` | 69 | 60 | 25.20% | — |
| 098 | Vine | normal | 27 | 7 | `C5;B1 B2 A2` | 213 | 211 | 82.81% | — |
| 099 | Mercury | normal | 27 | 6 | `A2;E5 E4` | 195 | 200 | 77.15% | — |
| 100 | Vine | normal | 26 | 12 | `F1 F2 E2 D2;A3 B3 C3` | 208 | 212 | 82.03% | — |
| 101 | Mercury | normal | 26 | 12 | `A1 A2;G3` | 213 | 197 | 80.08% | — |
| 102 | — | tutorial | 36 | 15 | `C4;E4` | 256 | 255 | 99.80% | — |
| 103 | — | hard | 16 | 8 | `C5 E5 E7 C7 C5;F5 G6 F7 E6 F5` | 139 | 123 | 51.17% | — |
| 104 | Mercury | normal | 27 | 11 | `H3 G3 G2 F2;F1 G1` | 208 | 205 | 80.66% | — |
| 105 | Mercury | normal | 26 | 15 | `D2 G2 G3 D3 D2;H4 G4` | 210 | 211 | 82.23% | — |
| 106 | — | normal | 28 | 14 | `D5 D6;D3 D2` | 201 | 212 | 80.66% | — |
| 107 | Mercury | normal | 30 | 11 | `A4 B4 B5 A5 A4;B3` | 192 | 214 | 79.30% | — |
| 108 | Vine | hard | 24 | 13 | `F3 E3 E2;C3 D3 E3 E2` | 126 | 128 | 49.61% | — |
| 109 | — | normal | 35 | 7 | `F6 G7 F8 E7 F6;D4` | 199 | 190 | 75.98% | — |
| 110 | Mercury | normal | 35 | 10 | `F6 H6 H7 F7 F6;F6` | 207 | 215 | 82.42% | — |
| 111 | — | normal | 32 | 8 | `A1 B1 B4 A4 A1;D2 E2 E3 E4 D4` | 203 | 196 | 77.93% | — |
| 112 | Vine | normal | 28 | 11 | `G1 H1 H2 G2 G1;D3` | 204 | 213 | 81.45% | — |
| 113 | — | hard | 24 | 14 | `A5 B5 C5;C5 D5` | 125 | 118 | 47.46% | — |
| 114 | Vine | normal | 27 | 15 | `C3 C2 D2 D3;E5` | 194 | 205 | 77.93% | — |
| 115 | — | normal | 28 | 12 | `A2 D2 D5 A5 A2;D4 D3 E3 F3 F4` | 223 | 208 | 84.18% | — |
| 116 | — | normal | 31 | 17 | `C4;D4` | 213 | 211 | 82.81% | — |
| 117 | — | normal | 24 | 6 | `B3;F1 G2 F3 E2 F1` | 207 | 195 | 78.52% | — |
| 118 | — | normal | 24 | 11 | `B4 B5 B6 A6;G3 F3 E3 E4 E5` | 219 | 203 | 82.42% | — |
| 119 | Vine | normal | 25 | 7 | `G2 F2 E2;E7 D7 C7 B7 A7` | 209 | 203 | 80.47% | — |
| 120 | Vine | normal | 36 | 14 | `B6 C6 C7;A3 F3 F4 A4 A3` | 202 | 198 | 78.13% | — |
| 121 | — | hard | 19 | 10 | `C5 D5 D6;D6 C6` | 121 | 137 | 50.39% | — |
| 122 | — | tutorial | 34 | 7 | `C3;F6 F5 G5` | 256 | 256 | 100.00% | — |
| 123 | — | normal | 28 | 11 | `C3 D3 D2;E5 E6 F6` | 210 | 213 | 82.62% | — |
| 124 | Mercury | normal | 34 | 7 | `B1;D3 D4 E4` | 193 | 195 | 75.78% | — |
| 125 | Vine | normal | 31 | 6 | `B2 G2 G7 B7 B2;B3 A3 A4 A5 B5` | 205 | 196 | 78.32% | — |
| 126 | — | hard | 16 | 10 | `B1 E1 E3 B3 B1;C1 C2` | 112 | 135 | 48.24% | — |
| 127 | Vine | normal | 24 | 13 | `C1 D2 C3 B2 C1;D6` | 206 | 216 | 82.42% | — |
| 128 | — | normal | 24 | 8 | `A6 B6 B7 A7 A6;B7` | 218 | 213 | 84.18% | — |
| 129 | Mercury | normal | 24 | 11 | `D7 D6 E6 E5 E4;H2 H1 G1` | 214 | 205 | 81.84% | — |
| 130 | Vine | normal | 26 | 10 | `A3 E3 E5 A5 A3;E5 E4 D4` | 203 | 218 | 82.23% | — |
| 131 | Mercury | normal | 24 | 11 | `E5 F5 F6 E6 E5;D6 D5 C5` | 214 | 219 | 84.57% | — |
| 132 | Mercury | extraHard | 15 | 8 | `A7 A6 B6;C7 B7 B6` | 69 | 59 | 25.00% | — |
| 133 | — | normal | 25 | 9 | `E6 F7 E8 D7 E6;F3` | 216 | 212 | 83.59% | — |
| 134 | Vine | normal | 36 | 11 | `E6;C5` | 222 | 213 | 84.96% | — |
| 135 | — | normal | 24 | 13 | `E4;E6` | 207 | 211 | 81.64% | — |
| 136 | Vine | normal | 29 | 14 | `D1 E2 D3 C2 D1;D5 E6 D7 C6 D5` | 204 | 208 | 80.47% | — |
| 137 | — | normal | 24 | 3 | `C7 B7 B6 C6;E6 D6` | 201 | 211 | 80.47% | — |
| 138 | Vine | normal | 24 | 7 | `H8 G8 G7 F7;G3 H4 G5 F4 G3` | 203 | 216 | 81.84% | — |
| 139 | — | normal | 28 | 11 | `D3 C3;C4 D5 C6 B5 C4` | 209 | 203 | 80.47% | — |
| 140 | — | normal | 24 | 9 | `D2 E2 F2 F3 F4;C7` | 228 | 207 | 84.96% | — |
| 141 | — | hard | 22 | 11 | `C5 B5 B6 C6 D6 E6 E7;F4` | 131 | 133 | 51.56% | — |
| 142 | — | tutorial | 36 | 12 | `C3;E2` | 255 | 255 | 99.61% | — |
| 143 | Vine | normal | 32 | 11 | `C2 E2 E8 C8 C2;F6 E6 E5 D5` | 205 | 205 | 80.08% | — |
| 144 | Mercury | normal | 35 | 15 | `E4;F5 F6 E6 E7` | 210 | 215 | 83.01% | — |
| 145 | Vine | normal | 24 | 7 | `E6 E5 D5 D4 C4;A2` | 202 | 204 | 79.30% | — |
| 146 | Mercury | normal | 24 | 11 | `B2 B1 A1;B2 B1 A1` | 212 | 199 | 80.27% | — |
| 147 | Vine | normal | 29 | 16 | `A4 B4 B3 C3;B4` | 204 | 206 | 80.08% | — |
| 148 | Vine | hard | 22 | 13 | `F3 E3 D3 D4;D5` | 124 | 125 | 48.63% | — |
| 149 | — | normal | 26 | 12 | `C6 E6 E8 C8 C6;D3` | 222 | 213 | 84.96% | — |
| 150 | — | normal | 25 | 13 | `E7;G5 G4 F4 F3` | 209 | 222 | 84.18% | — |
| 151 | — | normal | 24 | 8 | `C5 D6 C7 B6 C5;D2` | 203 | 207 | 80.08% | — |
| 152 | Ink | normal | 29 | 3 | `A3 B3 B4;E6 F7 E8 D7 E6` | 219 | 209 | 83.59% | — |
| 153 | Ink | normal | 24 | 5 | `A4 A3 B3;C5 C4 B4` | 214 | 206 | 82.03% | — |
| 154 | — | normal | 29 | 10 | `C5 D6 C7 B6 C5;G6 G7 F7` | 206 | 210 | 81.25% | — |
| 155 | — | normal | 24 | 7 | `E4 B2;G2 F2 E2 E3` | 215 | 208 | 82.62% | — |
| 156 | — | normal | 24 | 6 | `G5 H6 G7 F6 G5;D2 D3 D4` | 215 | 211 | 83.20% | — |
| 157 | Ink | hard | 16 | 8 | `D1 E1 E7 D7 D1;D7 B8` | 121 | 141 | 51.17% | — |
| 158 | — | normal | 29 | 10 | `B6 B5 C5 C6 C7 D7 D6;D6 D5` | 207 | 208 | 81.05% | — |
| 159 | Ink | normal | 27 | 18 | `A5 B5 C5 C6 B6;D2 F2 F5 D5 D2` | 206 | 210 | 81.25% | — |
| 160 | Mercury | normal | 26 | 11 | `B1 G1 G4 B4 B1;B2 G2 G6 B6 B2` | 200 | 212 | 80.47% | — |
| 161 | — | normal | 24 | 13 | `C2 C3 C4 D4 D5;B2 B3 A3` | 216 | 205 | 82.23% | — |
| 162 | Ink | tutorial | 36 | 6 | `D4;G4` | 256 | 256 | 100.00% | — |
| 163 | Vine | hard | 21 | 8 | `E8 E7 E6 E5;B2 B3 C3 D3` | 130 | 125 | 49.80% | — |
| 164 | Ink | normal | 24 | 10 | `D1 C1 C2 C3;D2 D3 D4 C4` | 210 | 217 | 83.40% | — |
| 165 | Vine | normal | 26 | 14 | `D4 D5 C5 C6;F5 E5 E4 E3 D3 D2` | 205 | 205 | 80.08% | — |
| 166 | — | normal | 36 | 17 | `G6;H2 H3 G3` | 194 | 192 | 75.39% | — |
| 167 | — | normal | 24 | 12 | `C1 F1 F6 C6 C1;E2 D2 D3` | 210 | 218 | 83.59% | — |
| 168 | Mercury | hard | 17 | 11 | `F7;B3 C3` | 126 | 117 | 47.46% | — |
| 169 | — | normal | 29 | 15 | `A3 C3 C6 A6 A3;C4` | 215 | 220 | 84.96% | — |
| 170 | — | normal | 27 | 14 | `D4 G3;B5 B4 B3 C3 D3` | 215 | 207 | 82.42% | — |
| 171 | Mercury | normal | 34 | 18 | `G2 H2 H3 G3 F3;E2 F2 F3` | 213 | 208 | 82.23% | — |
| 172 | — | normal | 24 | 11 | `D1 E2 D3 C2 D1;F7` | 203 | 209 | 80.47% | — |
| 173 | Ink | hard | 17 | 6 | `C2 D2 D1;E2 G4 E6 C4 E2` | 120 | 128 | 48.44% | — |
| 174 | Vine | normal | 36 | 15 | `E6 F6 F7 E7 E6;E4 D4 D3 D2` | 213 | 215 | 83.59% | — |
| 175 | — | normal | 30 | 10 | `D4;F5` | 198 | 206 | 78.91% | — |
| 176 | — | normal | 24 | 12 | `C5;C7` | 219 | 211 | 83.98% | — |
| 177 | — | normal | 24 | 7 | `E6 F6 F7 E7 E6;D4` | 195 | 202 | 77.54% | — |
| 178 | — | normal | 24 | 13 | `B4 C4 C5;F2 F3` | 199 | 212 | 80.27% | — |
| 179 | — | normal | 24 | 6 | `G1;D3 E4 D5 C4 D3` | 217 | 216 | 84.57% | — |
| 180 | Ink | normal | 36 | 11 | `F2 G3 F4 E3 F2;A5 A6 B6 B5` | 218 | 217 | 84.96% | — |
| 181 | Ink | hard | 23 | 8 | `B3 C3 C2 D3 E4;F4` | 115 | 132 | 48.24% | — |
| 182 | — | tutorial | 28 | 7 | `D4;G4` | 256 | 256 | 100.00% | — |
| 183 | — | normal | 25 | 11 | `G2 H2 H5 G5 G2;E2` | 204 | 199 | 78.71% | — |
| 184 | Mercury | normal | 30 | 12 | `D4 G4 G6 D6 D4;E3 E4 D4 D3` | 211 | 211 | 82.42% | — |
| 185 | Vine | normal | 36 | 17 | `F5 E5 E4 F4 F3 G3 G2;B1 B2 C2` | 208 | 216 | 82.81% | — |
| 186 | Mercury | normal | 32 | 11 | `A2 B2 B1;G3 H3 H6 G6 G3` | 198 | 218 | 81.25% | — |
| 187 | Ink | normal | 26 | 13 | `C2 E2 E4 C4 C2;F6` | 218 | 210 | 83.59% | — |
| 188 | Ink | hard | 17 | 9 | `G3 G4 F3 F4 E3;D5 E5 E6` | 137 | 136 | 53.32% | — |
| 189 | Vine | normal | 25 | 9 | `G6 G7 F7;D2 E2 F2 G2` | 195 | 212 | 79.49% | — |
| 190 | Vine | normal | 26 | 14 | `C4;G7 H7 H8 G8 G7` | 217 | 201 | 81.64% | — |
| 191 | — | normal | 29 | 13 | `E2 F2 F4 E4 E2;F5 G5 G4` | 214 | 211 | 83.01% | — |
| 192 | — | normal | 29 | 16 | `F3 E3 D3;D7 D6 D5` | 196 | 195 | 76.37% | — |
| 193 | Vine | normal | 31 | 13 | `B4;B5 B4 C4 D4` | 195 | 199 | 76.95% | — |
| 194 | — | hard | 18 | 9 | `B3 C4 D5 C5 D4 E5 F4 E4;H3` | 147 | 125 | 53.13% | — |
| 195 | Ink | normal | 27 | 7 | `C4;F2 H4 F6 D4 F2` | 213 | 213 | 83.20% | — |
| 196 | Vine | normal | 24 | 12 | `D7 E7 E8 D8 D7;G6 G7 G8` | 213 | 203 | 81.25% | — |
| 197 | — | normal | 28 | 9 | `F4 G4 G3;F2 H4 F6 D4 F2` | 208 | 210 | 81.64% | — |
| 198 | Vine | normal | 36 | 3 | `F3 G3 F4 E4 E5 D5;E1 G3 E5 C3 E1` | 205 | 200 | 79.10% | — |
| 199 | — | normal | 29 | 15 | `C4 E4 E6 C6 C4;C2 B2 A2` | 216 | 211 | 83.40% | — |
| 200 | Vine | normal | 31 | 16 | `F3 F2 E2 D2;G8 F8 E8` | 209 | 213 | 82.42% | — |
| 201 | Mercury | hard | 19 | 12 | `B3 C3 D3 E3 F3 G3 G4 G5;G2` | 114 | 133 | 48.24% | — |
| 202 | — | normal | 28 | 10 | `F1 H3 F5 D3 F1;C4` | 204 | 207 | 80.27% | — |
| 203 | — | normal | 27 | 11 | `F1;F3 G3 G5 F5 F3` | 209 | 218 | 83.40% | — |
| 204 | — | normal | 28 | 8 | `D5;F2 E2 D2 D3 D4` | 213 | 215 | 83.59% | — |
| 205 | Vine | normal | 24 | 8 | `A1 C1 C4 A4 A1;D7` | 211 | 211 | 82.42% | — |
| 206 | — | normal | 24 | 4 | `B1 E1 E7 B7 B1;E3` | 216 | 219 | 84.96% | — |
| 207 | — | hard | 20 | 8 | `F5 F4 E4 E3;B2 C3 B4 A3 B2` | 131 | 118 | 48.63% | — |
| 208 | Vine | normal | 36 | 16 | `E6 E5 E4;C5 C4 D4` | 200 | 187 | 75.59% | — |
| 209 | Vine | normal | 27 | 14 | `C2 C3 D3;D3 D4 E4 F4 F5` | 221 | 212 | 84.57% | — |
| 210 | — | normal | 27 | 15 | `D2;B3 E3 E7 B7 B3` | 213 | 222 | 84.96% | — |
| 211 | — | normal | 35 | 13 | `B3;D2 F2 F6 D6 D2` | 202 | 213 | 81.05% | — |
| 212 | Flower | normal | 26 | 8 | `C5;D5` | 219 | 214 | 84.57% | — |
| 213 | Flower | hard | 16 | 10 | `E3 G5 E7 C5 E3;G4 F4 F5 E5 D5` | 136 | 143 | 54.49% | — |
| 214 | Ink | normal | 30 | 11 | `G4 G3 F3;B3 B4 C4 D4 E4` | 198 | 204 | 78.52% | — |
| 215 | Mercury | normal | 33 | 18 | `E4;D6 D7 C7 C6` | 198 | 201 | 77.93% | — |
| 216 | — | normal | 24 | 11 | `G5 F5 E5;D1 D2 E2` | 211 | 217 | 83.59% | — |
| 217 | Flower | normal | 25 | 11 | `C4;B5 F5 F8 B8 B5` | 211 | 215 | 83.20% | — |
| 218 | Vine | normal | 31 | 13 | `D4;D7` | 212 | 216 | 83.59% | — |
| 219 | Vine | normal | 28 | 9 | `B1 F1 F6 B6 B1;C3` | 214 | 211 | 83.01% | — |
| 220 | Ink | normal | 34 | 13 | `C6 C5 D5;C4 C3 B3` | 199 | 193 | 76.56% | — |
| 221 | Mercury | hard | 24 | 11 | `D1 F1 F3 D3 D1;E6` | 125 | 117 | 47.27% | — |
| 222 | — | normal | 24 | 9 | `C1 E3 C5 A3 C1;F7 E7 D7` | 200 | 197 | 77.54% | — |
| 223 | Vine | normal | 35 | 7 | `B4 B3 B2;G2 H3 G4 F3 G2` | 193 | 200 | 76.76% | — |
| 224 | Mercury | normal | 29 | 11 | `C4;D3` | 191 | 197 | 75.78% | — |
| 225 | Flower | normal | 25 | 16 | `E4;C3 D4 C5 B4 C3` | 206 | 209 | 81.05% | — |
| 226 | Flower | hard | 16 | 6 | `D6 C6 C5;F8 E8 D8 D7 E7` | 128 | 144 | 53.13% | — |
| 227 | Mercury | normal | 28 | 14 | `D1 E1 E2 D2 D1;C2 C3 C4 D4` | 197 | 205 | 78.52% | — |
| 228 | Ink | normal | 24 | 10 | `B3 C3 C2 C1;D1 F1 F8 D8 D1` | 194 | 222 | 81.25% | — |
| 229 | — | normal | 30 | 10 | `G2 H3 G4 F3 G2;E4` | 210 | 203 | 80.66% | — |
| 230 | — | normal | 24 | 9 | `B5 E5 E7 B7 B5;E5 D5 C5` | 213 | 194 | 79.49% | — |
| 231 | — | normal | 29 | 12 | `E4;E5 E4 F4 F3` | 207 | 210 | 81.45% | — |
| 232 | Flower | normal | 33 | 9 | `D2 C2 C1;E5` | 211 | 220 | 84.18% | — |
| 233 | Mercury | normal | 31 | 14 | `G4;C2 D2 D8 C8 C2` | 202 | 213 | 81.05% | — |
| 234 | Vine | normal | 36 | 9 | `E8 D8 C8 C7 D7 D6 D5 E5 E4;B3 B4` | 210 | 205 | 81.05% | — |
| 235 | Ink | normal | 33 | 13 | `B2 B2;E5` | 211 | 215 | 83.20% | — |
| 236 | Ink | normal | 24 | 10 | `G3 H4 G5 F4 G3;F6` | 216 | 211 | 83.40% | — |
| 237 | Mercury | hard | 18 | 12 | `E3;C2` | 138 | 120 | 50.39% | — |
| 238 | Vine | normal | 25 | 9 | `F3;D4` | 210 | 211 | 82.23% | — |
| 239 | Ink | normal | 28 | 8 | `F5 G6 F7 E6 F5;D2 G2 G3 D3 D2` | 211 | 220 | 84.18% | — |
| 240 | Flower | normal | 28 | 7 | `C6 D7 C8 B7 C6;F2` | 208 | 215 | 82.62% | — |
| 241 | Mercury | normal | 33 | 12 | `B4 C4 D4 E4 F4;C4 D4 D8 C8 C4` | 208 | 224 | 84.38% | — |
| 242 | Mercury | normal | 26 | 15 | `B4 C4;D5` | 202 | 194 | 77.34% | — |
| 243 | Vine | hard | 24 | 5 | `H4 G4 F4;D5` | 119 | 121 | 46.88% | — |
| 244 | Vine | normal | 36 | 15 | `D1 C1 C2 C3 B3;C6` | 213 | 209 | 82.42% | — |
| 245 | Mercury | normal | 31 | 17 | `G2 H2 H5 G5 G2;F1 E1 D1 D2 D3` | 219 | 214 | 84.57% | — |
| 246 | — | normal | 24 | 10 | `A3 H3 H5 A5 A3;D5 G5 G6 D6 D5` | 207 | 200 | 79.49% | — |
| 247 | Ink | normal | 30 | 14 | `C5 D5 D4;D6 D5 D4` | 198 | 200 | 77.73% | — |
| 248 | Mercury | hard | 21 | 10 | `C5 D5 D6 D7;B2 B3 B4 B5` | 129 | 135 | 51.56% | — |
| 249 | — | normal | 25 | 11 | `C6 C5 D5;E7 E6 E5 E4 E3` | 201 | 197 | 77.73% | — |
| 250 | Flower | normal | 36 | 12 | `D7 F7 F8 D8 D7;C4 C3 D3 D4` | 201 | 199 | 78.13% | — |
| 251 | Vine | normal | 28 | 14 | `E4;A4 B4 B5 A5 A4` | 195 | 193 | 75.78% | — |
| 252 | Ink | normal | 30 | 10 | `F5;C5 F5 F6 C6 C5` | 207 | 193 | 78.13% | — |
| 253 | Vine | normal | 36 | 10 | `E5;G5` | 193 | 203 | 77.34% | — |
| 254 | — | hard | 24 | 12 | `F3 H3 H4 F4 F3;B4` | 121 | 111 | 45.31% | — |
| 255 | — | normal | 25 | 9 | `D4;A5 A4 B4 B5` | 194 | 204 | 77.73% | — |
| 256 | Ink | normal | 24 | 8 | `C4;C4 F4 F7 C7 C4` | 204 | 212 | 81.25% | — |
| 257 | Mercury | normal | 30 | 11 | `D4 E4 E3 D3 C3 C4;C1 C2 D2` | 207 | 208 | 81.05% | — |
| 258 | — | normal | 29 | 12 | `G2 H3 G4 F3 G2;G4` | 189 | 197 | 75.39% | — |
| 259 | Ink | normal | 28 | 12 | `F4;C4` | 211 | 210 | 82.23% | — |
| 260 | Mercury | normal | 29 | 6 | `D4 F6 D8 B6 D4;D5 E6 D7 C6 D5` | 214 | 213 | 83.40% | — |
