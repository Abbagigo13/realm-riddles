# Architecture — Realm Riddles

## Runtime overview

The game is a Godot 4.7 project. `project.godot` starts `scenes/main.tscn`; the scene's `Node2D` runs `scripts/realm_riddles_main.gd`. That script defines the three lesson records, creates the interface, handles answer selection, manages sequential room unlocks, and loads/saves the local solved-state array. The map texture is loaded from `assets/realm/map-isles.png`.

## Current data flow

```text
Godot scene
  └─ realm_riddles_main.gd
       ├─ question/answer/explanation data in ROOMS
       ├─ solved[3] in memory
       └─ user://realm_riddles.save on this device
```

A correct local answer flips the corresponding Boolean, writes the array to the Godot user-data path, updates the mark count, and refreshes the room selector. The answer is checked in the client; local progress is therefore a convenience feature, not a trusted proof.

## Gno realm module

`gno/realm_riddles/realm_riddles.gno` is the separate on-chain design. It keeps a `map[address]Passport`, takes the transaction's original caller through `unsafe.OriginCaller()`, validates the fixed answer code and completion order, then records the mark. `GetPassport` and `CountMarks` read or summarize that record. The Gno test exercises ordered completion and isolation between signers.

The module is not currently deployed to Onyx. The running Godot game does not call it, the wallet is not connected, and local marks are not synchronized with the realm. Treat the module as source intended for deployment, not as the game's live persistence layer.

## Services and delivery

There is currently no game HTTP API, managed server, online database, account service, or leaderboard implementation. The bound Webdev project configuration uses a static Game output (`build.command: "true"`, `build.outputDirectory: "site"`); automatic publication is off. A prepared project checkpoint or a static export does not mean the project is published or that the Gno realm is live.

## Important boundary

If a real leaderboard or wallet integration is added, keep it separate from the local puzzle loop. A service outage must not prevent offline play, and online ranking data must never be presented as the authoritative on-chain completion record. See [Data and persistence](DATABASE.md), [API](API.md), and [Integrations](INTEGRATIONS.md).
