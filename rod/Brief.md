> This is the brief for a finished job, kept as a record. For new work, follow the [game direction](../GameDirection/Details.md). The game is set in an older time, so future rods should look less modern than this one.

Create a Roblox Tool model for the Tidebound Isles fishing game.

Use this concept art as the strict visual reference:

C:\Users\riley\Documents\Codex\2026-12-28\i\outputs\tidebound_starter_rod_line_bobber.png

The finished asset should closely match the concept art while being simplified and optimized for a polished Roblox game.

## Tool name and placement

Create the Tool with the exact internal name:

StarterSpaceRod

Use the display name:

Starter Space Rod

Place a testing copy inside:

StarterPack

Place a reusable source model or source Tool copy inside:

ReplicatedStorage

Do not create multiple inconsistent versions.

The StarterPack version and ReplicatedStorage version must use the same model structure and appearance.

## Scope

This task is for the fishing rod Tool model only.

Do not create:

- Fishing gameplay
- Casting logic
- Fishing minigames
- Reeling logic
- Fish detection
- Fishing rewards
- Currency systems
- Inventory systems
- Rod upgrades
- Luck systems
- Fishing animations that control gameplay
- NPCs
- Shops
- UI
- Quests
- Combat
- Boat systems

You may create basic placeholder equip and idle pose support so the rod can be tested in the character’s hands, but do not create functional casting or reeling systems.

## Visual style

Match the Tidebound Isles aesthetic:

- Grounded coastal fantasy
- Dark graphite and charcoal materials
- Warm cork handle
- Muted brass accents
- Compact dark spinning reel
- Slightly weathered surfaces
- Realistic proportions
- Simplified Roblox-ready geometry
- Medium visual detail
- Clean readable shapes
- Calm, serious fishing-game identity

Do not make the rod:

- Photorealistic
- Ultra-detailed
- Ultra-HD product-render style
- Cartoonish
- Anime-styled
- Neon
- Oversized
- Toy-like
- Covered in unnecessary decorations

The model should feel realistic enough to belong in the Tidebound Isles world, but clearly designed as a Roblox game prop.

## Rod proportions

Use normal R6 Roblox character scale.

Create a believable starter spinning rod approximately equivalent to a 7-foot real fishing rod, scaled appropriately for an R6 avatar.

The rod should have:

- A medium-length dark graphite rod blank
- A warm cork handle
- A compact dark spinning reel
- Muted brass or bronze ring accents
- A clean tapered tip
- Several guide rings along the rod
- A thin fishing line
- One simple red-and-white bobber

The handle should be thick enough to read clearly in third-person view.

The rod should not be so thin that it disappears at normal Roblox camera distance.

The rod should not be so thick that it looks cartoonishly oversized.

## Model construction

Use a hybrid construction approach.

Use clean modeled geometry or MeshParts for:

- Handle
- Cork grip
- Rod blank
- Reel body
- Reel spool
- Reel handle
- Guide rings
- Bobber

Use Roblox Parts where they are more practical and visually clean.

Keep the geometry efficient and readable.

Do not use overly dense geometry or unnecessary micro-detail.

## Required hierarchy

Create a clean hierarchy similar to:

StarterSpaceRod
- Handle
- RodBlank
- Reel
  - ReelBody
  - ReelSpool
  - ReelHandle
- Guides
  - Guide_01
  - Guide_02
  - Guide_03
  - Guide_04
  - TipGuide
- FishingLine
- Bobber
- GripAttachment
- LineOrigin
- TipAttachment
- ToolGrip
- AnimationSupport

Simplify the hierarchy if necessary, but keep the important parts clearly named.

The rod must remain easy to modify later.

## Fishing line

The fishing line must visibly begin at the reel.

It must travel through the guide rings in order.

It must continue through the final tip guide.

It must extend a short distance beyond the rod tip.

Use Attachments and a Beam or another clean Roblox-compatible line method.

Required attachment flow:

- LineOrigin at the reel
- Guide attachments along the rod
- TipAttachment at the rod tip
- FishingLine connected through the guide path
- Bobber attached at the end of the short idle line

The line should be thin and readable without becoming visually dominant.

Do not create loose disconnected line segments.

Do not let the line float away from the rod.

Do not make the line physically collide with the player.

## Bobber

Create one simple red-and-white bobber.

The bobber should:

- Remain attached to the end of the line for now
- Stay near the rod tip
- Be small but visible
- Have a red upper half
- Have a white lower half
- Have a subtle dark seam between the colors
- Use a simple rounded or spherical shape
- Match the concept art

Do not create a separate sinker, hook, bait, lure, or disassembled tackle set.

The bobber is decorative for this pass and should not cast into the world yet.

## R6 two-handed grip

The rod should be held in a two-handed fishing pose.

The primary hand should hold the rod grip near the reel.

The secondary hand should support the rod farther along the handle or lower rod section.

The rod should point naturally forward and slightly upward from the character.

The pose must work from a normal third-person Roblox camera.

Do not prioritize first-person view yet.

Do not let the rod clip deeply into the character’s torso, arms, head, or backpack.

Do not let the reel face backward or inward in an unreadable way.

The reel should remain visible from the third-person camera.

Create basic equip and idle pose support if needed, but do not create working cast or reel actions.

## Tool behavior

The Tool should equip cleanly from StarterPack.

When equipped:

- The rod should appear in the character’s hands
- The rod should align with the two-handed hold pose
- The rod should remain stable
- The line and bobber should remain attached
- The rod should not interfere with character movement
- The rod should not collide with the world
- The rod should not collide with the player
- The rod should not create touch events
- The rod should not create query interference

Set visual rod components to:

- CanCollide = false
- CanTouch = false
- CanQuery = false
- Massless = true

Use appropriate Tool grip settings and attachments.

## Reel preparation

The reel handle should be visually present and correctly modeled.

Keep the reel handle static for now, but organize it as a separate named component so it can rotate later.

Do not implement reel rotation yet.

## Rod tip preparation

Keep the rod tip rigid for now.

Place the guide rings and tip guide cleanly so future rod flexing can be added later.

Do not create rod flexing physics in this pass.

## Preview testing

Create a simple Studio test preview using an R6 character.

Verify the rod from:

1. Straight third-person rear view
2. Third-person rear three-quarter view
3. Side view
4. Front three-quarter view
5. Close normal gameplay distance
6. Standing on the Tidebound Isles dock
7. Standing near the lagoon shoreline

Check that:

- The rod scale is believable beside the R6 character
- The rod is not too thin
- The rod is not oversized
- The two-handed pose looks natural
- The reel faces the correct direction
- The handle fits the character’s hands
- The rod does not clip into the avatar
- The line passes through the guide rings
- The bobber remains attached
- The rod is readable from normal gameplay distance
- The model matches the concept art’s silhouette
- The colors match Tidebound Isles
- The rod does not look photorealistic
- The rod does not look cartoonish

## Final validation

Before finishing, confirm:

- The Tool is named StarterSpaceRod
- The display name is Starter Space Rod
- A testing copy exists in StarterPack
- A source copy exists in ReplicatedStorage
- Both versions match visually
- The model uses normal R6 scale
- The rod is two-handed when equipped
- The third-person alignment is correct
- The line passes through all rod guides
- The bobber is attached near the tip
- Rod parts have collision disabled
- No casting gameplay exists
- No reeling gameplay exists
- No fishing systems exist
- No UI exists
- No unnecessary tackle pieces were added
- No disassembled component display was created
- No extra gameplay attributes were added yet

The final result should be a clean, simplified, Tidebound Isles starter fishing rod Tool that closely matches the supplied concept art and is ready to support future fishing systems.