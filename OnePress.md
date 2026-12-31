> Updated December 31, 2026 to match the [game direction](GameDirection/Details.md). If the two ever disagree, the game direction wins.

FISHING INTERACTION

Create a traditional cast-and-wait fishing system inspired by Minecraft fishing and Fisch.

Do not use the shake mechanic shown in the reference clip.

The player must never be required to shake the mouse, rapidly click, repeatedly tap, or press a dedicated “Shake” button.

CASTING

The player can walk freely while holding a fishing rod.

Desktop controls:

- Hold left mouse button to charge a cast.
- Show a visible cast-strength meter.
- Cast strength increases continuously while the button is held.
- Release left mouse button to cast.
- The bobber travels in the direction the player’s camera is looking.
- Longer charge creates a longer cast.
- Short charge creates a short cast.
- Maximum charge should be approximately 1.25 seconds.
- The player should not need to aim at a special casting marker.

The character should visibly:

- Raise the rod
- Pull the line back
- Swing the rod forward
- Launch the bobber
- Extend the fishing line
- Create a water splash when the bobber lands

The bobber must land at the raycast position from the player’s camera direction, limited by the rod’s maximum cast distance.

The cast must be rejected if the target is:

- Not valid water
- A tiny decorative puddle
- A locked fishing zone
- Inside terrain
- Inside a building
- Outside the current island’s fishing boundaries

If a cast is invalid, show a short message and let the player immediately try again.

CAST STRENGTH

Cast strength must affect distance and fishing access.

Short casts:

- Reach nearby water
- Favor common fish
- Complete faster

Medium casts:

- Use the normal fishing pool
- Should be the default and most reliable cast

Long casts:

- Reach deeper fishing zones
- Improve the chance of larger fish
- May access rare fish pools
- May improve trait or mutation chances
- Take slightly longer to charge

Cast strength must never guarantee a rare fish.

The player must be able to understand the strength meter immediately.

WAITING FOR A BITE

After the bobber lands, the player enters a calm waiting state.

The player should wait for the bobber to bob or splash.

The bobber must visibly:

- Float on the water
- Move gently with the waves
- Dip or shake when a fish bites
- Create a splash on a successful bite
- Pull the line tight
- Cause the rod to bend

The player must not be able to instantly catch a fish after casting.

Recommended normal timing:

- Minimum bite wait: 6 seconds
- Typical bite wait: 8 to 15 seconds
- Rare fish wait: 10 to 20 seconds
- Mythological fish wait: up to 25 seconds

The waiting period must feel relaxing and intentional.

The player may rotate the camera while waiting.

The player may cancel the cast before the bite.

Canceling before the bite must not cost cooler space or fishing attempts. Bait is permanent and is never used up.

REMOVE THE SHAKE FEATURE

Do not include:

- Shake buttons
- Shake prompts
- Shake circles
- Repeated shake inputs
- Rapid mouse movement
- Repeated tapping
- Click-and-hold reeling
- Multiple reaction prompts

The player must only react once after the bite. Legendary and rarer fish may become an exception. See TARGET DIFFICULTY.

ONE-INPUT CATCH MINIGAME

After the bobber bites, display one simple horizontal timing bar near the lower center of the screen.

The minigame must resemble the current bar-style fishing minigame, but it must be changed in the following ways:

- The player only presses once.
- The player does not hold the button.
- The player does not click multiple times.
- The successful timing target is located in the middle of the bar.
- The player must time the input when the moving fish indicator reaches the center target.
- The player must not aim for the left side of the bar.
- The center target must be visually obvious.

The bar should contain:

- A dark background track
- A moving fish indicator
- A clearly highlighted target zone in the middle
- A center marker
- A progress or tension indicator
- A simple success or failure effect

Recommended layout:

- The timing bar is centered horizontally.
- The target zone is centered at 50% of the bar width.
- The moving fish indicator travels across the bar.
- The indicator may move left to right or right to left.
- The player clicks once when the indicator overlaps the central target.

Input support:

- Desktop uses one left-click.
- Mobile uses one tap.
- Controller uses one primary-button press.

The input must only be accepted once.

After the player presses:

- Freeze the indicator immediately.
- Evaluate the distance from the target center.
- End the minigame.
- Never request another input.

SUCCESS GRADES

Use three simple result grades:

Perfect:

- The indicator is very close to the center.
- Give the best catch-quality bonus.
- Increase the chance of a large fish or positive trait.
- Add a strong visual and audio effect.

Good:

- The indicator is inside the center target zone.
- Catch the fish normally.
- Give a small quality bonus.

Miss:

- The indicator is outside the acceptable center zone.
- The fish escapes. The player loses that fish and nothing else.
- Show a short readable failure effect.
- Let the player cast again after a brief reset.

Normal fish should have a large center target.

Rare fish should have a smaller center target.

Legendary and rarer fish should be really hard, or move really fast, so the player can feel that something special is on the line. They must remain learnable and fair.

Fish below legendary must not require perfect reflexes.

One press is the rule for normal fish. Whether the hardest fish take more than one press is still undecided, so ask before building it.

TARGET DIFFICULTY

Recommended center target sizes:

- Common fish: 22% of the bar width
- Uncommon fish: 18%
- Rare fish: 14%
- Epic fish: 11%
- Legendary fish: 9%
- Mythological fish: 7%

Rod control and resilience stats should increase the target size.

Hook and sinker effects may modify:

- Target size
- Indicator speed
- Indicator movement pattern
- Perfect-zone size
- Catch-quality chance

Do not let equipment make the minigame completely automatic during the early or middle game.

ANIMATION AND FEEDBACK

When the minigame starts:

- The rod bends
- The line becomes taut
- The camera makes a small controlled movement
- The timing bar fades in
- The fish indicator begins moving
- The center target pulses subtly

On a perfect input:

- Play a strong splash
- Briefly flash the center target
- Bend the rod sharply
- Play a rare-catch sound if appropriate
- Show a satisfying catch reveal

On a miss:

- Show the indicator stopping outside the center
- Play a soft line-release animation
- Let the fish escape visibly
- Avoid harsh punishment messaging

FISHING TIMELINE

A normal catch should follow this approximate sequence:

1. Player walks to valid water.
2. Player holds left click to charge the cast.
3. Player releases left click.
4. Rod swings forward.
5. Bobber travels toward the aim point.
6. Bobber lands with a splash.
7. Player waits approximately 6 to 15 seconds.
8. Bobber dips and the rod bends.
9. One center-timing minigame appears.
10. Player presses exactly once.
11. The game evaluates the timing.
12. Fish is caught or escapes.
13. Catch result appears.
14. The player can cast again after a short reset.

Do not shorten the entire normal cycle below approximately 12 seconds.

Do not make the player reel in immediately after the bobber lands.

Do not add an additional shake phase between the bite and the timing bar.

SERVER VALIDATION

The server must validate:

- Player position
- Rod equipped
- Cast direction
- Cast strength
- Maximum cast distance
- Valid water zone
- Bite timing
- Fish pool
- Fish rarity
- Fish weight
- Fish traits
- Fish mutations
- Catch result
- Cooler capacity
- Currency reward
- Experience reward

The client may display the cast and minigame, but the client must not decide the fish, reward, size, trait, mutation, or currency.