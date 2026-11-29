# Agent and Contributor Instructions

Use this file as project-specific guidance for agents and contributors working in Realm Riddles.

## Preserve the product

- Keep the core game a flat 2D map-and-panels coding-puzzle adventure with exactly three rooms unless the owner explicitly changes scope.
- Preserve the lesson order: persistent realm state, realm versus package paths, then calling a realm.
- Keep feedback, explanations, marks, sequential unlocks, replay, and device-local progress working when changing the puzzle UI.
- Use English for player-facing text unless the owner requests another language.

## Follow the implementation, not aspirational copy

- Treat `scripts/realm_riddles_main.gd`, `gno/realm_riddles/realm_riddles.gno`, and the tests beside it as the source of truth for shipped behavior.
- Clearly distinguish the local game save from the Onyx passport. The realm is deployed and live. The game opens player-initiated GnoConnect TxLinks and can read a passport for a checksum-valid public address, but it does not auto-connect, sign, or submit a transaction; no `Solve` call has been accepted end-to-end through the game. The game has no HTTP application API, backend database, or online leaderboard.
- Never claim that a wallet signature, transaction, leaderboard submission, or publication succeeded without verification. A TxLink is not a transaction receipt, and client-visible answer strings are not proof of local gameplay.
- Keep secrets, private keys, seed phrases, tokens, and generated credentials out of source control and documentation.

## Changes and verification

- Make the smallest coherent change. Preserve existing unrelated files under `docs/`, scripts, project settings, and managed runtime configuration.
- If puzzle content changes, review answer indices, explanatory text, unlock order, the three-mark save format, and matching Gno identifiers/answer codes. Consider old local saves when changing the format.
- For Gno changes, run `gno fmt ./...`, `gno lint ./...`, and `gno test ./...` from `gno/realm_riddles/` when the official toolchain is available.
- For Godot changes, use the managed project's documented checks. For docs-only changes, verify links and statements; no game engine boot is needed.
- Do not publish, redeploy the realm, submit a wallet transaction, add accounts, or provision online services unless explicitly requested and all required confirmations are obtained.

## Git and delivery

The existing `origin` is the Manus-managed canonical project remote. Do not replace, rename, or force-push it as an ordinary coding step. Use the platform's authorized repository-connection flow for any requested GitHub transfer. Never put credentials in a remote URL or commit.
