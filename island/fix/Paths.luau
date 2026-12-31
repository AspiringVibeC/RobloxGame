local v=Vector3.new
local beach={-34,-66}
local q={65,-25,5}
local loop={{-46,-73},{-10,-95},{28,-119},{52,-110},{89,-72},{105,-53},{81,-56},{53,-89},{28,-95},{-10,-95},{-46,-73}}
local checks={}
local terrain=RaycastParams.new()
terrain.FilterType=Enum.RaycastFilterType.Include terrain.FilterDescendantsInstances={workspace.Terrain} terrain.IgnoreWater=true
local function pt(a)
 return v(a[1],(a[3] or workspace:Raycast(v(a[1],120,a[2]),v(0,-220,0),terrain).Position.Y)+2.8,a[2])
end
local function route(name,a,b,w)
 local path=game.PathfindingService:CreatePath({AgentRadius=w,AgentHeight=5,AgentCanJump=true,Costs={Water=math.huge}})
 path:ComputeAsync(pt(a),pt(b))
 local wp=path:GetWaypoints()
 local jumps=0
 for i,node in wp do
  if node.Action==Enum.PathWaypointAction.Jump then jumps+=1 end
  if i%5==1 then
   local block=Instance.new("Part")
   block.Name=name block.CFrame=CFrame.new(node.Position+v(0,2.5,0)) block.Size=v(3,5,2)
   block.Color=Color3.fromRGB(40,204,250) block.Transparency=.68
   block.Anchored=true block.CanCollide=false block.CanQuery=false block.CanTouch=false block.Parent=root["DEV - clearance"]
  end
 end
 checks[name]={path.Status.Name,#wp,jumps}
end
for i=2,#loop do route("Loop "..(i-1),loop[i-1],loop[i],4) end
for i,a in {{-49,-73},{8,-109},{53,-113},{92,-74},{144,-30},{136,42},{79,-18,5}} do route("Hut "..i,beach,a,2) end
route("Beach",{-105,-27},beach,4)
route("West rim",{-100,-30},{-151,-44},2)
route("East rim",{121,9},{152,115},2)
route("Saddle",beach,{12,-150},2)
route("Cliff",beach,{-84,-110},2)
route("Shore",{-125,9},{-22,-72},2)
route("To quay",{55,-87},q,4)
route("Pier",q,{82,75,5},4)
route("Slip west",q,{49,-16,5},1.5)
route("Slip east",q,{68,0,5},1.5)
return game.HttpService:JSONEncode(checks)
