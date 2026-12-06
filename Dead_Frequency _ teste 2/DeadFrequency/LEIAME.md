# Dead Frequency — Protótipo 03: combate e pulo

Akemi Sato e Davi Silva andam, correm, pulam, socam, chutam (também no ar), defendem e agarram dentro da academia, contra o inimigo Andread, com HUD de vida, parry e KI.

Feito para **Godot 4.7** (GDScript, renderer Compatibility).

## Abertura (menu → seleção → história → capítulo → academia)

O jogo começa em `scenes/ui/menu_principal.tscn`. Recursos em `assets/ui/` (do `dead_frequency_ui.zip`; as imagens de referência ficaram em `ferramentas/originais/ui_referencias/`).

- **Menu:** ↑/↓ navegam, **Enter** só ativa START GAME (as outras opções mostram "NOT AVAILABLE IN DEMO").
- **Seleção:** ←/→ navegam, **Enter** confirma, **Esc** volta. Dados em `assets/ui/fighters.json`.
  Só quem está em `JOGAVEIS` (em `scripts/ui/selecao_personagem.gd`) confirma; `"demo": true` sem gameplay aparece como TEMPORARILY UNAVAILABLE.
- **História:** linhas surgem com fade; Enter completa o texto, Enter de novo vai ao capítulo, e depois à academia. Esc volta à seleção.
- Autoload **`Jogo`** (`scripts/jogo.gd`): troca de cena com fade (`Jogo.trocar_cena`) e guarda `lutador_escolhido`.
- Fontes: do Windows por enquanto (Impact, Consolas, Bahnschrift), em `scripts/ui/estilo_ui.gd` — troque ali por .ttf próprios.

## Controles (ações do Input Map)

| Ação | Teclas | Nome da ação |
|---|---|---|
| Mover | WASD / setas | `mover_*` |
| Correr | toque duplo ← ou → e segurar | — |
| Pular | Espaço | `pular` |
| Soco | O | `soco` |
| Chute | P | `chute` |
| Defesa | I (segurar) | `bloquear` |
| Agarrar | U | `agarrar` |
| Confirmar / pausa | Enter (e Enter do teclado numérico) | `menu_confirmar` |
| Voltar | Esc | `menu_voltar` |

### Comandos na luta

- **Soco (O):** apertar de novo, ou segurar, alterna os dois socos (Davi: jab de esquerda e direto de direita; Akemi: direita e esquerda).
  Parou por mais de `janela_alternar_soco` (0,45 s), recomeça no primeiro.
- **Chute (P):** apertar de novo alterna as pernas (`ataque_chute_2`; Davi: `davi_chute_esquerdo.tres`, Akemi: `akemi_chute_esquerdo.tres`), com a mesma janela do soco.
- **No ar:** **O** = soco voador, **P** = chute voador (um por pulo). Espaço + O/P quase juntos também vira golpe aéreo.
- **Defesa (segurar I):** defende golpes de frente (pelas costas não). Soltou, abaixa a guarda.
  O Davi muda a defesa conforme o golpe: animações `block_soco_N` / `block_chute_N`, sorteadas sem repetir a anterior.
- **Parry perfeito:** apertar I logo antes do golpe chegar (`janela_parry` × técnica do lutador) enche mais a barra de parry e dá KI e pontos.
- **Agarrar (U) perto do inimigo:** segura por até `tempo_max_segurando` (1,6 s). **O** segurando = arremesso (derruba o inimigo).
- **Pegar comida:** **O** em cima da coxinha come (+25 HP, `cura_alimento`). Passar por cima não pega. Se ninguém pegar em 4 s, o Andread vai comer.
- **Pausa:** Enter abre o menu de pausa (veja abaixo).
- **Atalhos de teste (só em build de depuração, na academia):** 1 = levar soco forte · 2 = parry perfeito · 3 = defesa comum ·
  4 = falha no parry · 5 = contra-ataque · 6 = especial · 7 = supremo · 8 = comer · 9 = inimigo derrotado · 0 = concluir seção ·
  − = trocar modo · = = reiniciar o HUD.

Dica: em **Debug → Visible Collision Shapes** você vê o piso, os pés, a hurtbox (azul) e a hitbox (vermelha, só nos quadros ativos).

## Lutadores

Os dois usam o mesmo script, `scripts/personagens/lutador.gd` (`class_name Lutador`). Cada um é uma cena:
`scenes/personagens/akemi_sato.tscn` e `scenes/personagens/davi_silva.tscn`, com o seu SpriteFrames e os seus golpes (`resources/ataques/`).
Golpe vazio no Inspector = o lutador não tem aquele golpe.

- A academia (`scripts/main/academia.gd`) troca a Akemi da cena pelo lutador escolhido na seleção (`CENAS_LUTADORES`).
  Rodando a academia direto (F6), aparece a Akemi.
- **Soco alternado (Davi):** com `Ataque Soco 2` preenchido, apertar **O** de novo — ou segurar **O** — alterna
  **jab de esquerda** (`davi_jab.tres`) e **direto de direita** (`davi_direto.tres`). Parou por mais de
  `Janela Alternar Soco` (0,45 s), recomeça no jab. `Segurar Repete Soco` liga/desliga a repetição segurando.
- Quadros do Davi: `ferramentas/processar_davi.gd` (originais em `ferramentas/originais/davi/`, retoques em `ferramentas/retoques/davi/`).
  Tela 232x278, pés em (116, 270), offset do Sprite (0, -131). O sheet `davi_soco_c` (direto longo) virou a animação `power_cross`, ainda sem uso.

## Máquina de estados (`scripts/personagens/lutador.gd`)

`IDLE · WALK · COMBAT_IDLE · JUMP · PUNCH · KICK · FLYING_PUNCH · FLYING_KICK · LANDING`

- Toda troca passa por `_mudar_estado()`; o sinal `estado_mudou` avisa (bom para sons e debug).
- **Input buffer** (`buffer_entrada`, 0,12 s): golpe/pulo apertado um pouco antes da hora é guardado.
- Golpe no chão: para, trava a direção; ao terminar volta para `COMBAT_IDLE` ou `WALK`. Martelar o botão não reinicia o golpe.
- **Pulo**: `position` é o ponto no piso (colisão, Y-sort, perspectiva); `altura` é só visual. A sombra fica no chão.
  Ajuste `altura_pulo`, `tempo_no_ar`, `controle_aereo`, `agachamento_pulo`. Sem pulo duplo.
  Os sheets aéreos já tinham a subida desenhada; o processador ancora esses quadros pelo cinto (quadril), então a altura vem só do código.
- **Modo de combate**: qualquer golpe liga; parada usa `combat_idle`. Depois de `tempo_sair_combate` (5 s) sem atacar, no chão, volta ao `idle`.

## Estrutura de combate (pronta para inimigos)

- `scripts/combate/dados_ataque.gd` (`DadosAtaque`): um `.tres` por golpe em `resources/ataques/` —
  animação, quadros ativos, área da hitbox, alcance de profundidade, dano, knockback, hitstop, quadro de cancelamento (combos), sons.
- `scripts/combate/hitbox.gd` (`Hitbox`): liga só nos quadros ativos, acerta cada alvo uma vez por golpe e ignora quem está em outra faixa de profundidade.
- `scripts/combate/hurtbox.gd` (`Hurtbox`): emite `golpe_recebido`; o dono decide dano, reação, contra-ataque. `vulneravel = false` = invencível.
- Camadas de física: 1 mundo · 2 hitbox_jogador · 3 hurtbox_jogador · 4 hitbox_inimigo · 5 hurtbox_inimigo.
- Hitstop: `aplicar_hitstop()` já é chamado quando a hitbox acerta. Sinais `ataque_iniciado`, `golpe_acertou`, `aterrissou` para sons/efeitos.

## Backup

`backups/2026-12-05_antes_combate/` tem os scripts, cenas, sprites e o `project.godot` de antes desta etapa (o Godot ignora a pasta).
Os sheets originais ficam em `ferramentas/originais/` com os nomes `akemi_*.png/webp`.

## Estrutura

```
DeadFrequency/
├── project.godot
├── assets/
│   ├── backgrounds/
│   │   └── academia.png              ← cenário 960x540
│   └── characters/akemi/
│       ├── idle.png                  ← Akemi, 104x220, fundo transparente
│       └── akemi_frames.tres         ← SpriteFrames (por enquanto só "idle")
├── scenes/
│   ├── main/academia.tscn            ← cenário, limites do piso, personagem
│   └── personagens/akemi_sato.tscn   ← CharacterBody2D + sombra + sprite + colisão dos pés
├── scripts/
│   ├── personagens/akemi_sato.gd     ← movimentação, espelhamento, idle/walk
│   └── efeitos/sombra_oval.gd        ← sombra oval configurável
└── ferramentas/                      ← ignorada pelo Godot
    ├── originais/                    ← PNGs originais, sem tratamento
    └── processar_recursos.py         ← script que gerou os PNGs do jogo
```

## O que foi feito com os recursos

- **Cenário:** o original tinha 1672x941. Foi reduzido para 960x540, a resolução interna, e preenche a tela inteira.
- **Akemi:** o PNG original **não tinha transparência real**. O xadrez do fundo estava desenhado na imagem. O script `processar_recursos.py`:
  - removeu o xadrez, inclusive os buracos no cabelo e entre o braço e o corpo;
  - limpou a franja clara do contorno;
  - recortou a personagem;
  - reduziu para 220 px de altura;
  - deixou o alfa binário, com bordas duras de pixel art.

## Ajustes no Inspector

Selecione **AkemiSato**:

| Propriedade | O que faz |
|---|---|
| Velocidade Movimento | Pixels por segundo (padrão 140) |
| Fator Profundidade | Velocidade vertical relativa (padrão 0.7, estilo beat 'em up) |
| Aceleracao | Quão rápido arranca/para (maior = mais seco) |
| Passos Por Segundo / Altura Passo / Inclinacao Passo | Balanço procedural usado enquanto não existe a animação `walk` |
| Respiracao | Leve sobe-e-desce parada (0 desliga) |
| Velocidade Anim Idle / Walk | Multiplicador do FPS das animações |
| Sprite Olha Para Direita | Ligado, porque a Akemi original olha para a direita |

No nó **Sombra**: `Tamanho` (padrão 104x20), `Cor` e `Pixelado`.

## Limites do piso

O nó `Piso/LimitesPiso` contorna o chão livre:
- a base da parede do fundo;
- a frente do ringue (inclinada, seguindo a perspectiva da saia do ringue: y≈353 no poste do canto até y≈323 na ponta direita);
- a frente dos armários;
- os dois bancos da frente.

Para ajustar, abra `academia.tscn`, selecione o nó e arraste os pontos do polígono. A colisão é feita só nos pés (retângulo de 56x10), então o corpo pode passar por cima da parede, como deve ser em perspectiva.

## Bancos em primeiro plano (sobreposição)

- `academia.png` agora é o cenário **sem** os bancos; os bancos ficam em `academia_bancos.png` (transparente).
- Cada banco é um `StaticBody2D` dentro de `Mundo` (que tem Y-sort). A posição Y do nó é a "linha de profundidade":
  pés da Akemi acima dela → banco desenhado na frente; abaixo → ela na frente.
- O `Colisao` de cada banco é a área que ele ocupa no chão, então não dá para atravessar, só passar atrás ou na frente.
- Para um objeto novo de primeiro plano: copie um banco, troque o `region_rect` do Sprite e ajuste Y do nó + polígono.

## Sprites e perspectiva

- `idle_0..7.png` (7 FPS) vem de `ferramentas/originais/akemi_*_sheet.webp`. `walk_0..7.png` (10 FPS) é montado por
  `ferramentas/montar_walk_akemi.gd` a partir de `ferramentas/originais/akemi_walk_8_linha.webp`, na ordem certa do ciclo
  (contato, desce, passagem, alcance — duas vezes, uma para cada perna): quadros 1 2 3 4 | 5 6 7 4.
  Para mudar a ordem, edite `ORDEM` nesse script e rode-o antes do processar_sprites. Passada: `passada_ciclo = 185`.
- Os PNGs são
  processados por `ferramentas/processar_sprites.gd` (roda no próprio Godot, sem Python):
  `Godot_console.exe --headless --path . -s "<caminho absoluto>/ferramentas/processar_sprites.gd"`.
  Todos os quadros de todas as animações ficam numa tela de 240x236 com os pés no pixel (120, 228); offset do Sprite = (0, -110).
  Escalas: idle/walk ≈0,60 (220 px), corrida 0,672, sheets 192x224 de combate 1,30 (guarda ≈202 px).
- **Retoques manuais** (ex.: tirar pixel branco): edite o PNG direto em `assets/characters/akemi/`.
  Ao reprocessar, quadros editados à mão são detectados (registro MD5 em `ferramentas/retoques/_gerados.json`),
  copiados para `ferramentas/retoques/` e preservados. Arquivo em `retoques/` sempre vence o gerado;
  apague-o para voltar ao automático. Detalhes em `ferramentas/retoques/COMO_USAR.txt`.
- **Perspectiva** (grupo no Inspector da AkemiSato): o desenho e a sombra vão de `Escala Fundo` (0.60, em `Y Fundo` 318)
  até `Escala Frente` (1.08, em `Y Frente` 536). A colisão dos pés não muda.

## Quando a animação de caminhada chegar (histórico)

1. Coloque a tira em `assets/characters/akemi/walk.png`.
2. Abra `akemi_frames.tres` no painel SpriteFrames e crie uma animação chamada **`walk`**.
3. Use **Add frames from sprite sheet** nessa animação.

O script troca para `walk` sozinho quando ela existir. Enquanto não existir, a personagem desliza em `idle`.

Os quadros precisam ter a mesma escala da `idle.png` (cerca de 220 px de altura) e os pés na base do quadro. Se o novo PNG vier do mesmo jeito que o anterior, com xadrez falso, o `processar_recursos.py` trata do mesmo jeito.

## Menu de pausa (na fase)

- **Enter** abre: a fase congela (`get_tree().paused`) e a tela fica em tons de cinza (shader de tela em `scripts/ui/menu_pausa.gd`).
- **↑/↓** navegam (dá a volta), **Enter** confirma, **Esc** volta ao jogo.
- **RESUME** continua · **SAVE GAME** grava `user://savegame.json` (lutador, fase, posição) e mostra "GAME SAVED" · **EXIT GAME** volta ao menu principal.
- Arte: `assets/ui/pausa/pause_resume|save|exit.png` (uma imagem por opção selecionada; originais em `ferramentas/originais/ui_pausa/`).
- O save ainda não é carregado por nenhuma tela: `Jogo.carregar_jogo()` já devolve os dados para um futuro CONTINUE.

## Saco de pancada (`Mundo/SacoPancada`)

- `scripts/cenario/saco_pancada.gd` (StaticBody2D no Y-sort): dá para passar **atrás** e **na frente** do saco;
  a colisão é uma faixa no chão (30x10), como os pés. A origem fica 6 px atrás do ponto do chão, para quem está ao lado batendo ser desenhado na frente.
- **Golpes:** a `Hurtbox` (camada `hurtbox_inimigo`) recebe socos e chutes; o saco balança **para longe de quem bateu**
  (`graus_por_dano`, entre `graus_minimo` e `graus_maximo`).
- **Esbarrão:** andando contra o saco ele balança pouco (`graus_andando`), correndo balança mais (`graus_correndo`).
  O `Lutador` avisa qualquer objeto com o método `esbarrar()` em que trombar.
- **Balanço:** `Balanco` (`scripts/cenario/balanco.gd`) balança sempre de leve (`amplitude_graus`, `periodo`) e soma
  os empurrões, que morrem aos poucos (`periodo_golpe`, `amortecimento`).
- Arte: `assets/backgrounds/academia_saco_pendurado.png`, gerado por `ferramentas/montar_saco.gd` a partir do saco
  original (`ferramentas/originais/cenario/academia_saco.webp`): 15% maior e com a corrente esticada até o teto.

## Plataformas (subir no banco da direita)

- `scripts/cenario/plataforma.gd`: um `StaticBody2D` com essa script vira plataforma (grupo `plataformas`).
  No chão ele bloqueia; **pulando** acima de `altura_topo` (banco direito: 59) dá para passar por cima e pousar.
- A área em que dá para ficar em pé é o polígono do filho `Colisao` (ou `area_topo`, se preenchido).
- Em cima: anda, pula, golpeia; saindo pela borda, cai. A sombra fica no topo da plataforma.
- Ajuda no pouso: descendo por cima do banco, a personagem não sai da área dele até pousar (o topo é estreito).
- No `Lutador`: `piso` = altura do chão embaixo dos pés (0 no piso); o impulso do pulo acontece uma vez só (`_decolou`).
