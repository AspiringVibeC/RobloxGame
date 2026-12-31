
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
local seen={}
local rays=RaycastParams.new()
rays.FilterType=Enum.RaycastFilterType.Include
local checked,miss,added=0,0,0
for _,stone in root.Cliffs:GetDescendants() do
 if not stone:IsA("BasePart") or seen[stone] then continue end
 if stone.Name=="Shingle" and stone.Size.Z>=3 then solid(stone,"WorldStatic") end
 if not stone.CanCollide then continue end
 local queue={stone}
 seen[stone]=true
 local gap,foot,bottom=math.huge,nil,0
 local i=1
 while i<=#queue do
  local p=queue[i] i+=1
  solid(p,"WorldStatic")
  rays.FilterDescendantsInstances={p}
  local v=p.Position
  local h=workspace:Raycast(v-Vector3.yAxis*95,Vector3.yAxis*180,rays)
  checked+=1
  if h then
   local diff=h.Position.Y-floor(v.X,v.Z)
   if diff<gap then gap,foot,bottom=diff,p,h.Position.Y end
  else miss+=1 end
  for _,other in workspace:GetPartsInPart(p,op) do
   if not seen[other] and other.CanCollide then seen[other]=true table.insert(queue,other) end
  end
 end
 if foot and gap>.45 then
  local v=foot.Position
  local radius=math.clamp(math.min(foot.Size.X,foot.Size.Z)*.72,1,11)
  local col=foot:Clone()
  col.Name="Submerged rock foot"
  col.Size=Vector3.new(radius,gap*1.3+2,radius)
  col.CFrame=CFrame.new(v.X,bottom-gap*.53,v.Z)
  col.Parent=foot.Parent
  seen[col]=true
  added+=1
  note("Rock supports",string.format("%s near %.1f, %.1f. Added matching solid stone down to bed across %.1f stud center gap.",foot.Parent.Name,v.X,v.Z,gap))
 end
end
note("Rocks",string.format("%d original convex colliders tested from below. %d center misses. %d detached groups given rock feet. Original shapes and positions preserved.",checked,miss,added))
return {checked,miss,added}
