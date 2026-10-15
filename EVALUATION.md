# Self Evaluation

## Exercise 3

| User story | Done | How I checked |
| ---------- | ---- | ------------- |
| Core loop | Done | The game opens on a main menu with instructions and a Play button. Each round lasts 60 seconds, and the goal is to score as many points as possible by hitting targets spread around the range at different distances and heights. Arrows are RigidBody3D projectiles that arc under gravity and stick into whatever they hit, and hits score 50, 25, or 10 depending on the ring. The controls use the 3D space: the mouse orbits the camera in both yaw and pitch, the archer walks freely around the field, and aiming higher sends arrows on a higher arc. When time runs out, a game over screen shows the final score with Play Again and Main Menu buttons. |
| UI integration | Done | Holding right mouse draws the bow, zooms the camera over the shoulder, and shows a dotted arc of exactly where the arrow will fly. The arc is calculated with the same gravity the physics engine uses and stops at the first obstacle in the way. A gold power bar fills while drawing so I can see how hard the shot will be before letting go. The HUD shows time remaining and score at the top of the screen, and both update live during play. |
| Audio | Not started | |

Stories complete: **2 / 3**.

## Reflection