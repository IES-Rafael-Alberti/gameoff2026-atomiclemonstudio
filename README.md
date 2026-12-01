# ColorShift

[![ColorShift main menu: Larry, a white rabbit knight, shoots a rainbow beam that brings color back to a grey forest and Béchamel's castle.](docs/assets/img/devlog/finalpost/main-menu.png)](https://atomic-lemon-studio.itch.io/colorshift)

[![Build and publish to itch.io](https://github.com/IES-Rafael-Alberti/gameoff2026-atomiclemonstudio/actions/workflows/itch.yml/badge.svg?branch=main)](https://github.com/IES-Rafael-Alberti/gameoff2026-atomiclemonstudio/actions/workflows/itch.yml)
[![Lowercase folders](https://github.com/IES-Rafael-Alberti/gameoff2026-atomiclemonstudio/actions/workflows/scripts-case.yml/badge.svg?branch=develop)](https://github.com/IES-Rafael-Alberti/gameoff2026-atomiclemonstudio/actions/workflows/scripts-case.yml)

A 2D puzzle platformer where color decides what exists. Larry, a small rabbit knight, turns the lenses of an old visor to win back the colors that Béchamel the Sixth stole from ChromaVale.

Made by **Atomic Lemon Studio** (IES Rafael Alberti) for **GitHub Game Off 2026**, theme *Shift*.

**[Play it on itch.io](https://atomic-lemon-studio.itch.io/colorshift)** · [Website and dev logs](https://ies-rafael-alberti.github.io/gameoff2026-atomiclemonstudio/) · [Wiki](https://github.com/IES-Rafael-Alberti/gameoff2026-atomiclemonstudio/wiki)

## How to play

Find the key, open the door and the next level unlocks. Seven levels lead to Béchamel's castle.

- **Shift colors.** Every level starts in grey. Turn a color wheel to change the active color.
- **Read the world.** Colored blocks and platforms only exist in their color. Some walls do the opposite and vanish in it.
- **Press buttons.** Colored buttons show up in their color and open barriers.
- **Mix.** From level 4 a second wheel lets you combine colors.

| Mix | Result |
|---|---|
| Red + Yellow | Orange |
| Red + Blue | Purple |
| Yellow + Blue | Green |

- **Enemies.** Jump on them: frogs are defeated, snakes are stunned for a moment.
- **Danger.** Spikes, falls and enemies restart the level.
- **Carrots.** They are hidden around the levels, and in the boss fight each one is an extra life.

### Boss fight

Projectiles of your current color cannot hurt you, and the one that chases you disappears if you switch to its color. Shift to red and press the button to drop the floor under Béchamel. Béchamel gets faster with every fall.

### Controls

| Action | Keyboard | Gamepad (Xbox / PlayStation) |
|---|---|---|
| Move | A / D or arrows | Left stick or D-pad |
| Jump (hold for a higher jump) | Space | A / Cross |
| Drop through a platform | S or Down | Down |
| Right color wheel | Right Shift | RB / R1 |
| Left color wheel (from level 4) | Left Shift | LB / L1 |
| Interact (key, door) | E | Y / Triangle |
| Pause, skip cutscene or credits | Esc / P | Menu / Options |

Every main control can be remapped in **Options**, which also has volume sliders, fullscreen and color blind modes.

## Getting started

You need [Godot 4.7.1](https://godotengine.org/download/archive/4.7.1-stable/).

```bash
git clone https://github.com/IES-Rafael-Alberti/gameoff2026-atomiclemonstudio.git
```

Import `ColorShift/project.godot` from the Godot project manager and press **F5**.

To export the web build, install the export templates and run this from `ColorShift/`:

```bash
mkdir -p build/web
godot --headless --export-release "Web" build/web/index.html
```

## How we work

- Every change starts on its own branch from `develop` and comes back through a pull request.
- Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `docs:`…).
- Folders are lowercase (`scenes/`, `scripts/`): a check fails otherwise, because the web build runs on Linux.
- `main` is protected. A pull request into it builds the web export, and merging it publishes the game to itch.io with [butler](https://itch.io/docs/butler/).

## Team

| Person | Role | In ColorShift |
|---|---|---|
| Sergio ([@sdurutr436](https://github.com/sdurutr436)) | Producer, programmer | Menus, UI, boss balance, credits, web and releases |
| Antonio ([@trueantonio](https://github.com/trueantonio)) | Level designer, sound | Levels, enemies, sound |
| Alejandro ([@GunterMagno](https://github.com/GunterMagno)) | Programmer, VFX | Color system, dialogue, input |
| Joel ([@JoelDevHub](https://github.com/JoelDevHub)) | Lead designer, programmer | Boss fight, first enemies, parallax backgrounds |
| Lorena ([@lorenagl-1402](https://github.com/lorenagl-1402)) | Art, marketing | Tilesets, UI art, dev log illustrations |
| Gloria ([@Gloriaa177](https://github.com/Gloriaa177)) | Lead artist | Sprite sheets, level backgrounds and decoration |

## Design documents

- [One-page GDD](GDD.md): the **initial design document**. The game changed during development.
- [Wiki](https://github.com/IES-Rafael-Alberti/gameoff2026-atomiclemonstudio/wiki): the game as released.
- [Story and world](colorshift_story_lore_english.md): early story notes.

## Licenses

The project is released under the [MIT license](LICENSE). Third-party assets keep their own licenses:

| Asset | Author |
|---|---|
| Godot Engine | Godot contributors (MIT) |
| Dialogic | Dialogic contributors (MIT) |
| DynaPuff font | The DynaPuff Project Authors (OFL) |
| "Replace Color" shader | edo0xff (CC0) |
| "Underwater" (menu music) | [Cleyton Kauffman](https://soundcloud.com/cleytonkauffman) |
| "Enchanted Tiki 86" (level music) | [cynicmusic.com](https://opengameart.org/content/enchanted-tiki-86) |
| "Fantastic Battle Music" (boss fight) | [ISAo](https://opengameart.org/content/fantastic-battle-music-piano-electronic) (SOUND AIRYLUVS) |
| "Snowfall" (credits) | [Kistol](https://opengameart.org/content/snowfall) |
| Light switch sound | Sound effect by Nicole Marie T |
| "Annulet of Absorption" | CosmicD ([freesound.org](https://freesound.org/people/CosmicD/)) |
| "7 Eating Crunches" | [StarNinjas](https://opengameart.org/content/7-eating-crunches) (CC0) |
| Jump, steps, impact and carrot sounds | freesound_community (Pixabay) |
| Door sound | dragon-studio (Pixabay) |
| Key sound | litupsubway (Pixabay) |
| Snake rattle | tanweraman (Pixabay) |
| Magic spell sounds | koiroylers, daviddumaisaudio (Pixabay) |
