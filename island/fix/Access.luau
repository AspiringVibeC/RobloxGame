local root=workspace.StarterIsland
local temp=Instance.new("Folder")
temp.Name="DEV R6 support probes" temp.Parent=workspace
local rig=game.Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R6)
local list={}
for _,b in root.Boats:GetChildren() do list[b.Name]=b:GetPivot().Position end
for name,pos in list do
 local c=rig:Clone()
 c.Name=name
 for _,p in c:GetChildren() do if p:IsA("BasePart") then p.CollisionGroup="Player" end end
 c.Parent=temp c:PivotTo(CFrame.new(pos+root.Boats[name]:GetPivot().RightVector*8+Vector3.yAxis*2))
 c.HumanoidRootPart:SetNetworkOwner(nil)
end
task.wait(1)
for _,c in temp:GetChildren() do
 c.Humanoid.Jump=true
 c.Humanoid:MoveTo(list[c.Name]+Vector3.yAxis*2)
end
task.wait(2)
local report={}
for _,c in temp:GetChildren() do
 local p=c.HumanoidRootPart.Position
 local ray=RaycastParams.new() ray.FilterType=Enum.RaycastFilterType.Exclude ray.FilterDescendantsInstances={temp} ray.IgnoreWater=true
 local h=workspace:Raycast(p,-Vector3.yAxis*4,ray)
 report[c.Name]={c.Humanoid:GetState().Name,c.Humanoid.FloorMaterial.Name,h and h.Instance:GetFullName() or "-"}
end
temp:Destroy()
return report
