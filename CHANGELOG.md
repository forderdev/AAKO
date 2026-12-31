# Changelog

## 1.1.1

- The first meow after you turn the robot on is the deeper one now. It used to be the same as on a normal Kerfur-O.
- The face is angry as soon as the robot appears. It used to take up to two seconds.

## 1.1.0

- Crafting and spawning work again. The robot was missing because AAKO needed Fusion, and Fusion doesn't run on 0.9 anymore. AAKO uses FusionFix 1.0.0 now.
- The robot is in the sandbox spawn menu. The game only shows colored Kerfur-Os there while you are flying, and AAKO did the same until now.
- An orange++ that came to life keeps the voice the game gives it. AAKO used to replace it every five seconds.
- Fixed a rare crash caused by the check that runs every few seconds.
- I rewrote the Lua script. It went from 490 lines to 120.

## 1.0.3

- The deeper meow and the metal hit sound work now. The script couldn't load them from AAKO's own pak before.

## 1.0.2

- Fixed a stutter every five seconds. The script was searching through every object in the game to find its robots.

## 1.0.1

- Fixed the robot and its recipe missing from the game. Fusion looks for a mod's tables in a folder named after the pak, and the pak had the wrong name.

## 1.0.0

First release.

- Added Kerfur-O orange++ and its recipe.
- Orange texture and the angry red face.
- Moves twice as fast as the other colors.
- Has a deeper meow, makes a metal sound when you hit it and can't be broken.
