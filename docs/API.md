# API and Gno Realm Surface

## Current game/API status

The Godot game has no application backend, account endpoint, or login API. Its approved online leaderboard is not implemented and no backend server/database is configured. The game now opens player-initiated GnoConnect TxLinks and performs a public read-only Onyx RPC query for a passport address entered by the player. It does not hold wallet credentials, auto-connect to an account, sign, or submit transactions.

The passport query is an ABCI query to `https://rpc.onyx.testnets.gno.land:443/` using method `abci_query`, path `vm/qeval_json`, and a base64-encoded expression of the form `gno.land/r/<namespace>/realm_riddles.GetPassport(address("<public-address>"))`. RPC and query errors leave the local game progress usable and do not mark a room as confirmed on-chain.

Before sending the query, the client requires a lowercase `g1...` Gno address with a valid Bech32 checksum. A `0/3` result means the queried address returns no true passport fields; it does not prove account ownership or that the address has never played. The game cannot verify that the entered public address belongs to the player.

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

After a local solve, the game builds a TxLink that pre-fills `Solve` for that room. The player must review and sign the call in their wallet. A TxLink is not a transaction receipt. The game then allows a read-only `GetPassport` refresh for the same public address; only returned passport fields are shown as on-chain. This task has verified the live realm rendering and a public read-only `GetPassport` query, but has not signed or accepted a `Solve` transaction through the game. See [`../gno/realm_riddles/README.md`](../gno/realm_riddles/README.md) for the exact link forms and limitations.

For the official protocol and query formats, see [GnoConnect](https://docs.gno.land/resources/gnoconnect), [RPC clients](https://docs.gno.land/builders/rpc-clients), [query-state API](https://docs.gno.land/builders/query-state-api), and [JSON-RPC endpoints](https://docs.gno.land/resources/rpc-endpoints).
