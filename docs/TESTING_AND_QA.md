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
- the status text does not imply on-chain progress while the realm remains undeployed.

Do not infer a successful user journey from a successful export alone. Do not claim Web/browser acceptance, wallet acceptance, leaderboard success, or publication unless that behavior was directly observed.

## Current gaps

There is no dedicated Godot gameplay test suite for the three local puzzles, no online service test, no wallet transaction test, and no live-realm test. The absence of those tests is a limit on evidence, not evidence that those integrations work.
