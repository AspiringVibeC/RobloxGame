# Game direction: detailed notes

For anyone building the game, including future Claude sessions. The short version is [README.md](README.md). Based on the design discussion of December 31, 2026.

## How to read this

- **Decided:** the creator said it clearly. Build to it.
- **Leaning:** the creator raised it as a "maybe" or an example. Keep room for it, but ask before building it.
- **Suggestion:** Claude proposed it. The creator likes the overall direction but has not approved these one by one. Don't treat them as requirements.

These systems are for later. The current work is the look of Starter Cove, as scenery only. This document does not ask anyone to start building gameplay.

When a newer decision conflicts with this file, the newer one wins. Update both files together.

## Purpose

**Decided**
- This is a passion project first: a game the creator finds fun and awesome to play. Impressing Roblox players is a hope as well.
- The core loop is fish, catch rares, sell, earn money, buy rods. Depth comes from builds.
- Things to grind for outside the core loop have to feel rewarding.
- Story is not a priority, but the game should lead players on to fun places.

**What each inspiration is for**

| Game | What to take from it |
| --- | --- |
| Fisch | Catching big fish, progression, the core loop |
| Arcane Odyssey | Relaxing fishing, plus a defining build choice at a high level |
| Hypixel Skyblock | A grind where a fish can matter for a super rare drop or use, and lava fishing |
| Warframe | Making a favorite piece of gear work with everything else |
| Genshin Impact | Random stat rolls (four per item) for endgame min-maxing |
| Dragon Ball | Earning a wish and choosing the reward |

## Mood and world

**Decided**
- A darker vibe, in an older time that isn't super advanced.
- The ocean goes up and down and feels like an ocean. Waves should feel meaningful even inside the starter cove.
- Docked boats float naturally.
- The ocean is the progression.
- The game can get a little crazy and experimental.

**Leaning**
- Bigger boats and ships, eventually.
- A volcano area with lava fishing that needs specific gear.

**Suggestion**
- Rougher, darker water needs better boats and holds stranger fish.
- "Something is down there": sea monsters and cursed fish, rather than only a lonely mood.
- Each place has a condition that tests a build. Lava burns normal line, the deep needs weight, and fog hides the bite. The wrong build can still go, but it struggles.

## Catching fish

**Decided**
- Fishing is relaxing overall, with moments of pressure and a dopamine rush.
- Failing to reel in time loses that fish. It costs nothing else.
- The catch itself must hint that a fish is special. A legendary should be felt through a much harder or faster minigame.
- Every fish is worth something, though not always as money.

**Suggestion**
- Tease a legendary in steps without naming it: the float is dragged under, the music drops, the water darkens, a shadow passes, and the fish darts and fakes.
- On an escape, show only a silhouette and "something huge got away."
- Big fish take several presses, and each miss strains the line. *This conflicts with the current one-press rule. See "Conflicts" below.*
- Legendary fish act as bosses, each fighting differently.

## Builds

The latest structure, which replaces earlier versions:

| Part | Where it sits | Status |
| --- | --- | --- |
| Rod, with its own personality | Rod | Decided |
| Enchant on the rod | Rod | Decided |
| 3 or 4 rod pieces as equipment slots | Rod | Decided. The exact pieces are open: bait, line, and sinker and/or hook |
| One "relic" | Character | Leaning. Late game, and the name is a placeholder |

**Decided**
- Players are free to build for what they value, such as catching lots of fish or multi-catch.
- Builds should not be forced trade-offs.
- A best-in-slot setup existing is fine, and so is min-maxing. A player should still be able to prefer another rod and make up for it by investing time in it.
- Showing off a build matters.

### Relic

**Leaning**
- The character has one relic slot. It is the "crowning gem" that completes a build at around level 100, like choosing a class in Arcane Odyssey.
- Example: an extra line, so a double-cast build throws two lines at once.

**Not current:** relics as collectible items with random stats and set bonuses. That idea was replaced by the single slot.

**Suggestion**
- A relic changes a rule instead of adding a stat. Ideas: Twin Line (two casts), Leviathan's Eye (see fish shadows before casting), Drowned Bell (call a legendary that fights twice as hard), Still Heart (time slows when a big fish bites).
- Choosing one is an event: sail somewhere special, see them all, pick one.
- It can be changed later through a tough quest.
- Names: Tidemark or Sea's Oath.

### Rod pieces and stats

**Suggestion**
- Hook: the catch (perfect window, double catch).
- Line: the fight (strength, mistakes survived).
- Sinker: where you fish (depth, and which fish live there).
- Bait: what you attract (fish type, rarity, bite speed).
- Stats: perfect window, perfect power, line strength, lure speed, multi-catch, rare luck. Perfect window and perfect power play the role of crit chance and crit damage.
- Random stat rolls go on the hook, line and sinker, with one stat rerolled at a time. Bait stays a simple unlock.
- Players can inspect anyone's rod at the dock.
- Keep all of this out of a new player's first hour.

### Rod abilities

**Leaning:** abilities could be really cool, but how they work is open.

**Suggestion**
- Perfect catches build a charge that each rod spends its own way.
- Swarm (next cast pulls up five fish), Storm (lightning, then rare fish bite for 20 seconds), Gambler's (double the catch or lose it), Abyss (hooks something that shouldn't be there).

## Items and money

**Decided**
- Bait is permanent. It is unlocked and never used up.
- Players unlock things and don't lose them. Consumables are only for items meant to be used up, and using one for nothing would feel lame.
- No auction house, because it encourages real-money trading.

**Leaning**
- Potions, and something spilled in the water that buffs the area around it.
- Special boss bait.
- Trading limited rods. The creator sees this as risky.
- Crafting rods from rare things fished up.

**Suggestion**
- Money buys power and access: boats, upgrading a rod you love, crafting and enchant rerolls. The coolest things are earned.
- No trading at launch, and the best items can't be traded.
- Buffs poured in the water are shared by everyone fishing there.
- Boss bait always brings the boss. If it escapes, the player keeps something that counts toward the next one.

## The wish

**Leaning**
- After a certain quest, the player picks one reward. Examples given: a fish worth tons of money, a relic used to craft a cool rod, or a gem for a super rare enchant.

The relic reward came before relics became the single character slot, so that choice needs a new prize or a new name.

**Suggestion**
- Replace it with a rare rod material, or one chance to change your relic.
- Players earn a wish by gathering a set of finds from different islands.
- A wish darkens the sky for the whole server.

## Open questions

1. What makes players want a lot of money?
2. How do rod abilities work?
3. Are there three or four rod pieces, and which ones?
4. What does the wish offer now that relics have changed?
5. What do we call rare crafting finds, so they aren't confused with the relic slot?
6. What is the relic really called, and can players change it?
7. Is there ever any trading?
8. How dark is it: moody and lonely, or is something down there?
9. In a game with no enemies or death, what tests a build and gates new places?

## Conflicts with the existing notes

The older notes and the current playable version have not been changed. Until the creator settles these, ask before building in any of these areas.

| Topic | Existing notes or game | This direction |
| --- | --- | --- |
| Mood | [Brief.md](../Brief.md) asks for a "cozy, colorful tropical island" | Darker. [island/Brief.md](../island/Brief.md) already matches this |
| Rod pieces | Brief.md limits the first version to a hook and a sinker | 3 or 4 pieces, including bait and possibly line. This could be a later step |
| Bait | Brief.md has effects that save bait from being used up | Bait is never used up, so those effects have no purpose |
| Hard catches | [OnePress.md](../OnePress.md) says rare fish must not need perfect reflexes | Legendaries should be really hard or fast. How hard is open |
| Number of presses | OnePress.md allows exactly one press per catch. The separate [fishing prototype](../prototype/Brief.md) gives a second try after a miss | Several presses is only a suggestion, so one press stands for now |
| Gambling | Brief.md rules it out | The suggested Gambler's rod may break that rule |
| Level range | The playable version's unlocks stop at level 12 | The relic choice is around level 100, so progression needs a new plan |
| Old-time setting | [rod/Brief.md](../rod/Brief.md) describes a dark graphite rod with a spinning reel | An older time. The starter rod may look too modern |
| Trading | Brief.md says no player trading | Matches for now. Limited-rod trading is only a maybe |
