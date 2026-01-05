# N-Back Trainer (Flutter)

A simple N-back working memory training app built with **Flutter** using the **MVVM** pattern.  
Supports **single** and **dual** N-back with both **visual** and **auditory** stimuli, a **1-minute timer**, and **persistent high score & settings**.

---

## Features

- 🧠 **Single & Dual N-Back**
  - Visual (grid position)
  - Auditory (spoken letters)
  - Dual mode (both at the same time)

- 🎮 **Game Logic**
  - Configurable **N** (e.g. 1-back, 2-back, 3-back…)
  - 3×3 (or larger) grid for visual stimuli
  - 1-minute round timer **or** manual end via “End Game” button
  - Score, correct, wrong counts
  - Persistent **high score**

- ⚙️ **Settings (MVVM)**
  - N-back level
  - Grid size
  - Number of events per round
  - Time between events
  - Number of letters used in audio mode
  - All settings saved with `SharedPreferences`


## Tech Stack

- Flutter (Dart)
- Provider (`ChangeNotifier`)
- SharedPreferences (local persistence)
- Dart `Timer` for game loop & countdown
- Text-to-speech (via `AudioService`)

---

##How to Play

1)Open the app and choose: Mode: visual, audio, or dual
:N-back level and other settings (grid size, interval, etc.)

2)Press Start Game.
A sequence of:
   Grid positions (visual)
   Spoken letters (audio)
will appear over time.

3)Press the Visual Match button when the current position matches the one N steps back.
  Press the Audio Match button when the current letter matches the one N steps back.

4)The round ends when:
The 1-minute timer reaches 0, or You press End Game.

5)Your score and high score are shown on the home screen.
