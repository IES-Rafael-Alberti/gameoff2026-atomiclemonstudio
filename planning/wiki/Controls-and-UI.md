# Controls and UI

Controls, HUD, menu flow and saving.

## Controls
| Action | Keyboard | Gamepad (Xbox layout) |
|---|---|---|
| Move | A / D or arrows | Left stick / D-pad |
| Jump | Space | A (or stick up) |
| Drop through a platform | S / Down | Stick or D-pad down |
| Right color wheel | Right Shift | RB |
| Left color wheel | Left Shift | LB |
| Interact (key, door) | E | Y |
| Pause / skip | Esc / P | Start |
| Advance dialogue | Enter / Space / X / left click | A |

- **Remapping:** all of the above except advancing dialogue can be changed in Options.
- **Prompts** show the keys or buttons of the device in use.
- **Cutscenes:** a *Skip >>* button sits at the top right; the pause button also skips.
- **Credits:** hold Jump to speed up, pause to skip. The skip hint only appears if another button is pressed.

## HUD
- The game is centred on a 16:9 screen with two side bars.
- **Color wheels:** half hidden at mid height of the side bars; the active color points outwards.
- **Carrot counter:** carrots collected; in the boss fight, lives left.
- **Hints:** tips in level 1 and prompts next to keys and doors.
- **Boss:** health bar and wheel cooldown.

## Menu flow
```mermaid
flowchart LR
  A[Studio intro] --> B[Main menu]
  B --> L[Level select]
  B --> D[Options]
  B --> E[Credits]
  L --> I[Story intro, first time]
  I --> C[Level]
  L --> C
  C --> F[Pause]
  F --> C
  F --> D
  F --> B
  C -->|door| L
  C -->|boss defeated| E
  E --> B
```

| Screen | Options |
|---|---|
| Main menu | Play, Options, Quit game (shows the credits) |
| Level select | Unlocked levels, Back |
| Pause | Continue, Reset level, Options, Main menu, Quit game |
| Options | Fullscreen, master, music and effects volume, controls, color blind mode |

**Color blind modes:** normal, protanopia, deuteranopia and tritanopia.

## Saving
| Saved | Kept |
|---|---|
| Unlocked levels, carrots, second wheel, seen cutscenes | Between sessions |
| Remapped controls | Between sessions |
| Volumes and color blind mode | Until the game is closed |

Each cutscene plays only once.

## Cut from the original plan
Touch controls, direct color keys, victory screen and Super Mario style map.
