# Objects and hazards

How each element of a level behaves. The general color rules are in [[Mechanics]].

## Level objects
| Object | Behavior | Interaction |
|---|---|---|
| Colored block | Only there in its color | Passive |
| Hiding wall | There in every color except its own | Passive |
| Moving platform | Follows a path, back and forth, at 120 px/s or more. Grey ones are permanent; colored ones only exist in their color | Ride it |
| Button | Opens the barrier that shares its color ID | Touch it |
| Barrier | Blocks the way until its button is pressed | Passive |
| Key | Follows Larry once picked up | Interact |
| Door | Exit of the level; unlocks the next one | Interact, with the key |
| Carrot | Hidden collectible, saved once picked up; a life in the boss fight | Touch it |
| Second wheel | Pickup in level 4 that drops into the left side of the HUD | Touch it |

## Hazards
| Hazard | Behavior |
|---|---|
| Spikes | Kill on touch, only while they are visible |
| Fall | Leaving the level kills |
| Frog | Patrols, turns at walls and chases Larry when close. A stomp defeats it |
| Snake | Patrols and chases Larry, with a rattle. A stomp only stuns it for a few seconds |

Patrol distance, speed and detection range can be tuned on each enemy.

## Boss: Béchamel the Sixth
| Attack | How to survive it |
|---|---|
| Rain of colored projectiles | Stand in the column with the gap, or match the color |
| Chasing projectile | Switch to its color and it disappears |
| Color spell | Changes the world's color; the boss glows with the coming color first |
| Walls from the sides | Stand in the gap, or match the color |

- **Projectiles of your color** turn see-through and cannot hurt you.
- **Damaging the boss:** switch to red and press the button; the floor under Béchamel disappears. Each fall removes 1 of 6 health points.
- **Rage:** after each hit the boss attacks faster and the button's cooldown gets shorter.
- **Lives:** each collected carrot absorbs one hit, followed by a second of invulnerability. With none left, the next hit restarts the fight.
- **Defeat:** the death animation plays, then the final dialogue and the credits.
