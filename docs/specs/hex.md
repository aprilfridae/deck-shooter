# Hex / Meridian plaza

The free-play area and 1v1 match copies use the same arena. The playable layout follows River's sketch. The 2026-12-13 city pass replaces the enclosed vault with an open station plaza.

**Code:** `src/server/Outpost/Hex.luau` builds the map at server start with the Outpost's `Kit`. `src/server/Outpost/Outpost.server.luau` handles travel and spawns. It's reached from the Play page's area list in the Outpost menu (`PlayPanel.luau`; it had a terminal in the test room until 2026-11-10). An `OUTPOST` terminal stands by each spawn for the way back.

## Layout

A 184 by 104 stud plaza has continuous 39-stud perimeter walls for wall jumps. The movement layout is point-symmetric. Apartment blocks, a broken elevated train line and distant towers distinguish the approaches.

- **Spawns:** one at each end, facing the middle.
- **Spawn cover:** a slab 28 long and 12.5 high, 32 studs in front of each spawn.
- **Ramp:** on each spawn's right, along the side wall, its foot 14 studs clear of the end wall so there is room to run onto it. It's 25 wide, rises 14 studs over 21 (about 34 degrees; River asked for steeper) toward the middle and ends on a plain flat lookout. River asked for no lip on it.
- **Ring:** six walls in a hexagon around the centre (32 studs out, 29 long, 15 high), with gaps of about 8 between them. Each wall has two windows to shoot through, 7 wide and from 3.8 to 7.4 up, around head height. A lit strip on top shows which side a wall is on (orange or teal).

## Look

- **Concrete:** the floor is one damp pour; walls, ring, cover and ramps are weathered concrete with grime and water streaks (`Kit:dirty`). Rusted bar ends poke out of walls and bleed stains down them.
- **Side colours:** orange for one side and teal for the other (River, 2026-11-10: no green; every map keeps a teal and orange look), as weathered paint on the ring and cover. The wall lamps use warm practical light.
- **Dressing:** each side has a heavy analog control desk and three rusted crates in the dead corner on the spawn's left; these are solid. Dead CRT monitors lie in heaps: about half are smashed, and the intact ones still scroll code (the Outpost's screen script), some casting a small stuttering glow. Thick cables snake across the floor in slack bends, some ending in a coil, and hang slack along the walls; River wants no straight or taut cables. You walk and shoot through all of those, so the lanes are unchanged.
- **Skyline.** See `tools/city/hex_district.py` and `collapse.py`. Shuttered storefronts, occupied windows, damaged apartment floors, roof tanks and the severed Line 08 viaduct frame the street. These surfaces do not collide or participate in queries.
- **Flicker:** `OutpostFlicker.client.luau` flickers the lamps subtly and the monitor glow hard (the light's `FlickerDepth` attribute).
- **Open roof.** The former barrel vault is gone. The warm pool on the dial remains. The shaft above it was removed to keep sightlines to the buildings clear.
- **Windows are for bullets only (2026-11-11, not tried in Play):** an unseen block fills each ring-wall window (`WindowBlock`, collides but can't be queried), so bodies can't jump into or through them while shots and other rays pass. River was getting stuck inside the walls after they were thickened to 3.5.
- **Fog and light.** Late daylight with light haze and no scene bloom with a warmer central pool, a steady light 39 studs above the floor and a 46-degree cone. The active spawn selects the arena whose lamps flicker, including renamed match copies. On arrival the camera faces along the spawn at a six-degree downward tilt.
- **Industrial detail.** `HexArchitecture` supplies window trim, landing paint and the floor dial. There are no wall numbers, signs or luminous strips. MeridianFinishes supplies the cracked road, cast concrete and weathered steel. The map owns its cable attachments. The district loader follows the actual spawn to find match copies.

Arena dimensions live at the top of `Hex.luau`. See [Blender workflow](../../tools/city/README.md) for the visual layer.

## Checks

Studio Play covered entry, respawn, the ramp and views from both sides. Check opponent contrast in a live two-player match. The Lune suite checks the rotating map slot, all twelve windows, both walls, numeral orientation, trim and beam cleanup.
