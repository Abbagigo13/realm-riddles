# Realm Riddles Onyx realm

This module implements the authoritative on-chain field notebook. `Solve` checks a short answer code for one of the three lessons, requires sequential completion, and writes a persistent `Passport` under `unsafe.OriginCaller()`. A successful repeated call remains idempotent for the mark count.

## Configured namespace

The intended Onyx package path is `gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles`. The `gnomod.toml` module path now matches this wallet-address namespace. A live Gnoweb check returned HTTP 404 for this path, so the realm is **not yet deployed**. Do not present the links below as live until the deployment is confirmed on Onyx.

## Local checks

With the official Gno toolchain installed:

```sh
gno fmt ./...
gno lint ./...
gno test ./...
```

## Onyx deployment and wallet handoff

The current network is Onyx (`onyx-1`), RPC `https://rpc.onyx.testnets.gno.land:443`, and Gnoweb `https://onyx.testnets.gno.land/`. Deployment requires testnet funds and a transaction signed by the wallet that owns the address namespace. No deployment or wallet transaction has been submitted by this project.

After the realm is deployed and verified, its GnoConnect transaction links should call `Solve` with these arguments:

```text
https://onyx.testnets.gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles$help&func=Solve&arg1=memory&arg2=realm_scope
https://onyx.testnets.gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles$help&func=Solve&arg1=paths&arg2=realm_path
https://onyx.testnets.gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles$help&func=Solve&arg1=calling&arg2=realm_call
```

Because the realm rejects out-of-order puzzles, later TxLinks only succeed after earlier marks are on-chain for the same signing address. TxLinks prefill a wallet call; they do not prove that a transaction was signed, submitted, or confirmed. The in-game marks remain device-local until the realm is deployed and a wallet signs the corresponding call.

The answer codes prove only that the signer supplied the published solution strings. They are not a cryptographic attestation of how the user played the local interface; do not describe them as cheat-proof gameplay.
