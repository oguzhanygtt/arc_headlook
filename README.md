# arc_headlook

Free FiveM script that lets players turn their character's head with the mouse. Look at the camera for photos, glance at someone next to you, or lock your head in place during roleplay scenes. Standalone: works with ESX, QBCore, Qbox or no framework.

## Features

- Hold a key and move the mouse to turn your head while the camera stays still
- Lock the head in place so you can pose without holding the key
- Works with the camera behind or in front of your character
- Other players see your head turn
- Standalone: works with ESX, QBCore, Qbox or no framework
- Players can rebind the key in the game settings

## Controls

| Action | Default |
|---|---|
| Turn head | Hold `J` and move the mouse |
| Lock head | Left click while holding `J` |
| Release a locked head | Tap `J` |
| Adjust a locked head | Hold `J`, move the mouse, left click to lock again |

To change the key, go to **Settings > Key Bindings > FiveM** and look for **Turn head (hold)**.

## Installation

1. Put the `arc_headlook` folder in your server's `resources` folder. Keep the folder name.
2. Add this line to your `server.cfg`:

   ```cfg
   ensure arc_headlook
   ```

3. Restart the server.

There are no dependencies and no database changes.

## Configuration

Edit `config.lua`:

| Option | Default | Description |
|---|---|---|
| `key` | `'J'` | Default key for new players |
| `keyDescription` | `'Turn head (hold)'` | Name shown in the key bindings menu |
| `lockControl` | `24` | [Control](https://docs.fivem.net/docs/game-references/controls/) that locks the head (24 is left click) |
| `lockSound` | `true` | Play a sound when locking or unlocking |
| `sensitivity` | `8.0` | Mouse sensitivity |
| `maxYaw` | `80.0` | Maximum angle to the left and right, in degrees |
| `maxPitch` | `45.0` | Maximum angle up and down, in degrees |

Changing `key` only affects players who have not joined with the script before. FiveM remembers the key for everyone else, and they can change it in their settings.

## Good to know

- Some animations control the head themselves, so it may turn less or not at all during those emotes.
- It does not work in phone selfie mode. Phones and menus that capture the keyboard can also block the key while they are open.
- Other players only see the head turn if clients are allowed to write replicated state bags. If you set `sv_stateBagStrictMode` to `true`, the effect is only visible to the player using it.
- If another script also controls where heads look, such as one that faces the person talking, the two may compete.

## License

Copyright (C) 2026 Arc (Arceaper)

Licensed under the [GNU General Public License v3.0](LICENSE). You can use, change and share this script. If you distribute it, changed or not, keep the copyright notice and provide the source code under the same license.
