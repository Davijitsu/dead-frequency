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

Davi Silva and Akemi Sato are playable in the current demo (Davi alternates jab and cross when punch is pressed repeatedly or held).

### Current features

- Main menu, character select and story intro screens
- Player movement with depth (beat 'em up style), running, jumping and perspective scaling
- Ground and aerial attacks (punch, kick, flying punch, flying kick)
- Combat system ready for enemies: hitboxes, hurtboxes, per-attack data, hitstop and input buffer

### Controls

| Action | Keys |
|---|---|
| Move | WASD / Arrow keys |
| Run | Double-tap and hold ← or → |
| Jump | Space |
| Punch | O |
| Kick | P |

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
