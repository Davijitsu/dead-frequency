# Davi Silva: redesenhar os sprites no ChatGPT

> **Para usar: siga o `PROMPT_PACOTE_HD.md`** (o mesmo processo que deu certo com o Andread: guarda aprovada + pacote, uma sheet por resposta, ZIP no fim).

Mesmo processo que deu certo com o Andread: **uma aparência aprovada** primeiro, depois **uma animação por mensagem, em alta definição**, sempre anexando a aparência aprovada.

O que muda no Davi:
- **Guarda de Muay Thai** (idle e combat_idle): postura alta, mãos na altura da testa, perna da frente leve na ponta do pé, balanço rítmico.
- **Socos mais longos** (jab, cross, power_cross, counter_soco): braço totalmente esticado, ombro e quadril girando junto, passo à frente, o punho vai bem mais longe que hoje.
- O resto do visual fica **igual** ao de hoje.

As imagens desta pasta saem dos sprites do jogo, na escala e com os pés alinhados como no jogo. Para gerar de novo:
`Godot_console.exe --headless --path . -s res://ferramentas/gerar_referencias.gd -- davi`

| Arquivo | Para que serve |
|---|---|
| `00_lineup.png` | Akemi, Andread e Davi (à direita) em guarda, escala real |
| `01_identidade.png` | A guarda atual do Davi ampliada: a "cara oficial" dele |
| `02_poses.png` | Poses que já existem (só consulta) |
| `<animação>.png` | O movimento atual, quadro a quadro (anexo B de cada mensagem) |

## Regras para dar certo

1. **Uma conversa nova** no ChatGPT, só para o Davi. Não misture personagens.
2. **Uma animação por mensagem, uma imagem por animação.** Quando ele faz várias de uma vez, os bonecos saem minúsculos.
3. Primeiro aprove a **guarda de Muay Thai** (Mensagem 1). Ela vira o anexo **A** de todas as outras mensagens.
4. Corrija na mesma conversa, citando o quadro (frases no fim).
5. Salve o que ficar bom em `CHARACTER/DAVI SILVA/novos/<animação>.png` e me avise. Eu tiro o fundo, corto, alinho os pés, igualo a altura e mostro no jogo.
6. Se ele começar a mudar o personagem, abra uma conversa nova, cole a Mensagem 0 com a guarda aprovada e continue de onde parou.

---

## Mensagem 0: a identidade e as regras (anexe `00_lineup.png` e `01_identidade.png`)

```
I'm making a 2D beat 'em up game. Attached:
1) lineup of the characters at real scale (DAVI is the one on the RIGHT)
2) DAVI's current guard pose, enlarged. This is EXACTLY how DAVI looks.

DAVI (keep EXACTLY, in every image):
Muay Thai fighter, athletic and very muscular, tanned skin, about 7.5 heads tall;
short dark-brown wavy hair, thick eyebrows, serious focused face, light stubble;
black short-sleeve rash guard, tight, with thin RED trim and a small WHITE TRIANGLE logo on the chest;
tribal tattoo on the upper arm; WHITE hand wraps on both hands (no gloves);
black Muay Thai shorts with GOLD/ORANGE flame pattern, red trim and a red waistband;
black ankle supports with a white stripe; barefoot.

STYLE LOCK (same game as the lineup):
16-bit arcade beat 'em up pixel art, 90s fighting game sprite look.
Side view, character facing RIGHT. Dark brown outline, light from top-left,
one shadow tone, flat colors, no blur, no glow.

HIGH RESOLUTION RULES for EVERY image from now on:
- Draw it NEW with the image generator. Never crop, resize, upscale or reuse frames with code.
- One image = one animation only. Size 1536x1024.
- Solid flat magenta #FF00FF background. No text, no numbers, no grid lines, no floor, no shadow.
- Frames in a grid, reading order left to right, top to bottom.
  NORMAL grid: 4 columns x 2 rows. WIDE grid (long punches, kicks, lying down): 3 columns x 2 rows.
- DAVI is BIG: standing, about 440 px tall, the SAME size in every frame. Never shrink him to fit.
  If it does not fit, use fewer frames and I will ask for part 2.
- Feet on the same ground line in every frame (in the air: higher, as the pose needs).
- Each frame stays inside its own cell, with space between frames. Facing RIGHT.

When I attach an OLD animation (attachment B), copy ONLY its poses, movement and number of
frames. Always draw DAVI with the approved look.
Reply "ok" and wait.
```

## Mensagem 1: a guarda de Muay Thai (anexe `combat_idle.png`)

Repita até ficar do jeito que você quer. **Essa imagem aprovada vira o anexo A.** Salve como `novos/combat_idle.png`.

```
ANIMATION: combat_idle, 8 frames, NORMAL grid. Loop.
Change his stance to a classic MUAY THAI guard:
- Tall upright posture, hips square to the front, chest open, chin down.
- Weight mostly on the BACK leg; the LEAD (front) leg is light, heel lifted, only the ball of the foot touching.
- Both hands HIGH, fists at forehead/eyebrow level, wrists turned slightly forward, forearms almost vertical,
  elbows tucked in front of the ribs (long guard, not a boxing guard).
- Rhythmic Muay Thai bounce: the body rocks gently up and down and slightly forward/back,
  the lead knee lifts a little on frames 3-4 and settles back, hands stay high.
- Frame 8 leads smoothly back into frame 1.
Attachment B is the OLD guard: use it only for size and frame count, NOT for the stance.
```

## Mensagens 2 em diante (anexe A = guarda aprovada + B = o arquivo da animação)

Em toda mensagem, acrescente no fim:

```
Attachment A is DAVI's approved look and guard. Attachment B is the OLD animation: copy only its poses, movement and frame count. Start and end every attack in the Muay Thai guard of attachment A.
```

Ordem sugerida: os socos primeiro, já que eles são a mudança principal.

Golpes de 8 quadros vêm em 2 partes (a grade WIDE tem 6 células). Depois da parte 1, peça: `part 2: frames 7-8, WIDE grid, continue exactly from the last frame of part 1.`

### idle (B = `idle.png`)
```
ANIMATION: idle, 8 frames, NORMAL grid. Loop. The same Muay Thai guard as attachment A, a calmer and slower bounce.
```

### jab (B = `jab.png`)
```
ANIMATION: jab, 8 frames. Part 1: frames 1-6, WIDE grid.
LONG lead-hand jab, much longer reach than attachment B:
guard, small step forward with the lead foot, lead shoulder rolls forward, arm shoots out
to FULL extension (arm completely straight, fist far in front of the body),
impact frame held, arm snaps back, guard.
```

### cross (B = `cross.png`)
```
ANIMATION: cross, 8 frames. Part 1: frames 1-6, WIDE grid.
LONG rear straight punch, much longer reach than attachment B:
guard, back heel pivots, hips and shoulders rotate fully, rear arm goes to FULL extension
with the shoulder reaching forward and the torso leaning into it (impact), hold 1 frame,
arm comes back, guard.
```

### power_cross (B = `power_cross.png`)
```
ANIMATION: power_cross, 8 frames. Part 1: frames 1-6, WIDE grid.
The strongest straight punch: big step forward, deep hip turn, whole body behind the punch,
arm FULLY extended as far as possible, front knee bent, back leg straight (impact), hold,
recover to the guard. The longest reach of all his punches.
```

### walk (B = `walk.png`)
```
ANIMATION: walk, 9 frames, NORMAL grid (4 + 4, I ask part 2 for frame 9 if needed). Loop.
Walking forward in the Muay Thai guard, hands high, short steps.
```

### run (B = `run.png`)
```
ANIMATION: run, 8 frames, NORMAL grid. Loop. Running forward, same as attachment B.
```

### kick (B = `kick.png`)
```
ANIMATION: kick, 8 frames. Part 1: frames 1-6, WIDE grid. Muay Thai roundhouse kick with the rear leg, shin hits (impact), same as attachment B.
```

### kick_left (B = `kick_left.png`)
```
ANIMATION: kick_left, 8 frames. Part 1: frames 1-6, WIDE grid. Same as attachment B.
```

### block (B = `block.png`) e block_end (B = `block_end.png`)
```
ANIMATION: block, 2 frames, NORMAL grid. Muay Thai high cover: both forearms up in front of the face, same as attachment B.
```
```
ANIMATION: block_end, 2 frames, NORMAL grid. From the block back to the Muay Thai guard.
```

### jump (B = `jump.png`) e landing (B = `landing.png`)
```
ANIMATION: jump, 6 frames, NORMAL grid. Same as attachment B.
```
```
ANIMATION: landing, 2 frames, NORMAL grid. Same as attachment B.
```

### hurt_head e hurt_body (B = `hurt_head.png` / `hurt_body.png`)
```
ANIMATION: hurt_head, 7 frames, NORMAL grid. Gets hit in the face, head snaps back, recovers to guard.
```
```
ANIMATION: hurt_body, 7 frames, NORMAL grid. Gets hit in the stomach, bends forward, recovers to guard.
```

### fall (B = `fall.png`)
```
ANIMATION: fall, 9 frames. Part 1: frames 1-6, WIDE grid. Knocked down backwards, ends lying on his back.
```
Depois: `fall part 2: frames 7-9, WIDE grid, continue exactly from the last frame of part 1.`

### get_up_tired (B = `get_up_tired.png`) e get_up_strong (B = `get_up_strong.png`)
```
ANIMATION: get_up_tired, 11 frames. Part 1: frames 1-6, WIDE grid. Gets up slowly and tired, ends in the Muay Thai guard.
```
```
ANIMATION: get_up_strong, 10 frames. Part 1: frames 1-6, WIDE grid. Gets up fast and energetic, ends in the Muay Thai guard.
```
(As partes 2 com `continue exactly from the last frame of part 1`.)

### grab, grab_hold, grab_end, throw
```
ANIMATION: grab, 5 frames, NORMAL grid. Same as attachment B (Muay Thai clinch: both hands behind the opponent's neck).
```
```
ANIMATION: grab_hold, 2 frames, NORMAL grid. Holding the clinch, same as attachment B.
```
```
ANIMATION: grab_end, 4 frames, NORMAL grid. Lets go, back to the Muay Thai guard.
```
```
ANIMATION: throw, 12 frames. Part 1: frames 1-6, WIDE grid. Same as attachment B.
```

### counter_soco, counter_chute, counter_hold
```
ANIMATION: counter_soco, 8 frames. Part 1: frames 1-6, WIDE grid. Same as attachment B, with the punch at FULL, LONG extension like the new cross.
```
```
ANIMATION: counter_chute, 8 frames. Part 1: frames 1-6, WIDE grid. Same as attachment B.
```
```
ANIMATION: counter_hold, 4 frames, NORMAL grid. Same as attachment B.
```

### taunt (B = `taunt_0.png` e `taunt_1.png`)
```
ANIMATION: taunt, 10 frames. Part 1: frames 1-5 (attachment B = taunt_0), NORMAL grid. Same as attachment B.
```
Depois a parte 2 com `taunt_1.png` e `continue exactly from the last frame of part 1`.

---

## Frases de correção

- `Frame 5 is bigger than the others. Same body size in every frame.`
- `In frame 3 the shorts lost the gold flame pattern. Keep his look exactly like attachment A.`
- `The punch is too short. In the impact frame the arm must be completely straight and reach much farther forward.`
- `His hands are too low. In the Muay Thai guard the fists are at forehead level.`
- `The lead foot must be light, heel lifted, weight on the back leg.`
- `The character is too small. Standing, he must be about 440 px tall. Redraw at full size.`
- `Remove all text, numbers and grid lines. Plain magenta background.`
