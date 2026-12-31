-- Edit command for the environment-only copy of the existing project.
assert(game:GetService("RunService"):IsEdit())
local function discard(parent,names)
	for _,name in names do
		local item=parent:FindFirstChild(name)
		if item then item:Destroy() end
	end
end
discard(game.StarterPlayer.StarterPlayerScripts,{"Angler"})
discard(game.ServerScriptService,{"World","Profiles","Tide","Economy"})
discard(game.ReplicatedStorage,{"Catalog","Visual","Fishing","UI"})
discard(workspace,{"Isles","StarterIsland"})
workspace.Terrain:Clear()
local island=Instance.new("Model")
island.Name="StarterIsland"
for _,name in {"Terrain","Lagoon","Ocean","Cliffs","Beaches","Paths","Village","Dock","Boats","Vegetation","Props","Lighting","Atmosphere"} do
	local f=Instance.new("Folder")
	f.Name=name
	f.Parent=island
end
island.Parent=workspace
return island:GetFullName()
