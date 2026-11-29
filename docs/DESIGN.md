# Design — Realm Riddles

## Design intent

The experience pairs a mysterious Gno-inspired world map with a restrained, premium-feeling interface. The map supplies the sense of discovery; clear labels, question text, answer buttons, feedback, and marks keep the coding lesson readable. The game remains a flat 2D map-and-panels experience rather than a 3D world or free-roaming character game.

## Learning journey

The three landmarks appear in a fixed progression:

1. **The Memory Grove — Realm State.** Teaches that a realm-scope variable persists between calls while a function-local variable does not.
2. **The Path Library — Realm or Package.** Teaches that realm paths use `/r/` and package paths use `/p/`.
3. **The Calling Bridge — Calling a Realm.** Teaches that a transaction can call a realm function and record state changes.

A player chooses one of three answers. Incorrect choices keep the player in the room and invite another attempt. A correct choice saves the mark, displays a short explanation, and enables the next room. Solved rooms remain selectable for replay.

## Visual and interaction system

The current screen is assembled from Godot `Control` nodes in `scripts/realm_riddles_main.gd`. It uses a shared map texture at `assets/realm/map-isles.png`, subdued dark teal/blue panels and controls, warm cream titles, mint accents, and gold mark text. Room state is communicated through a mark, an available/open symbol, or a lock label. The room selector uses three columns when the viewport is at least 620 logical pixels wide and one column below that threshold. The project viewport is configured as 400 × 800 with canvas-item stretching.

All puzzle choices are live text in buttons, not text baked into the map art. The buttons work with mouse and touch input; there is no separate movement model or keyboard control scheme. The game currently reuses one map image rather than rendering a unique room scene for each landmark.

## Design status and follow-up

The current interface shows the live Onyx target, opens a player-initiated GnoConnect `Solve` TxLink after a local solve, and offers a read-only public passport refresh for a checksum-valid address. The game does not auto-connect or sign, and no `Solve` transaction has been accepted end-to-end from the game. The seven approved visual-coverage roles remain unresolved, so the current single-map art and basic panels are not the finished production-art treatment. The approved online leaderboard is also unimplemented. Track the remaining work in [`../TODO.md`](../TODO.md).
