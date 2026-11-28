# Feature Development

## Extend a puzzle carefully

The current three lessons are defined in the `ROOMS` constant in `scripts/realm_riddles_main.gd`. Each entry contains a player-facing name and tag, prompt, ordered choices, the correct choice index, and an explanation. `_select_room()` builds the answer buttons, `_answer()` compares the selected index, and `_refresh_map()` derives the room selector and mark count from `solved`.

When editing a lesson, keep the prompt self-contained, ensure the correct index matches the intended answer, explain the Gno concept in plain language, and check both correct and incorrect feedback. Preserve the fixed sequence and the ability to replay solved rooms.

## Progress and saves

The client uses `solved`, a three-element Boolean array, and saves it to `user://realm_riddles.save`. The room index is also the save-array index. Changing the number or order of rooms changes the save format: design an explicit migration or reset policy rather than silently reinterpreting existing files. Do not treat this local file as authoritative or tamper-resistant.

## Keep the Gno lesson aligned

The Gno source uses puzzle IDs `memory`, `paths`, and `calling`, answer codes `realm_scope`, `realm_path`, and `realm_call`, and three fields in `Passport`. If lesson semantics change, update the UI text, Gno validation, tests, and documentation together. The Gno realm does not currently receive calls from the game; keep that distinction clear until the wallet and transaction flow are actually integrated and verified.

## New systems

A wallet connection, realm transaction, leaderboard, server, or database is a separate integration, not a small client-only feature. Check the open scope in [`TODO.md`](../TODO.md) and the relevant architecture/security notes first. Keep offline puzzle play usable, establish server/chain authority and error states, and never show fabricated ranks or transaction success.

## Verification

Run the managed project check for gameplay changes. Run Gno formatting, lint, and tests for realm changes when the toolchain is available. Inspect the changed screen and test the affected flow. Docs-only edits need link/factual checks rather than a Godot boot.
