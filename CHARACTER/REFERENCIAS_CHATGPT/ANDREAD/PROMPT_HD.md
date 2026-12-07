# Andread em ALTA DEFINIÇÃO (uma animação por mensagem)

O pacote anterior veio com o boneco pequeno (150 a 270 px) porque o ChatGPT juntou várias
animações numa folha só. O walk ficou ótimo (413 px) porque veio sozinho numa imagem.
Então a regra é: **uma animação por mensagem, uma imagem por animação.**

## Como fazer

1. Na conversa do ChatGPT onde ele fez o walk aprovado, cole o **TEXTO 1** uma vez.
2. Depois cole o **TEXTO 2** trocando o nome da animação, uma por vez. Espere a imagem e
   baixe o PNG antes de pedir a próxima.
3. Salve cada imagem com o nome da animação (ex.: `jab.png`, `jump_1.png`) na pasta
   `CHARACTER/THUG ANDREAD/hd/` e me avise. Eu corto, alinho e coloco no jogo.

## TEXTO 1 (regras, cole uma vez)

```
From now on I will ask for ONE animation per message for ANDREAD, in HIGH RESOLUTION.
Use the approved walk sheet as the exact look (same face, hair, red jacket with white stripes,
white tank top, brown cargo pants, red/white sneakers, fingerless gloves).

Rules for EVERY image:
- Draw it NEW with the image generator. Never crop, resize, upscale or reuse frames with code.
- One image = one animation only. Size 1536x1024.
- Solid flat magenta #FF00FF background. No text, no numbers, no grid lines, no floor, no shadow.
- Frames in a grid, reading order left to right, top to bottom.
  NORMAL grid: 4 columns x 2 rows. WIDE grid (lying down / long kicks): 3 columns x 2 rows.
- The character is BIG: standing, about 440 px tall, the same size in every frame.
  Never shrink him to fit. If it does not fit, use fewer frames and I will ask for part 2.
- Feet on the same ground line in every frame (in the air: higher, as the pose needs).
- Each frame stays inside its own cell, with space between frames. Facing RIGHT.
- Same pixel-art style and detail as the approved walk.
Reply "ok" and wait for my first animation.
```

## TEXTO 2 (uma animação por vez, troque a linha ANIMATION)

```
ANIMATION: jab, 6 frames, NORMAL grid. Quick straight left punch, back to guard.
```

## Lista para pedir (uma por mensagem)

| arquivo | quadros | grade | o que é |
|---|---|---|---|
| idle | 4 | NORMAL | guarda respirando, em loop |
| walk | 7 | NORMAL | o walk aprovado, redesenhado igual |
| jab | 6 | NORMAL | soco rápido de frente |
| punch | 8 | NORMAL | soco forte (direto/cruzado) |
| kick | 8 | NORMAL | chute lateral |
| front_kick | 8 | NORMAL | chute frontal |
| block | 4 | NORMAL | entra na defesa (braços na frente do rosto) |
| block_end | 3 | NORMAL | sai da defesa |
| hit_head | 7 | NORMAL | leva golpe no rosto, cabeça vai para trás |
| hit_body | 7 | NORMAL | leva golpe na barriga, curva para frente |
| grab | 5 | NORMAL | agarra o oponente |
| grab_end | 3 | NORMAL | solta o agarrão |
| air_punch | 8 | NORMAL | soco no ar, no meio do pulo |
| get_up | 6 | WIDE | levanta do chão |
| jump_1 | 5 (1-5 de 9) | NORMAL | agacha e sobe |
| jump_2 | 4 (6-9 de 9) | NORMAL | desce e aterrissa |
| taunt_1 | 5 (1-5 de 9) | NORMAL | provocação, começo |
| taunt_2 | 4 (6-9 de 9) | NORMAL | provocação, fim |
| air_kick_1 | 5 (1-5 de 10) | WIDE | chute voador, começo |
| air_kick_2 | 5 (6-10 de 10) | WIDE | chute voador, fim |
| takedown_1 | 5 (1-5 de 9) | WIDE | derruba o oponente, começo |
| takedown_2 | 4 (6-9 de 9) | WIDE | derruba o oponente, fim |
| knockdown_1 | 5 (1-5 de 13) | WIDE | é nocauteado, cai para trás |
| knockdown_2 | 4 (6-9 de 13) | WIDE | quica no chão |
| knockdown_3 | 4 (10-13 de 13) | WIDE | deitado, parado |

Para as partes 2 e 3, escreva junto: `continue exactly from the last frame of part 1`.
