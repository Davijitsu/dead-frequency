# Dead Frequency — Prototype 03: combat and jumping

Akemi Sato and Davi Silva walk, run, jump, punch, kick (also in the air), block and grab inside the gym, against the enemy Andread, with a HUD for health, parry and KI.

Made for **Godot 4.7** (GDScript, Compatibility renderer).

> Note: the code (scripts, scenes, node and variable names) is written in Portuguese. This document translates the names it mentions where that helps.

## Opening flow (menu → character select → story → chapter → gym)

The game starts at `scenes/ui/menu_principal.tscn` (main menu). Assets live in `assets/ui/` (from `dead_frequency_ui.zip`; the reference images are in `ferramentas/originais/ui_referencias/`).

- **Menu:** ↑/↓ navigate, **Enter** only activates START GAME (the other options show "NOT AVAILABLE IN DEMO").
- **Character select:** ←/→ navigate, **Enter** confirms, **Esc** goes back. Data in `assets/ui/fighters.json`.
  Only fighters listed in `JOGAVEIS` ("playable", in `scripts/ui/selecao_personagem.gd`) can be confirmed; `"demo": true` without gameplay shows as TEMPORARILY UNAVAILABLE.
- **Story:** lines fade in; Enter completes the text, Enter again goes to the chapter card, then to the gym. Esc goes back to character select.
- Autoload **`Jogo`** ("Game", `scripts/jogo.gd`): scene changes with a fade (`Jogo.trocar_cena`), keeps `lutador_escolhido` (chosen fighter) and plays the menu sounds.
- Autoload **`Trilha`** ("Soundtrack", `scripts/audio/trilha_sonora.gd`): music and ambience per scene, with crossfade (see *Soundtrack* below).
- Fonts: Windows fonts for now (Impact, Consolas, Bahnschrift), in `scripts/ui/estilo_ui.gd` — replace them there with your own .ttf files.

## Controls (Input Map actions)

| Action | Keys | Action name |
|---|---|---|
| Move | WASD / arrow keys | `mover_*` |
| Run | double-tap ← or → and hold | — |
| Jump | Space | `pular` |
| Punch | O | `soco` |
| Kick | P | `chute` |
| Block | I (hold) | `bloquear` |
| Grab | U | `agarrar` |
| Confirm / pause | Enter (and keypad Enter) | `menu_confirmar` |
| Back | Esc | `menu_voltar` |

### Fight commands

- **Punch (O):** pressing again, or holding, alternates the two punches (Davi: left jab and right cross; Akemi: right and left).
  After a pause longer than `janela_alternar_soco` (0.45 s), it starts over with the first one.
- **Kick (P):** pressing again alternates legs (`ataque_chute_2`; Davi: `davi_chute_esquerdo.tres`, Akemi: `akemi_chute_esquerdo.tres`), with the same window as the punch.
- **In the air:** **O** = flying punch, **P** = flying kick (one per jump). Space + O/P pressed almost together also becomes an aerial attack.
- **Block (hold I):** blocks hits from the front (not from behind). Releasing lowers the guard.
  Davi changes his guard to match the attack: animations `block_soco_N` (punch) / `block_chute_N` (kick), picked at random without repeating the previous one.
- **Perfect parry:** pressing I just before the hit lands (`janela_parry` × the fighter's technique) fills the parry bar faster and gives KI and points.
- **Counter attack:** a perfect parry with at least `ki_contra_ataque` (30) KI grabs the attacker's arm (blocked punch) or leg (blocked kick) and plays `counter_hold`. While holding, the player picks the strike: punch → `counter_soco` (`ataque_contra_soco`), kick → `counter_chute` (`ataque_contra_chute`). The strike leaves after at least `tempo_segurando_contra` (0.1 s); with no choice by `tempo_escolha_contra` (0.45 s) it is a punch for a held arm and a kick for a held leg. One strike, 24 damage, knocks the enemy down; the fighter cannot be hit during it. Punch/kick pressed during the hitstop is kept in the buffer. Sprites: `ferramentas/processar_counters.gd` cuts `originais/akemi_counter_{soco,chute}.webp` and `davi/davi_counter_{soco,chute}.webp` (one row, white background, hand-set cuts); impact frames are in `resources/ataques/*_counter_*.tres`.
- **Taunt (Y):** costs `ki_provocar` (15) KI; without it nothing happens ("NO KI"). Enemies with `cai_na_provocacao` within `alcance_provocacao` get angry for `tempo_raiva` (1.3 s): they stop, cannot attack or block, and getting hit does not end it; afterwards they attack at once. Akemi and Davi each have two taunts, `taunt_0` and `taunt_1` (top and bottom rows of `ferramentas/originais/akemi_taunt.webp` and `davi/davi_taunt.webp`, cut by `ferramentas/processar_taunts.gd`); pressing Y picks one at random and the taunt lasts as long as its animation. The enemy's anger is still provisional (`angry`; until it exists: a red pulse + "!!").
- **Grab (U) near the enemy:** holds for up to `tempo_max_segurando` (1.6 s). **O** while holding = throw (knocks the enemy down).
- **Picking up food:** **O** on top of the coxinha eats it (+25 HP, `cura_alimento`). Walking over it does not pick it up. If nobody takes it within 4 s, Andread goes to eat it.
- **Pause:** Enter opens the pause menu (see below).
- **Test shortcuts (debug builds only, in the gym):** 1 = take a strong punch · 2 = perfect parry · 3 = regular block ·
  4 = failed parry · 5 = counter-attack · 6 = special · 7 = super · 8 = eat · 9 = enemy defeated · 0 = complete section ·
  − = change mode · = = reset the HUD.

Tip: with **Debug → Visible Collision Shapes** you can see the floor, the feet, the hurtbox (blue) and the hitbox (red, only on active frames).

## Fighters

Both use the same script, `scripts/personagens/lutador.gd` (`class_name Lutador`, "Fighter"). Each one is a scene:
`scenes/personagens/akemi_sato.tscn` and `scenes/personagens/davi_silva.tscn`, with its own SpriteFrames and attacks (`resources/ataques/`).
An empty attack in the Inspector = the fighter does not have that attack.

- The gym (`scripts/main/academia.gd`) replaces the Akemi in the scene with the fighter chosen on the select screen (`CENAS_LUTADORES`).
  Running the gym scene directly (F6) shows Akemi.
- **Stats sheet (`ficha`):** each fighter reads POWER, SPEED, DEFENSE, GRAPPLING and TECHNIQUE from `assets/ui/fighters.json`.
  Akemi is the reference (multipliers 1.0); the others scale damage, speed, damage taken, throw damage and the parry window from her.
- **Alternating punch (Davi):** with `Ataque Soco 2` filled in, pressing **O** again — or holding **O** — alternates
  **left jab** (`davi_jab.tres`) and **right cross** (`davi_direto.tres`). After a pause longer than
  `Janela Alternar Soco` (0.45 s), it starts over with the jab. `Segurar Repete Soco` turns repeat-on-hold on/off.
- Davi's frames: `ferramentas/processar_davi.gd` (originals in `ferramentas/originais/davi/`, touch-ups in `ferramentas/retoques/davi/`).
  Canvas 232x278, feet at (116, 270), Sprite offset (0, -131). The `davi_soco_c` sheet (long cross) became the `power_cross` animation, not used yet.
- Davi's reactions, grab, block poses and left kick: `ferramentas/processar_davi_reacoes.gd` — run it **after** `processar_davi.gd`.
  It supports sheets with several rows (`fileiras`) and removing a red fringe around the drawing (`franja_vermelha`).

## State machine (`scripts/personagens/lutador.gd`)

`IDLE · WALK · COMBAT_IDLE · JUMP · PUNCH · KICK · FLYING_PUNCH · FLYING_KICK · LANDING · BLOCK · HURT · GRAB · GRAB_HOLD · GRAB_END · THROW · AGARRADA (grabbed) · CAIDA (knocked down) · LEVANTANDO (getting up)`

- Every change goes through `_mudar_estado()`; the `estado_mudou` signal reports it (useful for sounds and debugging).
- **Input buffer** (`buffer_entrada`, 0.12 s): an attack/jump pressed slightly early is kept.
- Ground attack: stops, locks the facing; when it ends it goes back to `COMBAT_IDLE` or `WALK`. Mashing the button does not restart the attack.
- **Jump**: `position` is the point on the floor (collision, Y-sort, perspective); `altura` (height) is visual only. The shadow stays on the floor.
  Tune `altura_pulo`, `tempo_no_ar`, `controle_aereo`, `agachamento_pulo`. No double jump.
  The aerial sheets already had the rise drawn in; the processor anchors those frames by the belt (hips), so the height comes only from code.
- **Combat mode**: any attack turns it on; standing still uses `combat_idle`. After `tempo_sair_combate` (5 s) without attacking, on the ground, it goes back to `idle`.
- **Getting up:** with more than `energia_levantar_forte` (50%) health the fighter gets up strong, otherwise tired.

## Combat structure

- `scripts/combate/dados_ataque.gd` (`DadosAtaque`, "attack data"): one `.tres` per attack in `resources/ataques/` —
  animation, active frames, hitbox area, depth reach, damage, knockback, hitstop, cancel frame (combos), sounds.
- `scripts/combate/hitbox.gd` (`Hitbox`): only on during active frames, hits each target once per attack and ignores anyone on a different depth lane.
- `scripts/combate/hurtbox.gd` (`Hurtbox`): emits `golpe_recebido` (hit received); the owner decides damage, reaction, counter-attack. `vulneravel = false` = invincible.
- `scripts/combate/regras_combate.gd` (`RegrasCombate`, "combat rules") and `estado_combate.gd` (`EstadoCombate`, "combat state"): HP, parry, KI, score, combo and timer numbers and logic, observed by the HUD.
- Physics layers: 1 world · 2 player hitbox · 3 player hurtbox · 4 enemy hitbox · 5 enemy hurtbox.
- Hitstop: `aplicar_hitstop()` is called when the hitbox connects. Signals `ataque_iniciado`, `golpe_acertou`, `aterrissou` for sounds/effects.

## Enemy: Andread (`scripts/inimigos/inimigo.gd`)

- Lines up on the player's depth lane and stops at fighting distance. Attacks with punch, jab, kick, front kick and the jab → punch combo;
  jumps in with a flying kick or punch from mid range; grabs and throws (especially a player who just stays in guard) and laughs when the player loses.
- AI (`Inteligência` group in the Inspector): punishes an attack that just missed near him, steps back, anti-airs jumps, blocks a repeated pattern and varies his attacks.
- **Food:** if the player leaves food on the floor for `tempo_para_inimigo` (4 s) and he is hurt, he walks over and eats it (+25% of his max health). `busca_comida` turns it off.

## Food: coxinha (`scripts/cenario/item_comida.gd`)

- The crate (`caixa_quebravel.gd`) drops `item_dentro` (`scenes/itens/coxinha.tscn`) when it breaks. The coxinha hops out, lands and glows (pulse, halo and sparkles).
- The player eats it by pressing punch on top of it (`Lutador._pegar_comida`); every character plays `assets/audio/cenario/comer.mp3` when eating.
- Sprite made by `ferramentas/processar_coxinha.gd` from `ferramentas/originais/cenario/coxinha.png`.

## Soundtrack (`scripts/audio/trilha_sonora.gd`)

| Scene | Music | Rain |
|---|---|---|
| Main menu, character select | First Step (keeps playing between the two) | yes |
| Story | First Step (1), with crossfade | yes |
| Gym | Golden Hour Dojo, then Sunlit Dojo | no |

- Music at −13 dB and rain at −9 dB (`volume_musica_db`, `volume_chuva_db`), so they don't compete with hits and voices; 1.2 s crossfade.
- The story plays a low radio transmission (`assets/audio/ambiente/radio_transmissao.wav`, −18 dB) when the "radio transmission" line appears.
- Voices: fight shouts (`vozes_golpe`) play only sometimes and never the same one twice in a row; `voz_derrota` (defeat shout) plays on a bus with echo (`VozEco`).

## Tests

Run from the project folder with the Godot console executable:

```
Godot_console.exe --headless --path . -s "<absolute path>/ferramentas/testar_luta_andread.gd"
Godot_console.exe --headless --path . -s "<absolute path>/ferramentas/testar_hud.gd"
Godot_console.exe --headless --path . -s "<absolute path>/ferramentas/testar_contra_provocacao.gd"
```

`testar_luta_andread.gd` covers the fight, the AI, the stats sheet, Davi, the food, the voices, Davi's block poses and alternating kick.
Each timed step waits for Andread to be idle first and presses block by the time left until the hit, so the test gives the same result every run (24 of 24 clean).
`testar_contra_provocacao.gd` covers the counter attack (perfect parry + KI, punch or kick choice, default strike) and the taunts (KI cost, two random taunts, enemy anger).

## Demos (watch only)

Open straight in the gym and play by themselves in a loop; close the window to stop:

```
Godot.exe --path . -s res://ferramentas/demo_tudo.gd      # counters and taunts, Akemi and Davi
Godot.exe --path . -s res://ferramentas/demo_counter.gd   # counters only
Godot.exe --path . -s res://ferramentas/demo_taunt.gd     # taunts only
```

## Backup

`backups/2026-12-05_antes_combate/` has the scripts, scenes, sprites and `project.godot` from before this stage (Godot ignores the folder).
The original sheets live in `ferramentas/originais/` as `akemi_*.png/webp`.

## Assets processing

- **Background:** the original was 1672x941. It was reduced to 960x540, the internal resolution, and fills the whole screen.
- **Akemi:** the original PNG **had no real transparency**. The checkerboard background was painted into the image. The script `processar_recursos.py`:
  - removed the checkerboard, including the holes in the hair and between the arm and the body;
  - cleaned the light fringe on the outline;
  - cropped the character;
  - reduced her to 220 px tall;
  - made the alpha binary, with hard pixel-art edges.

## Inspector settings

Select **AkemiSato**:

| Property | What it does |
|---|---|
| Velocidade Movimento (movement speed) | Pixels per second |
| Fator Profundidade (depth factor) | Relative vertical speed (default 0.7, beat 'em up style) |
| Aceleracao (acceleration) | How quickly it starts/stops (higher = snappier) |
| Passos Por Segundo / Altura Passo / Inclinacao Passo | Procedural bob used while there is no `walk` animation |
| Respiracao (breathing) | Slight up-and-down while standing (0 turns it off) |
| Velocidade Anim Idle / Walk | Multiplier for the animations' FPS |
| Sprite Olha Para Direita (sprite faces right) | On, because the original Akemi faces right |

On the **Sombra** (shadow) node: `Tamanho` (size, default 104x20), `Cor` (color) and `Pixelado` (pixelated).

## Floor limits

The `Piso/LimitesPiso` node outlines the walkable floor:
- the base of the back wall;
- the front of the ring (slanted, following the perspective of the ring skirt: y≈353 at the corner post to y≈323 at the right end);
- the front of the lockers;
- the two front benches.

To adjust it, open `academia.tscn`, select the node and drag the polygon points. Collision is only on the feet (a 56x10 rectangle), so the body can overlap the wall, as it should in perspective.

## Foreground benches (overlap)

- `academia.png` is the background **without** the benches; the benches are in `academia_bancos.png` (transparent).
- Each bench is a `StaticBody2D` inside `Mundo` (which has Y-sort). The node's Y position is the "depth line":
  Akemi's feet above it → bench drawn in front; below → she is in front.
- Each bench's `Colisao` is the area it takes up on the floor, so you can't walk through it, only behind or in front.
- For a new foreground object: copy a bench, change the Sprite's `region_rect` and adjust the node's Y + polygon.

## Sprites and perspective

- `idle_0..7.png` (7 FPS) comes from `ferramentas/originais/akemi_*_sheet.webp`. `walk_0..7.png` (10 FPS) is built by
  `ferramentas/montar_walk_akemi.gd` from `ferramentas/originais/akemi_walk_8_linha.webp`, in the right cycle order
  (contact, down, passing, reach — twice, once per leg): frames 1 2 3 4 | 5 6 7 4.
  To change the order, edit `ORDEM` in that script and run it before `processar_sprites`. Stride: `passada_ciclo = 185`.
- The PNGs are
  processed by `ferramentas/processar_sprites.gd` (runs inside Godot itself, no Python):
  `Godot_console.exe --headless --path . -s "<absolute path>/ferramentas/processar_sprites.gd"`.
  Every frame of every animation sits on a 240x236 canvas with the feet at pixel (120, 228); Sprite offset = (0, -110).
  Scales: idle/walk ≈0.60 (220 px), run 0.672, 192x224 combat sheets 1.30 (guard ≈202 px).
- **Manual touch-ups** (e.g. removing a white pixel): edit the PNG directly in `assets/characters/akemi/`.
  When reprocessing, hand-edited frames are detected (MD5 log in `ferramentas/retoques/_gerados.json`),
  copied to `ferramentas/retoques/` and kept. A file in `retoques/` always wins over the generated one;
  delete it to go back to the automatic one. Details in `ferramentas/retoques/HOW_TO_USE.txt`.
- **Perspective** (group in the AkemiSato Inspector): the drawing and the shadow go from `Escala Fundo` (back scale, 0.60, at `Y Fundo` 318)
  to `Escala Frente` (front scale, 1.08, at `Y Frente` 536). The feet collision does not change.

## Pause menu (in a stage)

- **Enter** opens it: the stage freezes (`get_tree().paused`) and the screen turns grayscale (screen shader in `scripts/ui/menu_pausa.gd`).
- **↑/↓** navigate (wrapping around), **Enter** confirms, **Esc** returns to the game.
- **RESUME** continues · **SAVE GAME** writes `user://savegame.json` (fighter, stage, position) and shows "GAME SAVED" · **EXIT GAME** goes back to the main menu.
- Art: `assets/ui/pausa/pause_resume|save|exit.png` (one image per selected option; originals in `ferramentas/originais/ui_pausa/`).
- No screen loads the save yet: `Jogo.carregar_jogo()` already returns the data for a future CONTINUE.

## Punching bag (`Mundo/SacoPancada`)

- `scripts/cenario/saco_pancada.gd` (StaticBody2D in the Y-sort): you can walk **behind** and **in front of** the bag;
  its collision is a strip on the floor (30x10), like the feet. The origin is 6 px behind the floor point, so whoever is beside it hitting is drawn in front.
- **Hits:** the `Hurtbox` (layer `hurtbox_inimigo`) takes punches and kicks; the bag swings **away from whoever hit it**
  (`graus_por_dano`, between `graus_minimo` and `graus_maximo`).
- **Bumping:** walking into the bag swings it a little (`graus_andando`), running swings it more (`graus_correndo`).
  The `Lutador` notifies any object with an `esbarrar()` (bump) method that it runs into.
- **Swing:** `Balanco` (`scripts/cenario/balanco.gd`) always swings slightly (`amplitude_graus`, `periodo`) and adds up
  the pushes, which fade out (`periodo_golpe`, `amortecimento`).
- Art: `assets/backgrounds/academia_saco_pendurado.png`, made by `ferramentas/montar_saco.gd` from the original bag
  (`ferramentas/originais/cenario/academia_saco.webp`): 15% bigger and with the chain stretched up to the ceiling.

## Platforms (climbing the right bench)

- `scripts/cenario/plataforma.gd`: a `StaticBody2D` with this script becomes a platform (group `plataformas`).
  On the ground it blocks; **jumping** above `altura_topo` (top height; right bench: 59) you can pass over it and land.
- The area you can stand on is the polygon of the `Colisao` child (or `area_topo`, if set).
- On top: walk, jump, attack; stepping off the edge, you fall. The shadow sits on the platform's top.
- Landing help: coming down over the bench, the character does not leave its area until landing (the top is narrow).
- In `Lutador`: `piso` = height of the ground under the feet (0 on the floor); the jump impulse happens only once (`_decolou`).
- The breakable crate is also a platform: once broken it stops being one and whoever is on top falls.
