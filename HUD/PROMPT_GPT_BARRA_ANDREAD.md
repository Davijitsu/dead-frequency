I need the health bar for the enemy ANDREAD for the HUD of my beat 'em up (16-bit pixel art, 90s arcade style). It has to match the Akemi Sato hud_base.png you already made (same wine/gold palette, same gold frames with corners, same pixel lettering as "1P AKEMI SATO", same pixel thickness). The attached image is ANDREAD: use his face as the portrait.

Layout (mirrored from Akemi's):
- ANDREAD's small portrait (head and shoulders only, looking to the LEFT) sits at the RIGHT end, inside a gold frame in the same style as Akemi's portrait.
- To the left of the portrait: the name "ANDREAD" in light pixel letters (like "1P AKEMI SATO", without the "1P"), and under the name a long health channel, with the same slanted-segment style as Akemi's HP bar.
- The bar is HP only (red). No PARRY, KI, timer, score or combo needed.
- It will sit on the right side of the screen, just below the main HUD.

Deliver these files, RGBA PNG with a transparent background, no antialiasing, no shadow outside the area and no text other than "ANDREAD":

1) andread_bar_base.png, 880 × 120 px
   - Frame, portrait, name and the EMPTY bar channel (dark, like the empty channel in hud_base.png).
   - No numbers, no values, no red fill.

2) andread_hp_fill.png
   - Only the red fill of the FULL bar (100%), with the slanted segments, cropped exactly to the shape of the channel: no frame and no background.
   - The PNG size must be exactly the channel's width × height in andread_bar_base.png, and it must fit pixel for pixel when pasted at the channel's (x, y) position.
   - Everything outside the channel shape transparent, because the game crops this PNG according to health.

3) andread_bar_manifest.json, in exactly this format (coordinates in the 880 × 120 space of andread_bar_base.png):
{
  "base": "andread_bar_base.png",
  "bars": {
    "hp": {"file": "andread_hp_fill.png", "rect": [x, y, width, height], "max": 100, "fill_direction": "right_to_left"}
  }
}
   - "rect" = position and size of the channel in andread_bar_base.png (the same size as andread_hp_fill.png).
   - "fill_direction" = "right_to_left": health stays anchored on the portrait side (right) and, as he takes hits, the bar empties from left to right.

I also want a preview.png (880 × 120) with the bar at about 60%, just for reference. Deliver everything in a zip, without changing hud_base.png.
