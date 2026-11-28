# Debugging

## The project does not open or the main scene is missing

Confirm the editor is Godot 4.7-compatible, open the repository's `project.godot`, and check that `scenes/main.tscn` exists and is configured as `run/main_scene`. In the Manus-managed environment, run `npm run check` and inspect its actual output. Avoid exporting with an unrelated system Godot if the managed runtime is required.

## A room is locked or progress disappeared

Room two unlocks after room one; room three unlocks after room two. Progress is stored at `user://realm_riddles.save` on that device. A missing, unreadable, or wrong-length save loads as a fresh three-room run. Check that the same OS/app user and Godot user-data location are being used. The current game has no account or cross-device sync, so another device starts separately.

## A correct answer appears wrong

Compare the selected button index with the `answer` index in the corresponding `ROOMS` entry in `scripts/realm_riddles_main.gd`; the index is zero-based. Check that button order, question wording, and explanation agree. If editing the Gno version, also compare its puzzle ID and answer code with `gno/realm_riddles/realm_riddles.gno` and run `gno test ./...` from that directory.

## Gno commands are unavailable

The `gno` commands require the official Gno toolchain. Install/configure that toolchain according to its official instructions, then retry the documented checks. Local Gno tests are separate from deploying a realm; the current realm has not been deployed to Onyx.

## Wallet, realm, or leaderboard appears unavailable

That is expected in the current build: there is no in-game wallet connection, the realm is not deployed, and no leaderboard API/database is configured. The app intentionally states that marks remain on this device. Do not interpret a prepared TxLink, a local mark, or a source-code test as a live transaction or leaderboard result.

## Managed preview/check command fails

The `npm run` scripts dispatch through the current Manus-managed Game runtime. Confirm the project is running in its registered managed environment and use the current runtime receipt's command guidance. Capture the exact failure and distinguish a missing/mismatched toolchain from a gameplay defect; do not replace managed helpers or alter remote credentials as a workaround.
