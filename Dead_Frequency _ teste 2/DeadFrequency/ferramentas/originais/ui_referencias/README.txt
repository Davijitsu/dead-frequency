DEAD FREQUENCY — UI prototype

Copy the folder to res://assets/ui/ (or adjust the paths).
Use menu_background.png at 960x540, with the logo already built in. Place the texts START GAME, OPTIONS, CREDITS, EXIT GAME and the green arrow as Godot controls in the dark area on the left, below the logo. Up/Down navigate, Enter only activates START GAME.

Use select_background.png and the four 300x400 portraits as independent assets. The order and the stats are in fighters.json. Render names, stats, frames and the NOT AVAILABLE IN DEMO notice through Godot; do not draw the selection into the texture. Left/Right navigate, Enter confirms only a working character; Escape goes back. If Davi is not ready yet, show TEMPORARILY UNAVAILABLE.

Use story_background.png to show the texts with a fade. It is the same darkened texture as the select screen, reused to keep things simple.
NOVEMBER 17, 1995
SANTA BRASA, BRAZIL
For seven years, the city kept its secrets.
Tonight, a mysterious radio transmission will bring the past back to life.
Four names. One forgotten incident.
And a signal that was never meant to be heard.
CHAPTER 01 — THE LAST BROADCAST
PRESS ENTER TO CONTINUE

The *_reference.png files are static references cropped from a concept (they are not interactive screens); do not use the controls drawn on them. Keep the existing gym, sprites, audio and combat.
