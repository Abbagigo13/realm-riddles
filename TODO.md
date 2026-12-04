# TODO — Realm Riddles

## 1. Playable three-room Gno learning loop — IN PROGRESS
- Build a fun, polished, single-player, flat 2D pixel-art map with exactly three tappable rooms; do not turn it into 3D, free-roaming gameplay, or a generic quest/tavern game.
- The three short replayable coding puzzles teach, in order: persistent realm state; realm versus package paths; and calling a realm.
- Give immediate correct/incorrect feedback, explain the Gno concept after a solve, award an explorer mark, and unlock rooms sequentially. Preserve earned progress and allow solved puzzles to be replayed.
- Make the first minute understandable and usable on mobile-sized screens; keep player-facing copy in English.

## 2. Genuine Onyx realm and GnoConnect wallet handoff — IN PROGRESS
- The realm source validates the three lesson answer codes, enforces ordered completion, and records a durable passport by `unsafe.OriginCaller()`. The publisher reports it deployed and enabled on Onyx; the live Gnoweb page was independently checked and rendered `# Realm Riddles`.
- The deployed package path is `gno.land/r/g15rf3ccj2kct5fu7yxhw6klarr0q0yp4z2altzu/realm_riddles`, network `onyx-1`, RPC `https://rpc.onyx.testnets.gno.land:443`, realm address `g1avpmjaqh0szgt8n3tzrc4vtnts5hy0mns00cux`. The reported AddPkg transaction is `8B9D9600D7FC049565D0A0171DA05DE2BDC2F10FE100970A67C1CD83915C5C49` (block 1473529); EnablePkg is reported at block 1473537.
- Use genuine GnoConnect-compatible metadata and player-initiated `Solve` transaction links. The game opens the matching TxLink after a local solve and can read `GetPassport` over the public Onyx RPC for a public address entered by the player. The official TxLink syntax matches the generated URL, but the live Gnoweb page currently displays both call arguments empty; show their exact values and a manual-input fallback. A TxLink does not prove signing or transaction success.
- Keep the game playable when the wallet, realm, or network is unavailable. Local progress must remain usable offline; only a successful passport read may label marks as on-chain. Wallet signing and end-to-end confirmation from the game remain open until a player signs a `Solve` call and the resulting passport is read back successfully.
- The answer codes are visible in the client and prove only that the signer supplied the published solution strings; do not describe the local gameplay as cheat-proof.

## 3. Online leaderboard — IN PROGRESS
- Provide the approved online leaderboard as a separate casual ranking; preserve offline play when the API is unavailable and show actual pending/success/failure states rather than inventing ranks.
- Rank a completed three-room timed run by elapsed milliseconds on the immutable `fastest-three-rooms-v1` / `v1` board, lower times first, within the server's accepted 1,000–1,800,000 ms range. Obtain a server-issued guest identity and run ticket; keep the exact submission payload for retry. Keep local progress independent and do not upload old local scores.
- Use the game's own project database and API, server-only database credentials, and the documented Godot hybrid `/api/*` server plus static fallback. Do not store a ranked player ID or admin credential in the game client or Addon database.
- Keep online rankings distinct from the authoritative on-chain completion record. Explain that scores/times are client-reported casual results, not verified competitive play. Do not claim online acceptance without a real successful submission and standings refresh.

## 4. Game-specific visual identity and presentation — IN PROGRESS
- Replace the inherited Plushie Merge identity and loading screen with a Realm Riddles identity; retain working Godot export and project infrastructure, but do not retain unrelated merge-game mechanics or themed copy.
- Integrate original AI-generated production pixel art for the map/landmarks/reward and a game-specific favicon before the first complete checkpoint. Keep all interface labels live text, not baked into art; do not use concept/mockup imagery as production art.
- Deliver a readable, coherent map-and-panels interface, a satisfying first solve, visible unlock/mark feedback, and practical start/replay states.

## 5. Managed delivery and truthful readiness — IN PROGRESS
- Keep `applicationKind: game` and the Godot `true` / `site` export; preserve the approved hybrid API deployment and ordered `/api/*` server plus static fallback.
- Run the required Godot finite checks, prepare the release, run the matching packed check, push the exact prepared SHA to canonical `main`, and confirm the recorded checkpoint. Publish the requested prepared version only after release readiness is confirmed.
- Distinguish what is built and tested from wallet signing, live leaderboard submission/refresh, checkpoint Preview acceptance, and publication results that have not been directly observed.


## Release notes
- Realm Riddles is a local-only puzzle game with three short coding puzzles that unlock sequentially.
- Mobile UI fixes improve readability on small screens.
- Visual coverage role evidence was recorded in commit `f29de50`.
- Sharing preparation has completed.
- The leaderboard is offline in Preview; no online leaderboard result is claimed.
