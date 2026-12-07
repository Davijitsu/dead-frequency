# Davi: pacote HD por etapas, 4 sheets por mensagem

Mesmo processo do Andread (`PROMPT_PACOTE_HD.md`), dividido em etapas de 4 sheets.
Tudo na MESMA conversa: Mensagem 1 → Mensagem 2 → Etapas 1 a 8.
Se ele parar no meio de uma etapa, responda `continue`.
Salve cada sheet em `CHARACTER/DAVI SILVA/novos/` com o nome da lista e mande para o Claude conferir.

## Mensagem 1: aprovar a guarda (anexe `00_lineup.png` e `01_identidade.png`)

```
I'm making a 2D beat 'em up game. Attached:
1) lineup of the characters at real scale (DAVI is the one on the RIGHT)
2) DAVI's current guard pose, enlarged. This is EXACTLY how DAVI looks.

DAVI (keep EXACTLY):
Muay Thai fighter, athletic and very muscular, tanned skin, about 7.5 heads tall;
short dark-brown wavy hair, thick eyebrows, serious focused face, light stubble;
black short-sleeve rash guard, tight, with thin RED trim and a small WHITE TRIANGLE logo on the chest;
tribal tattoo on the upper arm; WHITE hand wraps on both hands (no gloves);
black Muay Thai shorts with GOLD/ORANGE flame pattern, red trim and a red waistband;
black ankle supports with a white stripe; barefoot.
Detailed 16-bit arcade pixel-art style, like the lineup. Facing RIGHT.

Draw ONE sheet: his NEW guard, a classic MUAY THAI guard, 4 frames breathing loop,
in a 4 columns x 1 row grid, image 1536x1024, solid flat magenta #FF00FF background.
- Tall upright posture, hips square, chest open, chin down.
- Weight on the BACK leg; LEAD leg light, heel lifted, only the ball of the foot touching.
- Both fists HIGH at forehead/eyebrow level, forearms almost vertical, elbows tucked in front
  of the ribs (long Muay Thai guard, not a boxing guard).
- Small rhythmic bounce; the lead knee lifts a little in frames 2-3.
- He is BIG: about 440 px tall, the same size in every frame, feet on the same ground line.
- NO text, numbers, grid lines, floor or shadow.
```

Repita até ficar perfeita. Salve como `novos/guarda_aprovada.png`.

## Mensagem 2: as regras (anexe a guarda aprovada)

```
The attached Muay Thai guard is APPROVED. It is DAVI's look and quality from now on.
I will ask for his sprite sheets in STAGES of 4 sheets. Rules for EVERY sheet:

LOOK (copy exactly): same face, short dark-brown wavy hair, black rash guard with red trim and
white triangle logo, tribal arm tattoo, white hand wraps, black Muay Thai shorts with gold/orange
flames and red waistband, black ankle supports, barefoot. Detailed 16-bit arcade pixel art. Facing RIGHT.

COLORS ARE LOCKED: the exact same colors in EVERY sheet. In another character's package the
jacket changed from dark maroon to bright red between sheets. That must NOT happen here.

HIS STYLE:
- Every move starts and ends in the approved MUAY THAI guard (fists high, weight on the back leg).
- His punches are LONG: in the impact frame the arm is completely straight, shoulder and hip
  rotate into it, and the fist reaches far in front of the body.
- Kicks hit with the SHIN, Muay Thai style.

HOW TO MAKE THEM:
1. Each sheet is its OWN image from the image generator. One sheet = one animation.
   In a stage, make the 4 sheets one after the other, as 4 separate images.
2. NEVER crop, extract, resize, upscale or recombine frames with code.

EVERY SHEET:
- 1536 x 1024 px, solid flat magenta #FF00FF background.
- Frames in a grid, reading order left to right, top to bottom.
  NORMAL grid = 4 columns x 2 rows. WIDE grid = 3 columns x 2 rows (long punches, kicks,
  lying down, throws).
- The character is BIG: standing about 440 px tall, the SAME size in every frame and every
  sheet. Never shrink him to fit.
- Feet on the same ground line in every frame (jumps: higher; lying: on the ground line).
- Clear magenta space between frames; no frame touches another; a long punch or kick fits
  inside its own cell. Unused cells stay plain magenta.
- NO text, numbers, labels, grid lines, boxes, floor or shadow.
- Smooth motion: each frame changes a little from the previous one; attacks start and end
  in the guard. A part 2 continues exactly from the last frame of part 1.

Reply "ok" and wait for STAGE 1.
```

## Etapa 1

```
STAGE 1 — make these 4 sheets, each as its own image:
01 combat_idle.png  8 frames NORMAL  the approved Muay Thai guard, rhythmic bounce, loop
02 idle.png         8 frames NORMAL  same guard, calmer and slower breathing, loop
03 walk.png         8 frames NORMAL  walks forward in the guard, IN PLACE like on a treadmill
                                     (hips at the same x in every frame), short even steps,
                                     one foot always on the ground, no high knees, loop
04 run.png          8 frames NORMAL  runs forward, fists up, loop
```

## Etapa 2

```
STAGE 2 — make these 4 sheets, each as its own image:
05 jab.png          6 frames WIDE    LONG lead-hand jab: guard, step in, arm shoots out,
                                     full extension (impact), arm snaps back, guard
06 cross.png        6 frames WIDE    LONG rear straight: back heel pivots, hips turn, rear arm
                                     fully extended (impact), comes back, guard
07 power_cross.png  6 frames WIDE    strongest straight: big step forward, whole body behind it,
                                     the LONGEST reach of all (impact), recovers, guard
08 kick.png         8 frames NORMAL  rear-leg Muay Thai roundhouse, shin hits at body height
```

## Etapa 3

```
STAGE 3 — make these 4 sheets, each as its own image:
09 kick_left.png    8 frames NORMAL  lead-leg roundhouse (switch kick), shin hits
10 block.png        4 frames NORMAL  raises a high Muay Thai cover, forearms in front of the face
11 block_end.png    3 frames NORMAL  lowers the cover back to the guard
12 block_hits.png   8 frames NORMAL  single block poses: frames 1-3 absorbing punches on the
                                     high cover (slightly pushed back); frames 4-8 checking kicks
                                     (shin check with the lead leg lifted, forearm cover on the
                                     side, low cover)
```

## Etapa 4

```
STAGE 4 — make these 4 sheets, each as its own image:
13 hurt_head.png    7 frames NORMAL  takes a hit to the face, head snaps back, recovers to guard
14 hurt_body.png    7 frames NORMAL  takes a hit to the stomach, bends forward, recovers to guard
15 jump_1.png       5 frames NORMAL  jump frames 1-5: guard, crouch, take off, rising
16 jump_2.png       4 frames NORMAL  jump frames 6-9: top, falling, landing crouch, guard
```

## Etapa 5

```
STAGE 5 — make these 4 sheets, each as its own image:
17 grab.png         5 frames NORMAL  steps into a Muay Thai clinch: both hands behind the
                                     opponent's neck
18 grab_hold.png    4 frames NORMAL  holding the clinch, small shifts of weight, loop
19 grab_end.png     3 frames NORMAL  lets go and returns to guard
20 throw_1.png      6 frames WIDE    throw frames 1-6: in the clinch, twists his hips and turns
```

## Etapa 6

```
STAGE 6 — make these 4 sheets, each as its own image:
21 throw_2.png      6 frames WIDE    throw frames 7-12: swings the opponent down to the floor,
                                     ends crouched, rises to guard
22 fall_1.png       5 frames WIDE    knocked down frames 1-5: hit hard, flies backward
23 fall_2.png       4 frames WIDE    frames 6-9: hits the ground on his back, ends lying still
24 get_up_tired_1.png 6 frames WIDE  gets up SLOWLY, tired, frames 1-6: from lying on his back
                                     to one knee
```

## Etapa 7

```
STAGE 7 — make these 4 sheets, each as its own image:
25 get_up_tired_2.png  5 frames WIDE frames 7-11: pushes up, breathing hard, back to guard
26 get_up_strong_1.png 5 frames WIDE gets up FAST, energetic, frames 1-5: from lying on his
                                     back, kip-up / quick roll up
27 get_up_strong_2.png 5 frames WIDE frames 6-10: lands on his feet, snaps into the guard
28 counter_soco.png    6 frames WIDE counter: spinning back elbow / backfist; turns his back,
                                     spins, arm whips around at FULL length (impact), recovers, guard
```

## Etapa 8

```
STAGE 8 — make these 4 sheets, each as its own image:
29 counter_chute.png 6 frames WIDE   counter: spinning back kick; turns, chambers, back kick
                                     fully extended (impact), retracts, guard
30 counter_hold.png  4 frames NORMAL after a perfect parry: grabs and holds the attacker's arm
                                     with both hands, ready to counter, loop
31 taunt_a.png       5 frames NORMAL hands on hips smiling, opens arms wide looking up proudly,
                                     then waves "come here" with his fingers
32 taunt_b.png       5 frames NORMAL hand on chest, dismissive wave, leans on his knees grinning,
                                     crosses his arms, opens hands "is that all?"
Then put all 32 ORIGINAL sheets of this conversation, unchanged, in a ZIP named DAVI_HD.zip.
```

## Se ele mudar o Davi

`Stop. In <file> frame <X> changed his look/colors. Redraw this sheet exactly like the approved guard.`
