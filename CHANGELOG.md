# Changelog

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
