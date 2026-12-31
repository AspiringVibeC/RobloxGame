> This is the brief for a finished job, kept as a record. For new work, follow the [game direction](../GameDirection/Details.md).

I researched the interaction loops you referenced and combined the approachable cast/wait/reel structure with the clean feedback and customization-ready architecture you want. Fisch documents the cast, bite, and reel phases, while Hypixel SkyBlock demonstrates how deeper gear systems can be added later without making the basic loop complex. [Fisch fishing guide](https://fisch.wiki/wiki/fishing/), [Hypixel rod parts](https://hypixelskyblock.minecraft.wiki/w/Rod_Parts)

Copy this into Codex:

```text
Build the first playable fishing prototype for Tidebound Isles in Roblox Studio.

This prototype is focused only on:

- Smooth fishing animation
- Equipping the rod
- Short-distance casting
- Waiting for a bite
- A clear bite cue
- One simple reel timing minigame
- A temporary test result
- Multiplayer-visible fishing visuals

Do not build the full fish system yet.

## Do not create yet

Do not create:

- Real fish data
- Fish rarity
- Fish weight
- Fish traits
- Fish inventory
- Cooler storage
- Selling
- Coins
- Pearls
- XP
- Bestiary
- Rod upgrades
- Hook customization
- Sinker customization
- Bait
- Quests
- NPCs
- Shops
- Trading
- Fishing progression
- Real rewards
- Real catch tables
- Economy systems

Use temporary demo values only so the fishing loop can be tested.

## Platform and input

Target PC only for this first prototype.

Use:

- Left mouse button hold to begin charging the cast
- Left mouse button release to cast
- Left mouse button click once during the reel minigame

Do not add mobile or controller controls yet.

Keep the input code easy to expand later, but do not implement other platforms now.

## Rod and character

Use the existing `StarterSpaceRod` Tool and the existing Tidebound Isles starter rod design.

The rod should:

- Equip from `StarterPack`
- Use the two-handed R6 fishing pose
- Match the dark graphite, warm cork, muted brass, and compact spinning reel design
- Stay aligned with the third-person fishing camera
- Look clean and readable at normal gameplay distance
- Avoid clipping through the character
- Avoid exaggerated or cartoonish animation
- Avoid photorealistic movement

The player should hold the rod naturally with:

- One hand near the reel and handle
- The second hand supporting the lower grip
- The rod angled slightly forward and upward
- The reel visible from the third-person camera

## Camera

The player should retain normal third-person camera control during:

- Equipping the rod
- Charging the cast
- Casting
- Waiting for a bite

Do not force a cinematic camera.

Do not force a side angle.

Do not use camera shake.

When the reel minigame begins, temporarily move to a clear third-person fishing angle that keeps:

- The character visible
- The rod visible
- The bobber visible if possible
- The minigame readable
- The environment visible enough to preserve immersion

The minigame camera may be briefly stabilized while the timing interaction is active.

After the minigame ends, restore normal third-person camera control.

## Fishing state machine

Use a clear fishing state machine:

1. Idle
2. RodEquipped
3. ChargingCast
4. Casting
5. WaitingForBite
6. BiteTriggered
7. ReelMinigame
8. RetryMinigame
9. TestCatchResult
10. ReelingBack
11. ReturnToIdle

Prevent invalid state transitions.

The player should not be able to start a second cast while already fishing.

The player should be able to cancel fishing at any time before the bite or during the waiting state.

When the player cancels:

- Reel the bobber back smoothly
- Remove the line from the water
- End the fishing state
- Return the rod to idle
- Do not create a result
- Do not create a fish
- Do not award anything

## Cast meter

When the player holds Left Mouse Button with the rod equipped:

- Show a small vertical cast meter slightly to the right of the character in the third-person view.
- Do not place the meter in the middle of the screen.
- Do not cover the character’s face, rod, bobber, or water.
- Keep the meter compact and minimal.
- Use a dark translucent background with a calm aqua or muted green fill.
- Add a small highlighted perfect zone.
- Avoid oversized UI.

The cast meter should charge smoothly while the mouse button is held.

Use these initial cast distances:

- Minimum cast: approximately 6 studs
- Maximum cast: approximately 12 studs
- Perfect cast: close to maximum cast distance

The cast should remain short and believable for the starter island.

The player should not be able to cast across the entire lagoon or into the middle of the ocean.

A perfect cast should:

- Slightly improve the hidden future fish-quality value
- Slightly increase cast distance
- Set a temporary `PerfectCast = true` flag for testing
- Not award real rewards yet

Do not make perfect casting dramatically stronger.

## Cast targeting

Use the camera look direction and a raycast toward the world.

The player must cast in the direction they are looking.

The bobber may only land in valid water.

If the raycast hits:

- Land
- Rock
- Dock
- Hut
- Cliff
- Prop
- Any non-water surface

Then the cast must fail cleanly.

On a failed cast:

- Play a short incorrect cast animation
- Give a subtle error sound
- Do not place the bobber
- Do not start the waiting state
- Return to rod idle
- Do not punish the player

Do not automatically redirect a failed cast to nearby water.

If the player aims at land, the cast should simply fail.

## Cast animation

Create a clean, calm cast animation.

The cast should include:

1. The character smoothly pulls the rod back.
2. The rod moves forward in one readable motion.
3. The fishing line follows the rod.
4. The bobber travels in a short visible arc.
5. The bobber lands in valid water.
6. A small water splash appears.
7. A subtle ripple forms around the bobber.
8. The rod settles naturally into the waiting pose.

Avoid:

- Jerky movement
- Snapping
- Overly fast casting
- Camera shake
- Excessive particle effects
- Cartoon exaggeration

The cast should feel satisfying but relaxed.

## Waiting state

After a successful cast:

- Keep the bobber floating in the water.
- Keep the line visibly connected to the rod.
- Give the bobber subtle idle movement.
- Do not use the disliked shaking mechanic.
- Do not add a shake button.
- Do not add repeated shake prompts.
- Do not require spam clicking while waiting.

Use a base bite delay between 5 and 12 seconds.

For the first prototype, randomize the delay within that range.

The player may move while waiting, but movement must remain limited naturally.

Allow movement approximately 8–12 studs away from the cast position.

Do not freeze the player.

Do not disable normal walking.

If the player moves too far away:

- Cancel the line smoothly
- Reel the bobber back
- Return to idle
- Do not create a catch result

Allow the player to cancel manually at any time during the waiting state.

## Bite cue

When a bite occurs:

- Create one clear bobber reaction.
- Make the bobber dip or jerk once.
- Create a brief splash or ripple burst.
- Show a small exclamation mark above the bobber.
- Play one readable but non-intrusive splash or bite sound.
- Do not use a large center-screen alert.
- Do not clutter the UI.

The exclamation mark should remain visible for approximately 2 seconds.

The player must click during this reaction window to enter the reel minigame.

If the player does not click within approximately 2 seconds:

- The fish escapes
- The line reels back
- The player returns to idle
- No test result appears
- No fish is created

## Reel minigame

The reel minigame appears in the bottom-left area of the screen.

Do not place the minigame in the middle of the screen.

Keep the environment visible.

Use a minimal dark translucent bar with:

- A fixed green target in the center
- A swinging hook-shaped indicator
- A clean progress or state indicator
- Minimal text

The hook indicator should:

- Look like a small claw or hook
- Swing from the left side toward the right
- Travel along a wide bowl-shaped arc
- Pass through the center target
- Move smoothly
- Be readable at a glance
- Avoid jitter or random teleporting

The target should remain fixed in the center.

The player must click once when the hook reaches the middle green target.

Do not require repeated clicking.

Do not require holding.

Do not use the Fisch shake mechanic.

Do not make the player balance a moving fish bar.

This prototype is specifically testing a single center-timed click.

## Successful first attempt

If the player clicks inside the center target on the first attempt:

- Stop the hook animation
- Play a short successful reel animation
- Add subtle line tension
- Play a soft success sound
- Create a small water splash
- Reel the line back smoothly
- Show the temporary test result

Do not create a real fish.

Do not award XP.

Do not award coins.

Do not award pearls.

Do not modify inventory.

## Missed first attempt

If the player clicks outside the center target on the first attempt:

- Do not immediately end the fishing state.
- Begin one retry attempt.
- Make the green target smaller.
- Make the hook swing faster.
- Keep the hook movement smooth.
- Do not add a “one more chance” text label.
- Do not add extra attempts beyond the retry.

The retry should feel like the fish is pulling harder.

## Missed retry

If the player misses the second attempt:

- Play a short failed reel animation.
- Make the rod pull back slightly.
- Add a small line-tension release.
- Remove the bobber from the water.
- Reel the line back smoothly.
- Return the player to idle.
- Do not show a catch result.
- Do not create a fish.
- Do not award anything.

## Temporary test result

For now, use a temporary lower-right result reveal.

The result should be compact and not block the center of the screen.

Use placeholder text such as:

TEST CATCH
Sample Fish
Demo Result

The placeholder result should demonstrate:

- Fish-result placement
- Lower-right positioning
- Fade-in animation
- Short display duration
- Fade-out animation

Do not show:

- Real fish data
- Real weight
- Real rarity
- Modifier data
- Bestiary progress
- Coins
- Pearls
- XP
- Cooler information

The result exists only to prove that the future reward flow works visually.

## Multiplayer visibility

Nearby players should be able to see:

- The equipped rod
- The two-handed fishing pose
- The cast animation
- The bobber
- The fishing line
- The bobber splash
- The bite reaction
- The visible exclamation above the bobber if appropriate

Do not overwhelm the screen when multiple players fish nearby.

The following should remain private to the local player:

- Cast meter
- Reel minigame
- Camera adjustment
- Temporary test result
- Any future fish-result UI

Use server-authoritative state validation.

The server should validate:

- Whether the player has the rod equipped
- Whether the player is near valid water
- Whether a cast is allowed
- Whether the player is already fishing
- Whether the bite state is valid
- Whether the minigame result is valid

The client should control:

- Local animation
- Local camera behavior
- Local UI
- Local hook indicator
- Local temporary result display

Replicate only the world-visible fishing effects needed by other players.

## Animation quality requirements

All fishing animation must be:

- Smooth
- Calm
- Readable
- Weighty
- Consistent
- Suitable for a cozy but serious fishing game

Use easing and interpolation.

Avoid:

- Snapping
- Sudden teleporting
- Jerky arm movement
- Excessive camera movement
- Overly fast bobber movement
- Repetitive robotic motion
- Cartoon exaggeration
- Large particle explosions
- Screen-filling UI

The rod should feel like it has believable weight.

The line should follow the rod and bobber cleanly.

The bobber should move naturally with the water.

## Staged implementation

Build and test in these stages.

### Stage 1

Create and validate:

- Rod equip
- Two-handed R6 pose
- Third-person alignment
- Smooth idle fishing pose

### Stage 2

Create and validate:

- Cast meter
- Hold-to-charge input
- Release-to-cast input
- Six-to-twelve-stud cast range
- Camera-direction targeting
- Land-cast failure
- Cast animation
- Bobber splash

### Stage 3

Create and validate:

- Waiting state
- Limited player movement
- Manual cancellation
- Five-to-twelve-second bite delay
- Bobber idle movement

### Stage 4

Create and validate:

- Bite reaction
- Bobber dip
- Bobber splash
- Exclamation mark
- Bite sound
- Two-second reaction window

### Stage 5

Create and validate:

- Bottom-left reel minigame
- Wide bowl-shaped hook swing
- Fixed center green target
- Single click timing
- First-attempt success
- One faster, smaller-target retry
- Second-attempt failure

### Stage 6

Create and validate:

- Temporary lower-right test catch result
- Smooth result fade-in
- Smooth result fade-out
- No real fish or reward systems

Do not proceed to real fish data, cooler, selling, XP, pearls, coins, bestiary, hooks, sinkers, bait, or progression systems.

## Final validation checklist

Before finishing, confirm:

- PC left-click input works.
- Rod equips correctly.
- Rod uses a two-handed R6 pose.
- Rod does not clip into the character.
- Cast meter appears slightly to the right of the character.
- Cast meter does not cover the center of the screen.
- Low cast is approximately 6 studs.
- Maximum cast is approximately 12 studs.
- Perfect cast has only a small distance and hidden quality advantage.
- Casting uses the camera’s look direction.
- Casting onto land fails cleanly.
- Casting into water creates a bobber and line.
- Cast animation is smooth.
- Bobber splash is subtle.
- Player can move a limited distance while waiting.
- Player can cancel fishing.
- Bite delay is between 5 and 12 seconds.
- Bite cue appears above the bobber.
- Bite cue includes one soft splash sound.
- Bite cue lasts approximately 2 seconds.
- No shake mechanic exists.
- Minigame appears in the bottom-left.
- Hook swings in a smooth wide bowl-shaped path.
- Green target remains fixed in the center.
- Player clicks only once.
- First miss creates one faster smaller-target retry.
- Second miss returns the player to idle.
- Successful timing creates a temporary lower-right test result.
- No real fish is created.
- No real rewards are created.
- Nearby players can see rod, bobber, splash, and fishing animation.
- Minigame and result UI remain private.
- No unrelated gameplay systems are added.

This is a fishing-mechanics and animation prototype only. Keep the result polished, calm, smooth, and easy to expand later.
```