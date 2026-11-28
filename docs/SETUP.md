# Setup

## Prerequisites

- **Game:** Godot 4.7 or compatible Godot 4.7 tooling. Open the repository's `project.godot`; the configured startup scene is `scenes/main.tscn`.
- **Managed project checks/preview:** Node.js and npm plus the current Manus-managed Game runtime. The scripts in `package.json` route through the managed runtime helper, so they are not a promise of a standalone toolchain in an arbitrary clone.
- **Gno module (optional):** the official Gno toolchain. No wallet, testnet tokens, or network connection are required to run the local puzzle game or the source-level tests.

## Launch the game

1. Clone the repository and open `project.godot` in Godot 4.7.
2. Run the project from the editor; Godot loads `scenes/main.tscn`.
3. Use the room and answer buttons with a mouse or touch. No keyboard setup is needed.

The source-only Godot command line entry point is:

```sh
godot --path .
```

Use the executable name provided by your installed Godot 4.7 environment if it differs. The repo's managed preview command is `npm run dev`; it requires the registered Manus Game runtime and its current Session host/port.

## Run project checks

In the managed environment:

```sh
npm run check
```

A packed-release check is only meaningful after a matching project release has been prepared:

```sh
npm run check -- --pack
```

For the Gno module, change to its directory and run:

```sh
cd gno/realm_riddles
gno fmt ./...
gno lint ./...
gno test ./...
```

The Gno commands need the official Gno toolchain. The realm is not deployed, so setup and local checks do not submit a transaction.
