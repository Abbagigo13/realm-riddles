# Realm Riddles Onyx realm

This module implements the authoritative on-chain field notebook. `Solve` checks a short answer code for one of the three lessons, requires sequential completion, and writes a persistent `Passport` under `unsafe.OriginCaller()`. A successful repeated call remains idempotent for the mark count.

## Local check

The checked-in `gnomod.toml` uses `gno.land/r/demo/realm_riddles` solely as a local module/test identifier. **Do not deploy to the `demo` namespace.** The real deployment path must be `gno.land/r/<your-Onyx-address>/realm_riddles`, because Gno's default namespace is address based and no custom namespace has been provisioned.

With the official Gno toolchain installed:

```sh
gno fmt ./...
gno lint ./...
gno test ./...
```

## Onyx handoff

The verified Onyx network is chain ID `onyx-1`, RPC `https://rpc.onyx.testnets.gno.land:443`, and Gnoweb `https://onyx.testnets.gno.land/`. Deployment and calls need the wallet owner's address, testnet funds, and the owner's explicit wallet signatures. None of those transactions has been made by this project yet.

GnoConnect TxLinks should use the wallet-specific deployed realm path and call `Solve` with these argument pairs: `memory / realm_scope`, `paths / realm_path`, and `calling / realm_call`. Because this realm rejects out-of-order puzzles, later TxLinks will only succeed once earlier marks are on-chain for the same signing address.

The on-chain answer codes prove that the signer supplied the published solution strings; they are not a cryptographic attestation of how the user played the local interface. Do not describe them as cheat-proof gameplay.
