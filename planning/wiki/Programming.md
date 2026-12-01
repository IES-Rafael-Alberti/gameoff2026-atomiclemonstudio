# Programming

Architecture, engine, systems and publishing.

## Engine
- **Godot 4.7.1**, project `ColorShift/`, GDScript.
- **Renderer:** *Compatibility*, the one that exports to the web.
- **Export:** single-threaded HTML5, for itch.io.
- **Addons:** Dialogic (dialogues) and Animated Sprite to Player (editor tool).

## Autoloads
| Autoload | Responsibility |
|---|---|
| `GameManager` | Wheel colors, lives, carrots and saved progress |
| `SceneManager` | Scene changes and restarts with a fade |
| `UIManager` | Hints, messages and tips |
| `ColorBlindMode` | Screen filter for color blindness |
| `ScreenTransition` | Color-change sweep |
| `MusicAndSounds` | Music and sound effects |
| `InputSettings` | Remapping, saved controls and button names |
| `FocusManager` | Keyboard and gamepad focus in menus |
| `Dialogic` | Dialogue timelines |

## Color system
1. `color_shift_controller.gd` reads the Shift actions and starts the sweep.
2. `GameManager` turns the wheel, works out the resulting color and emits `color_changed`.
3. `tile_map_manager.gd` moves colored tiles into one layer per color and enables the collision of the active ones.
4. `tile_wiper_reveal.gdshader` reveals the new color behind the wiper bar.
5. Platforms, buttons, projectiles and the HUD listen to the same signal.

## Other systems
- **Player and enemies:** state machines (`StateMachine`, frog and snake states).
- **Camera:** moves room by room.
- **Player safety:** unstucks Larry after a color change and restarts the level on leaving it.
- **Boss:** `chameleon.gd` runs the attack sequence; the downward and side attacks have their own scripts.
- **Cutscenes:** `level_dialogue_trigger.gd` and `dialogue_intro.gd`, with `skip_button.gd`.
- **Credits:** text lives in `scenes/credits.tscn` under `Clip > Roll`; each animated character is a node under `Stage`.

## Saved files
| File in `user://` | Content |
|---|---|
| `collectables.cfg` | Carrots, second wheel, seen cutscenes, unlocked level |
| `input_settings.cfg` | Remapped controls |
| `intro_crunch.cfg` | Studio intro state |

Delete `collectables.cfg` to start over. On the web, `user://` lives in the browser's storage.

## Publishing
- A pull request into `main` builds the web export; merging it publishes to itch.io with butler (`.github/workflows/itch.yml`).
- It uses the repository variables `ITCHIO_USERNAME` and `ITCHIO_GAME` and the secret `BUTLER_API_KEY`.
- `.github/workflows/scripts-case.yml` fails if `Scripts/` or `Scenes/` paths come back: the build runs on Linux.

## Known issues
- Console errors when changing level (`player_safety.gd`) and when picking up the second wheel (`moving_platform.gd`).
- The carrot counter shows a total of 10, but the levels hold 9.
