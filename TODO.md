# TODO — Realm Riddles

## 1. Playable three-room Gno learning loop — IN PROGRESS
- Build a fun, polished, single-player, flat 2D pixel-art map with exactly three tappable rooms; do not turn it into 3D, free-roaming gameplay, or a generic quest/tavern game.
- The three short replayable coding puzzles teach, in order: persistent realm state; realm versus package paths; and calling a realm.
- Give immediate correct/incorrect feedback, explain the Gno concept after a solve, award an explorer mark, and unlock rooms sequentially. Preserve earned progress and allow solved puzzles to be replayed.
- Make the first minute understandable and usable on mobile-sized screens; keep player-facing copy in English.

## 2. Genuine Onyx realm and GnoConnect wallet handoff — OPEN
- Implement a real Gno realm that validates puzzle completion and records durable progress per wallet on the Onyx testnet; do not substitute local storage or an API leaderboard for on-chain progress.
- Use the current Onyx network (chain ID `onyx-1`, RPC `https://rpc.onyx.testnets.gno.land:443`) and genuine GnoConnect-compatible metadata/transaction links. Never claim a wallet transaction or deployment succeeded unless it is verified.
- Keep the game playable when the wallet, realm, or network is unavailable, and make on-chain readiness/status honest. Deployment and wallet acceptance remain open until verified.

## 3. Online leaderboard — OPEN
- Provide the approved online leaderboard as a separate casual ranking; preserve offline play when the API is unavailable and show actual pending/success/failure states rather than inventing ranks.
- Use the game's own project database and API, immutable board/rules identifiers, server-issued guest identity, bounded score/duration rules, and the documented Godot hybrid `/api/*` server plus static fallback. Do not store ranked player identity in the client or Addon database.
- Keep online rankings distinct from the authoritative on-chain completion record. Do not claim leaderboard acceptance without a real successful submission and refresh.

## 4. Game-specific visual identity and presentation — OPEN
- Replace the inherited Plushie Merge identity and loading screen with a Realm Riddles identity; retain working Godot export and project infrastructure, but do not retain unrelated merge-game mechanics or themed copy.
- Integrate original AI-generated production pixel art for the map/landmarks/reward and a game-specific favicon before the first complete checkpoint. Keep all interface labels live text, not baked into art; do not use concept/mockup imagery as production art.
- Deliver a readable, coherent map-and-panels interface, a satisfying first solve, visible unlock/mark feedback, and practical start/replay states.

## 5. Managed delivery and truthful readiness — OPEN
- Keep `applicationKind: game` and the Godot `true` / `site` export. Keep the project unpublished unless publication is requested.
- Run the required Godot finite checks, prepare the release, run the applicable packed check, push the exact prepared SHA to canonical `main`, and confirm the recorded checkpoint. Distinguish what is built and tested from wallet deployment, online acceptance, and publication that have not been observed.
