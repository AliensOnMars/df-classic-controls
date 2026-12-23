# Labors and Dwarf Therapist

## Labors: why everyone does everything, and the classic alternative

In this version of the game a labor is not something a dwarf has or lacks:
labors are handed out by work details, and **any labor that no work detail
restricts is done by every adult**. A new fort's details only restrict a
handful (miners, woodcutters, hunters, fisherdwarves, engravers); carpentry,
masonry, smelting, brewing and some forty others are in no detail at all. So
every dwarf really is set to do them, which is exactly what Dwarf Therapist
shows. It is the game's default, not something Therapist or this project
did.

Three ways to narrow it:

- The game's own: add a work detail for a labor, set it to "Only selected do
  this" and tick the dwarves (Labor tab, `a`, `N`, `2`, `e`).
- DFHack's labor automation: `M` on the work details page steps through
  off / legacy (autolabor) / modern (labormanager) / monitor. Autolabor keeps
  re-assigning labors by skill and by what work is waiting; anything set by
  hand is overwritten while it runs.
- Classic labors, in this project: labors per dwarf as they were in 0.47.05,
  with the old labor menu (`v` `p` `l`) to set them.

Classic labors are switched on with `c` on the Labor tab's work details page
(`y`, `c`), or by pressing `l` once more on a dwarf's work details (`v` `p`
`l`). The work details are set aside (the same switch as Therapist's "Allow
labor changes"), and you choose what everyone starts with:

- **What they do now**: nobody's labors change. This is the one for a fort
  whose work details already are as you want them, down to one detail for
  every labor. The command is `classic-labors keep`.
- **Their skills**: each adult is given exactly two things, below. The
  command is `classic-labors on`.

From then on each dwarf has its own labors:

- `v` `p` `l` on a dwarf is the labor menu of 0.47.05, with its groups and
  their labors in the old order. `Enter` opens a group or switches a labor,
  `Shift+Enter` a whole group, `v` goes to the next dwarf with the menu still
  open. The keys are in [keys.md](keys.md). New is the dwarf's skill beside
  each labor. What differs from 0.47.05 is what the game itself has changed:
  architecture and alchemy no longer exist, stone detailing has become stone
  carving, stonecutting and stone engraving, and construction removal is not
  a labor of its own any more.
- Mining, wood cutting and hunting switch one another off, as before. The
  dwarf puts one tool down and fetches the other by itself.
- Your settings are kept in the fort's save. Editing a work detail does not
  touch them. (Without classic labors one tick on any work detail gives every
  dwarf in the fort its labors anew.)
- Dwarf Therapist, where it knows the game's version, shows and changes the
  same labors.

What "their skills" gives:

- The core labors, on for everyone because they need no skill: stone, wood,
  item, furniture, food, refuse, water, trade good and animal hauling,
  burial, push/haul vehicles, cleaning, lever operation, construction,
  construction removal, road building, recovering wounded and feed
  patients/prisoners. (Therapist's table has no "alchemy" labor in this
  version of the game.)
- Each skilled labor in which the dwarf is at least a novice, and no other.
  A labor nobody in the fort is a novice at therefore ends up with nobody:
  the command lists those, and they are yours to hand out in the menu. In a
  new seven-dwarf fort that is most of them (50 of 65).
- Mining, woodcutting and hunting need a tool and exclude one another, so a
  dwarf skilled in more than one gets the one it is best at. Hunting goes by
  the ambusher skill, as in Therapist, not by weapon skills.
- A dwarf holding a hospital post (chief medical dwarf, doctor,
  diagnostician, surgeon, bone doctor) keeps its medical labors as they are,
  skilled or not.

And whichever start you chose:

- A newcomer, or a child coming of age, gets these skill defaults once, on
  arrival. After that its labors too are changed only by you.
- `classic-labors preview` shows what starting from skills (or `apply`) would
  change, labor by labor, without changing anything. `classic-labors apply`
  gives everyone the skill defaults again.
- The setting is kept in the fort's save, and the overlay puts the switch
  back each time the fort is loaded (the game forgets it), so Therapist's
  box does not need ticking every session.
- `c` again (or `classic-labors off`) hands labors back to the work details,
  at once and for everyone. What you had set for each dwarf is then gone.
- While it is on, the Labor tab's key list says "details set aside": ticking
  dwarves in work details has no effect then. It will not switch on while
  DFHack's labor automation is running, and stands aside if that is started.

Tested in 53.18, on the free version's Linux and Windows builds, with key
presses: every group and labor of the menu, on a new fort of seven and on a
fort of 80 with children, visitors and animals. Labors set by hand held
through days of play, an edited work detail, a wave of ten migrants (each got
the defaults once) and saving and loading. A dwarf given mining fetched a
pick and dug; moved on to wood cutting it changed the pick for an axe and
felled trees; one given hunting fetched a crossbow and a quiver, and put them
down when it was switched off. Of two tool labors a dwarf is equally good at,
"their skills" leaves on the one it had. A shorter round of the same on the
Steam version, with its graphics, in a fort of 19: both starts, the menu with
keys and mouse, a new miner taking a pick, and handing back.

## Dwarf Therapist

Dwarf Therapist (v42.1.21, the latest release when this was written) reads
the game's memory and needs a "memory layout" file for each build of the
game. It ships them up to 53.02, so against 53.17 or 53.18 it finds the game
and then stops with "Unidentified Game Version". DFHack can write the missing
file for whatever version is running, and with it Therapist connects and
reads the fort (names, squads, labors, skills checked against the test fort).

This project ships that file for 53.17 and 53.18 (the Steam release on
Windows), three ways:

- **A ready-to-run Therapist**: `DwarfTherapist-v42.1.21-win64-df53.18.zip`
  on the GitHub release is the official v42.1.21 with both layouts already in
  place. Unpack it anywhere and run `DwarfTherapist.exe`.
- **The layouts alone**, for a Therapist you already have: the `therapist`
  folder (in the repository, and in the installed mod's folder) holds
  `v0.53.17-steam_win64.ini` and `v0.53.18-steam_win64.ini`. Copy the one for
  your game into Therapist's `data\memory_layouts\windows` folder, or for both
  run, from a copy of the repository,
  `tools\update-therapist.ps1 -TherapistDir "<your Dwarf Therapist folder>" -Bundled`.
  The `therapist\README.md` there lists which game build each file is for.
- **A fresh one** for a game build not covered yet: after each game update,
  with the game running through DFHack and a fort loaded, run (from a copy of
  this repository)

      tools\update-therapist.ps1 -TherapistDir "<your Dwarf Therapist folder>"

  It runs DFHack's `devel/export-dt-ini` and moves the result into
  Therapist's `data\memory_layouts\windows` folder under the name Therapist
  expects (`v0.53.18-steam_win64.ini` for 53.18). Then start Therapist.
  `-GameDir` and `-DfhackRun` point it at a game installed somewhere other
  than Steam's default library. To ship it, add the file to `therapist\` and
  rebuild the bundle with `tools\build-therapist-bundle.ps1`.

- The layout only says where things are. If a game update changes what a
  structure means, Therapist itself needs a new release; a column that looks
  wrong after an update is the sign.
- Writing works too, tested on the test fort: with "Allow labor changes"
  ticked, a labor switched in the grid and "Commit" set that labor on the
  dwarf in the game, it was still set after the game ran on, and switching
  it back and committing cleared it again.
- "Allow labor changes" is what makes that stick. It tells the game to stop
  assigning labors from work details (`game.external_flag` becomes 1), for
  the current session only: tick it again each time a fort is loaded, or the
  game overwrites what Therapist set. Unticking it hands labors back to the
  work details. Therapist's own note says DFHack's `labormanager` must be
  off while it is used.
- Therapist's check for updates may fail ("TLS initialization failed" in its
  log), which does not affect anything else.
