# Integrations

## Current integration inventory

| Integration | Status | Notes |
| --- | --- | --- |
| Godot 4.7 | Implemented | Runs the standalone 2D puzzle game from `project.godot` and `scenes/main.tscn`. |
| Manus-managed Game runtime | Configured for project commands | `npm run check`, `npm run dev`, and related scripts dispatch through the current managed runtime. These helpers are not a public game API. |
| Static Web export | Configured | The bound Webdev project uses `build.command: "true"` and `build.outputDirectory: "site"`. Automatic publication is off. Configuration is not evidence of a live public deployment. |
| Gno realm source | Present, not deployed | Source and tests live in `gno/realm_riddles/`. The intended Onyx target returned 404 at the last recorded check. |
| GnoConnect wallet | Planned, not wired into game | The [Gno README](../gno/realm_riddles/README.md) contains transaction-link examples for after realm deployment. No wallet has signed or submitted a transaction. |
| Online leaderboard | Approved scope, not implemented | No API, database, identity service, rank retrieval, or submission flow is currently configured. |
| Game login/accounts | Not present | The local game does not require an account. |

## Onyx target notes

The intended target network is Onyx testnet, chain ID `onyx-1`, RPC `https://rpc.onyx.testnets.gno.land:443`, with the realm path under the wallet namespace documented in [`gno/realm_riddles/README.md`](../gno/realm_riddles/README.md). The source path and a prepared transaction URL are not proof that a realm is deployed or that a wallet accepted a call.

## Integration principles

Keep the local puzzle loop playable without a wallet or network. Give wallet calls and online rankings explicit pending/error states. Do not present a successful chain mark, leaderboard rank, or publication unless it has been observed. Keep the online leaderboard separate from the on-chain completion record. See [Authentication & Security](AUTHENTICATION_AND_SECURITY.md) and [API](API.md).
