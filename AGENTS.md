# Project instructions

- Respond in English unless the user asks for another language. Use English for default player-facing text, documentation and source text.
- Before creating or revising chapter illustrations, Path art or cards, follow the [artwork workflow](docs/artwork.md). Inspect the current chapter paintings and gameplay panoramas and use them as visual references. For cards, also inspect the walking pose, the [deck reference](docs/deck-reference.md#engraved-deck) and the current playable engravings. Match each character’s documented gender, presentation and body proportions across poses and media. Keep the engraved style confined to the deck.
- Try visuals first in the interface. Keep visible text to essential labels, values, and brief explanations.
- Use visible text for labels, controls, titles, values, a short puzzle objective and brief explanations in guided hint bubbles. Explain shared rules in suit-neutral terms and name the scoring suit when it determines the effect. Teach gestures with temporary paths, highlights, arrows and a pointer in the board's visual style. Put the guided hint on the board near its stroke and clear it as soon as the player starts tracing. Provide localized accessibility labels for the controls and board. Offer retry only after a failed deal.
- Use `docs/README.md` to find the home of each design fact, and keep each fact in that one place. Follow the product requirements in `docs/product-requirements.md`. Keep shared puzzle component behavior and presentation consistent wherever a component appears.
- Get explicit user approval before introducing any new gameplay mechanic.
- Plan mechanics before objectives for every playable deal. Register approved mechanics and ranks while designing them, including debuts beyond the current catalog. Follow [practice and rotation](docs/product-requirements.md#practice-and-rotation) and verify the plan against both the opening and refill supply.
- Enforce the [mechanic introduction cadence](docs/product-requirements.md#mechanic-introduction-cadence). Keep the original 001–010 onboarding. Follow the separate board, companion and trump tracks in the [campaign schedule](docs/campaign.md#schedule). Register every first appearance there.
- Register future card and fixed-obstacle variants as `card_variant` or `fixed_variant` before planning boards. Apply [practice and rotation](docs/product-requirements.md#practice-and-rotation) and keep their opportunities separate from the five-mechanic count.
- Powers are trumps on the board, earned on their scheduled level and dealt by later supplies as `docs/trumps.md` describes. Describe every level with the entry in `docs/levels/README.md`. Author layout variants as distinct numbered levels and follow the board silhouette requirements in `docs/product-requirements.md#board-obstacles`.
- Follow the [sound effects and haptics checklist](docs/levels/README.md#sound-effects-and-haptics) when adding or revising levels, mechanics or companions. Verify the actual interaction on the board, including any later wave that triggers it.
- When puzzle rules change, update the affected design documentation, in-game help and tutorial instructions together where applicable.
- Record every new or changed gameplay rule in the master mechanics reference at `docs/mechanics.md`.
- Keep the blind player current with every new or changed mechanic, action, rank and companion. Follow [blind-player coverage](docs/product-requirements.md#blind-player-coverage) and run `bin/test test/blind_mechanics_test.dart test/blind_player_test.dart` before using its calibration results.
- Whenever a code change alters a mechanic's rules, rebalance all affected boards.
- Apply the level validation rules in `docs/product-requirements.md#level-validation` to new or changed levels and to existing levels affected by shared rule changes.
- Add comments to code or tests only when required or when the user explicitly approves an unusual need.
- For app changes, run `bin/flutter analyze` and pass the relevant test files to `bin/test`. Check on the affected mobile platforms when changing native builds, input or layout.
- Run difficulty and calibration tests only when the change can affect calibration, such as changes to levels, move budgets, scoring, gameplay rules, refills or the calibration code itself. For unrelated changes, including layout, artwork and wording, skip these tests even during promotion. Avoid bare `bin/test` in those cases because it runs the calibration suites.
- Run automated tests on a separate simulator in the background. Leave the user’s playtest simulator available for their work. Keep the test simulator hidden and avoid bringing Simulator to the foreground. Reuse a compatible booted test simulator when available. Otherwise, boot a compatible existing test simulator before creating a new one.

## Local storage

- Use `bin/storage apk` for local ARM64 debug APKs. Keep cross-architecture checks and releases on their normal build commands.
- Share a pool of test simulators and emulators across games. Leave the user's playtest device free. Reuse the same compatible test device across runs, preferring one already booted and idle. Boot an existing one in the background before creating another. Create one only if none is suitable. Avoid simultaneous tests on one device. Shut down only devices you started and only when idle. Preserve saved games.
- For each completed app feature or visible fix, include one clear, legible screenshot from the running app inline in the final response. Show the change in use. Keep the image accessible after worktree cleanup. Use the writable output directory provided for the task when available.
- Leave bulk capture flags off. Only save additional visualisations when explicitly requested or strictly necessary. Report tooling-only changes in text. Preserve existing linked files and regression baselines.
- If a file is essential for a check, run the check in disposable scratch with `bin/storage capture -- COMMAND`. Clean up device-side copies as well. Do not persist intermediate frames, videos, HTML reports, galleries, contact sheets or ZIP files unless they are required deliverables. Reference shared artwork once instead of embedding it in every page.
- Keep original art, recovery files, signed archives, symbols and build history safe outside disposable directories. Use existing writable locations for routine checks. Skip optional cleanup if it would need extra access. Preview caches with `bin/storage clean` before retiring a checkout. Run `bin/storage clean --apply` only on an idle checkout after inspecting the candidates. Check ignored and untracked files before removing a worktree. Never clear a whole build tree or shared cache indiscriminately.

## Git

- Work in a `codex/*` branch or worktree unless the user explicitly authorizes work on `main`. Get explicit authorization before promoting to `main`, pushing or opening a pull request.
- After successfully promoting a branch, remove its worktree and delete the branch.
- Preserve unrelated work and stage only the files intended for the task. When asked to commit, make one commit per cohesive outcome and include the related source, tests and documentation.
- Keep commit subjects and all body lines at 80 characters or fewer. Use a body of up to three sentences only when it adds context, with a blank line after the subject. Validate the exact message before committing or amending and omit attribution trailers.
