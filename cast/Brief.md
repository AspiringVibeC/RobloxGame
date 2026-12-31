> This is the brief for a finished job, kept as a record. For new work, follow the [game direction](../GameDirection/Details.md).

Fix and rebuild the Tidebound Isles fishing cast animation in Roblox Studio.

Use both references:

1. The attached starter fishing rod concept art from this conversation.
2. The GLB animation reference:

C:\Users\riley\Downloads\Action_-_cast_a_fishing_rod.glb

The GLB is the primary motion reference for the casting body mechanics. The concept art is the primary visual reference for the rod, reel, grip, line, bobber, proportions, and Tidebound Isles aesthetic.

Import and inspect the GLB before implementing the animation.

If the GLB skeleton, animation, or file format cannot be imported correctly, stop and report the problem instead of inventing a completely different casting motion.

This is an animation and casting-presentation pass only.

Do not add:

- Fish data
- Fish rarity
- Fish weight
- Fish traits
- Fish inventory
- Cooler systems
- XP
- Coins
- Pearls
- Bestiary systems
- Selling
- Rod upgrades
- Hook customization
- Sinker customization
- Bait systems
- Quests
- NPCs
- Shops
- Combat
- Trading
- Boat systems
- Full fishing progression

Only improve the rod Tool, character animation, cast meter placement, cast trajectory, line movement, bobber movement, and post-cast fishing stance.

## Rod reference

Use the existing `StarterSpaceRod` Tool.

The rod must visually match the attached concept art:

- Dark graphite rod blank
- Warm cork handle
- Compact dark spinning reel
- Muted brass accents
- Thin fishing line
- Simple red-and-white bobber
- Grounded Tidebound Isles coastal aesthetic
- Simplified Roblox-ready proportions
- Medium detail
- Not photorealistic
- Not cartoonish
- Not anime
- Not neon

Do not redesign the rod during this pass.

Do not add separate tackle pieces.

Do not add a sinker, hook, bait, lure, or disassembled parts display.

## Character and grip requirements

Use the normal R6 Roblox character.

The rod must be held with both hands during the full casting sequence.

Required hand placement:

- Primary hand holds the rod grip near the reel.
- Secondary hand supports the lower handle or rod grip.
- Both hands remain visually connected to the rod.
- Neither hand may detach or float.
- The reel must remain readable from the third-person camera.
- The rod must not clip through the torso, head, arms, or backpack.

Create named animation markers or clear code points for:

- `CastStart`
- `ChargeBegin`
- `ChargeHeld`
- `CastRelease`
- `LineLaunch`
- `BobberSplash`
- `FollowThrough`
- `FishingStance`
- `CastCancel`
- `InvalidCast`

## Animation state machine

Use these animation states:

1. `FishingIdle`
2. `CastAnticipation`
3. `CastCharge`
4. `CastRelease`
5. `CastFollowThrough`
6. `FishingStance`
7. `CastCancel`
8. `InvalidCast`

The player should transition between states smoothly.

Do not snap between animations.

Do not teleport the character.

Do not blend directly from idle to release without anticipation.

Use animation blending and easing.

Use Roblox AnimationPriority appropriately:

- Idle fishing pose: `Idle`
- Charge and cast: `Action`
- Follow-through: `Action`
- Cancel and invalid cast: `Action`

## Fishing idle pose

The idle pose is not the main priority, but it must be usable.

The character should:

- Stand naturally
- Hold the rod with both hands
- Keep the rod pointed forward toward the water
- Maintain a relaxed fishing posture
- Avoid stiff arm locking
- Avoid exaggerated breathing
- Avoid unnecessary swaying

The idle rod position should be the starting pose for the casting animation and the ending pose for the follow-through.

## Exact casting sequence

The cast should feel like a real two-handed fishing cast adapted for an R6 Roblox character.

Do not use an arm-only throw.

The body must contribute to the motion through:

- Feet
- Hips
- Torso
- Shoulders
- Arms
- Wrists
- Rod follow-through

### Phase 1: Cast anticipation

Duration: approximately 0.15–0.25 seconds.

When the player begins holding Left Mouse Button:

1. Begin from the normal two-handed fishing stance.
2. Shift the character’s weight slightly backward.
3. Move the hips backward a small amount.
4. Rotate the torso slightly away from the cast direction.
5. Begin pulling the rod behind the shoulder.
6. Keep both hands on the rod.
7. Keep the front shoulder slightly lower than the rear shoulder.
8. Do not move the character forward yet.
9. Do not release the bobber yet.

The anticipation should visibly communicate that the player is preparing to cast.

### Phase 2: Rod charge

Duration: approximately 0.35–0.75 seconds while the mouse is held.

As the cast meter charges:

1. Pull the rod farther backward over the player’s shoulder.
2. Keep the rod angled upward and backward.
3. Lean the upper body backward.
4. Bend the elbows naturally.
5. Rotate the shoulders with the rod.
6. Keep the secondary hand supporting the rod.
7. Keep the feet grounded.
8. Keep the character balanced.
9. Increase the backward pose gradually with the cast meter.
10. Do not allow the rod to pass through the head or shoulder.
11. Do not rotate the whole character unnaturally.
12. Do not make the player look like they are holding a sword or bat.

At minimum charge, use a short controlled cast pose.

At maximum charge, use a stronger backward lean and deeper rod pull.

The character must not become frozen while charging.

The player may still make small natural camera adjustments.

### Phase 3: Perfect-cast pose

When the player reaches the perfect zone:

1. Briefly hold the strongest loaded pose.
2. Add a very subtle visual emphasis to the cast meter.
3. Do not add camera shake.
4. Do not add a large screen effect.
5. Do not create a dramatic slow-motion effect.
6. Keep the character ready to release instantly.

The perfect cast only slightly improves cast distance and future hidden fish quality.

### Phase 4: Cast release

When the player releases Left Mouse Button:

Use a fast but smooth throwing motion.

The release sequence must be:

1. Push the hips forward slightly.
2. Rotate the torso toward the cast direction.
3. Drive the rear shoulder forward.
4. Rotate both shoulders together.
5. Extend both arms forward.
6. Move the rod from behind the shoulder to in front of the character.
7. Make a short forward step or controlled lunge.
8. Shift the player’s weight onto the front foot.
9. Release the bobber at the correct animation marker.
10. Launch the bobber along a visible forward arc.
11. Extend the line through the rod guides.
12. Keep the rod pointing toward the cast direction.

The lunge should be small and purposeful.

The character may move a short distance forward, but must not dash.

The character must not slide.

The character must not teleport.

The character must not be launched by physics.

The cast should look like the player is throwing the line with their whole upper body, not simply flicking their wrist.

### Phase 5: Rod follow-through

Duration: approximately 0.25–0.4 seconds after release.

After the bobber launches:

1. Continue the rod motion forward naturally.
2. Let the rod tip follow through slightly.
3. Keep both hands on the rod.
4. Allow the torso to finish rotating.
5. Allow the front foot to settle.
6. Reduce the forward lean gradually.
7. Keep the rod pointed toward the bobber.
8. Keep the line visibly attached.
9. Do not snap the rod immediately into idle.

The follow-through should make the cast feel weighted and complete.

### Phase 6: Forward fishing stance

After the follow-through:

1. Settle into the normal two-handed fishing stance.
2. Keep the rod pointed toward the bobber.
3. Keep the character facing the water.
4. Restore relaxed posture.
5. Maintain normal third-person camera control.
6. Allow the player to move within the existing limited fishing movement range.
7. Keep the bobber floating naturally.
8. Keep the line connected between the rod tip and bobber.

## Cast distance

Increase the cast distance to approximately double the current maximum.

Use a configurable value.

If the existing maximum is 12 studs, set the new maximum to approximately 24 studs.

Do not allow casts to reach across the entire lagoon or map.

Use a believable starter-rod range.

Recommended values:

- Minimum cast: approximately 12 studs
- Maximum cast: approximately 24 studs
- Perfect cast: near maximum distance
- Normal cast: proportional to the released cast-meter value

A perfect cast should only slightly improve hidden future fish quality.

Do not implement actual fish quality yet.

## Cast meter

Move the cast meter close to the character.

The meter should appear slightly to the right of the character in normal third-person view, near the rod hand and shoulder.

Do not place it far away.

Do not place it in the screen center.

Do not cover:

- The character’s head
- The rod
- The bobber
- The main water view
- The future minigame area

Use Tidebound UI styling:

- Dark navy translucent background
- Thin aqua outline
- Muted sea-green charge fill
- Small perfect zone
- Minimal text
- Compact dimensions
- No giant panel
- No bright neon

The cast meter should charge smoothly while holding Left Mouse Button.

## Line and bobber animation

The line must remain attached to the rod guides.

During charge:

- The line remains attached to the rod.
- The bobber remains near the rod.
- The line should not stretch unnaturally.

During release:

- The line follows the rod’s movement.
- The bobber launches with a visible arc.
- The line trails behind the bobber.
- The line passes naturally through the rod guides.
- The bobber lands in the water at the cast target.

On water impact:

- Play a small splash.
- Create a subtle ripple.
- Do not create a large explosion.
- Do not create circular looping bubbles.
- Do not use excessive particles.

After impact:

- The line settles between the rod tip and bobber.
- The bobber floats with subtle movement.
- The character remains in the forward fishing stance.

## Invalid casts

If the player aims at:

- Land
- Rocks
- Huts
- Docks
- Cliffs
- Props
- Any non-water surface

The cast must fail cleanly.

On invalid cast:

1. Do not redirect the bobber.
2. Do not place the bobber in nearby water.
3. Play a short incorrect cast animation.
4. Bring the rod back under control.
5. Return the character to idle fishing stance.
6. Do not create a bite.
7. Do not start the waiting state.
8. Do not create any fish or reward.

## Canceling the cast

If the player releases or cancels before the cast is released:

1. Slowly lower the rod from the charged position.
2. Return the rod toward the normal fishing stance.
3. Remove any temporary cast effects.
4. Do not launch the bobber.
5. Do not create a line.
6. Do not start a bite timer.
7. Return to idle smoothly.

Do not make cancellation look like a failed injury animation.

## Bite and minigame placement

Keep the existing bite behavior:

- Small exclamation above the bobber
- Subtle splash
- Readable sound cue
- Approximately two-second reaction window

Keep the reel minigame in the center-lower portion of the screen, behind or just below the character.

Do not place it far to the side.

Keep the temporary test catch result in the lower-right corner.

Do not change the catch result content during this animation pass.

## Camera behavior

The player retains normal third-person camera control during:

- Charge
- Release
- Follow-through
- Fishing stance

Do not force a cinematic camera.

Do not force a side camera.

Do not add camera shake.

You may use a subtle camera follow adjustment during the forward lunge, but:

- Keep it extremely small
- Do not disorient the player
- Do not change the player’s aim
- Do not zoom dramatically
- Do not rotate the camera automatically

## Technical implementation

Use the existing rod Tool and existing character setup.

Preserve existing names and folders where possible.

Use Motor6D transforms, AnimationTracks, or Roblox-compatible animation systems appropriate to the current project.

Do not replace the entire character controller.

Do not create a second incompatible rod system.

Keep the animation reusable and configurable.

Expose clear timing values such as:

- `AnticipationDuration`
- `ChargeDuration`
- `ReleaseDuration`
- `FollowThroughDuration`
- `MinimumCastDistance`
- `MaximumCastDistance`
- `PerfectCastBonus`
- `LungeDistance`
- `BobberArcHeight`

Do not add real fish systems or progression attributes yet.

## Validation checklist

Test the animation from:

1. Rear third-person view
2. Rear three-quarter view
3. Side view
4. Dock casting position
5. Beach casting position
6. Minimum charge
7. Maximum charge
8. Perfect charge
9. Invalid land cast
10. Cancelled cast
11. Camera moving slightly during charge
12. Normal player movement after the cast

Confirm:

- The rod pulls over the player’s shoulder.
- The player leans backward.
- Both hands stay on the rod.
- The charge pose visibly builds with the meter.
- The release uses the hips, torso, shoulders, arms, and rod.
- The character makes a small forward lunge.
- The rod travels forward in a believable arc.
- The bobber launches in a clear forward arc.
- The line follows the rod guides.
- The bobber creates a small water splash.
- The character settles into a two-handed forward fishing stance.
- The maximum cast is approximately double the previous maximum.
- The cast meter is close to the character.
- The bite exclamation remains above the bobber.
- The reel minigame remains center-lower.
- The temporary catch result remains lower-right.
- No gameplay systems are added.
- No fish are created.
- No rewards are created.

The GLB motion reference and the attached rod concept art should guide the final animation. Preserve the reference’s believable body mechanics while adapting it cleanly to the existing R6 Roblox character and Tidebound Isles aesthetic.