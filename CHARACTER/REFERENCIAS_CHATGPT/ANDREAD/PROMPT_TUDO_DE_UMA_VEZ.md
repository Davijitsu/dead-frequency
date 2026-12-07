# Andread: tudo num pedido só, no tamanho certo

O ChatGPT pode gerar todas as imagens numa resposta só, mas **cada imagem precisa ter poucos quadros**. Uma imagem tem no máximo 1536×1024 px; quando ele põe 19 animações numa imagem só, cada boneco fica com uns 80 px de altura e não serve. A regra aqui é: **cada imagem tem no máximo 8 quadros grandes**, e a animação longa vira 2 ou 3 imagens.

Cole o texto abaixo na conversa em que ele já fez as animações (ele aproveita as imagens dela como referência de pose). Se ele parar no meio, responda `continue`.

```
Now generate the FINAL ANDREAD sprites at the RIGHT SIZE. Use the sheets you already made in
this conversation ONLY as pose references. ANDREAD's look = the approved walk sheet.

HOW TO MAKE THEM (very important):
- Draw every image NEW with the image generator. Do NOT crop, extract, resize or upscale
  frames from earlier images with code. Small frames enlarged look blurry and are useless.
- One image per item in the list below (25 images). Never put two animations in one image.

EVERY IMAGE:
- Size 1536 x 1024 px, solid flat magenta #FF00FF background.
- A grid of equal cells, frames in reading order (left to right, top to bottom).
  NORMAL grid: 4 columns x 2 rows (cell 384 x 512 px).
  WIDE grid (lying down / long kicks): 3 columns x 2 rows (cell 512 x 512 px).
- BIG character: standing, he is about 440 px tall. The SAME size in every frame and in every
  image (never shrink him to fit). Feet on a ground line 30 px above the bottom of the cell
  (in the air: higher, as the pose needs; on the floor: lying on that line).
- Each frame stays inside its own cell. Empty cells stay plain magenta.
- Facing RIGHT. Same pixel-art style, colors and details as the approved walk.
- NO text, NO numbers, NO titles, NO grid lines, NO boxes, NO floor, NO shadow.

LIST (name = animation, frames, grid):
 1. idle          4 frames  NORMAL  breathing guard, loop
 2. walk          7 frames  NORMAL  the approved walk, same poses, redrawn at this size
 3. jab           6 frames  NORMAL
 4. punch         8 frames  NORMAL
 5. kick          8 frames  NORMAL
 6. front_kick    8 frames  NORMAL
 7. block         4 frames  NORMAL
 8. block_end     3 frames  NORMAL
 9. hit_head      7 frames  NORMAL
10. hit_body      7 frames  NORMAL
11. grab          5 frames  NORMAL
12. grab_end      3 frames  NORMAL
13. air_punch     8 frames  NORMAL
14. get_up        6 frames  WIDE
15. jump part 1   frames 1-5 of 9   NORMAL
16. jump part 2   frames 6-9 of 9   NORMAL
17. taunt part 1  frames 1-5 of 9   NORMAL
18. taunt part 2  frames 6-9 of 9   NORMAL
19. air_kick part 1   frames 1-5 of 10   WIDE
20. air_kick part 2   frames 6-10 of 10  WIDE
21. takedown part 1   frames 1-5 of 9    WIDE
22. takedown part 2   frames 6-9 of 9    WIDE
23. knockdown part 1  frames 1-5 of 13   WIDE
24. knockdown part 2  frames 6-9 of 13   WIDE
25. knockdown part 3  frames 10-13 of 13 WIDE

At the end, give me a ZIP with the 25 PNGs named exactly like the list:
idle.png, walk.png, jab.png, ... jump_1.png, jump_2.png, taunt_1.png, taunt_2.png,
air_kick_1.png, air_kick_2.png, takedown_1.png, takedown_2.png,
knockdown_1.png, knockdown_2.png, knockdown_3.png
```

## Quando chegar

Salve o ZIP em `CHARACTER/THUG ANDREAD/` e me avise. Para cada imagem, eu:

- confiro se ela tem o tamanho e a grade pedidos;
- recorto os quadros e junto as partes da mesma animação;
- alinho os pés e igualo a altura com o jogo;
- mostro tudo na galeria, com o Andread atual ao lado.
