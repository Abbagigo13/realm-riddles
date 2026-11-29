# Project Implementation

## Stack

- **Game:** Godot 4.7, 2D, with `scenes/main.tscn` as the configured main scene.
- **Gameplay:** GDScript in `scripts/realm_riddles_main.gd`; the UI and room data are created in code.
- **Art/configuration:** `assets/realm/` and `project.godot`.
- **On-chain component:** deployed Gno realm and tests in `gno/realm_riddles/`.
- **Documentation:** project guides in `docs/`, plus the Gno module README.

## Important files

| Path | Responsibility |
| --- | --- |
| `project.godot` | Game identity, Godot feature version, main scene, viewport, renderer, and icon. |
| `scenes/main.tscn` | Main scene entry point. |
| `scripts/realm_riddles_main.gd` | Room definitions, UI construction, answer validation, feedback, unlock state, local save/load, player-triggered TxLinks, and public passport reads. |
| `assets/realm/map-isles.png` | Shared map texture used by the screen. |
| `gno/realm_riddles/realm_riddles.gno` | Deployed Onyx realm with signer-scoped passport and puzzle validation. |
| `gno/realm_riddles/realm_riddles_test.gno` | Gno unit test for ordered progression and address isolation. |
| [`TODO.md`](../TODO.md) | Open implementation and delivery items. |
| `package.json` | Project commands; the managed Game scripts dispatch through the current runtime helper. |

## Useful commands

In the Manus-managed Game environment:

```sh
npm run check
npm run check -- --pack
npm run dev
```

`check` runs the configured finite verification. `check -- --pack` checks a matching prepared release package and is run after release preparation. `dev` starts the managed preview using the current Session's host/port settings. See [Setup](SETUP.md) and [Testing & QA](TESTING_AND_QA.md); do not assume these runtime-dispatch commands work unchanged in a bare clone outside Manus.

For the Gno source, see [Gno realm checks](TESTING_AND_QA.md#gno-realm-checks). There is no game API server or database in the current implementation.
