---
layout: post
title: "1.0: Game finished!"
date: 2026-12-01 12:00:00 +0100
categories: dev-log
description: The last dev log of ColorShift (29 November to 1 December). The fight with Béchamel is ready, the story has an ending, the credits roll and version 1.0 is out on itch.io.
breadcrumb:
  - title: Dev log
    url: /dev-log/
---

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/finalpost/release-post-img.png' | relative_url }}" width="1600" height="1200"
       alt="A drawing on a dark grey background. Larry, the white rabbit, laughs and pops a party popper full of colorful streamers, with a red ribbon that says RELEASE!! Next to him, a smiling character with blond hair, a sprout on top and yellow overalls waves.">
  <figcaption><strong>Release!!</strong> Art by Lorena.</figcaption>
</figure>

## We did it!

After a whole month of drawing, coding, testing and eating way too many virtual carrots... **ColorShift 1.0 is finished!** 🎉 You can play it right now in your browser on [itch.io](https://atomic-lemon-studio.itch.io/colorshift).

In the [sixth devlog]({{ '/dev-log/2026/11/29/devlog-6-a-villain-a-fight-and-a-lot-of-carrots.html' | relative_url }}) we still had three things to do: put everything together in one version, play the fight again and again, and publish the game. These last days were all about that, and we are very happy with how it turned out. Grab a carrot and let's go!

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/finalpost/main-menu.png' | relative_url }}" width="1111" height="625"
       alt="The main menu of ColorShift. The title COLOR SHIFT over a grey forest and a castle. Larry, a white rabbit, shoots a rainbow beam that paints the right side of the picture in yellow and blue. Under the title there are three buttons: Play, Options and Quit game.">
  <figcaption><strong>The main menu.</strong> Larry is still painting the world.</figcaption>
</figure>

## Everything in one place

For weeks, the fight, the enemies and the backgrounds lived in different corners of the project, each one growing on its own. Now they are finally together in the same game:

- **Gloria's backgrounds and decorations** are in every level, and Larry, the enemies and the platforms are always drawn in front of them.
- **Antonio's frog and snake** are in the levels, with their new sounds: a bounce when you land on them and a rattle when a snake is on screen.
- **Joel's fight**, with every attack tuned after many, many tries (and many, many lost carrots), so it is hard but fair.

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/finalpost/level-select-boss.png' | relative_url }}" width="1111" height="625"
       alt="The level select screen, page two. Four cards in a row: Level 5, Level 6, Level 7 and BOSS. Behind them, a rainbow comes out of Béchamel's paintbrush in the top right corner.">
  <figcaption><strong>Levels 5 to 7, and the BOSS.</strong> You open each level by finishing the one before it.</figcaption>
</figure>

## The fight with Béchamel

Before the first projectile flies, Béchamel has a few words for Larry. Gunter wrote the dialogues and drew the scenes, and the characters make faces while they talk. Béchamel's angry face is our favourite.

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/finalpost/bechamel-before-the-fight.png' | relative_url }}" width="1111" height="625"
       alt="A dialogue in a dark forest. Larry stands on the left and Béchamel, a green chameleon with a crown and a cape, on the right. The text box says: You made it all the way here? How tiresome! I've shifted hues a thousand times, and still you follow, spinning those wheels!">
  <figcaption><strong>Béchamel is not happy to see Larry.</strong></figcaption>
</figure>

When Béchamel changes the color of the world, it now looks just like when you do it: a colored bar sweeps the screen and the level changes color behind it. Before that, he glows with the new color and a short magic sound warns you, so you have a moment to get ready. And every attack he throws comes with a spell sound, thanks to Antonio.

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/finalpost/boss-color-sweep.png' | relative_url }}" width="1111" height="625"
       alt="The boss fight in front of a grey castle. A blue light bar crosses the screen from the top right, and the platforms behind it are already blue. Larry, flashing red, stands on a platform on the left. At the bottom right, the carrot counter says 5/9.">
  <figcaption><strong>Here comes the blue.</strong> Béchamel's color change, halfway through.</figcaption>
</figure>

<figure class="sprite-sheet">
  <img class="sprite sprite--concept" src="{{ '/assets/img/devlog/finalpost/boss-new-color.png' | relative_url }}" width="1111" height="625"
       alt="The same fight a moment later. All the platforms and the border of the level are blue, and a row of red projectiles crosses the screen above Larry.">
  <figcaption><strong>All blue now.</strong> And the red projectiles are on their way.</figcaption>
</figure>

The fight also has its own music now: Antonio chose **"Fantastic Battle Music"** by ISAo. Try not to jump faster when it starts. We can't.

Oh, and a small confession: we counted again, and there are **9 carrots** in the levels, not 10. Oops! So you can have up to 9 lives in the fight. The carrot counter also has a black outline now, so you can read it on the light backgrounds.

## The end (and the credits)

Beat Béchamel and you will see how the story ends. No spoilers here, we promise!

After the ending, the **credits** roll with the names of the whole team and of everyone who made the music and sounds we used. While they roll, Larry, Béchamel, the frog and the snake walk and jump around at the bottom of the screen. The credits music is **"Snowfall"** by Kistol.

Already know the story by heart? No problem, you can skip it: each cutscene shows a **Skip** button in the top right corner, and the credits go faster if you hold the jump button (or end with the pause button).

## Small things that make a big difference

The kind of details nobody notices... until they are missing:

- Each cutscene only plays the first time. You do not have to watch the intro every time you start level 1.
- The second color wheel slides in from the side when you pick it up.
- Slow moving platforms are a bit faster, so you wait less.
- The key no longer follows Larry to the next level.
- The web version had a few problems that only showed up in the browser. The dialogues were missing, the logo at the start gave an error, and the names of the keys in the options could be wrong. They are all fixed now. Sorry about that!

## Thank you!

ColorShift was made in one month for **GitHub Game Off 2026** by Atomic Lemon Studio:

- **Sergio**: producer, programmer
- **Antonio**: level designer, sound
- **Alejandro (Gunter)**: programmer, VFX
- **Joel**: lead designer, programmer
- **Lorena**: art, marketing
- **Gloria**: lead artist

Making a game in a month was crazy, tiring and a lot of fun. Thanks a lot for reading our devlogs and for playing! If you try ColorShift, tell us how far you got against Béchamel. And if you beat him... well done, the colors are back thanks to you. 🌈

**[Play ColorShift on itch.io](https://atomic-lemon-studio.itch.io/colorshift)**
