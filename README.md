# Realm Riddles

**Realm Riddles** is a small, single-player coding-puzzle adventure created for the Gno.land / Gnome Tavern hackathon. It turns three foundational Gno ideas into short, replayable challenges: persistent realm state, realm-versus-package paths, and calling a realm. The goal is to make learning feel like exploring a tiny world—not reading a wall of technical documentation—and to connect that learning to a genuine Gno realm when the on-chain integration is ready.

> **Current status:** The playable puzzles and device-local progress are implemented. The Gno realm source and tests are present, but the realm has not been deployed to Onyx and no wallet transaction has been signed or submitted. Puzzle marks in the game are not currently on-chain. The online leaderboard is also not implemented.

## Explore the game

1. Open the project in Godot 4.7 and run the project (the main scene is `scenes/main.tscn`). In the managed preview, use the project's current `npm run dev` command.
2. Select **The Memory Grove**, the first unlocked room, and choose an answer. A wrong choice gives a retry hint; a correct choice earns a mark and reveals a short explanation.
3. Continue through the rooms in order:
   - **The Memory Grove** — realm-scope state persists between realm function calls; a function-local variable does not.
   - **The Path Library** — realm paths use `/r/`, while reusable package paths use `/p/`.
   - **The Calling Bridge** — a transaction calls a realm function to execute it and record its state changes.
4. Each solved room unlocks the next. You can revisit solved rooms, and the three-mark total is saved on this device. The room selector changes from one column on narrow viewports to three columns on wider viewports.

The interface uses buttons, so explore with a mouse or touch. No keyboard controls are required. The app's status line is intentional: until deployment and wallet handoff are verified, it tells you the realm is not deployed and marks stay on this device.

## Run and check

Open `project.godot` with Godot 4.7 or a compatible Godot 4.7 installation, then run the project. The Manus-managed Game environment also supplies project commands such as:

```sh
npm run check
```

For the Gno module, install the official Gno toolchain and run its checks from `gno/realm_riddles/`:

```sh
gno fmt ./...
gno lint ./...
gno test ./...
```

See [Setup](docs/SETUP.md) for environment details and [Testing & QA](docs/TESTING_AND_QA.md) for what each check does.

## Documentation

- [Product requirements](docs/PRD.md)
- [Design](docs/DESIGN.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Data and persistence](docs/DATABASE.md)
- [API and Gno realm surface](docs/API.md)
- [Agent and contributor instructions](docs/AGENTS.md)
- [Project implementation](docs/PROJECT_IMPLEMENTATION.md)
- [Setup](docs/SETUP.md)
- [Feature development](docs/FEATURE_DEVELOPMENT.md)
- [Authentication and security](docs/AUTHENTICATION_AND_SECURITY.md)
- [Integrations](docs/INTEGRATIONS.md)
- [Testing and QA](docs/TESTING_AND_QA.md)
- [Debugging](docs/DEBUGGING.md)

Existing implementation notes remain under [`docs/`](docs/), and the Gno-specific status and deployment notes are in [`gno/realm_riddles/README.md`](gno/realm_riddles/README.md). The project backlog is tracked in [`TODO.md`](TODO.md).
