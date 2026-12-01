---
layout: post
title: "Devlog 6: a villain, a fight and a lot of carrots"
date: 2026-11-29 20:00:00 +0100
categories: dev-log
description: Dev log 6 of ColorShift (27 to 29 November). Béchamel the Sixth gets a story and a fight, the carrots become lives, the game gets wider, and the frog and the snake are done.
breadcrumb:
  - title: Dev log
    url: /dev-log/
---

## Hello again!

It has only been two days since the [fifth devlog]({{ '/dev-log/2026/11/27/devlog-5-the-game-gets-dressed-up.html' | relative_url }}), but they were busy ones. Our chameleon finally has a name, a story and a fight, Larry has found a use for all those carrots, and the game got a little wider. This is the last devlog before the release, so let's go!

## Once upon a time...

...there was a kingdom called **ChromaVale**, full of color and joy, ruled by King Croquet Lion V. When the old king died, his son took the crown: **Béchamel the Sixth**, our chameleon. And the first thing he did was take every single color for himself.

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/sixthpost/bechamel-steals-the-color.png' | relative_url }}" width="1920" height="1080"
       alt="A grey forest and a dark castle on a green hill. On top of the castle wall, a small green chameleon with a crown, a white cape and a paintbrush looks over the realm.">
  <figcaption><strong>Béchamel the Sixth.</strong> Proud owner of every color in the realm.</figcaption>
</figure>

That is how the game starts now, with a short story told in drawings and dialogue boxes. Larry, a small rabbit knight, finds a strange visor that Béchamel left behind. It has a wheel with three colored lenses... and when Larry turns it, the color comes back. Yes: that visor is the color wheel you play with.

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/sixthpost/larry-finds-the-visor.png' | relative_url }}" width="1600" height="1200"
       alt="Larry, a white rabbit in a blue dress, looks surprised at a small black visor with wings that rests on a stone column in a dark forest.">
  <figcaption><strong>Hmm?</strong> That was not there yesterday.</figcaption>
</figure>

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/sixthpost/larry-uses-the-visor.png' | relative_url }}" width="1600" height="1200"
       alt="Larry looks through the visor, and a cone of blue light paints the grey trees in front of the rabbit.">
  <figcaption><strong>Blue!</strong> The forest looks much better like this.</figcaption>
</figure>

Alejandro also gave the characters **moods**, so Larry and Béchamel can look sad or angry while they talk.

## Time to face Béchamel

The BOSS card in the level select now takes you to the big fight. Joel built Béchamel's attacks and his health bar, and we spent the weekend playing it again and again until it felt fair (and fun). This is what Béchamel throws at you:

- **A rain of colored projectiles**, with a gap above one of the platforms. Find it!
- **Walls** that cross the screen from the sides. Look for the hole and stand there.
- **A projectile that chases Larry.** It always has a color you are not using... so change to its color and it is gone.
- **A spell that changes the color of the world.** Béchamel glows with the color that is coming, so you have a moment to get ready.

Here is the trick of the whole game: **projectiles of your color cannot hurt you**. They turn see-through, so you can still see them coming.

And how do you hurt a chameleon? With a **red button**. It only works when you are in red, and it takes away the floor under Béchamel's feet. Down he goes! But be careful: the angrier Béchamel gets, the faster he attacks.

## Carrots are lives

Remember the 10 carrots hidden in the levels? In the fight, **each carrot is a life**. When something hits Larry, Larry eats a carrot (*crunch!*), flashes red and is safe for a second. If you run out of carrots, the next hit sends you back to the start of the fight. So yes, it pays to collect them all.

The carrots also have a new sound when you pick them up. Antonio says the old one sounded like a hospital, and we all agree.

## A wider game

The levels now fill wide screens. The game stays in the middle, with two **side bars** drawn by Lorena, and the color wheels peek out from the edges. The level select is wider too, with four cards per page, and you will find level 7 and the BOSS card there.

The menus got their own drawn panels, the game has its own icon, and all the text uses the same round and friendly font, **DynaPuff**.

And Larry's colorful beam in the main menu is finally finished: yellow, red and blue slide down it one after another.

## Learning to play

New players get a little help now. The first room of level 1 shows how to move and change color, and the second one how to jump. The tips show **the button you are really using**, so if you play with a gamepad, they speak gamepad.

Antonio also fixed jumping from **moving platforms**, which used to throw Larry a bit too far.

## The frog and the snake are done

Antonio finished our two enemies, and now you can **jump on them**:

- The **frog** patrols, turns around at walls and, if you land on its head, it is defeated and Larry bounces off.
- The **snake** stopped going up and down: now it patrols from side to side and goes after Larry. Jump on it and it sees stars for a moment.

<figure class="sprite-sheet">
  <img class="sprite" src="{{ '/assets/img/devlog/sixthpost/snake-stun.png' | relative_url }}" width="1024" height="128"
       alt="Spritesheet of the green snake stunned: eight frames in a row with its eyes closed and yellow stars turning over its head.">
  <figcaption><strong>Snake, stunned.</strong> 8 frames of 128×128 px. It will be fine.</figcaption>
</figure>

## New backgrounds

Gloria has finished the backgrounds and decorations of **all the levels**, and is now drawing options for Béchamel's castle.

<figure class="sprite-sheet">
  <img class="sprite" src="{{ '/assets/img/devlog/sixthpost/boss-castle-background.png' | relative_url }}" width="1024" height="768"
       alt="A grey pixel art castle with pointed roofs and a wooden door, on a dark green hill, under a white sky with clouds.">
  <figcaption><strong>Béchamel's castle.</strong> No colors yet. We know who has them.</figcaption>
</figure>

## Before the release

Almost there! This is what we still have to do:

- Put the fight, the finished enemies and the new backgrounds together in the main version of the game.
- Play the fight many more times, to make sure it is hard but fair.
- Publish the release on itch.io, with one last devlog.

Thanks for following along. See you in the release!
