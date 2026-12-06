# AKEMI SATO V1.0 — HUD retrô

Pacote de interface para beat 'em up 2D, resolução virtual sugerida 640 × 360. Assets derivados das barras previamente geradas, reduzidos com nearest-neighbor, recortados e com alpha binário. As molduras de tempo e pontos são novas peças geométricas simples. Não há fonte externa ou dependências. A interface não está vinculada a uma engine específica.

## Uso
1. Extraia o ZIP na pasta do projeto, preservando a estrutura.
2. Abra o projeto no Claude Desktop com acesso à pasta (quando disponível), ou envie os arquivos extraídos. Use PROMPT_CLAUDE.md como instrução.
3. Abra demo.html em um navegador para experimentar as regras sem instalar nada.
4. Leia hud_manifest.json para coordenadas e nomes exatos dos assets.

## Composição
Cada barra possui 3 PNGs RGBA de 288 × 56 px, com a mesma origem: background, fill e frame (ordem de trás para frente). Posicione todas as camadas no mesmo x/y. **Não recorte a moldura, não estique o preenchimento.** O fill já está mascarado para o formato do canal.

Para um valor v, use `p = clamp(v / max, 0, 1)` e `cutoff = rect.x + floor(rect.width * p)`. Mostre apenas o fill em x de 0 até cutoff, sem deslocar a textura. As coordenadas vêm de `fill_rect` do manifesto e são relativas ao PNG. Com v=0, o fundo vazio permanece; com v=max, toda a cor aparece.

| Barra | Retângulo x,y,w,h | Cor |
|---|---|---|
| HP | 49,23,225,15 | Vermelho |
| PARRY | 48,21,226,14 | Azul |
| KI | 58,23,209,14 | Dourado |

Use filtro nearest-neighbor, coordenadas inteiras, escala inteira quando possível, sem mipmaps para HUD. Os painéis de tempo (80 × 32) e score (144 × 28) não têm dígitos gravados: desenhe texto dinâmico por cima. `preview.png` é só referência, não use como HUD estático.

## Regras iniciais (ajustáveis após playtest)
- HP 100, parry 0, KI 0, score 0, combo 0; máximos 100. Derrota quando HP = 0.
- Dano recebido: soco fraco 5, forte 12; chute fraco 8, forte 18; arremesso 20. Receber dano quebra combo. Alimento +25 HP.
- Parry perfeito: +20 parry, +10 KI, +250 score; defesa comum +5 parry; falha −15 parry. Contra-ataque especial custa 50 parry. A janela de parry é uma mecânica independente do medidor; inicialmente 100 ms, ajustável. Não exija barra cheia para o parry comum.
- Golpes confirmados: soco fraco +5 KI, forte +8, chute fraco +10, forte +10; +100 pontos por golpe confirmado; +1 combo. Derrotar inimigo +15 KI e +500 score. Não dar pontos por golpes no ar. KI especial custa 50; supremo 100. Não gaste se não houver saldo. Contra-ataque/especial só pontua no acerto.
- Combo zera ao receber dano ou após 1,5 s sem novo acerto. Score nunca diminui, usa 8 dígitos (mínimo de 8, sem truncar).
- História: sem contagem regressiva obrigatória. Arcade: 180 s por seção; chefe 99 s; congelar ao pausar ou durante transições. Tempo esgotado encerra tentativa (regra inicial). Bônus ao concluir seção: 10 × segundos inteiros restantes; conceder uma vez. Sobrevivência: tempo crescente; treinamento: sem limite.
- Sugestão de animação: resposta instantânea no estado lógico, interpolação visual de 120 ms, dano atrasado opcional em outra camada; alertas de HP crítico, tempo crítico, KI máximo e parry perfeito sem flashes intensos.
- Salvar valores de estado separados das imagens. HUD só observa eventos do combate. Evitar alterar outras partes do projeto sem necessidade.

## Arquivos
`assets/`: 9 PNGs de barras + 2 molduras de painel. `hud_manifest.json`: geometria e paths. `demo.html`: demonstração independente. `PROMPT_CLAUDE.md`: instrução de integração. `preview.png`: exemplo visual.
