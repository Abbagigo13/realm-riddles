# Data and Persistence

## Current game save

The Godot client stores progress locally at `user://realm_riddles.save`. In this project, `user://` resolves to Godot's per-user application-data location on the device running the game. `scripts/realm_riddles_main.gd` serializes a three-element Boolean array with `FileAccess.store_var`; each element corresponds by index to the Memory Grove, Path Library, and Calling Bridge.

The client loads that file at startup. If it does not exist, cannot be opened, or is not an array of length three, the game starts with all rooms unsolved. This is device-local convenience state: it does not follow a player to another device, is not backed up by a service, and is not protected against local editing.

## No online database today

The current Webdev configuration has the database and server features disabled. There is no user table, cloud save, leaderboard table, or service-side identity. Do not create the impression that the device save is an account record or an online ranking.

## On-chain passport

The Gno source defines a `Passport` with three Boolean marks and a realm-level `map[address]Passport`. The publisher reports that the realm is deployed and enabled on Onyx; the live Gnoweb page and a read-only `GetPassport` query have been checked. `Solve` records marks under the transaction signer, but the player must sign the game's prefilled GnoConnect TxLink. No `Solve` transaction has been accepted end-to-end through the game.

The client can read the public passport for a checksum-valid address entered by the player. A successful query displays the returned chain marks; it does not verify that the address belongs to the player. Local marks remain separate and are never uploaded or migrated to chain automatically. A `0/3` result means no true marks were returned for the queried address, not proof of ownership or prior gameplay. The public realm should contain only minimal completion marks, not email addresses, passwords, wallet secrets, or other personal data.

A successful read may also merge the returned on-chain marks into the device-local save. This is one-way convenience behavior: local-only marks are never sent to the realm, and the passport panel keeps on-chain marks scoped to the most recently queried address.

## Future data design notes

Before adding a database, define ownership, retention, deletion, validation, and identity rules for the specific feature. For an online leaderboard, follow the approved scope and its separate backend/API plan in [`TODO.md`](../TODO.md); do not repurpose the Gno passport or the client save as a leaderboard database. Keep offline play usable if that service is unavailable.
