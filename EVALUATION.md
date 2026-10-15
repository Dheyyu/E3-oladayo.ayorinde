# Self Evaluation

## Exercise 3

| User story | Done | How I checked |
| ---------- | ---- | ------------- |
| Core loop | Done | The game opens on a main menu with instructions and a Play button. Each round lasts 60 seconds, and the goal is to score as many points as possible by hitting targets spread around the range at different distances and heights. Arrows are RigidBody3D projectiles that arc under gravity and stick into whatever they hit, and hits score 50, 25, or 10 depending on the ring. The controls use the 3D space: the mouse orbits the camera in both yaw and pitch, the archer walks freely around the field, and aiming higher sends arrows on a higher arc. When time runs out, a game over screen shows the final score with Play Again and Main Menu buttons. |
| UI integration | Done | Holding right mouse draws the bow, zooms the camera over the shoulder, and shows a dotted arc of exactly where the arrow will fly. The arc is calculated with the same gravity the physics engine uses and stops at the first obstacle in the way. A gold power bar fills while drawing so I can see how hard the shot will be before letting go. The HUD shows time remaining and score at the top of the screen, and both update live during play. |
| Audio | Done | Every significant action has its own sound. Pressing right mouse plays a bow creak, and releasing an arrow plays a whoosh. After each shot there is a short pause to nock the next arrow so the whoosh and the next creak never overlap. Arrows that land in a target ring play a wooden impact, and a bullseye rings a bell. Arrows that miss, including ones that hit a target's post, play a softer thud. Jumping has its own sound, and trying to shoot while pressed against a wall plays a blocked sound instead of firing. Menu buttons click, and the game over screen plays a short jingle. The main theme loops on the main menu and during play, and picks back up on the game over screen after the jingle, so music plays throughout. |

Stories complete: **3 / 3**.
## Reflection