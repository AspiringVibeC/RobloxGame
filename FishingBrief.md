> Older fishing brief, kept for reference. [OnePress.md](OnePress.md) replaces its catch minigames. The [game direction](GameDirection/Details.md) wins over both.

CASTING AND REELING SYSTEM

Use a traditional cast-and-wait fishing system inspired by Minecraft fishing and Fisch.

The player must be able to walk freely to a valid body of water, aim their camera, and cast directly toward where they are looking.

Desktop controls:

- Hold left click to begin casting.
- The longer left click is held, the stronger the cast.
- Release left click to launch the bobber.
- Cast strength affects distance, but it must not allow casting into invalid locations.
- The cast direction must follow the player’s camera look direction.
- The player must see a visible casting arc, line, bobber, and splash.
- A short charge indicator must show casting strength.

Recommended cast timing:

- Minimum cast strength: 20%
- Comfortable cast strength: 45% to 70%
- Maximum cast strength: 100%
- Maximum cast duration: 1.25 seconds
- Releasing immediately should still produce a valid short cast.

Mobile and controller support:

- Mobile players should hold a cast button and release it to cast.
- Controller players should hold the primary action button and release it to cast.
- The same cast-strength system must work across all supported inputs.

VALID CASTING

The bobber may only land in approved fishing zones.

Approved fishing zones include:

- Ponds
- Lakes
- Rivers
- Ocean shorelines
- Deep-water zones
- Event-specific fishing areas

The player must not be able to fish from:

- Tiny puddles
- Decorative water
- Water inside buildings
- Invalid terrain gaps
- Areas outside the current fishing zone
- Water that belongs to a locked island

If the cast is invalid, show a short readable message and allow the player to cast again immediately.

BOBBER WAITING

After the cast, the bobber must float visibly in the water.

The player should wait for a bite.

The bite must be communicated with:

- Bobber movement
- A splash
- A short sound
- Line tension
- A small camera or rod reaction
- Optional water particles

The player must not reel in immediately after casting.

The minimum normal bite time should be approximately 6 seconds.

The normal bite window should be approximately 6 to 15 seconds.

Rare fish, event fish, deep-water fish, and mythological fish may take longer, with a maximum normal waiting period of approximately 25 seconds.

The waiting period must feel intentional and relaxing. Do not make the player repeatedly cast every few seconds.

While waiting, the player should be able to:

- Rotate the camera
- Look around
- View the bobber
- Open a small fishing status panel
- Cancel the cast by pulling the rod back

Pulling the rod back before a bite must not use up fish inventory space. Bait is permanent and is never used up.

REELING

When the bobber bites, the player must react by clicking, tapping, or pressing the primary action button.

If the player reacts too early, show a soft warning and keep the cast active when possible.

If the player reacts too late, the fish should escape with a short readable animation.

After a successful bite response, enter the catch phase.

The player must not instantly receive the fish after the bite unless the rod or sinker specifically has an automatic-reel ability.

CATCH MINIGAMES

The default catch minigame should be simple to learn but require enough attention to feel satisfying.

Use one of these minigames based on the fish, rod, or location:

1. Control bar

   The player moves a control zone left and right to keep it over the fish marker.

2. Timing sequence

   The player responds to a small number of clear timing prompts.

3. Tension control

   The player holds or releases the reel button to keep line tension inside a safe zone.

4. Directional movement

   The fish moves left, right, up, or down and the player makes simple matching inputs.

Normal fish should use generous success windows.

Rare fish should have:

- More movement
- Slightly shorter reaction windows
- More unusual patterns
- More line tension
- More catch progress required

Rare fish must remain readable and fair.

Do not create a minigame that requires perfect reactions, repeated button mashing, complicated combinations, or long uninterrupted concentration.

The catch phase should normally last 4 to 10 seconds.

Mythological fish may last up to 15 seconds, but must provide clear warnings and strong visual feedback.

REELING SPEED

The current fishing speed must be slower.

Do not allow the player to cast, bite, complete the catch, and cast again in only a few seconds.

Recommended timing for a normal fishing cycle:

- Casting: 0.5 to 1.25 seconds
- Waiting for bite: 6 to 15 seconds
- Catch minigame: 4 to 10 seconds
- Catch reveal: 1 to 2 seconds
- Optional short reset before the next cast: 0.5 to 1 second

A typical normal catch should take roughly 12 to 25 seconds.

Rare and mythological catches may take longer.

Rod upgrades can improve:

- Cast distance
- Bite speed
- Catch control
- Catch progress
- Resilience
- Maximum fish weight
- Mutation chance

Do not let lure-speed upgrades remove the fishing interaction entirely during the early or middle game.

Very late-game rods may provide automatic or heavily accelerated catches, but this must be a deliberate endgame feature.

CAST STRENGTH EFFECTS

Cast strength should have meaningful but understandable effects.

Short cast:

- Faster to perform
- Reaches shallow water
- Has a higher chance of common fish

Medium cast:

- Reaches normal fishing areas
- Uses the standard fish pool
- Provides the intended default experience

Long cast:

- Reaches deeper water
- Can access deeper fish pools
- Has a better chance at larger fish
- May increase the chance of rare traits
- Requires more charge time

Cast distance must never be the only way to catch rare fish. Location, rod, hook, sinker, bait, weather, and player level should also matter.

CAST FEEDBACK

Casting must feel physical and satisfying.

Include:

- Rod bending during charge
- A visible cast-power meter
- Line animation
- Bobber arc
- Water splash
- Bobber bobbing
- Line tension
- Rod bending during a bite
- Catch-specific splash effects
- Different sounds for normal, rare, legendary, and mythological catches

The player should always understand whether they are:

- Charging a cast
- Waiting for a bite
- Reacting to a bite
- Completing a catch minigame
- Reeling in successfully
- Losing the fish
- Waiting to cast again