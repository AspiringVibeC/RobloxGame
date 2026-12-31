> This is the brief for a finished job, kept as a record. For new work, follow the [game direction](../GameDirection/Details.md).

You are building the starter island for a Roblox fishing game called Tidebound Isles.

Use the attached concept image as the strict visual reference:

C:\Users\riley\AppData\Local\Temp\codex-clipboard-d80d7d6b-0094-4989-8ac9-537db23024a1.png

The goal is to recreate the island’s composition, orientation, atmosphere, terrain layout, village placement, lagoon shape, dock placement, and overall mood as closely as possible in Roblox Studio.

This is a map-building task only.

Do not create gameplay systems.
Do not create NPCs.
Do not create shops.
Do not create fishing spots.
Do not create quests.
Do not create UI.
Do not create inventory systems.
Do not create currency systems.
Do not create teleport systems.
Do not create combat.
Do not create interaction prompts.
Do not create dialogue.
Do not create collectible objects.
Do not create functional boats.
Do not create scripts for gameplay.

Only create the island environment, scenery, terrain, water, lighting, atmosphere, structures, paths, props, and organized map hierarchy.

The island must work visually from both:

1. A top-down or elevated map view.
2. A normal third-person Roblox R6 character view.

Use the size of an R6 Roblox character as the scale reference for all huts, paths, docks, boats, cliffs, props, and beaches.

Build the island at approximately 450 × 450 studs. Adjust the exact dimensions only if necessary to preserve the reference composition and comfortable player traversal.

The map should feel spacious but not empty. Players must be able to walk across the entire island, including the beach, village, paths, dock, shoreline areas, and most sloped terrain. The tallest cliffs may be difficult to climb naturally, but do not intentionally block the island with invisible walls yet.

The surrounding ocean should extend far beyond the island as a large playtesting environment. Do not create a hard map boundary or invisible perimeter at this stage.

## Visual target

Match the reference image’s aesthetic:

- Grounded realistic fantasy
- Calm but slightly dangerous
- Dark and mysterious ocean
- Muted olive vegetation
- Dark gray and brown rocks
- Warm desaturated sand
- Deep teal water
- Weathered dark timber buildings
- Soft late-afternoon or overcast lighting
- Realistic atmospheric haze
- Calm flowing waves
- A serious fishing-game mood
- Not bright, toy-like, or overly cartoonish
- Not anime
- Not neon
- Not colorful theme-park styling

The final map should look like a polished Roblox interpretation of the reference concept art, not a generic tropical island.

## Exact island composition

Preserve this overall orientation and composition:

- The largest rocky cliff formations are along the back and upper portion of the island.
- The central beach is a broad crescent-shaped sandy shoreline.
- The lagoon occupies the lower-middle portion of the island.
- The lagoon is mostly enclosed by the island.
- The lagoon has one narrow opening leading toward the surrounding ocean.
- The lagoon is shallow near the beach.
- The lagoon becomes deeper toward its center.
- The village huts form a loose arc around the beach and upper shoreline.
- The primary dock is on the right side of the lagoon.
- The main dock extends diagonally toward the lower-right portion of the image.
- Smaller piers and boat slips should match the reference arrangement.
- The left and lower shoreline should contain large rocky outcroppings.
- The right and upper shoreline should contain taller rocky terrain and dense foliage.
- The island should feel like one cohesive natural landform, not several disconnected chunks.

The orientation must remain consistent with the reference. Do not rotate the island, reverse the dock, move the village to the opposite side, or mirror the composition.

## Build in stages

Work in large, verifiable stages. Do not attempt to create every detail in one uncontrolled pass.

### Stage 1: Project inspection and map hierarchy

Inspect the existing Roblox Studio place before making changes.

Preserve existing project conventions when possible.

Create or use an organized hierarchy similar to:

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
  - Lighting
  - Atmosphere

Use clear object names.

Keep the entire starter island inside one top-level model or folder named `StarterIsland`.

Do not create gameplay scripts.

### Stage 2: Terrain blockout

Create the complete island silhouette first.

Match the reference shape before adding small details.

Build:

- Outer rocky island rim
- Central crescent beach
- Enclosed lagoon
- Narrow lagoon opening
- Tall upper cliffs
- Lower rocky shoreline
- Right-side rocky shoreline
- Walkable interior terrain
- Sloped paths between the village, beach, cliffs, and dock

Use a hybrid approach:

- Roblox Terrain for large land masses, sand, grass, and water where appropriate.
- MeshParts or modeled geometry for major rocks, cliffs, huts, dock pieces, boats, and detailed props.
- Use custom mesh-style forms when primitives would look too blocky.

Do not make the terrain perfectly symmetrical.

The island should have believable natural erosion, uneven cliff faces, rock shelves, irregular shorelines, and varied elevation.

### Stage 3: Lagoon and water

Create the central lagoon as the visual centerpiece.

The lagoon should:

- Be mostly enclosed
- Have a narrow ocean opening
- Be shallow and readable near the beach
- Become darker and deeper toward the center
- Have a deep teal-green color
- Reflect the overcast sky and nearby cliffs
- Show subtle underwater depth variation
- Have calm animated surface movement
- Have visible wave lines near the shore
- Have foam around major exposed rocks
- Have slightly stronger wave motion around the outer island edge

Use whichever water implementation looks best in Roblox Studio.

Prioritize appearance over technical purity.

Do not fill the lagoon with gameplay objects or fishing systems yet.

Keep underwater details minimal for now. Focus on beautiful water, depth, shoreline foam, and reflections.

### Stage 4: Cliffs and rocks

Match the reference’s rocky structure.

Create:

- Tall back cliffs
- Dark gray and brown rock faces
- Layered rock shelves
- Large boulders around the island perimeter
- Jagged rock formations near the water
- Rocky lower-left shoreline
- Rocky lower-right shoreline
- Scattered offshore rocks
- Natural gaps and erosion between rocks

Avoid smooth rounded mountains.

Avoid volcanic formations.

Avoid fantasy crystal formations.

The rocks should feel weathered, coastal, and believable.

Use collision for major walkable cliffs, shoreline rocks, dock structures, and buildings where appropriate.

Decorative small rocks may use simplified collision or no collision if needed.

### Stage 5: Main beach and paths

Create the broad crescent beach from the reference.

Use:

- Muted warm sand
- Irregular shoreline foam
- Scattered driftwood
- Small rocks
- A few footprints or subtle disturbed sand patches
- Natural transitions from sand into grass and dirt

Create a readable walking path network connecting:

- The beach
- Every village hut
- The upper cliff area
- The dock
- The lagoon edge
- The outer shoreline

Paths should mostly be packed dirt.

Use short wooden boardwalk sections only where the terrain naturally requires them.

Keep paths visually clear enough for an R6 player to walk comfortably.

### Stage 6: Village buildings

Recreate the village from the reference as closely as possible.

Use approximately seven or eight small fishing huts.

Each hut should use:

- Dark weathered timber walls
- Uneven wooden plank roofs
- Brown and gray wood tones
- Small porches or steps
- Canvas awnings on selected huts
- Crates
- Barrels
- Rope coils
- Fishing nets
- Simple lanterns
- Small piles of supplies
- Slight variation between structures

The huts should remain simple fishing homes, not large buildings.

Some huts may be open-fronted or visually open.

Some huts should remain closed.

Do not make every hut identical.

Do not add interior gameplay.

If interiors are created, they should be simple decorative shells only.

Everything remains non-interactive.

### Stage 7: Dock, piers, and boats

Recreate the right-side dock arrangement from the reference.

Create:

- One primary wooden dock
- Smaller connected pier sections
- Side slips
- Wooden support posts
- Rope details
- Crates and barrels
- A few small rowboats
- A slightly weathered dock surface
- Natural height variation in the dock planks

The dock must be walkable by an R6 character.

The dock should extend diagonally toward the lower-right, matching the concept image.

Keep the boats visually positioned like the reference.

Boats may be static decorative models.

They do not need functional physics or interaction.

### Stage 8: Vegetation

Place vegetation by hand or with controlled placement so it follows the reference composition.

Use:

- Palm trees
- Low tropical shrubs
- Sparse grass
- Broadleaf plants
- Vines
- Small flowers only where appropriate
- Dense greenery around the upper cliffs
- More open vegetation around the village and beach

Keep the vegetation readable from a top-down view.

Do not overcrowd the beach.

Do not cover the huts.

Do not turn the island into a dense jungle.

Palm trees may have subtle wind movement if it improves the atmosphere, but do not add unnecessary gameplay animation.

### Stage 9: Lighting and atmosphere

Match the reference lighting closely.

Use:

- Moody late-afternoon or overcast lighting
- Warm light toward the upper-left side of the scene
- Cooler shadows across the lower island
- Deep teal ocean tones
- Soft atmospheric haze
- Mild distance fog
- Subtle ocean reflections
- Realistic shadowing around huts, cliffs, palms, and rocks

The lighting should feel calm, mysterious, and slightly dangerous.

Do not use bright midday lighting.

Do not use saturated fantasy colors.

Do not use neon lighting.

Do not add dramatic cinematic effects that obscure the map.

### Stage 10: Collision and traversal

Make the following walkable:

- Main beach
- Village paths
- Hut exteriors
- Dock
- Piers
- Shoreline paths
- Most sloped terrain
- Safe portions of the cliff paths

Allow the player to swim in:

- The lagoon
- The narrow lagoon opening
- The surrounding ocean

Do not create invisible walls around the island yet.

Do not create teleport zones.

Do not create fall-zone gameplay.

If temporary testing safety is necessary, use only a basic fallback respawn point and clearly name it for later removal.

### Stage 11: Final visual validation

Before finishing, inspect the map from:

1. A top-down view matching the concept-art angle.
2. A normal third-person R6 player view from the beach.
3. A view from the village looking toward the lagoon.
4. A view from the dock looking back toward the huts.
5. A view from the lagoon looking toward the cliffs.

Check that:

- The main silhouette still matches the reference.
- The lagoon remains the visual centerpiece.
- The village remains around the upper beach.
- The dock remains on the right side.
- The tallest cliffs remain toward the back.
- The island does not look mirrored.
- The dock orientation is correct.
- Paths are readable.
- The map feels spacious but not empty.
- The water looks beautiful and mysterious.
- The island remains playable for an R6 character.
- Nothing interactive was added.
- No gameplay systems were created.

Do not proceed to fishing mechanics, NPCs, shops, UI, quests, or progression systems. This stage is only for creating the starter island environment and matching the concept art as accurately as possible.