# Testing and QA

## Managed Godot project

The project exposes a managed finite-check command:

```sh
npm run check
```

It runs the verification selected for the current Manus Game runtime. Use it after gameplay, input, save, or project-configuration changes. For a prepared release, the packed check is:

```sh
npm run check -- --pack
```

The packed check applies only to a matching prepared release; it does not replace release preparation. Docs-only edits do not require a Godot engine boot, but their links, commands, and status claims should be reviewed.

## Gno realm checks

From `gno/realm_riddles/`, with the official Gno toolchain installed:

```sh
gno fmt ./...
gno lint ./...
gno test ./...
```

`realm_riddles_test.gno` checks that a signer can complete the three puzzles in order, receives one/two/three marks, and has progress isolated from another signer. These are local realm tests; they do not deploy the realm or submit an Onyx transaction.

## Manual gameplay acceptance

For a gameplay change, verify the affected path in the running project:

- first launch opens the first unsolved room;
- a wrong selection shows retry feedback without granting a mark;
- a correct selection shows the explanation, increments marks once, and unlocks the next room;
- solved rooms remain replayable and progress reloads on the same device;
- the room selector remains usable at narrow and wide viewport sizes;
- the status text distinguishes device-local marks from a public passport result; a TxLink is only a wallet handoff, and on-chain marks appear only after a successful passport read.

Do not infer a successful user journey from a successful export alone. Do not claim Web/browser acceptance, wallet acceptance, leaderboard success, or publication unless that behavior was directly observed.

## Current gaps

There is no dedicated Godot gameplay test suite for the three local puzzles and no player-signed end-to-end wallet transaction test. A one-off live read-only `GetPassport` smoke test returned the expected passport shape, but this is not automated live-regression coverage and does not demonstrate that a `Solve` call succeeds.

## Recorded release checks (2026-11-30)

- `npm run check` completed with exit code 0 after integrating the leaderboard panel and wallet-argument fallback. Font diagnostics reported zero errors and zero missing glyphs. The same check reported the Blueprint's seven visual-coverage roles as unresolved and `visualQuality: requires_agent_review`; that is not a visual-acceptance pass.
- Backend JavaScript modules passed `node --check`. The project's ordered `npm --prefix server run db:migrate` command completed and reported migrations current. The project-owned board migration defines only `fastest-three-rooms-v1` / `v1`; it does not seed sample player scores.
- Managed configuration readback confirmed `true` → `site`, server/database enabled, `server/Dockerfile` with `/api/health`, and ordered `/api/*` server then `/*` static routing. These settings and a successful database migration do not prove a live deployment.
- A fresh `npm run preview:build` attempt failed with only a generic runtime message; `npm run preview:status` still reported `phase: ready` and `buildPhase: failed`. No current Preview server log or specific failure cause was available from the supported status/log endpoints. Do not infer a cause or claim Web Preview acceptance from this evidence.
- The live Gnoweb page observed with the project's `Solve` TxLink displayed empty argument fields. The player-facing game now shows manual `puzzleID` and `answer` values. No wallet signing, transaction broadcast, successful on-chain mark refresh, ranked submission, or standings refresh has been observed.
