# Dead Frequency

## ▶ Jogar / Play

Por enquanto não há executável para baixar: o jogo roda pelo Godot (veja **Editing the project** abaixo).

*No downloadable build for now: run it from Godot (see below).*

---

**Dead Frequency** is a 2D beat 'em up game set in Brazil, currently in development with **Godot 4** (GDScript).

Fighters from different martial arts traditions walk, run, jump, punch and kick their way through Brazilian locations, starting with a martial arts gym.

## Author

- **Name:** Davi da Silva Pinto
- **Location:** São Luís, Maranhão, Brazil
- **Born:** July 22, 1982

## About the game

- **Genre:** Beat 'em up (side-scrolling brawler)
- **Setting:** Brazil
- **Engine:** Godot 4.7 (Compatibility renderer)
- **Status:** Early prototype / demo

### Fighters

| Fighter | Style |
|---|---|
| Davi Silva | Muay Thai |
| Akemi Sato | Kyokushin Karate |
| Jorge Nascimento | Capoeira |
| Valentina Costa | MMA / Vale Tudo |

Davi Silva and Akemi Sato are playable in the current demo, against the enemy **Andread** in the gym.

### Current features

- Main menu, character select and story intro screens
- Player movement with depth (beat 'em up style), running, jumping and perspective scaling
- Ground and aerial attacks (punch, kick, flying punch, flying kick)
- Combat system ready for enemies: hitboxes, hurtboxes, per-attack data, hitstop and input buffer

### Controls / Comandos

#### In the fight / Na luta

| Action / Ação | Keys / Teclas | What it does / O que faz |
|---|---|---|
| Move / Mover | WASD or arrow keys / setas | Walk in all directions, including depth (up/down) · anda em todas as direções, inclusive para o fundo e para a frente |
| Run / Correr | Double-tap ← or → and hold / toque duplo e segure | Runs while the key is held · corre enquanto segurar |
| Jump / Pular | Space / Espaço | Jumps; you can land on top of benches and crates · pula; dá para subir no banco e na caixa |
| Punch / Soco | **O** | Press again (or hold) to alternate left and right punches · apertar de novo (ou segurar) alterna soco de esquerda e de direita |
| Kick / Chute | **P** | Press again to alternate right and left leg · apertar de novo alterna perna direita e esquerda |
| Flying punch / Soco voador | **O** in the air / no ar | One per jump · um por pulo (Space + O almost together also works / quase juntos também vale) |
| Flying kick / Chute voador | **P** in the air / no ar | One per jump · um por pulo (Space + P) |
| Block / Defesa | Hold **I** / segure **I** | Blocks hits from the front; Davi changes his guard to match punch or kick · defende golpes de frente; o Davi muda a defesa conforme o soco ou o chute |
| Perfect parry / Parry perfeito | Press **I** right as the hit arrives / na hora que o golpe chega | Fills the parry bar faster and gives KI and points · enche mais a barra de parry e dá KI e pontos |
| Grab / Agarrar | **U** close to the enemy / perto do inimigo | Holds the enemy for up to 1.6 s · segura o inimigo por até 1,6 s |
| Throw / Arremesso | **O** while holding / segurando | Slams the enemy to the ground · derruba o inimigo no chão |
| Pick up food / Pegar comida | **O** standing on it / em cima dela | Eats the coxinha (+25 HP). Leave it too long and the enemy eats it · come a coxinha (+25 HP); se demorar, o inimigo come |
| Pause / Pausa | **Enter** | Opens the pause menu (Resume, Save Game, Exit Game) · abre o menu de pausa |

#### Menus

| Action / Ação | Keys / Teclas |
|---|---|
| Choose option / Escolher opção | ↑ ↓ (main menu, pause) · ← → (character select) — also WASD |
| Confirm / Confirmar | Enter |
| Back / Voltar | Esc (character select, story, pause) |
| Story / História | Enter shows all the text, Enter again goes on · Enter mostra o texto todo, Enter de novo avança |

## Project structure

| Folder | Contents |
|---|---|
| `Dead_Frequency _ teste 2/DeadFrequency/` | Godot project (open `project.godot`) |
| `AUDIO/` | Music and sound |
| `CHARACTER/` | Character art |
| `STAGE/` | Stage / background art |

## Editing the project (developers only)

To play or edit the source:

1. Install [Godot 4.7](https://godotengine.org/).
2. In Godot, choose **Import** and select `Dead_Frequency _ teste 2/DeadFrequency/project.godot`.
3. Press **F5** to play.

---

© Davi da Silva Pinto. All rights reserved.
