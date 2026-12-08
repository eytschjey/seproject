# SEProject: A 3D Logic Puzzle Adventure

A first-person / third-person 3D puzzle-adventure game built with **Godot 4**, where classical theoretical computer science logic riddles are brought to life through interactive physical environments.

---

## 🚦 Current Project Status

- [x] **Project Foundation:** Godot 4 configured with Forward+ rendering, Jolt 3D Physics, and standard input map bindings (WASD, Space, Interact, Reset, Journal).
- [x] **Design & Source Extraction:** All 21 logic riddles extracted from course notes ([`story/logical_riddles.md`](story/logical_riddles.md)), full progression mapped ([`story/level_progression.md`](story/level_progression.md)), and formal requirements, agile user stories, and prioritized product backlog defined ([`docs/requirements.md`](docs/requirements.md), [`docs/user_stories.md`](docs/user_stories.md), [`docs/backlog.md`](docs/backlog.md)).
- [x] **Level 1 Logic Engine:** Headless state machine ([`scripts/logic/RiverCrossingLogic.gd`](scripts/logic/RiverCrossingLogic.gd)) verifying state constraints, transitions, and BFS pathfinding solver (46 automated assertions passing).
- [x] **Level 1 3D Prototype:** Functional 3D greybox scene ([`scenes/levels/Level01_Tutorial.tscn`](scenes/levels/Level01_Tutorial.tscn)) with one-click 3D object interaction (clicking Wolf, Goat, Cabbage, or Raft directly to load, swap, unload, or row with hover scale & cursor feedback), subtle Moss & Slate HUD theme, Auto-Solve debug button, dynamic lighting, smooth item hops, and raft movement tweening.
- [x] **Integration Testing:** Headless UI test ([`tests/TestLevel01Scene.gd`](tests/TestLevel01Scene.gd)) simulating complete 7-step solution sequence via direct 3D object clicks and automated solver execution.
- [x] **Level 2 (Hall of Nine Portals):** Headless logic ([`NinePortalsLogic.gd`](scripts/logic/NinePortalsLogic.gd)) with randomized layout and matching dynamic door inscriptions on start and reset, 30 unit assertions ([`TestNinePortals.gd`](tests/TestNinePortals.gd)), 3D scene ([`Level02_NinePortals.tscn`](scenes/levels/Level02_NinePortals.tscn)) with direct 3D door click selection, toggleable **First-Person Exploration Mode** (`[V]` + `Interactable3D` `[E]` plaque inspection synced with the Logic Journal), subtle Warm Stone & Antique Brass HUD theme, Auto-Solve debug button, and integration test ([`TestLevel02Scene.gd`](tests/TestLevel02Scene.gd), 31 checks).
- [x] **Level 3 (Sun Courtyard):** Headless logic ([`QueensLogic.gd`](scripts/logic/QueensLogic.gd), 29 assertions in [`TestQueens.gd`](tests/TestQueens.gd)), 3D board scene ([`Level03_SunCourtyard.tscn`](scenes/levels/Level03_SunCourtyard.tscn)) with subtle Sandstone & Warm Umber HUD theme, Auto-Solve debug button, and [`TestLevel03Scene.gd`](tests/TestLevel03Scene.gd).
- [x] **Level 4 (Knight's Chasm):** Headless logic ([`KnightsTourLogic.gd`](scripts/logic/KnightsTourLogic.gd), 26 assertions in [`TestKnightsTour.gd`](tests/TestKnightsTour.gd)), 3D lava cavern scene ([`Level04_KnightsChasm.tscn`](scenes/levels/Level04_KnightsChasm.tscn)) with non-overlapping Charcoal-Slate & Muted Steel-Blue HUD styling against the black & orange lava background, Auto-Solve debug button, and [`TestLevel04Scene.gd`](tests/TestLevel04Scene.gd).
- [x] **Level 5 (Dreadbury Manor):** Headless first-order logic model checker ([`DreadburyLogic.gd`](scripts/logic/DreadburyLogic.gd), 62 assertions in [`TestDreadbury.gd`](tests/TestDreadbury.gd)) supporting 3 randomized, uniquely deducible outcomes (Aunt Agatha, The Butler, or Charles) with dynamic clues, contradiction proofs, and outcome-specific endings; 3D Victorian manor scene ([`Level05_DreadburyManor.tscn`](scenes/levels/Level05_DreadburyManor.tscn)) with subtle Dusk-Plum & Muted Pewter HUD theme, Auto-Solve debug button, and [`TestLevel05Scene.gd`](tests/TestLevel05Scene.gd).
- [x] **Level 6 (The Cat Sanctuary):** 3D model showcase scene ([`Level06_Cat.tscn`](scenes/levels/Level06_Cat.tscn)) presenting the imported [`cat.glb`](assets/models/characters/cat.glb) asset and prefab ([`Cat.tscn`](scenes/props/Cat.tscn)) with turntable spin, skeletal animation playback, 3D mouse picking, subtle Warm Taupe & Dusty Rose HUD theme, and [`TestLevel06Scene.gd`](tests/TestLevel06Scene.gd).
- [x] **Main Menu & Persistent Progress:** Level select screen ([`MainMenu.tscn`](scenes/ui/MainMenu.tscn), startup scene) with subtle Slate-Indigo styling, muted per-level accent borders, Levels 1–6, Bonus Chamber, and Level 8 unlocked, persistent completion tracking ([`ProgressStore.gd`](scripts/logic/ProgressStore.gd) via `user://save.cfg`, `✓` badges, progress counter, `Reset Progress`, verified in [`TestProgressStore.gd`](tests/TestProgressStore.gd)), and a `< Menu` button in each level.
- [x] **In-Game Logic Journal & Deduction Matrix:** Headless [`JournalState.gd`](scripts/logic/JournalState.gd) + toggleable overlay ([`Journal.tscn`](scenes/ui/Journal.tscn) via `[J]`/`[Tab]` or HUD button) automatically logging discovered door inscriptions in Level 2 (with a 9×4 deduction matrix) and clues/FOL formulas in Level 5 (with a 3×4 suspect matrix), verified by [`TestJournal.gd`](tests/TestJournal.gd) (53 checks).
- [x] **First-Person 3D Player Controller:** Reusable [`Player.tscn`](scenes/player/Player.tscn), [`PlayerController.gd`](scripts/player/PlayerController.gd) (WASD, Sprint, Jump, mouse look with `Esc` toggle, centered `RayCast3D` & `[E]` prompt HUD), and [`Interactable3D.gd`](scripts/core/Interactable3D.gd), verified by [`TestPlayerController.gd`](tests/TestPlayerController.gd) (21 checks).
- [x] **Bonus Chamber (The Midnight Bridge):** Headless Bridge & Torch state machine, undo, and Dijkstra optimal 15-minute solver ([`MidnightBridgeLogic.gd`](scripts/logic/MidnightBridgeLogic.gd), 45 assertions in [`TestMidnightBridge.gd`](tests/TestMidnightBridge.gd)), playable 3D midnight ravine scene ([`Level07_MidnightBridge.tscn`](scenes/levels/Level07_MidnightBridge.tscn)) with 3D picking, flickering shrinking torch light, 15:00 countdown, Auto-Solve debug button, Main Menu entry, and integration test ([`TestLevel07Scene.gd`](tests/TestLevel07Scene.gd), 17 checks).
- [x] **Level 8 (Einstein's Zebra Puzzle):** Headless solver ([`ZebraPuzzleLogic.gd`](scripts/logic/ZebraPuzzleLogic.gd)) enumerates the unique assignment satisfying all 14 clues. In the five-house 3D garden ([`Level08_ZebraPuzzle.tscn`](scenes/levels/Level08_ZebraPuzzle.tscn)), players click houses, residents, pets, drinks, and cigarette models to open contextual choice popups; models update to show chosen colors, flag shirts, pets, and drinks. Five distinct Kenney blocky characters serve as residents, and Cube Pets models represent dogs and foxes; the missing snail, horse, and zebra models remain greybox. Garden scenery uses reusable prefabs from Kenney's CC0 Nature Kit ([`assets/models/environment/kenney_nature_kit`](assets/models/environment/kenney_nature_kit)). [`TestZebraPuzzle.gd`](tests/TestZebraPuzzle.gd) and [`TestLevel08Scene.gd`](tests/TestLevel08Scene.gd) cover the solver and interaction flow.
- [x] **GitHub Actions CI Pipeline:** Automated workflow ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) and shared runner ([`scripts/ci/run_tests.sh`](scripts/ci/run_tests.sh)) executing all 20 headless test suites and validating all 12 scenes on every push and PR to `main`.
- [x] **Project Tracking & Workflow:** Open PBIs (`PBI-03`, `PBI-05`–`PBI-08`, `PBI-12`, `PBI-15`) tracked as GitHub Issues with standard priority/domain labels, and branch/PR development rules defined in [`AGENTS.md`](AGENTS.md).
- [ ] **Next Up:** 3D asset integration replacing CSG greyboxes with glTF models (`#3`, `#5`–`#8`), First-Person gameplay across remaining levels after 3D asset insertion (`#27`), and Audio & Atmosphere (`#12`).

---

## 📖 Premise

Rather than solving abstract logic puzzles on paper or through 2D menus, players explore a stylized 3D world where each chamber is built around a distinct mathematical puzzle from Prof. Dr. Karl Stroetmann's *Theoretical Computer Science: Logic & Puzzles*. Players manipulate the environment—pushing statues, navigating collapsing stone tiles, rowing rafts, and gathering detective evidence—to satisfy logical constraints and unlock passage to the next area.

---

## 🗺️ Level Progression & Riddle Mechanics

| Level | Puzzle Source | Setting | Core Gameplay Mechanic | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Level 1: The Ferryman's Crossing** | *Wolf, Goat & Cabbage* (Ch. 5, Ex. 19) | Misty Riverbank & Dock | **Tutorial & Raft Physics:** Transporting items one by one across a river, checking state constraints to prevent items from being eaten. | **Playable Prototype** |
| **Level 2: The Hall of Nine Portals** | *Smullyan’s Princess & Tiger* (Ch. 4, Ex. 13) | Palace Throne Corridor | **Propositional Deduction:** 9 doors with etched inscriptions. Avoid lethal tiger traps by reasoning about truth and deception. | **Playable Prototype** |
| **Level 3: The Sun Courtyard** | *The 8-Queens Problem* (Ch. 4, §4.8.1) | Romanesque Checkered Courtyard | **Spatial Placement & Optics:** Moving 8 queen statues that project light beams. Conflicting beams glow red until a non-attacking configuration is reached. | **Playable Prototype** |
| **Level 4: The Knight's Chasm** | *The Knight's Tour* (Ch. 5, §5.6.2) | Subterranean Lava Cavern | **Platforming & Pathfinding:** Leaping across an $8 \times 8$ grid of floating stone runes using only chess knight ($L$-shaped) moves; visited tiles crumble. | **Playable Prototype** |
| **Level 5: Dreadbury Manor** | *Who Killed Aunt Agatha?* (Ch. 6, §6.5.2) | Stormy Victorian Mansion | **Detective Investigation:** Interrogating suspects (Charles & the Butler), collecting written clues, and proving the truth at an accusation altar. | **Playable Prototype** |
| **Level 6: The Cat Sanctuary** | *3D Asset Exhibit & Demo* | Marble Gallery Pavilion | **3D Inspection & Interaction:** Turntable orbit, animation playback ('Take 001'), and direct 3D mouse petting. | **Playable Exhibit** |
| **Bonus: The Midnight Bridge** | *Bridge & Torch Problem* (Ch. 5, Ex. 25) | Dark Ravine Rope Bridge | **Resource & Time Management:** Guiding 4 characters of differing speeds across a swaying bridge before a 15-minute torch burns out. | **Playable Prototype** |
| **Level 8: Einstein's Zebra Puzzle** | *Zebra Puzzle* (Ch. 4, §4.8.2) | Five-house deduction garden | **Multi-category Deduction:** Match five categories to five houses from 14 clues. | **Playable Prototype** |

Full game design specifications and exact riddle texts are located in [`story/level_progression.md`](story/level_progression.md).

---

## 📁 Repository Structure

```text
seproject/
├── docs/                          # Software engineering specifications (German)
│   ├── requirements.md            # Functional & non-functional requirements (SRS) + traceability
│   ├── user_stories.md            # Agile user stories & Given/When/Then acceptance criteria
│   └── backlog.md                 # Prioritized product backlog, story points & sprint roadmap
│
├── story/                         # Game narrative, design docs & logic source material
│   ├── logic.pdf                  # "Theoretical Computer Science: Logic & Puzzles" (K. Stroetmann)
│   ├── logical_riddles.md         # Full catalog of 21 extracted logic puzzles & mathematical formulas
│   └── level_progression.md       # Detailed Game Design Document (GDD) with Godot 3D mechanics
│
├── assets/
│   └── models/
│       └── characters/
│           ├── cat.glb            # glTF 2.0 binary 3D model
│           └── cat_0.png          # PBR texture
│
├── scenes/
│   ├── player/
│   │   └── Player.tscn            # First-person CharacterBody3D with RayCast3D & prompt HUD
│   ├── ui/
│   │   ├── MainMenu.tscn          # Level select (startup scene)
│   │   └── Journal.tscn           # In-game Logic Journal overlay ([J]/[Tab])
│   ├── props/
│   │   └── Cat.tscn               # Reusable inherited prefab with collision picking
│   └── levels/
│       ├── Level01_Tutorial.tscn  # Playable 3D greybox scene for Level 1 
│       ├── Level02_NinePortals.tscn # Playable 3D greybox scene for Level 2
│       ├── Level03_SunCourtyard.tscn # Playable 3D greybox scene for Level 3
│       ├── Level04_KnightsChasm.tscn # Playable 3D greybox scene for Level 4
│       ├── Level05_DreadburyManor.tscn # Playable 3D greybox scene for Level 5
│       ├── Level06_Cat.tscn       # Playable 3D exhibit scene for Level 6
│       ├── Level07_MidnightBridge.tscn # Playable 3D bonus chamber (Bridge & Torch)
│       └── Level08_ZebraPuzzle.tscn # Playable Einstein Zebra deduction level
│
├── scripts/
│   ├── core/
│   │   ├── BackToMenuButton.gd    # "< Menu" HUD button
│   │   └── Interactable3D.gd      # Reusable 3D raycast interactable component
│   ├── player/
│   │   └── PlayerController.gd    # First-person movement, mouse look & interaction raycast
│   ├── ui/
│   │   ├── MainMenuController.gd  # Level select logic
│   │   └── JournalController.gd   # Logic Journal overlay controller
│   ├── levels/
│   │   ├── Level01Controller.gd   # 3D visuals & UI controller for Level 1
│   │   ├── Level02Controller.gd   # 3D visuals & UI controller for Level 2
│   │   ├── Level03Controller.gd   # 3D visuals & UI controller for Level 3
│   │   ├── Level04Controller.gd   # 3D visuals & UI controller for Level 4
│   │   ├── Level05Controller.gd   # 3D visuals & UI controller for Level 5
│   │   ├── Level06Controller.gd   # 3D visuals & UI controller for Level 6
│   │   ├── Level07Controller.gd   # 3D visuals, torch flicker & UI controller for Bonus Chamber
│   │   └── Level08ZebraController.gd # Clickable greybox models, choice popup & clue UI
│   └── logic/
│       ├── RiverCrossingLogic.gd  # Headless rules validator for Wolf, Goat & Cabbage
│       ├── NinePortalsLogic.gd    # Headless rules & solver for the Nine Portals
│       ├── QueensLogic.gd         # Headless rules & solver for 8-Queens
│       ├── KnightsTourLogic.gd    # Headless rules & solver for Knight's Tour
│       ├── DreadburyLogic.gd      # Headless first-order model checker for Dreadbury Manor
│       ├── JournalState.gd        # Headless data model for the In-Game Logic Journal
│       ├── MidnightBridgeLogic.gd # Headless Bridge & Torch rules & Dijkstra solver
│       ├── ProgressStore.gd       # Headless persistent progress store (user://save.cfg)
│       └── ZebraPuzzleLogic.gd    # Headless Einstein Zebra constraints & solver
│
├── tests/
│   ├── TestRiverCrossing.gd       # Unit tests for pure logic rules (46 assertions)
│   ├── TestLevel01Scene.gd        # Integration test for 3D UI & solution playback
│   ├── TestMainMenu.gd            # Menu lists levels, loads them, back button works
│   ├── TestLevel01Transition.gd   # Level 1 win auto-advances to Level 2
│   ├── TestNinePortals.gd         # Unit tests for Nine Portals logic (30 assertions)
│   ├── TestLevel02Scene.gd        # Integration test for Level 2 UI
│   ├── TestQueens.gd              # Unit tests for 8-Queens logic (29 assertions)
│   ├── TestLevel03Scene.gd        # Integration test for Level 3 UI
│   ├── TestKnightsTour.gd         # Unit tests for Knight's Tour logic (26 assertions)
│   ├── TestLevel04Scene.gd        # Integration test for Level 4 UI
│   ├── TestDreadbury.gd           # Unit tests for Dreadbury Manor logic (62 assertions)
│   ├── TestLevel05Scene.gd        # Integration test for Level 5 UI
│   ├── TestLevel06Scene.gd        # Integration test for Level 6 Cat Showcase UI
│   ├── TestJournal.gd             # Unit & integration tests for the Logic Journal & Matrix (53 checks)
│   ├── TestPlayerController.gd    # Unit & physics tests for Player.tscn & Interactable3D (21 checks)
│   ├── TestMidnightBridge.gd      # Unit tests for Midnight Bridge logic & solver (45 assertions)
│   ├── TestLevel07Scene.gd        # Integration test for Bonus Chamber 3D scene & torch (17 checks)
│   ├── TestProgressStore.gd       # Persistence & Main Menu progress UI tests
│   ├── TestZebraPuzzle.gd         # Zebra clue consistency, uniqueness & assignment tests
│   └── TestLevel08Scene.gd        # Level 8 model picking, choice popup & completion
│
├── project.godot                  # Godot 4.x project configuration & input maps
├── icon.svg                       # Default project icon
├── .editorconfig                  # Formatting configurations
├── .gitignore                     # Git ignore rules (.godot/, etc.)
├── AGENTS.md                      # Contributor & AI agent guidelines (architecture, Git & issues)
├── HANDOVER.md                    # Current state & prioritized handover notes
└── README.md                      # Project documentation & status
```

---

## ⚙️ Technical Specifications

* **Engine:** Godot Engine 4.x (Forward+ Renderer)
* **Physics Engine:** Jolt 3D Physics (`3d/physics_engine="Jolt Physics"`)
* **Aspect Ratio:** Canvas items stretch with expand mode (`canvas_items` / `expand`)
* **Architecture Pattern:** Decoupled Model-View-Controller:
  * **Model:** Pure GDScript classes validating puzzle rules and constraints (e.g. `RiverCrossingLogic.gd`).
  * **View / Controller:** 3D nodes (`MeshInstance3D`, `CSG`, `Tween`) and UI handling animations, user input, and feedback.
  * **3D Asset Pipeline:** glTF 2.0 (`.glb`) inherited scene prefabs (`scenes/props/`) preserving collision shapes and interaction markers.

---

## 🧪 Running Tests

You can run automated tests either directly in the Godot Editor or headlessly via terminal:

### Run All Tests & Scene Validations (CI Runner):
Both scripts automatically resolve the repository root, so they can be executed either from the repo root or directly inside `scripts/ci/`:
```bash
# Linux / macOS:
GODOT_BIN=godot ./scripts/ci/run_tests.sh
# or from scripts/ci/:
cd scripts/ci && ./run_tests.sh
```
```bat
REM Windows (cmd):
set GODOT_BIN=godot
scripts\ci\run_tests.bat
REM or directly inside scripts\ci\:
cd scripts\ci && run_tests.bat
```

### Pure Logic Unit Tests:
```bash
godot --headless -s res://tests/TestRiverCrossing.gd   # Level 1 (46 assertions)
godot --headless -s res://tests/TestNinePortals.gd     # Level 2 (30 assertions)
godot --headless -s res://tests/TestQueens.gd          # Level 3 (29 assertions)
godot --headless -s res://tests/TestKnightsTour.gd     # Level 4 (26 assertions)
godot --headless -s res://tests/TestDreadbury.gd       # Level 5 (62 assertions)
godot --headless -s res://tests/TestMidnightBridge.gd  # Bonus: Midnight Bridge (45 assertions)
godot --headless -s res://tests/TestZebraPuzzle.gd     # Level 8: Einstein's Zebra logic
```

### 3D Scene & UI Integration Tests:
```bash
godot --headless -s res://tests/TestLevel01Scene.gd      # Level 1 Full Playback
godot --headless -s res://tests/TestLevel01Transition.gd # Level 1 -> 2 Auto-Advance
godot --headless -s res://tests/TestLevel02Scene.gd      # Level 2 Doors, Banner & Auto-Solve
godot --headless -s res://tests/TestLevel03Scene.gd      # Level 3 UI & Auto-Solve
godot --headless -s res://tests/TestLevel04Scene.gd      # Level 4 UI & Auto-Solve
godot --headless -s res://tests/TestLevel05Scene.gd      # Level 5 UI & Auto-Solve
godot --headless -s res://tests/TestLevel06Scene.gd      # Level 6 Cat Showcase UI & Petting
godot --headless -s res://tests/TestLevel07Scene.gd      # Bonus: Midnight Bridge 3D Scene, Torch & Auto-Solve
godot --headless -s res://tests/TestLevel08Scene.gd      # Level 8: Zebra Puzzle assignment & completion
godot --headless -s res://tests/TestMainMenu.gd          # Level Select & Navigation
godot --headless -s res://tests/TestProgressStore.gd     # Save State & Main Menu Progress Display
godot --headless -s res://tests/TestJournal.gd           # Logic Journal Model, UI & Level 2/5 Integration
godot --headless -s res://tests/TestPlayerController.gd  # First-Person Player & Interactable3D Physics Tests
```

---

## 🚀 Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/eytschjey/seproject.git
   cd seproject
   ```
2. Open **Godot Engine 4.x** (v4.3+ recommended).
3. Click **Import**, navigate to this directory, and select `project.godot`.
4. Press **Play** ($\blacktriangleright$ or `F5`) to launch into the Main Menu and choose any unlocked level.
