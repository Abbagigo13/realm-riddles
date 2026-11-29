# Product Requirements — Realm Riddles

## Product summary

Realm Riddles is a compact, single-player 2D coding-puzzle adventure for people encountering Gno.land. It teaches three concepts through a map-and-panels experience: persistent realm state, realm versus package paths, and calling a realm. The hackathon idea is to make the distinctive behavior of Gno realms tangible through a short playable lesson sequence, then use a genuine Onyx realm—not a centralized imitation—for durable wallet-scoped completion.

## Audience and problem

The primary audience is a Go-curious developer, hackathon participant, or Gno newcomer who wants an approachable first interaction with Gno. Documentation explains the concepts, but a tiny challenge with immediate feedback helps a learner test their understanding and see the lesson sequence as a coherent experience.

## Experience requirements

- Present exactly three short rooms in a clear sequence.
- Teach realm-scope persistence, `/r/` realm paths versus `/p/` package paths, and calling a realm.
- Provide multiple-choice answers, immediate retry feedback, a concise explanation after a correct answer, and a visible explorer mark.
- Unlock rooms sequentially, preserve solved state between launches on the same device, and allow completed rooms to be replayed.
- Keep the experience a flat 2D map-and-panels puzzle game, not a 3D or free-roaming RPG.
- Be understandable with mouse or touch; the current interface uses buttons and requires no keyboard controls.
- Be honest about local versus on-chain progress and unavailable network features.

## Current implementation

The Godot scene presents three room selectors, one question at a time, answer buttons, feedback, local marks, and a live Onyx status. Correct choices persist in `user://realm_riddles.save`. The publisher reports the Onyx realm deployed and enabled, and the live Gnoweb page and a read-only `GetPassport` query have been checked. After a local solve, the game opens a player-initiated GnoConnect `Solve` TxLink; a passport panel can read public progress for a checksum-valid address entered by the player. The game does not auto-connect, sign, or submit transactions, and no `Solve` transaction has been accepted end-to-end from the game. The approved online leaderboard, game accounts, and backend database are not implemented.

## Goals and success criteria

1. A first-time player can identify the first room, answer it, understand why the answer is correct, and see the next room unlock.
2. All three lessons can be completed in order; earlier rooms can be replayed; progress survives a restart on that device.
3. The Gno source validates ordered completion and isolates passports by transaction signer in its tests.
4. The README and status UI do not imply that local marks are on-chain or that wallet acceptance, leaderboard submission, or publication happened without evidence.

## Out of scope for the current implementation

Automatic wallet authentication/connection and game-side transaction submission are not shipped; wallet signing is player-controlled through a GnoConnect TxLink and end-to-end acceptance remains pending. The realm itself is deployed and enabled on Onyx. Cross-device synchronization, online leaderboard services, account profiles, multiplayer, financial features, and additional rooms are not shipped. See [`TODO.md`](../TODO.md) for the remaining wallet acceptance, leaderboard, and production-art work.
