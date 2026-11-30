# API and Gno Realm Surface

## Current game/API status

The Godot game includes a guest-only online leaderboard backend and UI client; it has no account endpoint or login API. Managed server/database capabilities, hybrid deployment routes, the required board/rules declaration, and the ordered leaderboard migrations are configured for this project. A saved checkpoint/public backend acceptance is still required before ranked API calls can succeed. The game also opens player-initiated GnoConnect TxLinks and performs a public read-only Onyx RPC query for a passport address entered by the player. It does not hold wallet credentials, auto-connect to an account, sign, or submit transactions.

The passport query is an ABCI query to `https://rpc.onyx.testnets.gno.land:443/` using method `abci_query`, path `vm/qeval_json`, and a base64-encoded expression of the form `gno.land/r/<namespace>/realm_riddles.GetPassport(address("<public-address>"))`. RPC and query errors leave the local game progress usable and do not mark a room as confirmed on-chain.

Before sending the query, the client requires a lowercase `g1...` Gno address with a valid Bech32 checksum. A `0/3` result means the queried address returns no true passport fields; it does not prove account ownership or that the address has never played. The game cannot verify that the entered public address belongs to the player.

## Online leaderboard API

The game uses the packaged guest REST API under `/api/leaderboards/v1`; the server selects the fixed `production` namespace. Guest creation is `POST /guests` with a 1–48 character `displayName`. The client persists the opaque server-issued token in origin-specific `user://` storage and sends it as both `Authorization: Bearer` and `X-Guest-Token`. Tokens expire after 30 days; they are not accounts and do not provide cross-device recovery. Public top times are read through `GET /boards/fastest-three-rooms-v1?limit=10`; readiness is `GET /health`, separate from the database-independent container probe `GET /api/health`.

The immutable `fastest-three-rooms-v1` / `v1` rules bind a completed MEMORY → PATHS → CALLING run to elapsed milliseconds: lower is better, and accepted times are 1,000–1,800,000 ms. The client requests a server run ticket at `POST /boards/fastest-three-rooms-v1/runs` using protocol 1 and `rulesVersion: "v1"`, then submits `PUT /runs/<runId>` with `{ "score": elapsedMs, "durationMs": elapsedMs }`. Failed submissions retain the same run ID and exact payload for retry; local progress is not uploaded or blocked by network/API errors.

The ranking is casual and explicitly `client_reported`: the server bounds and records the score but cannot verify that the client actually solved the rooms or measured the time honestly. It is separate from the Onyx passport. Do not describe ranks as cheat-proof or verified competition.

## Gno realm interface

`gno/realm_riddles/realm_riddles.gno` defines these exported realm functions:

| Function | Source-level purpose |
| --- | --- |
| `Solve(_ realm, puzzleID string, answer string) int` | Uses `unsafe.OriginCaller()` as the signer; rejects an invalid caller, unknown puzzle, wrong answer, or out-of-order completion; records the mark and returns the updated mark count. |
| `GetPassport(owner address) Passport` | Returns the public completion record for an address. |
| `CountMarks(passport Passport) int` | Counts the three Boolean marks. |
| `Render(path string) string` | Returns the realm's readable Gnoweb overview. |

The expected answer codes in this source are `realm_scope`, `realm_path`, and `realm_call`, paired with puzzle IDs `memory`, `paths`, and `calling`. The realm deliberately enforces the sequence; an invalid call panics, so a failed transaction does not commit partial state.

## Deployment and transaction status

The publisher reports the realm deployed and enabled on Onyx testnet (`onyx-1`) at `gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles`, realm address `g1avpmjaqh0szgt8n3tzrc4vtnts5hy0mns00cux`, using RPC `https://rpc.onyx.testnets.gno.land:443`. The [live Gnoweb page](https://onyx.testnets.gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles) was checked and renders `# Realm Riddles`. The reported AddPkg transaction is [on GnoScan](https://gnoscan.io/transactions/details?chainId=onyx-1&txhash=8b9d9600d7fc049565d0a0171da05de2bdc2f10fe100970a67c1cd83915c5c49) (block 1473529); EnablePkg is reported at block 1473537.

After a local solve, the game builds a TxLink for `Solve` and opens the player-initiated wallet handoff. The official TxLink syntax matches the generated URL, but a live Gnoweb fetch showed both argument fields empty; the game therefore displays the exact `puzzleID` and `answer` values for manual entry. The player must review and sign the call in their wallet. A TxLink is not a transaction receipt. The game then allows a read-only `GetPassport` refresh for the same public address; only returned passport fields are shown as on-chain. The live realm rendering and public read-only query were checked, but no `Solve` transaction has been signed or accepted through the game. See [`../gno/realm_riddles/README.md`](../gno/realm_riddles/README.md) for the exact link forms and limitations.

For the official protocol and query formats, see [GnoConnect](https://docs.gno.land/resources/gnoconnect), [RPC clients](https://docs.gno.land/builders/rpc-clients), [query-state API](https://docs.gno.land/builders/query-state-api), and [JSON-RPC endpoints](https://docs.gno.land/resources/rpc-endpoints).
