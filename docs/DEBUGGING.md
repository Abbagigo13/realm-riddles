# Debugging

## The project does not open or the main scene is missing

Confirm the editor is Godot 4.7-compatible, open the repository's `project.godot`, and check that `scenes/main.tscn` exists and is configured as `run/main_scene`. In the Manus-managed environment, run `npm run check` and inspect its actual output. Avoid exporting with an unrelated system Godot if the managed runtime is required.

## A room is locked or progress disappeared

Room two unlocks after room one; room three unlocks after room two. Progress is stored at `user://realm_riddles.save` on that device. A missing, unreadable, or wrong-length save loads as a fresh three-room run. Check that the same OS/app user and Godot user-data location are being used. The current game has no account or cross-device sync, so another device starts separately.

## A correct answer appears wrong

Compare the selected button index with the `answer` index in the corresponding `ROOMS` entry in `scripts/realm_riddles_main.gd`; the index is zero-based. Check that button order, question wording, and explanation agree. If editing the Gno version, also compare its puzzle ID and answer code with `gno/realm_riddles/realm_riddles.gno` and run `gno test ./...` from that directory.

## Gno commands are unavailable

The `gno` commands require the official Gno toolchain. Install/configure that toolchain according to its official instructions, then retry the documented checks. Local Gno tests are source tests; they do not deploy the realm or submit a wallet transaction. The publisher reports the realm deployed and enabled on Onyx, and the live Gnoweb page has been checked.

## Wallet, realm, or leaderboard appears unavailable

The game remains playable offline without a wallet. After a local solve, **Open GnoConnect wallet call** opens a prefilled Onyx `Solve` call; the player must review and sign it in their own wallet. If the page does not open, check the browser's popup policy or open the live realm page manually. The game does not auto-connect, sign, or submit transactions.

The passport panel reads `GetPassport` for a checksum-valid lowercase Gno address entered by the player. An RPC error leaves local progress intact. A `0/3` result means that the queried address has no true passport marks; it is not proof of account ownership or prior gameplay. No `Solve` transaction has been accepted end-to-end through the game yet. The online leaderboard and its API/database are not implemented. Do not treat a TxLink, a local mark, or a source-code check as transaction or leaderboard evidence.

## Managed preview/check command fails

The `npm run` scripts dispatch through the current Manus-managed Game runtime. Confirm the project is running in its registered managed environment and use the current runtime receipt's command guidance. Capture the exact failure and distinguish a missing/mismatched toolchain from a gameplay defect; do not replace managed helpers or alter remote credentials as a workaround.
