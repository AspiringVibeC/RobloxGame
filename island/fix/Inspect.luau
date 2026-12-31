local root=workspace.StarterIsland
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={workspace.Terrain}
params.IgnoreWater=true
local function floor(x,z)
 local h=workspace:Raycast(Vector3.new(x,160,z),Vector3.new(0,-270,0),params)
 return h and h.Position.Y or -72
end
local op=OverlapParams.new()
op.FilterType=Enum.RaycastFilterType.Include
op.FilterDescendantsInstances={root.Cliffs}
local free={}
local tested,miss=0,0
local rays=RaycastParams.new()
rays.FilterType=Enum.RaycastFilterType.Include
for _,p in root.Cliffs:GetDescendants() do
 if not p:IsA("BasePart") or not p.CanCollide then continue end
 local v=p.Position
 rays.FilterDescendantsInstances={p}
 local h=workspace:Raycast(v-Vector3.yAxis*95,Vector3.yAxis*160,rays)
 tested+=1
 if not h then miss+=1 continue end
 local gap=h.Position.Y-floor(v.X,v.Z)
 if gap>.4 and #workspace:GetPartsInPart(p,op)==0 then
 table.insert(free,string.format("%s %d %d %.1f",p.Parent.Name,v.X,v.Z,gap))
 end
end
return {tested,miss,free}
