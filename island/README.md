# Tidebound Isles • Starter Island

Open **Tidebound Isles - Starter Island.rbxlx** in Roblox Studio. This is a local environment study. The gameplay place remains separate.

Workspace → StarterIsland groups the models and scenery. Terrain, water, clouds, and lighting live in Roblox's native services. The Environment references under the island point to those services. Copying the model alone omits the land, sea and lighting.

The removable SpawnLocation in Beaches starts a test player on the sand. The two moored tenders follow a shared swell around fixed horizontal positions. The beach dinghy stays anchored on the sand. See [the environment report](fix/Report.md) for the audit and Play checks. The original environment is backed up in fix/Before.rbxlx. The character pictured in the beach scale check was removed before saving.

## Reference camera

In Studio's Edit command bar, use this to return to the elevated composition.

```lua
local camera = workspace.CurrentCamera
camera.FieldOfView = 38.6
camera.CFrame = CFrame.lookAt(Vector3.new(0,382,416), Vector3.new(0,0,28))
camera.Focus = CFrame.new(0,0,28)
```

## Construction notes

The original construction commands below describe the baseline. The corrected place contains four environment scripts in StarterIsland → EnvironmentScripts. The fix folder includes their source and separate Studio audit and edit commands. Reset clears terrain and removes named scripts and models, so only use it on a disposable working copy. Run Reset alone, then prepend Base to each subsequent command in order. Allow the terrain to settle before placing geometry.

1. Ground, Light, Cliffs
2. Village, Dock, Plants
3. Surf, Spawn

The native ocean spans 3,072 studs per side. Surface waves use one global setting. The corrected version stops the scrolling textures. Local surface highlights and the skiffs sample a shared wave field. Distant foam visibility depends on Studio graphics settings and camera distance.

## Baseline checks

Studio computed paths from the beach to twelve destinations using a 5-stud-tall agent with a 2-stud radius and jumping enabled. The destinations cover the seven hut approaches, pier tip, two coastal paths and two upper slopes. The R6 preview checks scale. Neither check simulates every possible player movement.



