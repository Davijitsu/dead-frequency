# Davi: pacote ZIP em HD, uma sheet por movimento

O mesmo processo que deu certo com o Andread (`ANDREAD/PROMPT_PACOTE_HD.md`):
1. **Mensagem 1:** aprovar a aparência nova (a guarda de Muay Thai), sozinha, grande.
2. **Mensagem 2:** o pacote: uma sheet por resposta, `continue` entre elas, ZIP no fim.

Mudanças do Davi: guarda de **Muay Thai** e **socos bem mais longos**. O resto do visual fica igual.
Lição do Andread: a cor da roupa mudou de uma sheet para outra. Aqui o prompt trava as cores.

---

## Mensagem 1: a guarda aprovada

Conversa NOVA. Anexe `00_lineup.png` e `01_identidade.png` (desta pasta) e cole:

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

Repita até ficar perfeita. Salve como `CHARACTER/DAVI SILVA/novos/guarda_aprovada.png`.

---

## Mensagem 2: o pacote

Na MESMA conversa, anexe a guarda aprovada (`novos/guarda_aprovada.png`) e `01_identidade.png`, e cole:

```
I need a COMPLETE HD sprite package for my 2D beat 'em up character DAVI.
The approved Muay Thai guard you just made is his look and quality. Copy that look exactly:
same face, short dark-brown wavy hair, black rash guard with red trim and white triangle logo,
tribal arm tattoo, white hand wraps, black Muay Thai shorts with gold/orange flames and red
waistband, black ankle supports, barefoot. Same detailed 16-bit arcade pixel-art style. Facing RIGHT.

COLORS ARE LOCKED: the exact same colors in EVERY sheet (black top, black shorts with gold
flames, white wraps, tanned skin). In another character's package the jacket changed from
dark maroon to bright red between sheets. That must NOT happen here.

HIS STYLE:
- Every move starts and ends in the approved MUAY THAI guard (fists high, weight on the back leg).
- His punches are LONG: in the impact frame the arm is completely straight, the shoulder and
  hip rotate into it, and the fist reaches far in front of the body.
- Kicks hit with the SHIN, Muay Thai style.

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
  NORMAL grid = 4 columns x 2 rows. WIDE grid = 3 columns x 2 rows (long punches, kicks,
  lying down, throws).
- The character is BIG: standing he is about 440 px tall, the SAME size in every frame and
  in every sheet. Never shrink him to fit. A long animation is split into parts instead.
- Feet on the same ground line in every frame (jumps: higher, as the pose needs; lying: on
  the ground line).
- Clear empty magenta space between frames; no frame touches another. Unused cells stay
  plain magenta. A long punch or kick must fit inside its own cell.
- NO text, numbers, labels, grid lines, boxes, floor or shadow.
- The motion must be smooth: each frame changes a little from the previous one, and the
  first and last frames of attacks are the guard pose.

SHEETS (file name, frames, grid, motion):
01 combat_idle.png      8  NORMAL  the approved Muay Thai guard, rhythmic bounce, loop
02 idle.png             8  NORMAL  same guard, calmer and slower breathing, loop
03 walk.png             8  NORMAL  walks forward in the guard, IN PLACE like on a treadmill
                                   (hips at the same x in every frame), short even steps,
                                   one foot always on the ground, no high knees, loop
04 run.png              8  NORMAL  runs forward, fists up, loop
05 jab.png              6  WIDE    LONG lead-hand jab: guard, step in, arm shoots out, full
                                   extension (impact), arm snaps back, guard
06 cross.png            6  WIDE    LONG rear straight: back heel pivots, hips turn, rear arm
                                   fully extended (impact), comes back, guard
07 power_cross.png      6  WIDE    strongest straight: big step forward, whole body behind it,
                                   the LONGEST reach of all (impact), recovers, guard
08 kick.png             8  NORMAL  rear-leg Muay Thai roundhouse, shin hits at body height
09 kick_left.png        8  NORMAL  lead-leg roundhouse (switch kick), shin hits
10 block.png            4  NORMAL  raises a high Muay Thai cover, forearms in front of the face
11 block_end.png        3  NORMAL  lowers the cover back to the guard
12 block_hits.png       8  NORMAL  single block poses: frames 1-3 absorbing punches on the
                                   high cover (slightly pushed back); frames 4-8 checking
                                   kicks (shin check with the lead leg lifted, forearm cover
                                   on the side, low cover)
13 hurt_head.png        7  NORMAL  takes a hit to the face, head snaps back, recovers to guard
14 hurt_body.png        7  NORMAL  takes a hit to the stomach, bends forward, recovers to guard
15 jump_1.png           5  NORMAL  jump frames 1-5: guard, crouch, take off, rising
16 jump_2.png           4  NORMAL  jump frames 6-9: top, falling, landing crouch, guard
17 grab.png             5  NORMAL  steps in into a Muay Thai clinch: both hands behind the
                                   opponent's neck
18 grab_hold.png        4  NORMAL  holding the clinch, small shifts of weight, loop
19 grab_end.png         3  NORMAL  lets go and returns to guard
20 throw_1.png          6  WIDE    throw frames 1-6: in the clinch, twists his hips and turns
21 throw_2.png          6  WIDE    throw frames 7-12: swings the opponent down to the floor,
                                   ends crouched, rises to guard
22 fall_1.png           5  WIDE    knocked down frames 1-5: hit hard, flies backward
23 fall_2.png           4  WIDE    frames 6-9: hits the ground on his back, ends lying still
24 get_up_tired_1.png   6  WIDE    gets up SLOWLY, tired, frames 1-6: from lying on his back
                                   to one knee
25 get_up_tired_2.png   5  WIDE    frames 7-11: pushes up, breathing hard, back to guard
26 get_up_strong_1.png  5  WIDE    gets up FAST, energetic, frames 1-5: from lying on his back,
                                   kip-up / quick roll up
27 get_up_strong_2.png  5  WIDE    frames 6-10: lands on his feet, snaps into the guard
28 counter_soco.png     6  WIDE    counter: spinning back elbow / backfist; turns his back,
                                   spins, arm whips around at FULL length (impact), recovers,
                                   guard
29 counter_chute.png    6  WIDE    counter: spinning back kick; turns, chambers, back kick
                                   fully extended (impact), retracts, guard
30 counter_hold.png     4  NORMAL  after a perfect parry: grabs and holds the attacker's arm
                                   with both hands, ready to counter, loop
31 taunt_a.png          5  NORMAL  hands on hips smiling, opens arms wide looking up proudly,
                                   then waves "come here" with his fingers
32 taunt_b.png          5  NORMAL  hand on chest, dismissive wave, leans on his knees grinning,
                                   crosses his arms, opens hands "is that all?"
For every part 2: continue exactly from the last frame of part 1.

AT THE END:
- Put the 32 ORIGINAL images, unchanged, in a ZIP named DAVI_HD.zip with:
  sheets/ (the 32 PNGs with the names above)
  animations.json: for each animation its file(s), frame count, grid (columns x rows),
  fps and loop (combat_idle, idle, walk, run, grab_hold and counter_hold loop).
- Before giving me the ZIP, check every image with code (only reading, no changes) and list:
  file, size in px, number of frames, and the height in px of the tallest standing frame.
  If any image is not 1536x1024 or the standing character is shorter than 400 px, generate
  that sheet again before making the ZIP.

Start now with 01 combat_idle.png.
```

Sempre que ele parar, responda `continue`. Se começar a mudar o Davi, diga:
`Stop. Frame X changed his look/colors. Redraw this sheet exactly like the approved guard.`

## Quando o ZIP chegar

Salve em `CHARACTER/DAVI SILVA/` e me diga "teste o pacote do Davi". Eu corto, alinho,
mostro lado a lado com o Davi atual e no jogo.
