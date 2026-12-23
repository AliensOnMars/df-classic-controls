# Changelog

## 1.1.0 (2026-12-23)

- The labor menu of 0.47 is back, as a player asked: `v` `p` `l` on a dwarf,
  with the old groups, order and keys, and new beside each labor the dwarf's
  skill. It works in forts with classic labors switched on (`y`, then `c`),
  where it takes the place of the work details on a dwarf's Labor page. With
  them off, `v` `p` `l` offers to switch them on.
- Switching classic labors on can now leave everyone's labors as they are.
  Until now it always handed out new ones by skill, which is still the other
  choice.
- Fixed: a dwarf that classic labors gave mining did not fetch a pick, and so
  never dug. The same went for wood cutting and hunting.
- Switching classic labors off gives everyone the labors of the work details
  again at once, not only when a work detail is next changed.
- `v` (next) goes on from a creature whose panel was opened from the creatures
  list or with the mouse. It did nothing there, or went back to where the
  cursor had last been.
- `v` always opens on the page you last looked at. On a slow computer, or with
  a high frame limit, it often came up on the overview.
- `a` at a mason's or craftsdwarf's workshop works again after "Engrave
  memorial slab" was chosen with nobody to commemorate. The game's own "Add
  new task" gets stuck there, and took `a` with it.
- In ASCII, `Tab` and pressing a page's key again reach the sub-pages of a
  creature's panel. They did nothing there. The yellow arrow on its Labor page
  is on the selected row, not on the line under it.
- The key list says what `Enter` does on a creature's Labor page. On its
  Workshops and Locations pages that is taking the dwarf off the workshop, or
  out of the post, at once. Where nothing is assigned, the yellow arrow no
  longer lands in the middle of the game's sentence.

## 1.0.4 (2026-12-23)

- Fixed a crash, reported by a player, when adding a task to a workshop with
  the keys: `q` on a mason's workshop, `a`, `b` (blocks). On Linux this
  crashed the game at some workshops, and at all the others the task was
  added but the list stayed on the screen, no longer working. On Windows it
  did not show.
- The add-task list closes as soon as a task is added, as in 0.47: two beds
  are `a` `b` `a` `b`, or `a` `b` `a` `Enter`. It also closes when the task
  is clicked in the game's own list beside it.
- Dwarf Therapist: a memory layout for 53.18 (Steam, Windows), beside the one
  for 53.17 in the mod's `therapist` folder, and a ready-to-run Therapist
  v42.1.21 with both in place on the GitHub release.

## 1.0.3 (2026-12-22)

- Fixed a crash, reported by a player: `v` on the expedition leader, then `v`
  again (next). Going from anyone who holds a position (expedition leader,
  mayor, militia commander and so on) to an animal could crash the game, with
  the arrows in `v` and with `k` and `Enter` as well.
- The next creature's panel no longer opens with the last one's quote, or with
  its expel or naming box still up.

## 1.0.2 (2026-12-22)

Fixes for moving around the map with the game's default key bindings:

- `<` and `>` move one level per press. They moved two on the bare map, and
  holding either down ran through the levels far too fast everywhere.
- The arrows scroll the map again, and Shift+arrow scrolls it further. They
  did nothing unless they had been added to the game's camera keys by hand.
- The README says that digging and building need "Keyboard cursor enabled" in
  the game's settings, as the Workshop page already did.

Also:

- The Zones screen (`i`) shows its key list. It has been missing since 1.0.0,
  and so has the list of every zone but a bedroom, dining hall, office or
  tomb: an error drawing it also hid other DFHack overlays while the screen
  was open. The keys themselves worked.

## 1.0.1 (2026-11-21)

- The mod's author is shown as AliensOnMars, the Steam name, in the game's
  mod list. Nothing else changes.

## 1.0.0 (2026-11-19)

First release, for Dwarf Fortress 53.17 with DFHack 53.17-r1.

- The 0.47.05 top-level keys on the map, with a `?` main menu listing them.
- Designations (`d`): the old menu and letters, with priorities on `-` `=`,
  new designations replacing old ones, and the box marked on the map.
- Building (`b`): the old build menu and letters, a footprint and area
  preview at the keyboard cursor, keyboard material choice.
- Workshops: tasks on their old hotkeys, the add-task list remembering the
  last task, suspend, repeat, remove.
- Stockpiles (`p`): the old types, container limits, links, the full settings
  screen on keys, `x` to remove.
- Zones (`i`): every type, assignment, locations and their details, the name
  builder; zone keys whether the zone was opened with `q` or the mouse.
- Hauling (`h`): routes, stops placed at the cursor, minecart assignment,
  departure conditions, stockpile links and the items a stop loads.
- Military: squads, positions, orders (move, kill, patrol, burrows,
  training), schedules and routines, equipment and uniforms.
- The info window: every tab on keys, with the map's letters switching tabs;
  work orders (the old manager) with conditions and details, nobles, tasks,
  places, labor (work details, standing orders, chores, kitchen, stone),
  objects, justice.
- Creature sheets: the old `v` keys for every page.
- Trade and moving goods to the depot.
- Announcements and a combat reports screen (`r`) with scrolling.
- Classic labors: per-dwarf labors with skill-based defaults
  (`classic-labors` command, or `c` on the work details page).
- `k` names the material of the tile under the cursor; anything other than
  the bare map pauses the game.
- Dwarf Therapist: a memory layout for 53.17 (the latest Therapist release
  stops at 53.02), shipped in the mod's `therapist` folder, and a
  ready-to-run Therapist v42.1.21 with it in place on the GitHub release.
