# Integrations

## Current integration inventory

| Integration | Status | Notes |
| --- | --- | --- |
| Godot 4.7 | Implemented | Runs the standalone 2D puzzle game from `project.godot` and `scenes/main.tscn`. |
| Manus-managed Game runtime | Configured for project commands | `npm run check`, `npm run dev`, and related scripts dispatch through the current managed runtime. These helpers are not a public game API. |
| Static Web export | Configured; hybrid deployment prepared | The bound Webdev project keeps `build.command: "true"` and `build.outputDirectory: "site"`; `/api/*` routes to the game-owned backend and the static game remains the fallback. Automatic publication is off. No live publication is claimed until its result is confirmed. |
| Gno realm | Deployed and live on Onyx | The publisher reports deployment and enablement; the Gnoweb page and a read-only passport query have been independently checked. See [`gno/realm_riddles/README.md`](../gno/realm_riddles/README.md). |
| GnoConnect wallet handoff | TxLink and public passport refresh implemented; wallet acceptance pending | The game opens the relevant `Solve` TxLink after a local solve. Official URL syntax matches, but the observed live Gnoweb form leaves both arguments empty; the game now shows the exact `puzzleID` and `answer` values for manual entry. Players approve calls in their own wallet and can refresh the same address's public passport. No `Solve` call has been accepted end-to-end from the game. |
| Online leaderboard | Integrated; saved-checkpoint/live acceptance pending | Guest-only same-origin API, managed database migrations, ordered hybrid routes, and the Godot UI client are implemented. The `fastest-three-rooms-v1` / `v1` board ranks client-reported elapsed milliseconds ascending. The server is not confirmed live until publication; do not claim a ranked run succeeded before a real submission and refreshed standings. |
| Game login/accounts | Not present | The local game does not require an account and the game does not auto-connect to a wallet. |

## Onyx target notes

The current target is Onyx testnet, chain ID `onyx-1`, RPC `https://rpc.onyx.testnets.gno.land:443`, with the live realm under `gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles`. Its realm address is `g1avpmjaqh0szgt8n3tzrc4vtnts5hy0mns00cux`. The AddPkg transaction is `8B9D9600D7FC049565D0A0171DA05DE2BDC2F10FE100970A67C1CD83915C5C49` (block 1473529); EnablePkg is reported at block 1473537. The Gnoweb page was fetched successfully, and a read-only `GetPassport` call through the public RPC returned the expected passport shape.

The GnoConnect tags in the Web shell advertise the RPC, chain ID, and Onyx transaction domain. A TxLink only prefills a wallet call; it does not prove signing, broadcast, or confirmation. The game does not receive the connected wallet address automatically. Passport refresh reads the public address entered by the player and never blocks local play.

## Integration principles

Keep the local puzzle loop playable without a wallet or network. Give wallet calls and online rankings explicit pending/error states. Do not present a successful chain mark, leaderboard rank, or publication unless it has been observed. Keep online rankings separate from the on-chain completion record. See [Authentication & Security](AUTHENTICATION_AND_SECURITY.md) and [API](API.md).
