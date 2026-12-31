# Tidebound Isles

## Game direction

Where the game is heading, in two versions:

- **[Game Direction](GameDirection/README.md)** is the quick read. Start here.
- **[Detailed notes](GameDirection/Details.md)** cover what is decided, what is only an idea, and what is still open.

## Play it

Open **Tidebound Isles.rbxlx** in Roblox Studio and press Play. The full terrain, shops, piers, prompts, and 3D scenery are already in the place. Stage.rbxlx is the development copy. Both were identical at handoff. Changes in one copy won't sync to the other.

## First trip

1. Aim the camera over open water. Hold left click, the touch Cast button, F or R2. Release to cast. Power rises from 20% to 100% in 1.25 seconds. Red marks a bad target. The server checks the final path and landing.
2. Wait for the bobber to dip. A fish crosses one bar. Click, tap, or press R2 **once** as it enters the middle. The gold core earns Perfect (+15% value, better size odds and 12 extra percentage points of trait chance). The mint band earns Good (+5% value). A Miss lets the fish swim away. No second action is needed to complete the catch. The first discovery grants 50 Tide Coins and two Pearls in addition to the fish.
   While waiting, use Status (T or Y) or Pull back (Q or B) for free cancellation. Short casts favor common fish. From 75% power, larger fish are more likely and trait chance rises from 22% to 28%.
3. Open **Cooler**. Star a favorite or sell your catch. The bestiary keeps the record after a sale. A double catch takes two slots.
4. Select your level for equipped stats, the server leaderboard, upcoming unlocks, and the five-Pearl Aurora cosmetic. Check **Shop** for gear, boats, and the island pass.
5. Launch on open water, steer with movement controls, and jump to leave. Follow the buoys toward the mountainous island. The entrance is between the two arms of the mountain ring. Fish by the inner docks, the violet deep-water markers, or the eastern grotto.

## Development

The level panel exposes **Open developer test bench** in Studio. The live allowlist in ServerScriptService.Tide is empty. If you add approved numeric UserIds, those developers can modify their own live profiles and trigger server-wide events. Reset clears the current player's profile. No paid products are configured.

Local unpublished play uses session-only progress. Published servers use the Tidebound1 DataStore. Studio in a published test experience uses TideTest1 when API access is available. Autosaves run every 55 seconds and the server attempts a final save on departure and shutdown. A session lease expires after 180 seconds if a server crashes. A failed live load prevents entry to protect existing data.

Source lives in **src**. Fishing, Catalog, Visual, and UI belong in ReplicatedStorage. Economy, Profiles, World, and the Tide script belong in ServerScriptService. Angler is a LocalScript under StarterPlayerScripts. The place includes all nine scripts. Keep catalog order stable across releases because indices are persistent IDs.

Run `node build.mjs` to generate a separate source-only **Tidebound-Source.rbxlx** without third-party dependencies. This secondary build constructs the scenery on Play. To bake a fresh map in that copy, run `require(game.ServerScriptService.World).scenery()` in the Edit command bar and save. Existing maps with Workspace.Isles skip generation.

## Test record

- **tests/Fishing.luau** checks 26 charge levels, all six zones, a camera ray aimed off axis, monotonic marker travel, all rarity tiers and grading. Modeled average normal cycles are 16.2–17.1 seconds including the reveal. **tests/Play.luau** measured 12.38 seconds to the reward, with one Perfect input plus a duplicate to check idempotence. **tests/Grades.luau** covers early failure, Good, and repeat input attempts. Use fresh local sessions for each client test.

- Studio server command bar during Play, **tests/Economy.luau**. Passed 720 sampled casts across six habitats, plus equipment, favorite protection, capacity, records, and sale checks.
- Studio client command bar on a fresh unpublished play session, **tests/Play.luau**. Resets temporary test progress. Passed casting, catch, resale, purchases, Aurora unlock, test fish, weather command, boat seating, and travel.
- Studio Edit command bar, **tests/Profiles.luau**. Passed serialization, reloading, competing session and stale write checks against simulated storage.
- Checked all six fishing locations and opened the shop, gear, cooler, bestiary, level, and developer panels. Inspected desktop and simulated iPhone 17 Pro layouts. Adjusted dock casting and the portrait camera after testing.
- Still to verify before public release are live DataStore behavior in a private published test experience, simultaneous clients including passenger replication and group rewards, and performance on physical phones. The first 15 minutes of balance have not been measured with new players.

**OnePress.md** is the current fishing brief. It supersedes the earlier multi-round interaction in FishingBrief.md. **Brief.md** covers the rest of the game.
