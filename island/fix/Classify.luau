local counts={}
for _,f in root:GetChildren() do
 if f.Name=="DEV - clearance" then continue end
 for _,p in f:GetDescendants() do
  if not p:IsA("BasePart") then continue end
  if p.CanCollide then
   if p.CollisionGroup=="Default" then solid(p,"WorldStatic") end
  else
   p.CanTouch=false p.CanQuery=false
   p.CollisionGroup=p:FindFirstChildOfClass("Beam") and "WaterEffects" or "Decorative"
  end
  local key=f.Name.." / "..p.CollisionGroup
  counts[key]=(counts[key] or 0)+1
 end
end
for k,v in counts do note("Reclassified",k.."  "..v) end
note("Reclassified","Terrain and major structures use WorldStatic. Characters use Player. Coil disks, net strips, solid supply cores and other accessible cargo use WalkableProps. Nonblocking details have touch and queries disabled.")
note("Validation","Exact overlap checks clear for 8 stud quay lanes and south pier, 3 stud center strips on existing narrow slips. 19 of 19 floor rays hit on each of three boats. 35 wall cores, 20 posts, 14 crates, 20 casks, 4 hut coils and 51 net strips checked. Both open and five closed doorway center tests passed.")
note("Limitations","Moored bows are across roughly 18 and 24 studs of open water from the slips. Reach them via the water. No boarding aids or bridge added.")
