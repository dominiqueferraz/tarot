# Project instructions

- Respond in English unless the user asks for another language. Use English for default player-facing text, documentation and source text.
- Try visuals first in the interface. Keep visible text to essential labels, values, and brief explanations.
- Use visible text for labels, controls, titles, values, a short puzzle objective and brief explanations in guided hint bubbles. Explain shared rules in suit-neutral terms and name the scoring suit when it determines the effect. Teach gestures with temporary paths, highlights, arrows and a pointer in the board's visual style. Put the guided hint on the board near its stroke and clear it as soon as the player starts tracing. Provide localized accessibility labels for the controls and board. Offer retry only after a failed deal.
- Use `docs/README.md` to find the home of each design fact, and keep each fact in that one place. Follow the product requirements in `docs/product-requirements.md`. Keep shared puzzle component behavior and presentation consistent wherever a component appears.
- Get explicit user approval before introducing any new gameplay mechanic.
- Enforce the campaign mechanic cadence in `docs/product-requirements.md#mechanic-introduction-cadence`. Allow one debut at most per eligible slot. Use five-level spacing through 050. The playable Popess and Empress chapters use five-level debut slots through 096, in the order element, obstacle, numbered rank, trump, blank variant. The playable Emperor chapter opens with Iron at 101, then introduces Order at 111 on a ten-level cadence. In the ranked campaign use ten-level spacing from 051 and widen to twenty levels from 311 as `docs/campaign.md#schedule` records. List every first appearance in that schedule. Level 002 teaches fixed water gaps. The redesign teaches suit traces and squares at 001, filling blank cards at 005 and crystallising Salt at 016. In the ranked campaign, water is the only obstacle before the Magician chapter. Each later obstacle type uses a debut slot. Chapter and volume transitions keep the same count.
- Powers are trumps on the board, earned on their scheduled level and dealt by later supplies as `docs/trumps.md` describes. Describe every level with the entry in `docs/levels/README.md`. Author layout variants as distinct numbered levels and follow the board silhouette requirements in `docs/product-requirements.md#board-obstacles`.
- When puzzle rules change, update the affected design documentation, in-game help and tutorial instructions together where applicable.
- Record every new or changed gameplay rule in the master mechanics reference at `docs/mechanics.md`.
- Whenever a code change alters a mechanic's rules, rebalance all affected boards.
- Apply the level validation rules in `docs/product-requirements.md#level-validation` to new or changed levels and to existing levels affected by shared rule changes.
- Add comments to code or tests only when required or when the user explicitly approves an unusual need.
- For app changes, run `bin/flutter analyze` and pass the relevant test files to `bin/test`. Check on the affected mobile platforms when changing native builds, input or layout.
- Run difficulty and calibration tests only when the change can affect calibration, such as changes to levels, move budgets, scoring, gameplay rules, refills or the calibration code itself. For unrelated changes, including layout, artwork and wording, skip these tests even during promotion. Avoid bare `bin/test` in those cases because it runs the calibration suites.
- Run automated tests on a separate simulator in the background. Leave the user’s playtest simulator available for their work. Keep the test simulator hidden and avoid bringing Simulator to the foreground. Reuse a compatible booted test simulator when available. Otherwise, boot a compatible existing test simulator before creating a new one.

## Git

- Work in a `codex/*` branch or worktree unless the user explicitly authorizes work on `main`. Get explicit authorization before promoting to `main`, pushing or opening a pull request.
- After successfully promoting a branch, remove its worktree and delete the branch.
- Preserve unrelated work and stage only the files intended for the task. When asked to commit, make one commit per cohesive outcome and include the related source, tests and documentation.
- Keep commit subjects and all body lines at 80 characters or fewer. Use a body of up to three sentences only when it adds context, with a blank line after the subject. Validate the exact message before committing or amending and omit attribution trailers.
