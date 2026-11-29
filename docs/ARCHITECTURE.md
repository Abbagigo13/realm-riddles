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

`gno/realm_riddles/realm_riddles.gno` defines the on-chain passport map. `Solve` uses `unsafe.OriginCaller()` as the signer, validates the fixed answer code and completion order, then records the mark. `GetPassport` and `CountMarks` read or summarize that record. The Gno test exercises ordered completion and isolation between signers.

The publisher reports the realm deployed and enabled on Onyx. The live Gnoweb page and a public read-only passport query have been checked. After a local solve, the game opens a prefilled GnoConnect TxLink; the player must review and sign it in their wallet. The game can also refresh a public passport for a checksum-valid address entered by the player. It does not auto-connect, sign, or submit transactions, and no `Solve` transaction has been accepted end-to-end through the game. Local marks remain device-local and are not uploaded or automatically reconciled into the passport.

After a successful passport read, returned on-chain marks may be added to the device-local save. This is one-way convenience behavior: local-only marks are never uploaded, and on-chain marks are displayed separately for the most recently queried address.

## Services and delivery

There is currently no game HTTP API, managed server, online database, account service, or leaderboard implementation. The bound Webdev project configuration uses a static Game output (`build.command: "true"`, `build.outputDirectory: "site"`); automatic publication is off. A prepared project checkpoint or static export does not mean the Godot game itself has been published, and a TxLink does not establish that an on-chain `Solve` transaction was signed or confirmed. The Gno realm is live on Onyx.

## Important boundary

Keep the player-controlled wallet handoff and public passport read distinct from the local puzzle loop. A service outage must not prevent offline play, and online ranking data must never be presented as the authoritative on-chain completion record. See [Data and persistence](DATABASE.md), [API](API.md), and [Integrations](INTEGRATIONS.md).
