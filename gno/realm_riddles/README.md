# Realm Riddles Onyx realm

This module implements the authoritative on-chain field notebook. `Solve` checks a short answer code for one of the three lessons, requires sequential completion, and writes a persistent `Passport` under `unsafe.OriginCaller()`. A successful repeated call remains idempotent for the mark count.

## Verified Onyx deployment

The realm is deployed and enabled on Onyx testnet (`onyx-1`). Its package path is `gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles`, and its realm address is `g1avpmjaqh0szgt8n3tzrc4vtnts5hy0mns00cux`. The publisher supplied the deployment record: AddPkg transaction `8B9D9600D7FC049565D0A0171DA05DE2BDC2F10FE100970A67C1CD83915C5C49` at block 1473529 and EnablePkg at block 1473537. The [live Gnoweb page](https://onyx.testnets.gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles) was independently checked and rendered the Realm Riddles overview. The [AddPkg transaction](https://gnoscan.io/transactions/details?chainId=onyx-1&txhash=8b9d9600d7fc049565d0a0171da05de2bdc2f10fe100970a67c1cd83915c5c49) is linked on GnoScan.

The network RPC is `https://rpc.onyx.testnets.gno.land:443`. The complete EnablePkg hash was not included in the project notes, so this README records its reported block rather than inventing a full hash.

## Local checks

With the official Gno toolchain installed:

```sh
gno fmt ./...
gno lint ./...
gno test ./...
```

## GnoConnect wallet handoff

The game shell advertises the Onyx RPC and chain ID through GnoConnect metadata and allows the Onyx Gnoweb domain in `gnoconnect:txdomains`. After a local solve, the game opens a TxLink for the corresponding `Solve` call:

```text
https://onyx.testnets.gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles$help&func=Solve&arg1=memory&arg2=realm_scope
https://onyx.testnets.gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles$help&func=Solve&arg1=paths&arg2=realm_path
https://onyx.testnets.gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles$help&func=Solve&arg1=calling&arg2=realm_call
```

A TxLink only prefills a call; the player must approve and sign in their GnoConnect-compatible wallet. The game does not connect to a wallet account automatically and does not submit transactions itself. After signing, the player can enter that same public address in the passport panel. The game then performs a read-only `abci_query` using `vm/qeval_json` and `GetPassport(address("<address>"))`; a successful read can merge confirmed on-chain marks into local progress. RPC or wallet failure does not block offline play. No `Solve` transaction has been signed or accepted end-to-end through the game yet.

Before sending a passport query, the client checks the lowercase Gno Bech32 checksum. A `0/3` response means that checksum-valid address has no true passport mark fields; it is not proof of address ownership, an active wallet, or prior gameplay.

Because the realm rejects out-of-order puzzles, later TxLinks only succeed after earlier marks are on-chain for the same signing address. The answer codes are visible in the client and prove only that the signer supplied the published solution strings; they are not a cryptographic attestation of local gameplay.

Official references: [GnoConnect standard](https://docs.gno.land/resources/gnoconnect), [RPC clients](https://docs.gno.land/builders/rpc-clients), [querying on-chain state](https://docs.gno.land/builders/query-state-api), and [JSON-RPC endpoints](https://docs.gno.land/resources/rpc-endpoints).
