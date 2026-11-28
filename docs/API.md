# API and Gno Realm Surface

## Current HTTP/API status

The game has no HTTP API, RPC client, account endpoint, or network call from its Godot interface. The active puzzle flow runs locally in `scripts/realm_riddles_main.gd`. The approved online leaderboard is not implemented, and no backend server is configured. Do not invent endpoint URLs or claim that a wallet transaction is currently triggered by a button.

## Gno realm source interface

`gno/realm_riddles/realm_riddles.gno` defines these exported realm functions:

| Function | Source-level purpose |
| --- | --- |
| `Solve(_ realm, puzzleID string, answer string) int` | Uses `unsafe.OriginCaller()` as the signer; rejects an invalid caller, unknown puzzle, wrong answer, or out-of-order completion; records the mark and returns the updated mark count. |
| `GetPassport(owner address) Passport` | Returns the public completion record for an address. |
| `CountMarks(passport Passport) int` | Counts the three Boolean marks. |
| `Render(path string) string` | Returns the realm's readable Gnoweb overview. |

The expected answer codes in this source are `realm_scope`, `realm_path`, and `realm_call`, paired with puzzle IDs `memory`, `paths`, and `calling`. The realm deliberately enforces the sequence; an invalid call panics, so a failed transaction does not commit partial state.

## Deployment and transaction status

The configured target is `gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles` on Onyx testnet (`onyx-1`; RPC `https://rpc.onyx.testnets.gno.land:443`). The last recorded Gnoweb check returned 404. The realm is not deployed, the in-game wallet handoff is not wired, and no transaction has been signed, submitted, or confirmed.

The Gno README contains deployment-ready GnoConnect transaction-link examples for after deployment. Those links prefill a wallet call; they are not proof of a successful transaction. See [`../gno/realm_riddles/README.md`](../gno/realm_riddles/README.md) for the exact examples and namespace notes.
