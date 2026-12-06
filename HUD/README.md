# AKEMI SATO V1.0 — retro HUD

Interface package for a 2D beat 'em up, suggested virtual resolution 640 × 360. Assets derived from the previously generated bars, reduced with nearest-neighbor, cropped and with binary alpha. The time and score frames are new, simple geometric pieces. No external font or dependencies. The interface is not tied to a specific engine.

## Usage
1. Extract the ZIP into the project folder, keeping the structure.
2. Open the project in Claude Desktop with access to the folder (when available), or send the extracted files. Use PROMPT_CLAUDE.md as the instruction.
3. Open demo.html in a browser to try the rules without installing anything.
4. Read hud_manifest.json for coordinates and exact asset names.

## Composition
Each bar has 3 RGBA PNGs of 288 × 56 px, sharing the same origin: background, fill and frame (back-to-front order). Place every layer at the same x/y. **Do not crop the frame, do not stretch the fill.** The fill is already masked to the shape of the channel.

For a value v, use `p = clamp(v / max, 0, 1)` and `cutoff = rect.x + floor(rect.width * p)`. Show only the fill from x = 0 to cutoff, without shifting the texture. The coordinates come from the manifest's `fill_rect` and are relative to the PNG. At v=0 the empty background remains; at v=max the whole color shows.

| Bar | Rectangle x,y,w,h | Color |
|---|---|---|
| HP | 49,23,225,15 | Red |
| PARRY | 48,21,226,14 | Blue |
| KI | 58,23,209,14 | Gold |

Use nearest-neighbor filtering, integer coordinates, integer scale when possible, no mipmaps for the HUD. The time (80 × 32) and score (144 × 28) panels have no digits baked in: draw dynamic text on top. `preview.png` is only a reference, do not use it as a static HUD.

## Initial rules (adjustable after playtesting)
- HP 100, parry 0, KI 0, score 0, combo 0; maximums 100. Defeat when HP = 0.
- Damage taken: light punch 5, strong 12; light kick 8, strong 18; throw 20. Taking damage breaks the combo. Food +25 HP.
- Perfect parry: +20 parry, +10 KI, +250 score; regular block +5 parry; failed parry −15 parry. The special counter-attack costs 50 parry. The parry window is a mechanic independent from the meter; initially 100 ms, adjustable. Do not require a full bar for a regular parry.
- Confirmed hits: light punch +5 KI, strong +8, light kick +10, strong +10; +100 points per confirmed hit; +1 combo. Defeating an enemy +15 KI and +500 score. No points for hits in the air. KI special costs 50; super 100. Do not spend without enough balance. Counter-attack/special only scores on hit.
- Combo resets on taking damage or after 1.5 s without a new hit. Score never decreases and uses 8 digits (minimum of 8, no truncation).
- Story: no mandatory countdown. Arcade: 180 s per section; boss 99 s; freeze while paused or during transitions. Time running out ends the attempt (initial rule). Section clear bonus: 10 × whole seconds left; grant it once. Survival: counting-up timer; training: no limit.
- Animation suggestion: instant response in the logical state, 120 ms visual interpolation, optional delayed damage on another layer; alerts for critical HP, critical time, max KI and perfect parry without intense flashes.
- Keep state values separate from the images. The HUD only observes combat events. Avoid changing other parts of the project unless needed.

## Files
`assets/`: 9 bar PNGs + 2 panel frames. `hud_manifest.json`: geometry and paths. `demo.html`: standalone demo. `PROMPT_CLAUDE.md`: integration instruction. `preview.png`: visual example.
