# Andread: pacote ZIP em HD, uma sheet por movimento

## Antes de colar

Na conversa do ChatGPT, anexe estas 2 imagens como referência do visual:
- `CHARACTER/THUG ANDREAD/novos/walk.webp` (o walk aprovado)
- `CHARACTER/THUG ANDREAD/novos/idle_walk_referencia.png`

Depois cole o texto abaixo. Ele vai gerar uma imagem por vez; sempre que parar, responda
`continue`. No fim ele monta o ZIP.

## Texto para colar

```
I need a COMPLETE HD sprite package for my 2D beat 'em up character ANDREAD.
The attached images are the APPROVED look and quality. Copy that look exactly: same face,
brown spiky hair, red jacket with white stripes on the sleeves, white tank top, brown cargo
pants with side pockets, red/white sneakers, dark fingerless gloves. Same detailed 16-bit
arcade pixel-art style. Facing RIGHT.

WHY THE LAST PACKAGE FAILED: you put several animations in one sheet, so the character came
out 150-270 px tall. In the WALK sheet he was alone and came out ~410 px tall, sharp.
That is the quality I need in EVERY sheet.

HOW TO MAKE IT (follow strictly):
1. Generate each sheet below as its OWN image with the image generator, one per reply.
   After each image, stop and wait for me to say "continue".
2. NEVER crop, extract, resize, upscale or recombine frames with Python/code. Every frame
   must come straight from the image generator. Code may ONLY be used at the very end to
   put the original images, unchanged, into the ZIP.
3. One sheet = one animation. Never two animations in the same image.

EVERY SHEET:
- 1536 x 1024 px, solid flat magenta #FF00FF background (I remove it myself).
- Frames in a grid, reading order: left to right, top to bottom.
  NORMAL grid = 4 columns x 2 rows. WIDE grid = 3 columns x 2 rows (lying down, long kicks).
- The character is BIG: standing he is about 440 px tall, the SAME size in every frame and
  in every sheet. Never shrink him to fit. A long animation is split into parts instead.
- Feet on the same ground line in every frame (jumps: higher, as the pose needs; lying: on
  the ground line).
- Clear empty magenta space between frames; no frame touches another. Unused cells stay
  plain magenta.
- NO text, numbers, labels, grid lines, boxes, floor or shadow.
- The motion must be smooth: each frame changes a little from the previous one, and the
  first and last frames of attacks are the guard pose.

SHEETS (file name, frames, grid, motion):
01 idle.png          4  NORMAL  fighting guard, breathing, loop
02 walk.png          7  NORMAL  the approved walk, same poses, at this size
03 jab.png           6  NORMAL  quick straight lead punch, back to guard
04 punch.png         8  NORMAL  strong rear straight punch with hip rotation
05 kick.png          8  NORMAL  side kick at body height
06 front_kick.png    8  NORMAL  front push kick
07 block.png         4  NORMAL  raises both forearms in front of the face
08 block_end.png     3  NORMAL  lowers the arms back to guard
09 hit_head.png      7  NORMAL  takes a hit to the face, head snaps back, recovers
10 hit_body.png      7  NORMAL  takes a hit to the stomach, bends forward, recovers
11 grab.png          5  NORMAL  reaches forward and grabs the opponent's collar
12 grab_end.png      3  NORMAL  lets go and returns to guard
13 air_punch.png     8  NORMAL  punch downward while in the air
14 get_up.png        6  WIDE    from lying on his back to standing guard
15 jump_1.png        5  NORMAL  jump frames 1-5: crouch, take off, rising
16 jump_2.png        4  NORMAL  jump frames 6-9: top, falling, landing crouch, guard
17 taunt_1.png       5  NORMAL  taunt frames 1-5: opens arms, "come on" gesture
18 taunt_2.png       4  NORMAL  taunt frames 6-9: cracks knuckles, back to guard
19 air_kick_1.png    5  WIDE    flying kick frames 1-5
20 air_kick_2.png    5  WIDE    flying kick frames 6-10
21 takedown_1.png    5  WIDE    takedown frames 1-5: grabs and pulls the opponent down
22 takedown_2.png    4  WIDE    takedown frames 6-9: slams him, kneels, gets up
23 knockdown_1.png   5  WIDE    knocked out frames 1-5: hit hard, flies backward
24 knockdown_2.png   4  WIDE    frames 6-9: hits the ground on his back, bounces
25 knockdown_3.png   4  WIDE    frames 10-13: lying on his back, still
For every part 2 or 3: continue exactly from the last frame of the previous part.

AT THE END:
- Put the 25 ORIGINAL images, unchanged, in a ZIP named ANDREAD_HD.zip with:
  sheets/ (the 25 PNGs with the names above)
  animations.json: for each animation its file(s), frame count, grid (columns x rows),
  fps and loop (only idle and walk loop).
- Before giving me the ZIP, check every image with code (only reading, no changes) and list:
  file, size in px, number of frames, and the height in px of the tallest standing frame.
  If any image is not 1536x1024 or the standing character is shorter than 400 px, generate
  that sheet again before making the ZIP.

Start now with 01 idle.png.
```

## Quando o ZIP chegar

Salve em `CHARACTER/THUG ANDREAD/` e me diga "teste o pacote HD". Eu corto, alinho,
mostro lado a lado no jogo e, se você aprovar, coloco no Andread.
