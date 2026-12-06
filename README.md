# Dead Frequency

## ▶ Play

**Download the latest build:** https://github.com/Davijitsu/dead-frequency/releases/latest

**Last update:** December 6, 2026, 18:40 (Brasília time) — counter attack (choose punch or kick after a perfect parry) and taunts.

Download the `.zip` under *Assets*, extract it and open the `.exe` (Windows 64-bit). If Windows shows "Windows protected your PC", click **More info → Run anyway** (the game is not digitally signed yet).

---

**Dead Frequency** is a 2D beat 'em up game set in Brazil, currently in development with **Godot 4** (GDScript).

Fighters from different martial arts traditions walk, run, jump, punch, kick, block, parry, counter, taunt and grab their way through Brazilian locations, starting with a martial arts gym.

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

- Main menu, character select and story intro, with soundtrack, rain ambience and a radio transmission
- Player movement with depth (beat 'em up style), running, jumping and perspective scaling
- Ground and aerial attacks, alternating punches and kicks, blocking, perfect parry, grabs and throws
- Counter attack: a perfect parry with KI grabs the enemy's arm or leg, then you choose a counter punch or kick
- Taunts (two per fighter, picked at random) that make some enemies angry and open for a moment
- An enemy (Andread) with punches, kicks, jump attacks, grabs and an AI that punishes and reads patterns
- HUD with health, parry, KI, timer, score and combo; enemy health bar
- Breakable crate with a coxinha (Brazilian snack) inside that restores health
- Fighter stats from the character select screen (power, speed, defense, grappling, technique) applied in game

### Controls

#### In the fight

| Action | Keys | What it does |
|---|---|---|
| Move | WASD or arrow keys | Walk in all directions, including depth (up/down) |
| Run | Double-tap ← or → and hold | Runs while the key is held |
| Jump | Space | Jumps; you can land on top of benches and crates |
| Punch | **O** | Press again (or hold) to alternate left and right punches |
| Kick | **P** | Press again to alternate right and left leg |
| Flying punch | **O** in the air | One per jump (Space + O almost together also works) |
| Flying kick | **P** in the air | One per jump (Space + P) |
| Block | Hold **I** | Blocks hits from the front; Davi changes his guard to match a punch or a kick |
| Perfect parry | Press **I** right as the hit arrives | Fills the parry bar faster and gives KI and points |
| Counter attack | Perfect parry with **30 KI**, then **O** or **P** | Grabs the arm (punch) or the leg (kick), and you choose the strike: **O** for the counter punch, **P** for the counter kick. With no choice in 0.45 s, the strike comes out by itself. It knocks the enemy down. Without enough KI it is a normal perfect parry |
| Taunt | **Y** (costs **15 KI**) | Calls the enemy out with one of two taunts, picked at random. Some enemies get angry and stay nervous for a moment: they cannot attack or block. You are open while taunting |
| Grab | **U** close to the enemy | Holds the enemy for up to 1.6 s |
| Throw | **O** while holding | Slams the enemy to the ground |
| Pick up food | **O** standing on it | Eats the coxinha (+25 HP). Leave it too long and the enemy eats it |
| Pause | **Enter** | Opens the pause menu (Resume, Save Game, Exit Game) |

#### Menus

| Action | Keys |
|---|---|
| Choose option | ↑ ↓ (main menu, pause) · ← → (character select) — WASD also works |
| Confirm | Enter |
| Back | Esc (character select, story, pause) |
| Story | Enter shows all the text, Enter again continues |

## Project structure

| Folder | Contents |
|---|---|
| `Dead_Frequency _ teste 2/DeadFrequency/` | Godot project (open `project.godot`); technical notes in its `README.md` |
| `AUDIO/` | Music and sound |
| `CHARACTER/` | Character art |
| `HUD/` | HUD art package and notes |
| `STAGE/` | Stage / background art |

## Editing the project (developers only)

To play or edit the source:

1. Install [Godot 4.7](https://godotengine.org/).
2. In Godot, choose **Import** and select `Dead_Frequency _ teste 2/DeadFrequency/project.godot`.
3. Press **F5** to play.

---

© Davi da Silva Pinto. All rights reserved.
