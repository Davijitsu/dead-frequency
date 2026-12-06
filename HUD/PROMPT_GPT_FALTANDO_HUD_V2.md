I need to complete the Akemi Sato HUD V2 package (16-bit pixel art, same style as the hud_base.png and preview.png I already sent you). I already have: hud_base.png (2172×208, transparent background, empty bars and no numbers) and preview.png (2172×208, with sample values). The files below are missing. Generate all of them at exactly the requested sizes, RGBA PNG with a transparent background, no antialiasing, no shadow outside the area and no extra text.

1) hp_fill.png, parry_fill.png, ki_fill.png
- Each one is ONLY the fill of the FULL bar (100%), cropped to the rectangle of the bar's channel in hud_base.png, with no frame and no background.
- HP red, PARRY blue, KI gold, with the same slanted segments as preview.png, but going all the way to the end of the channel.
- Each PNG must be exactly the width × height of the bar's channel in hud_base.png, and the drawing must fit pixel for pixel when pasted at the channel's (x, y) position.
- The game crops the fill from left to right (shows from 0 to width × value/100), so the texture must have nothing outside the channel shape.

2) digits.png
- A strip with 11 characters in this order: 0 1 2 3 4 5 6 7 8 9 :
- Each character is 5 px wide × 7 px tall, with 1 transparent px between them (6 px step). Total size: 65 × 7 px.
- Character n starts at x = n × 6. The colon is at position 10 (x = 60).
- Same style as the yellow/gold numbers in preview.png (TIME 02:59, SCORE 00001250, COMBO x 03), solid color with a dark outline if it fits in 5×7.

3) hud_manifest.json (coordinates in the 2172×208 space of hud_base.png), in exactly this format:
{
  "base": "hud_base.png",
  "digits": "digits.png",
  "bars": {
    "hp":    {"file": "hp_fill.png",    "rect": [x, y, width, height], "max": 100},
    "parry": {"file": "parry_fill.png", "rect": [x, y, width, height], "max": 100},
    "ki":    {"file": "ki_fill.png",    "rect": [x, y, width, height], "max": 100}
  },
  "numbers": {
    "time":  {"center": [x, y], "scale": s},
    "score": {"center": [x, y], "scale": s},
    "combo": {"center": [x, y], "scale": s}
  }
}
- Each bar's "rect" = position and size of the channel in hud_base.png (the same size as the matching fill PNG).
- "center" = where the text should be centered: "MM:SS" time inside the torii (where 02:59 is in the preview), 8-digit score to the right of "SCORE" (where 00001250 is) and 2-digit combo after "COMBO x" (where 03 is).
- "scale" = integer that multiplies the 5×7 digits so they match the size of the numbers in preview.png (the time is bigger than the score).

Deliver the 5 files (hp_fill.png, parry_fill.png, ki_fill.png, digits.png, hud_manifest.json) ready to download, preferably in a zip, without changing hud_base.png.
