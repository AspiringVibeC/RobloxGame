tool.Grip=cf(-.26,0,0)*rot(0,-math.pi/2,0)
at(handle,"GripAttachment",V(-.26,0,0))
at(handle,"SupportAttachment",V(1.12,0,0))
local mount=at(handle,"ToolGrip",V(-.26,0,0))
mount.CFrame=tool.Grip
local count=0
for _,p in tool:GetDescendants() do
 if p:IsA("BasePart") then
  p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CastShadow=true
  if p~=handle then
   local j=Instance.new("WeldConstraint")
   j.Name="Mount" j.Part0=handle j.Part1=p j.Parent=p
  end
  count+=1
 end
end
local pose=Instance.new("Script")
pose.Name="AnimationSupport"
pose.Source=poseSource
pose.Parent=tool
for _,p in tool:GetDescendants() do if p:IsA("BasePart") then p.Anchored=false end end
for _,container in {game.ReplicatedStorage,game.StarterPack} do
 local prev=container:FindFirstChild(tool.Name)
 if prev then assert(prev:IsA("Tool") and prev:FindFirstChild("AnimationSupport")) prev:Destroy() end
end
tool.Parent=game.ReplicatedStorage
tool:Clone().Parent=game.StarterPack
stage:Destroy()
return {count,#tool:GetDescendants(),#tool.FishingLine:GetChildren()}
