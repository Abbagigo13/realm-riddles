# Authentication and Security

## Current status

Realm Riddles has no game account system, login, session cookie, API credential, or connected wallet. The local Godot game can be played without an account. Progress is saved as a file on the current device. The Gno realm source uses the signing transaction's original caller as the passport key, but the realm is not deployed and the game does not initiate wallet transactions.

## Trust boundaries

- **Local answers and marks are client-controlled.** A player can inspect or alter the local save, and the expected answers are part of the client. Local completion is for learning and convenience, not anti-cheat proof.
- **The Gno source is designed to validate a signer and ordered completion.** `Solve` checks `unsafe.OriginCaller()`, a fixed puzzle ID, the expected answer code, and the previous mark. This source-level design is not a live security guarantee until the realm is deployed, tested on the target network, and invoked through the intended wallet flow.
- **There is no API service.** Do not add shared secrets or private keys to client code, Godot resources, URLs, logs, docs, or commits.

## Future wallet work

Before enabling GnoConnect, verify the official wallet handoff format, chain ID, RPC, realm deployment, argument encoding, failure handling, and transaction confirmation signal. Ask the wallet to sign; never request, store, or transmit a seed phrase or private key. Treat a prefilled transaction link as a request for review, not confirmation that a transaction was accepted. Show pending, success, rejection, and network-error states only from observable wallet/chain results.

The Gno passport is intended to be public, minimal completion data. Do not put personal information into it. Local progress and on-chain progress remain distinct until a verified read/write reconciliation flow is implemented.

## Future online leaderboard

The approved online leaderboard is not implemented. If it is built, use server-side validation and the project-specific design recorded in [`TODO.md`](../TODO.md); do not trust a client-provided wallet, score, identity, or rank without verification. Keep the leaderboard distinct from the authoritative on-chain passport and preserve offline play.
