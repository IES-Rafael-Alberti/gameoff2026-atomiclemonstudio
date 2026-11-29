---
layout: post
title: "Devlog 6: the chameleon fights back"
date: 2026-11-29 20:00:00 +0100
categories: dev-log
description: Dev log 6 of ColorShift (27 to 29 November). The story of Béchamel the Sixth, the fight against him with carrots as lives, levels in 16:9, how-to-play tips, the frog and the snake finished and new backgrounds.
breadcrumb:
  - title: Dev log
    url: /dev-log/
---

## What these days were about

In the [fifth devlog]({{ '/dev-log/2026/11/27/devlog-5-the-game-gets-dressed-up.html' | relative_url }}) the game got dressed up. These three days were about **the end of the game**: the story now has a villain with a name, and that villain has a fight. Around it, the levels got wider, the first level teaches how to play, and the enemies and the backgrounds are finished. This is the last devlog before the release.

## The story

The game now opens with a short story, told with illustrations and dialogue boxes. The kingdom of **ChromaVale** lived in color under King Croquet Lion V. When he died, his son **Béchamel the Sixth**, the chameleon, took the crown and drained every color from the realm.

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/sixthpost/bechamel-steals-the-color.png' | relative_url }}" width="1920" height="1080"
       alt="A grey forest and a dark castle on a green hill. On top of the castle wall, a small green chameleon with a crown, a white cape and a paintbrush looks over the realm.">
  <figcaption><strong>Béchamel the Sixth.</strong> A grey world is terribly dull, and entirely his.</figcaption>
</figure>

Larry, a rabbit knight of ChromaVale, finds a visor that Béchamel left behind. It has a wheel with three colored lenses, and turning it changes the world. That visor is the color wheel of the game.

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/sixthpost/larry-finds-the-visor.png' | relative_url }}" width="1600" height="1200"
       alt="Larry, a white rabbit in a blue dress, looks surprised at a small black visor with wings that rests on a stone column in a dark forest.">
  <figcaption><strong>The visor.</strong> Found on a column in the forest.</figcaption>
</figure>

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/sixthpost/larry-uses-the-visor.png' | relative_url }}" width="1600" height="1200"
       alt="Larry looks through the visor, and a cone of blue light paints the grey trees in front of the rabbit.">
  <figcaption><strong>The first color.</strong> Wherever the visor looks, the color comes back.</figcaption>
</figure>

Gunter gave the characters **moods** in the dialogues, so Larry and Béchamel can look sad or angry while they talk.

## The fight with Béchamel

The BOSS card of the level select now opens the fight. Joel built Béchamel's attacks and his health bar, and we spent the weekend tuning them until the fight felt fair:

- **Rain of projectiles:** lines of colored projectiles fall from the top, each one with a gap right above a platform.
- **Walls:** columns of projectiles cross the screen from the sides, with a gap at the height of one platform.
- **Heatseeker:** a projectile that follows Larry. It is always born in a color you are not using, so changing to its color makes it vanish.
- **Color spell:** Béchamel changes the color of the world. Before casting it, his white parts take the color that is coming and flash, so you can prepare.

Projectiles of the color you are using cannot hurt you, and they are **see-through** instead of invisible, so you see them coming before you change color.

To hurt Béchamel there is a **button that only works in red**. It removes the row of blocks under Béchamel, who falls, takes a hit and jumps back up. The button needs less time to recharge after every hit, and the attacks get **faster** as Béchamel loses health. During the fight the color wheels also recharge in half the time.

## Carrots are lives

The carrots finally have a use beyond the counter. In the fight, **every carrot you collected is one life**: a hit eats a carrot, you hear a crunch, and Larry flashes red and cannot be hurt for a second. The carrot counter stays on screen with the carrots you have left. With no carrots, the next hit sends you back to the start of the fight.

The carrots also got a new sound when you pick them up. In Antonio's words, the old one sounded like a hospital.

## Levels in 16:9

The levels are still played in a 4:3 space, but now they fill a 16:9 screen. The game sits in the middle between two **side bars** drawn by Lorena, and the two color wheels sit half hidden on the edges, turned outwards so the active color is easy to read.

The level select is 16:9 too: one row of four cards, with arrows on both sides to turn the page. Level 7 and the BOSS card are in it. The options, controls and pause menus have their own panel art, and the game uses the ColorShift logo as its icon.

## Learning to play

The first level now explains the basics: the first room shows how to move and change color, and the second one how to jump. These tips, and the messages of keys and doors, show **the key or button you are really using**, on the keyboard or on a gamepad. The pixel fonts of the menus gave way to **DynaPuff**, a rounder font, and now every text of the game uses it.

Larry's beam of light in the main menu is finished: yellow, red and blue slide down it and blend into each other.

## Jumps

Antonio fixed the jump on **moving platforms**, which pushed Larry too far to the side. The horizontal jump is back to the earlier version, and the short jump, which worked well, stays.

## The frog and the snake, finished

Antonio finished both enemies, and both can now be **stomped**:

- **Frog:** it patrols, turns around when it meets a wall, and you cannot walk through it anymore. Jumping on it defeats it, and Larry bounces off.
- **Snake:** it no longer moves up and down. It patrols from side to side and goes after Larry when Larry comes close. Jumping on it leaves it stunned for a moment, with stars over its head.

<figure class="sprite-sheet">
  <img class="sprite" src="{{ '/assets/img/devlog/sixthpost/snake-stun.png' | relative_url }}" width="1024" height="128"
       alt="Spritesheet of the green snake stunned: eight frames in a row with its eyes closed and yellow stars turning over its head.">
  <figcaption><strong>Snake, stunned.</strong> 8 frames of 128×128 px, 1024×128 px.</figcaption>
</figure>

## Backgrounds

Gloria decorated the backgrounds of levels 1 to 5, and has now finished the backgrounds and decoration of **all the levels**, plus options for the castle where the fight with Béchamel happens.

<figure class="sprite-sheet">
  <img class="sprite" src="{{ '/assets/img/devlog/sixthpost/boss-castle-background.png' | relative_url }}" width="1024" height="768"
       alt="A grey pixel art castle with pointed roofs and a wooden door, on a dark green hill, under a white sky with clouds.">
  <figcaption><strong>Béchamel's castle.</strong> Still without its colors.</figcaption>
</figure>

## Behind the scenes

The web version of the game is built on Linux, where `Scripts` and `scripts` are two different folders. Files kept ending up in the wrong one and broke the build, so now a check runs on every change to the main branches and fails if it happens again.

## Before the release

- Bringing the fight with Béchamel, the finished frog and snake and the new backgrounds into the main version of the game.
- Playing the fight many times to balance it.
- Publishing the release on itch.io, with one last devlog.
