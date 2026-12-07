# Akemi: pacote HD por etapas, 4 sheets por mensagem

Mesmo processo do Davi, dividido em etapas de 4 sheets.
Tudo na MESMA conversa: Mensagem 1 → Mensagem 2 → Etapas 1 a 8.
Se ele parar no meio de uma etapa, responda `continue`.
Salve cada sheet em `CHARACTER/AKEMI SATO/novos/` com o nome da lista e mande para o Claude conferir.

Se algum golpe sair diferente do que existe hoje, anexe o arquivo da animação antiga desta pasta
(ex.: `counter_chute.png`) e diga: `Copy only the poses and movement of the attached OLD animation.`

## Mensagem 1: aprovar a guarda (anexe `00_lineup.png` e `01_identidade.png`)

```
I'm making a 2D beat 'em up game. Attached:
1) lineup of the characters at real scale (AKEMI is the one on the RIGHT)
2) AKEMI's current guard pose, enlarged. This is EXACTLY how AKEMI looks.

AKEMI (keep EXACTLY):
Japanese female karate fighter, slim and athletic, about 7 heads tall, a little shorter than DAVI;
long dark-brown hair in a HIGH PONYTAIL tied with a RED ribbon, the ponytail long and flowing behind her,
a few loose bangs; brown eyes, determined calm face;
white karate gi (slightly cream white) with wide sleeves to the elbow and a V neckline,
BLACK belt tied in front with two hanging ends; loose white gi pants; barefoot.
Detailed 16-bit arcade pixel-art style, like the lineup. Facing RIGHT.

Draw ONE sheet: her karate fighting guard, 4 frames breathing loop,
in a 4 columns x 1 row grid, image 1536x1024, solid flat magenta #FF00FF background.
- Same stance as attachment 2: wide front stance, lead fist forward at chest height,
  rear fist chambered at the hip/belt, knees bent, weight centered.
- Small breathing motion; the ponytail sways a little.
- She is BIG: about 430 px tall, the same size in every frame, feet on the same ground line.
- NO text, numbers, grid lines, floor or shadow.
```

Repita até ficar perfeita. Salve como `novos/guarda_aprovada.png`.

## Mensagem 2: as regras (anexe a guarda aprovada)

```
The attached karate guard is APPROVED. It is AKEMI's look and quality from now on.
I will ask for her sprite sheets in STAGES of 4 sheets. Rules for EVERY sheet:

LOOK (copy exactly): same face, long dark-brown hair in a high ponytail with a red ribbon,
white gi with wide elbow-length sleeves, black belt with two hanging ends, loose white pants,
barefoot. Detailed 16-bit arcade pixel art. Facing RIGHT.

LOOK IS LOCKED: the exact same hair, face, colors and body size in EVERY sheet.
Her OLD sprites changed between animations (hair loose in one, short in another, gi grey in
another). That must NOT happen here. The ponytail is ALWAYS tied with the red ribbon.

HER STYLE:
- Every move starts and ends in the approved karate guard.
- Clean, sharp traditional karate technique: straight punches with the fist turned down,
  snapping kicks, strong stances.
- Her PUNCHES are LONG: in the impact frame she lunges forward in a deep front stance, the arm
  is completely straight, the shoulder reaches forward and the fist ends far in front of the body.
- Her KICKS are LONG: in the impact frame the kicking leg is completely straight and fully
  extended, the hips turn over and the body leans back to reach farther; the foot ends far
  from the body, at head height.
- All punches and kicks reach MUCH farther than in her OLD sprites. They use the WIDE grid,
  so each frame has room for the full reach.
- The ponytail follows the motion (flies back on fast moves, swings on spins).

HOW TO MAKE THEM:
1. Each sheet is its OWN image from the image generator. One sheet = one animation.
   In a stage, make the 4 sheets one after the other, as 4 separate images.
2. NEVER crop, extract, resize, upscale or recombine frames with code.

EVERY SHEET:
- 1536 x 1024 px, solid flat magenta #FF00FF background.
- Frames in a grid, reading order left to right, top to bottom.
  NORMAL grid = 4 columns x 2 rows. WIDE grid = 3 columns x 2 rows (long kicks, spins,
  lying down, flying).
- The character is BIG: standing about 430 px tall, the SAME size in every frame and every
  sheet. Never shrink her to fit.
- Feet on the same ground line in every frame (jumps: higher; lying: on the ground line).
- Clear magenta space between frames; no frame touches another; a punch, kick or the
  ponytail fits inside its own cell. Unused cells stay plain magenta.
- NO text, numbers, labels, grid lines, boxes, floor, shadow or motion-blur swooshes.
- Smooth motion: each frame changes a little from the previous one; attacks start and end
  in the guard. A part 2 continues exactly from the last frame of part 1.

Reply "ok" and wait for STAGE 1.
```

## Etapa 1

```
STAGE 1 — make these 4 sheets, each as its own image:
01 combat_idle.png  8 frames NORMAL  the approved karate guard, light bounce, loop
02 idle.png         8 frames NORMAL  relaxed upright stance (shizentai): feet shoulder-width,
                                     arms down, fists loosely closed at her sides, calm
                                     breathing, ponytail sways, loop
03 walk.png         8 frames NORMAL  walks forward in the guard, IN PLACE like on a treadmill
                                     (hips at the same x in every frame), even steps,
                                     one foot always on the ground, loop
04 run.png          8 frames NORMAL  runs forward, fists up, ponytail flying back, loop
```

## Etapa 2

```
STAGE 2 — make these 4 sheets, each as its own image:
05 karate_jab.png       6 frames WIDE  LONG lead-hand straight punch (kizami zuki): guard, big
                                       sliding step in, lead arm shoots out to FULL extension,
                                       fist far in front of the body (impact), snaps back, guard
06 karate_punch.png     6 frames WIDE  LONG rear straight punch (gyaku zuki): deep lunge forward,
                                       hips and shoulders turn fully, rear arm completely straight,
                                       other fist pulled to the hip, the LONGEST punch (impact),
                                       recovers, guard
07 karate_kick_1.png    5 frames WIDE  LONG rear-leg roundhouse kick (mawashi geri) frames 1-5:
                                       guard, knee chambers high, hips turn over, leg FULLY
                                       extended at head height, foot far from the body (impact)
08 karate_kick_2.png    3 frames WIDE  frames 6-8: leg retracts, foot sets down, guard
```

## Etapa 3

```
STAGE 3 — make these 4 sheets, each as its own image:
09 karate_kick_left_1.png 5 frames WIDE LONG lead-leg high kick frames 1-5: guard, skips in,
                                       knee chambers high, leg FULLY extended at head height,
                                       body leaning back for reach (impact)
10 karate_kick_left_2.png 5 frames WIDE frames 6-10: holds the extension one frame, leg
                                       retracts, foot sets down, guard
11 block.png        4 frames NORMAL  raises a karate block: both forearms up in front of the face
12 block_end.png    3 frames NORMAL  lowers the block back to the guard
```

## Etapa 4

```
STAGE 4 — make these 4 sheets, each as its own image:
13 jump.png         8 frames NORMAL  frames 1-6 jump: guard, crouch, take off, rising, top
                                     (knees tucked), falling; frames 7-8 landing: lands in a
                                     crouch, rises to the guard
14 flying_kick.png  4 frames WIDE    LONG jumping side kick in the air: tucks, leg shoots out
                                     FULLY extended, foot far in front (impact), holds, tucks
15 flying_punch.png 4 frames WIDE    LONG jumping straight punch: in the air with knees tucked,
                                     lead arm shoots straight forward to FULL extension (impact)
16 hurt_head.png    5 frames NORMAL  takes a hit to the face, head snaps back, recovers to guard
```

## Etapa 5

```
STAGE 5 — make these 4 sheets, each as its own image:
17 hurt_body.png      5 frames NORMAL  takes a hit to the stomach, bends forward, recovers to guard
18 fall_1.png         4 frames WIDE    knocked down frames 1-4: hit hard, flies backward
19 fall_2.png         3 frames WIDE    frames 5-7: hits the ground on her back, ends lying still
20 get_up_tired_1.png 4 frames WIDE    gets up SLOWLY, tired, frames 1-4: from lying on her back
                                       to sitting, pushing up
```

## Etapa 6

```
STAGE 6 — make these 4 sheets, each as its own image:
21 get_up_tired_2.png  4 frames WIDE   frames 5-8: one knee, stands up breathing hard, guard
22 get_up_strong_1.png 5 frames WIDE   gets up FAST, energetic, frames 1-5: from lying on her
                                       back, kip-up
23 get_up_strong_2.png 4 frames WIDE   frames 6-9: lands on her feet, snaps into the guard
24 grab.png            4 frames NORMAL from the guard, steps in and reaches forward with both
                                       open hands to grab the opponent (opponent NOT drawn)
```

## Etapa 7

```
STAGE 7 — make these 4 sheets, each as its own image:
25 grab_hold.png    2 frames NORMAL  holding the grip, small shift of weight, loop
26 grab_end.png     2 frames NORMAL  lets go and returns to guard
27 throw.png        8 frames NORMAL  shoulder throw: holding the grip, turns her hips in,
                                     pulls and bends forward (the opponent is NOT drawn),
                                     arms swing down, rises back to guard
28 counter_soco.png 5 frames WIDE    counter: LONG lunge into a deep front stance, both fists
                                     driven forward together, arms completely straight, far in
                                     front of the body (impact), held, back to guard
```

## Etapa 8

```
STAGE 8 — make these 4 sheets, each as its own image:
29 counter_chute_1.png 5 frames WIDE   counter: spinning hook kick frames 1-5: turns on the
                                       standing foot, knee chambers, spins, leg swings up
30 counter_chute_2.png 5 frames WIDE   frames 6-10: leg COMPLETELY straight at head height,
                                       foot far from the body, LONG reach (impact),
                                       comes down, sets the foot, back to guard
31 counter_hold.png    2 frames NORMAL after a perfect parry: holds her guard, lead fist forward,
                                       rear fist at the hip, ready to counter, loop
32 taunt.png           8 frames NORMAL taunt: row 1: from the guard, relaxes, smiles, raises the
                                       lead hand palm up, beckons "come here" with her fingers;
                                       row 2: leans forward with a grin beckoning again, then
                                       straightens and returns to the guard
Then put all 32 ORIGINAL sheets of this conversation, unchanged, in a ZIP named AKEMI_HD.zip.
```

## Frases de correção

- `Stop. In <file> frame <X> changed her look/colors. Redraw this sheet exactly like the approved guard.`
- `In <file> the ponytail is loose/short. It is ALWAYS a long high ponytail with the red ribbon.`
- `Frame <X> is bigger than the others. Same body size in every frame.`
- `The character is too small. Standing, she must be about 430 px tall. Redraw at full size.`
- `The kick is too low. In the impact frame the leg must be fully extended at head height.`
- `The punch is too short. In the impact frame she lunges forward, the arm is completely straight and the fist reaches much farther in front of the body.`
- `The kick is too short. In the impact frame the leg is completely straight and the foot ends much farther from the body.`
- `The punch/kick touches the edge of its cell. Keep her the same size and leave room for the full reach inside the cell.`
- `Remove all text, numbers, swooshes and grid lines. Plain magenta background.`
