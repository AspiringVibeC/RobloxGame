> This is the brief for a finished job, kept as a record. For new work, follow the [game direction](../../GameDirection/Details.md).

You are fixing the existing Tidebound Isles starter island in Roblox Studio.

Use the existing starter island as the source of truth. Preserve the current island layout, huts, rocks, dock, boats, lagoon, ocean, paths, lighting, and overall art direction.

This is an environment-quality pass only.

Do not add gameplay systems.
Do not add NPCs.
Do not add shops.
Do not add fishing spots.
Do not add quests.
Do not add UI.
Do not add currency.
Do not add inventory.
Do not add dialogue.
Do not add collectibles.
Do not add combat.
Do not add teleport systems.
Do not add vehicle gameplay.
Do not add boat controls.
Do not add boarding prompts.

You may create environment-only scripts for:

- Collision setup
- Collision auditing
- Animated ocean waves
- Decorative boat movement
- Water visual effects
- Temporary collision visualization
- Environment validation reports

## 1. Inspect the existing map

Before making changes:

1. Inspect the existing Roblox Studio hierarchy.
2. Identify the starter island model or folder.
3. Preserve existing object names whenever possible.
4. Identify all terrain, huts, rocks, paths, dock pieces, boats, crates, barrels, rope coils, fishing nets, foliage, water, foam, bubbles, and effects.
5. Create an internal audit of obvious inconsistencies.
6. Do not silently delete objects.

Preserve or create this organized hierarchy:

- StarterIsland
  - Terrain
  - Lagoon
  - Ocean
  - Cliffs
  - Beaches
  - Paths
  - Village
  - Dock
  - Boats
  - Vegetation
  - Props
  - WaterEffects
  - EnvironmentScripts
  - Lighting
  - FixerReport

## 2. Collision rules

Do not blindly set every object to CanCollide true.

### Solid objects

These must physically block the player:

- Terrain ground
- Cliffs
- Large shoreline rocks
- Major boulders
- Hut walls
- Hut foundations
- Crates
- Barrels
- Rope coils
- Fishing nets
- Dock decks
- Pier decks
- Dock support structures
- Decorative boat hulls
- Large physical props

Fishing nets must not be walk-through objects.

Crates, barrels, rope coils, and nets should have collision, but they must not be placed in the center of important walking routes.

Boats are decorative and non-interactive, but their hulls should be physically solid enough for an R6 character to stand on or walk onto naturally.

Do not add boat controls, seats, vehicle systems, or boarding gameplay.

### Non-blocking objects

These should generally not block the player:

- Small grass
- Palm leaves
- Small flowers
- Small decorative foliage
- Water foam
- Ripple effects
- Bubble particles
- Mist
- Lighting effects
- Tiny cosmetic debris that creates frustrating snag points

Use separate visual and collision geometry when necessary.

## 3. Collision groups

Create or preserve sensible collision groups:

- Player
- WorldStatic
- WalkableProps
- Boats
- Decorative
- WaterEffects

Recommended behavior:

- Player collides with WorldStatic.
- Player collides with WalkableProps.
- Player collides with Boats.
- Player does not collide with Decorative.
- Player does not collide with WaterEffects.
- Boats do not collide with WaterEffects.
- Decorative effects never interfere with walking.

Keep CanTouch and CanQuery enabled only where needed.

## 4. Path and dock audit

Audit the map using an R6-sized test character or temporary collision proxy.

Test these routes:

- Main beach
- Beach-to-village path
- Full village loop
- Every hut approach
- Village-to-dock route
- Main dock
- Side piers
- Dock-to-boat access
- Lagoon shoreline
- Outer shoreline paths
- Cliff paths

Primary paths should maintain approximately 8–10 studs of clear walking width unless the reference clearly shows a narrower space.

Do not allow crates, barrels, rope coils, nets, rocks, or dock pillars to block the centerline of a required route.

If an object blocks a path:

1. Move it to a believable nearby location.
2. Rotate it to fit the environment.
3. Resize it only if necessary.
4. Delete it only if it cannot be placed naturally.
5. Record the action in the fixer report.

Preserve the visual density of the village while keeping the walking routes functional.

## 5. Dock pillar correction

Inspect every dock and pier.

Dock pillars must:

- Support the dock visually
- Be placed beneath the deck or along the outer edges
- Never stand in the middle of a walkable dock lane
- Never block the route from the village onto the dock
- Never obstruct a side pier
- Never intersect normal player walking space

If a pillar blocks the middle of a dock:

- Move it to the nearest logical outer edge.
- Place it below the dock deck where possible.
- Preserve believable structural support.
- Add another support only if needed.
- Do not remove all dock supports.

The finished dock must look structurally believable and remain walkable.

## 6. Rock and shoreline correction

Preserve the current visual rock shapes.

Fix:

- Holes through solid-looking rocks
- Gaps where players fall through
- Collision gaps between rock pieces
- Invisible collision walls that do not match the visible rocks
- Sharp collision spikes that snag the player
- Rocks floating above the terrain
- Rocks intersecting paths
- Rocks blocking natural traversal
- Mismatched visual and collision geometry

Large rocks and cliffs remain solid.

Small decorative rocks may use simplified collision or no collision if they cause unnecessary snagging.

The collision shape must feel consistent with the visual shape.

## 7. Hut and prop collision

Hut exterior walls must be solid.

Players must not walk through:

- Hut walls
- Crates beside huts
- Barrels beside huts
- Rope coils
- Fishing nets
- Wooden fences
- Porches
- Steps
- Structural posts

Leave current hut doorway behavior unchanged unless collision is clearly broken.

Do not add hut interiors or interaction systems.

If a doorway is intended to be open, keep it open.

If a hut is visually closed, do not create an accidental walk-through hole.

## 8. Decorative boat collision

The existing boats should remain decorative and stay in their current horizontal positions.

They should:

- Have simplified physical hull collision
- Allow an R6 character to stand on or walk onto them naturally
- Not become controllable
- Not become vehicles
- Not receive seats
- Not receive prompts
- Not receive boarding gameplay

Use a simplified hull collision proxy instead of detailed mesh collision when needed.

Do not create invisible giant collision boxes around boats.

## 9. Remove incorrect water effects

Remove or disable the large circular bubble effects that currently travel around the water in continuous loops.

They look artificial and do not fit the environment.

Do not replace them with another obvious looping circle.

Use either:

- No bubbles
- Sparse short-lived bubbles
- Small temporary ripple rings
- Subtle foam flecks near rocks
- Natural shoreline foam

Do not create perfect circular effects that continuously repeat around the lagoon or ocean.

## 10. Medium-sized ocean waves

The entire visible ocean must have calm but clearly noticeable medium-sized wave motion.

Use these Roblox-scale targets:

- Lagoon wave height: 0.6–1.0 studs
- Outer-ocean wave height: 1.0–1.5 studs
- Wave wavelength: 12–20 studs
- Decorative boat vertical bob: 0.6–1.0 studs
- Decorative boat pitch and roll: approximately 2–4 degrees
- Wave speed: slow and smooth
- Wave direction: consistent but slightly varied

The waves should visibly rise and fall from a dock-level player camera.

They should be larger than subtle ripples, but still calm and controlled.

Do not create:

- Crashing waves
- Whitecaps
- Storm conditions
- Violent rocking
- Large circular bubble loops
- Sudden height changes
- Jitter
- Snapping
- Fast choppy movement

Do not move the dock, huts, cliffs, rocks, beaches, or shoreline.

The lagoon and outer ocean should use the same overall wave system. The lagoon may be slightly calmer, but it must not look stationary.

If Roblox Terrain Water cannot provide enough visible motion, use layered animated wave surfaces or a custom visual wave mesh over the base water.

Avoid obvious repeating seams between wave sections.

## 11. Decorative boat buoyancy

The decorative boats must visibly respond to the water.

They should:

- Rise and fall with the wave surface
- Tilt slightly forward and backward
- Roll slightly left and right
- Stay in their existing horizontal positions
- Avoid drifting away
- Avoid snapping
- Avoid sinking
- Avoid launching upward
- Avoid rotating uncontrollably

Use three or four sample points beneath each boat to estimate local wave height.

Use the sampled wave data to calculate:

- Vertical position
- Pitch
- Roll

Keep boat movement subtle, smooth, and synchronized with the wave surface.

The boats must remain decorative only.

Do not add player-controlled movement.

## 12. Shoreline integration

Make the animated water blend correctly into:

- Beaches
- Rocks
- Dock edges
- Boat hulls
- Lagoon walls
- Outer shoreline

Avoid water clipping through land.

Avoid foam floating above the beach.

Avoid foam appearing inside rocks.

If shoreline foam cannot be synchronized cleanly, reduce it rather than allowing obvious artifacts.

## 13. Temporary collision debugging

During development, create a temporary collision visualization mode using:

- Transparent collision proxies
- Debug outlines
- Temporary path markers
- A Studio-only toggle
- A clearly labeled development folder

Use it to verify:

- R6 player movement
- Hut walls
- Doorways
- Crates
- Barrels
- Nets
- Rope coils
- Shoreline rocks
- Dock decks
- Dock pillars
- Side piers
- Boat hulls
- Beach routes

Disable or remove the debug visuals from the final playable map.

## 14. Final validation

Test the corrected island from:

1. The beach.
2. The village loop.
3. Every hut entrance.
4. The village-to-dock path.
5. The center of the main dock.
6. Each side pier.
7. Each decorative boat.
8. The lagoon shoreline.
9. The outer shoreline.
10. The surrounding ocean.

Confirm:

- Players cannot walk through physical objects.
- Players can still walk through intended paths.
- Crates, barrels, rope coils, nets, rocks, hut walls, and dock structures have sensible collision.
- Dock pillars never block the middle of a dock.
- Rock collision has no unexplained holes.
- There are no giant invisible collision boxes.
- Boats remain physical but non-interactive.
- Boats rise, fall, tilt, and roll with the water.
- Boats stay in their original horizontal positions.
- The entire ocean has visible medium-sized wave motion.
- Lagoon water moves consistently with the outer ocean.
- Circular looping bubbles are gone.
- Shoreline foam does not clip through land.
- No wave jitter occurs.
- No boat snapping occurs.
- No gameplay systems were added.

## 15. Fixer report

Create a readable report at:

`StarterIsland/FixerReport`

Also print a concise summary to the output.

The report must list:

- Objects moved
- Objects resized
- Objects deleted
- Objects reclassified
- Collision groups created
- Dock pillars corrected
- Path blockers fixed
- Rock collision gaps fixed
- Bubble effects removed or reduced
- Wave system created
- Boat buoyancy system created
- Any issues that could not be safely resolved

Do not claim an object was fixed unless it was actually inspected.

This is an environment fixer pass only. Preserve the island’s existing art direction and do not add gameplay.