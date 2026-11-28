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

The implemented interaction is intentionally small and teachable. Do not describe the on-chain passport as active UI: the current status label says that the realm is not deployed and marks stay on this device. More elaborate room artwork, production art coverage, wallet states, and a leaderboard must be implemented and verified before they are presented as finished features. The open work is tracked in `../TODO.md`.
