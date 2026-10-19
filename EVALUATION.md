# Self Evaluation

## Exercise 3

| User story | Done | How I checked |
| ---------- | ---- | ------------- |
| Core loop | Done | The game opens on a main menu with instructions and a Play button. The goal is to defeat five enemies spread around the field. Arrows are RigidBody3D projectiles that arc under gravity, and enemies throw RigidBody3D rocks whose launch velocity is solved so they arc toward the player's position. The controls use the 3D space: the mouse orbits the camera in both yaw and pitch, the archer walks freely around the field, and aiming higher sends arrows on a higher arc. Each enemy stays inside its own zone, so rocks come from different directions and moving around the field matters. The round ends with a Victory screen when all enemies are defeated or a Defeated screen when the player's health reaches zero, and both show how many enemies were defeated with Play Again and Main Menu buttons. |
| UI integration | Done | Holding right mouse draws the bow, zooms the camera over the shoulder, and shows a dotted arc of exactly where the arrow will fly. The arc is calculated with the same gravity the physics engine uses and stops at the first obstacle. A gold power bar fills while drawing so I can see how strong the shot will be before letting go. The HUD shows a health bar that changes from green to yellow to red as the player gets hurt, and an "Enemies left" counter that updates every time an enemy is defeated. |
| Audio | Done | Every significant action has its own sound. Drawing the bow creaks, releasing an arrow whooshes, and there is a short nock delay so the two never overlap. Arrows that hit an enemy play an impact, and arrows that miss play a softer thud. Enemies play a whoosh at the moment they release a rock, and getting hit plays a heavy thump. Jumping and blocked shots have their own sounds, menu buttons click, and the game over screen plays a jingle. The main theme loops on the main menu and during play and picks back up after the jingle, so music plays throughout. |

Stories complete: **3 / 3**.

## Reflection