# Authentication and Security

## Current status

Realm Riddles has no game account system, login, session cookie, API credential, automatic wallet connection, or backend. Local play requires no account and progress is saved on the current device. The publisher reports the Gno realm deployed and enabled on Onyx. The game opens player-initiated GnoConnect TxLinks and reads a public passport for a checksum-valid address entered by the player. It does not hold wallet credentials, sign, or submit transactions.

## Trust boundaries

- **Local answers and marks are client-controlled.** A player can inspect or alter the local save, and the expected answers are part of the client. Local completion is for learning and convenience, not anti-cheat proof.
- **The Gno realm enforces signer-scoped ordered completion.** `Solve` checks `unsafe.OriginCaller()`, a fixed puzzle ID, the expected answer code, and the previous mark. The live realm and read-only `GetPassport` query have been checked, but no `Solve` transaction has been accepted end-to-end through the game. The answer codes are client-visible and prove only that the signer supplied the published strings, not how the local interface was played.
- **The passport query is public and read-only.** The client checks the lowercase Gno Bech32 checksum before sending `GetPassport`. The game cannot verify that the entered public address belongs to the player. A `0/3` response means that address has no true passport marks; it does not prove ownership, an active wallet, or that no one has played.
- **There is no API service.** Do not add shared secrets or private keys to client code, Godot resources, URLs, logs, docs, or commits.

## Wallet handoff and acceptance

After a local solve, the game opens a prefilled GnoConnect TxLink for the corresponding Onyx `Solve` call. The player must review and sign it using their own compatible wallet. A TxLink is a request for wallet review, not evidence that a transaction was signed, broadcast, or confirmed. The player then enters the same public address in the passport panel; only a successful read of the realm's passport is shown as on-chain progress. The local game remains playable if the wallet or network is unavailable. End-to-end signing and readback remain pending player acceptance.

Never request, store, or transmit a seed phrase or private key. Show pending, success, rejection, and network-error states only from observable wallet/chain results. Do not mark local answers as on-chain without a successful passport read.

The Gno passport is public, minimal completion data. Do not put personal information into it. The game never uploads a local mark automatically; a player-signed `Solve` call is required before that mark can appear in the public passport.

## Future online leaderboard

The approved online leaderboard is not implemented. If it is built, use the game's project database and API, and follow the project-specific design recorded in [`TODO.md`](../TODO.md); do not trust a client-provided wallet, score, identity, or rank without verification. Keep the leaderboard distinct from the authoritative on-chain passport and preserve offline play.
