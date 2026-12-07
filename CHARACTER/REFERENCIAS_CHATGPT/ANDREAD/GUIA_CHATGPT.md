# Andread: redesenhar os sprites no ChatGPT

Teste: refazer as 19 animações do Andread com o mesmo visual em todas, no estilo do jogo, sem perder o movimento que já funciona.

As imagens desta pasta saem dos sprites do jogo, na escala e com o alinhamento de pés do jogo. Para gerar de novo: `ferramentas/gerar_referencias.gd -- andread`.

| Arquivo | Para que serve |
|---|---|
| `00_lineup.png` | Akemi, Davi e Andread em guarda, escala real. Garante tamanho e estilo de "mesmo jogo" |
| `01_identidade.png` | A guarda do Andread ampliada. É a "cara oficial" dele |
| `02_poses.png` | Poses que já existem (só para consulta, não precisa anexar) |
| `<animação>.png` | O movimento atual, quadro a quadro. É o que ele vai redesenhar |

## Como fazer (o jeito com mais chance de dar certo)

1. **Uma conversa nova só para o Andread.** Não misture personagens na mesma conversa.
2. **Primeira mensagem:** anexe `00_lineup.png` e `01_identidade.png` e cole o **Passo 1** abaixo. Ele redesenha só a guarda. Repita até ficar do jeito que você quer: essa guarda vira a referência oficial.
3. **Uma animação por mensagem, na mesma conversa:** anexe a nova guarda aprovada e o `<animação>.png`, e cole o prompt daquela animação (Passo 2). Comece pelas mais simples: `walk`, `jab`, `punch`.
4. **Corrija na mesma conversa**, citando o quadro: "o quadro 5 está maior que os outros", "no quadro 3 a jaqueta perdeu as listras", "o quadro 8 tem que voltar à guarda do quadro 1".
5. **Salve o que ficar bom** em `CHARACTER/THUG ANDREAD/novos/<animação>.png` (o mesmo nome da animação) e me avise. Eu tiro o fundo, corto os quadros, alinho os pés, igualo a altura com o jogo e mostro funcionando.

Dica: se ele começar a mudar o personagem depois de várias animações, abra uma conversa nova e recomece pelo passo 2, anexando a guarda aprovada.

## Passo 1: a guarda oficial (primeira mensagem)

```
I'm making a 2D beat 'em up game. Attached:
1) lineup of the 3 characters in the game at real scale (Akemi, Davi, and ANDREAD on the right)
2) ANDREAD's current guard pose, enlarged

ANDREAD (keep EXACTLY):
street thug, stocky medium build, about 7 heads tall; short messy dark-brown hair, stern face;
burgundy/maroon leather bomber jacket, open, with TWO WHITE STRIPES on each upper sleeve;
white tank top; black fingerless gloves; dark charcoal-brown baggy cargo pants with side pockets;
white sneakers with maroon details.

STYLE LOCK (same game as the lineup):
16-bit arcade beat 'em up pixel art, 90s fighting game sprite look.
Side view, character facing RIGHT, same camera angle as the reference.
Dark brown outline, light from top-left, one shadow tone, flat colors, no blur, no glow.
Same proportions and size relative to Akemi and Davi as in the lineup.

Redraw ONLY ANDREAD's guard pose (attachment 2), same pose, cleaner and consistent with this style.
One single character, full body, centered.
Background: solid flat magenta #FF00FF (no checkerboard, no white, no floor, no shadow, no text).
```

## Passo 2: o modelo para cada animação

Troque `<NOME>`, `<N>` e `<GRADE>` pelos da tabela e cole a descrição.

```
Attached: 1) ANDREAD's approved guard  2) the current "<NOME>" animation, <N> frames (<GRADE>).

Redraw attachment 2 frame by frame:
- SAME number of frames (<N>), SAME order, SAME pose in each frame, SAME grid (<GRADE>).
- ANDREAD must look EXACTLY like attachment 1 in every frame: same jacket with two white
  stripes on each sleeve, white tank top, fingerless gloves, cargo pants, sneakers, hair, face, body size.
- Same body height in every frame (no zoom in or out), feet on the same ground line in every
  cell (except where he is in the air or on the floor, as in attachment 2).
- Consecutive frames change only a little, so the motion is smooth.
- Each frame stays inside its own cell; effects do not cross into the next cell.
- Same pixel-art style as before: 16-bit arcade, facing right, dark brown outline, flat colors.
- Background: solid flat magenta #FF00FF. No grid lines, no numbers, no text, no floor, no shadow.

Motion: <DESCRIÇÃO>
```

## As animações

| Arquivo | N | Grade | Descrição (cole no lugar de `<DESCRIÇÃO>`) |
|---|---|---|---|
| `idle.png` | 1 | 1 quadro | Standing guard. (Optional: ask for a 4-frame breathing loop: 1 x 4 grid, shoulders rise and fall slightly.) |
| `walk.png` | 7 | 2 rows: 4 + 3 | Walking forward, a smooth loop: the last frame leads back into the first. |
| `jab.png` | 6 | 2 rows: 3 + 3 | Quick lead-hand jab: guard, small step, fast arm extension, impact, return to guard. |
| `punch.png` | 8 | 2 rows: 4 + 4 | Strong right straight punch: wind-up, hip turn, full extension (impact), return to guard. |
| `kick.png` | 8 | 2 rows: 4 + 4 | Mid-height roundhouse kick: knee up, leg extends (impact), leg returns, back to guard. |
| `front_kick.png` | 8 | 2 rows: 4 + 4 | Front push kick: knee chambers up, foot pushes straight forward (impact), returns to guard. |
| `block.png` | 4 | 1 row | Raises both forearms to cover his face, holds the block. |
| `block_end.png` | 3 | 1 row | Lowers the forearms from the block back to guard. |
| `jump.png` | 9 | 2 rows: 5 + 4 | Crouch, jump up, knees tucked at the top, come down, land and absorb. |
| `air_punch.png` | 8 | 2 rows: 4 + 4 | Mid-air punch forward and down, body leaning into it, then recover in the air. |
| `air_kick.png` | 10 | 2 rows: 5 + 5 | Flying kick: rises, leg extends forward (impact), leg retracts, comes down. |
| `grab.png` | 5 | 2 rows: 3 + 2 | Steps in and reaches forward with both hands to grab. |
| `grab_end.png` | 3 | 1 row | Lets go and returns to guard. |
| `takedown.png` | 9 | 2 rows: 5 + 4 | Grabs and slams the opponent down: bends forward, drives down, ends crouched with a dust cloud at the floor. |
| `hit_head.png` | 7 | 2 rows: 4 + 3 | Gets punched in the face: head snaps back (small impact spark), staggers, recovers to guard. |
| `hit_body.png` | 7 | 2 rows: 4 + 3 | Gets hit in the stomach: bends forward holding the belly, recovers to guard. |
| `knockdown.png` | 13 | 2 rows: 7 + 6 | Knocked down: hit backwards, lifts off the floor, falls on his back, ends lying flat. |
| `get_up.png` | 6 | 2 rows: 3 + 3 | Gets up from the floor to the guard. |
| `taunt.png` | 9 | 2 rows: 5 + 4 | Mocking laugh: leans back laughing, then points forward at the player. |

## Animações novas (depois do teste)

Se o teste der certo, vale pedir também o que o Andread ainda não tem. No lugar do anexo 2, descreva os quadros:

- `combat_idle`: guarda de luta respirando, 4 quadros.
- `run`: corrida, 8 quadros.
- `angry`: raiva depois da provocação, 6 quadros (bufa, cerra os punhos, treme de raiva).
- `held_arm` e `held_leg`: braço ou perna presos no counter, 3 quadros cada.
