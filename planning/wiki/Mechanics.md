# Mechanics

The color rules and the mix table, used by programming and level design.

## Core loop
Explore → spot the colored obstacles → turn the wheels → get the key → open the door → next level.

## The color wheels
- **Right wheel:** available from level 1.
- **Left wheel:** picked up in level 4 and kept for the rest of the game.
- **Each wheel has 4 positions:** grey (clear), red, yellow and blue. Each press moves one position.

| Wheel | Order |
|---|---|
| Right (Right Shift) | Grey → Yellow → Blue → Red |
| Left (Left Shift) | Grey → Red → Blue → Yellow |

- **Start of a level:** both wheels are back on grey.
- **Transition:** a wiper bar sweeps the screen and the world changes behind it. Collision changes as soon as the sweep starts.
- **Boss fight:** changes have a 0.5 s cooldown.

## Mix table
| Left \ Right | Grey | Red | Yellow | Blue |
|---|---|---|---|---|
| **Grey** | Grey | Red | Yellow | Blue |
| **Red** | Red | Red | Orange | Purple |
| **Yellow** | Yellow | Orange | Yellow | Green |
| **Blue** | Blue | Purple | Green | Blue |

## Color rules
| Element | Its color is active | Any other color |
|---|---|---|
| Grey scenery | Solid | Solid |
| Colored block | Visible and solid | Not there |
| Hiding wall | Not there | Visible and solid |
| Colored moving platform | Visible and solid | Not there |
| Colored button | Visible, can be pressed | Not there (unless set to always show) |

- **Mixes are colors in their own right:** a purple block only appears under purple.
- **Overlapping a block that turns solid:** Larry is moved to the nearest free spot; if there is none, the level restarts.

## Player movement
- Run and jump, with a short jump when the button is released early.
- A short grace time to jump right after leaving a ledge.
- Drop through one-way platforms with Down.
- Interact to pick up the key and open the door.

## Keys and doors
Each level has a key and an exit door. Interact to take the key, then interact with the door. The key is lost when the level restarts or changes.

## Death and restart
- **You die from:** spikes, falls and enemies.
- **On death:** the death animation plays and the level restarts.
- **Manual restart:** Pause → Reset level.

## Cut from the original plan
Color abilities (weight, float, super jump), tinting of the whole scenery, collectible brushes, dotted outlines, wrong-color vibration and keys that jump straight to a color.
