# Arrow Fall

A 3D archery game implemented by Oladayo David Ayorinde.

You are an archer on an open field surrounded by five rock throwers. Each one guards its own part of the field, closes in when you get near, and hurls rocks at you in an arc. Move between the crates and pillars, line up your shots, and take them all down before they take you down.

## Controls

| Action | Input |
| ------ | ----- |
| Move Up | W, Up Key |
| Move Left | A, Left Key |
| Move Down | S, Down Key |
| Move Right | D, Right key |
| Jump | Space |
| Look around | Mouse |
| Aim (draw the bow and zoom in) | Hold right mouse button|
| Shoot | Left mouse button while aiming |
| Release mouse | Escape |
| Recapture mouse | Click in the window |

## How to Play

Hold right mouse to draw the bow. A dotted arc shows exactly where the arrow will fly, and it reaches farther as the power bar fills over one second. Click left mouse to let the arrow go. Arrows are physics objects that fall under gravity, so distant enemies need a higher aim. After each shot there is a short pause while the archer nocks the next arrow.

Each enemy takes three arrows to defeat, and the bar over its head shows how close it is. Enemies throw rocks that arc toward where you are standing, so keep moving to make them miss. You have 100 health and each rock takes 20. Defeating an enemy restores 20 health, enough to undo one rock hit, so staying aggressive keeps you alive.

Defeat all five enemies to win. If your health runs out, you lose.

## Juice

The camera shakes when a rock hits you. Enemies bump bigger when an arrow lands and pop away when they are defeated. The health bar drains quickly when you are hit and fills back up smoothly when you heal, shifting from red to yellow to green as it rises. Inspired by [Juice It or Lose It](https://www.youtube.com/watch?v=Fy0aCDmgnxg).

## Third-Party Assets


- Play button icon and star rating graphics from [Kenney's UI Pack](https://kenney.nl/assets/ui-pack) licensed under [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/)

- Kenney Future font from [Kenney Fonts](https://kenney.nl/assets/kenney-fonts) licensed under [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/)

- Bow draw, bow release, blocked shot, and enemy throw sounds from [Kenney's RPG Audio](https://kenney.nl/assets/rpg-audio) licensed under [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/)

- Replay and home icons from [Kenney's Game Icons](https://kenney.nl/assets/game-icons) licensed under [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/)

- Arrow impact, enemy hit, and player hurt sounds from [Kenney's Impact Sounds](https://kenney.nl/assets/impact-sounds) licensed under [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/)

- Button click and heal chime from [Kenney's Interface Sounds](https://kenney.nl/assets/interface-sounds) licensed under [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/)
- Menu background from [Kenney's Background Elements Remastered](https://kenney.nl/assets/background-elements-remastered) licensed under [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/)

- Jump sound from [Kenney's Digital Audio](https://kenney.nl/assets/digital-audio) licensed under [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/)

- Game over jingle from [Kenney's Music Jingles](https://kenney.nl/assets/music-jingles) licensed under [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/)

- "Adventure Theme" from Bullier's Gate OST by Saiabingi, from [OpenGameArt](https://opengameart.org/content/adventure-theme-bulliers-gate-ost), licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)