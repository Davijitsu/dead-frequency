# Andread: prompts prontos (rodada 2)

O andar (`CHARACTER/THUG ANDREAD/novos/walk.webp`) ficou bom e define a aparência do Andread. Daqui em diante o ChatGPT copia esse visual em todas as animações.

## Regras para dar certo

1. **Uma conversa nova** no ChatGPT, só para isto.
2. **Uma animação por mensagem.** Quando ele faz tudo de uma vez, os bonecos saem minúsculos, com títulos e números, e ele erra a contagem dos quadros.
3. Em toda mensagem, anexe **2 imagens**:
   - **A:** `CHARACTER/THUG ANDREAD/novos/walk.webp` (a aparência dele)
   - **B:** o arquivo da animação, desta pasta (por exemplo `punch.png`)
4. Copie o bloco da animação **inteiro** e envie.
5. Se vier errado, corrija na hora, na mesma conversa. As frases de correção estão no fim deste arquivo.
6. Quando ficar bom, baixe e salve em `CHARACTER/THUG ANDREAD/novos/` com o nome da animação (por exemplo `punch.png`).
7. Se ele começar a mudar o personagem ou o estilo, abra uma conversa nova e comece de novo pela mensagem 0.

---

## Mensagem 0: combinar as regras (anexe só A)

```
I'm making a 2D beat 'em up game. The attached sheet is ANDREAD's approved walk.
This is EXACTLY how ANDREAD looks: same face, spiky brown hair, red jacket with two
white stripes on each sleeve, white tank top, black fingerless gloves, brown cargo pants,
white-and-red sneakers, same pixel-art style, same line work, same size.

I will send you his other animations ONE AT A TIME. For each one I attach:
A) this walk (his look)  B) the current animation, which you redraw frame by frame.
IMPORTANT: attachment B shows the OLD design of the character. Use B ONLY for the poses,
the movement and the number of frames. Always draw him with the NEW look of attachment A.

Rules for EVERY answer:
- Only ONE animation per image, only the one I ask for.
- SAME number of frames as attachment B, same order, same poses, same grid as B.
- Big frames, filling the image. One single image.
- Same character size in every frame, feet on the same ground line (unless he jumps or falls).
- Facing RIGHT.
- Background solid flat magenta #FF00FF.
- NO titles, NO frame numbers, NO text, NO boxes, NO grid lines, NO floor, NO shadow.
Reply "ok" and wait for the first animation.
```

---

## Mensagens 1 a 18 (anexe A + B em cada uma)

Em todas as mensagens, acrescente no fim esta linha (o anexo B é o desenho ANTIGO, só serve para as poses):

```
Attachment B is the OLD design: copy ONLY its poses and movement. Draw him with the NEW look of the walk (attachment A).
```

Ordem sugerida: das mais simples para as mais difíceis.

### 1. idle (B = `idle.png`)
```
Animation "idle": 4 frames in 1 row (4 x 1).
His fighting guard standing still, breathing: shoulders and fists rise slightly in frames 2-3
and come back down in frame 4. Loop. (Attachment B shows the guard pose to use.)
```

### 2. jab (B = `jab.png`)
```
Animation "jab": 6 frames, grid 3 + 3 (2 rows), same as attachment B.
Quick lead-hand jab: guard, small step forward, fast arm extension, impact (arm fully extended),
arm comes back, guard.
```

### 3. punch (B = `punch.png`)
```
Animation "punch": 8 frames, grid 4 + 4 (2 rows), same as attachment B.
Strong right straight punch: guard, wind-up (shoulder back), hip turns, full arm extension
(impact), hold, arm returns, guard, guard.
```

### 4. kick (B = `kick.png`)
```
Animation "kick": 8 frames, grid 4 + 4 (2 rows), same as attachment B.
Mid-height roundhouse kick: guard, knee comes up, leg extends forward (impact), hold,
leg comes back, foot down, guard, guard.
```

### 5. front_kick (B = `front_kick.png`)
```
Animation "front_kick": 8 frames, grid 4 + 4 (2 rows), same as attachment B.
Front push kick: guard, knee chambers up, foot pushes straight forward (impact), hold,
knee comes back, foot down, guard, guard.
```

### 6. block (B = `block.png`)
```
Animation "block": 4 frames in 1 row (4 x 1), same as attachment B.
From guard he raises both forearms in front of his face and holds the block.
```

### 7. block_end (B = `block_end.png`)
```
Animation "block_end": 3 frames in 1 row (3 x 1), same as attachment B.
He lowers the forearms from the block back to his guard.
```

### 8. hit_head (B = `hit_head.png`)
```
Animation "hit_head": 7 frames, grid 4 + 3 (2 rows), same as attachment B.
Gets punched in the face: head snaps back with a small yellow impact spark, he staggers back,
then recovers to guard.
```

### 9. hit_body (B = `hit_body.png`)
```
Animation "hit_body": 7 frames, grid 4 + 3 (2 rows), same as attachment B.
Gets hit in the stomach: bends forward holding his belly, then straightens up back to guard.
```

### 10. grab (B = `grab.png`)
```
Animation "grab": 5 frames, grid 3 + 2 (2 rows), same as attachment B.
Steps in and reaches forward with both hands to grab someone in front of him.
```

### 11. grab_end (B = `grab_end.png`)
```
Animation "grab_end": 3 frames in 1 row (3 x 1), same as attachment B.
He lets go and returns to his guard.
```

### 12. jump (B = `jump.png`)
```
Animation "jump": 9 frames, grid 5 + 4 (2 rows), same as attachment B.
Crouch, push off, rising with knees tucked, top of the jump, coming down, landing crouched,
back to guard. Keep his size the same in every frame.
```

### 13. air_punch (B = `air_punch.png`)
```
Animation "air_punch": 8 frames, grid 4 + 4 (2 rows), same as attachment B.
In the air: pulls the arm back, punches forward and down (impact), recovers, lands.
```

### 14. air_kick (B = `air_kick.png`)
```
Animation "air_kick": 10 frames, grid 5 + 5 (2 rows), same as attachment B.
Flying kick: jumps, rises, leg extends forward almost horizontal (impact), hold, leg retracts,
comes down, lands, guard.
```

### 15. takedown (B = `takedown.png`)
```
Animation "takedown": 9 frames, grid 5 + 4 (2 rows), same as attachment B.
Grabs and slams an (invisible) opponent down: bends forward, drives down with both arms,
ends crouched low with a small dust cloud at the floor, then rises.
```

### 16. knockdown (B = `knockdown.png`)
```
Animation "knockdown": 13 frames, grid 7 + 6 (2 rows), same as attachment B.
Knocked down: hit backwards, lifts off the floor, flies back, falls on his back, bounces,
ends lying flat on the floor (last frames lying still).
```

### 17. get_up (B = `get_up.png`)
```
Animation "get_up": 6 frames, grid 3 + 3 (2 rows), same as attachment B.
From lying on the floor: props up on an elbow, sits, gets on one knee, stands, back to guard.
```

### 18. taunt (B = `taunt.png`)
```
Animation "taunt": 9 frames, grid 5 + 4 (2 rows), same as attachment B.
Mocking: drops the guard, leans back laughing, then points forward at the player, back to guard.
```

---

## Frases de correção (cole quando precisar)

- Veio com títulos ou números: `Redo it with NO text, NO numbers, NO titles, NO boxes. Only the frames on magenta.`
- Juntou várias animações: `Only the "<nome>" animation, nothing else, in one image.`
- Quadros pequenos: `Make the frames much bigger, filling the whole image.`
- Contagem errada: `It must have exactly <N> frames in a <grade> grid, same as attachment B.`
- Personagem mudou: `In frame <X> he does not look like the walk (attachment A). Fix: <o que mudou>.`
- Tamanho mudando: `Frame <X> is bigger/smaller than the others. Same body size in every frame.`
- Fundo errado: `Background must be solid flat magenta #FF00FF, no checkerboard, no white.`
- Olhando para o lado errado: `He must face RIGHT in every frame.`

## Animações novas (depois que as 18 estiverem prontas)

Só com o anexo A, descrevendo os quadros:
- `run`: corrida, 8 quadros (4 + 4).
- `angry`: raiva depois da provocação, 6 quadros (3 + 3): bufa, cerra os punhos, treme.
- `held_arm` e `held_leg`: braço ou perna presos no counter, 3 quadros cada.
