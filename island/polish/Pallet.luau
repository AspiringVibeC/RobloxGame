local pad=root.Village["South cottage"].Supplies["Cargo sleepers"]
local plank=pad["Oak sill 0"]
local f=plank.CFrame*CFrame.new(0,plank.Size.Y/2,0)
local v=Vector3.new
for _,p in pad:GetChildren() do
 local top=p.CFrame*CFrame.new(0,p.Size.Y/2,0)
 p.Size=v(3.7,.29,1.068)
 p.CFrame=top*CFrame.new(0,-.145,0)
 p.Color=Color3.fromRGB(96,76,57)
end
local rp=RaycastParams.new()
rp.FilterType=Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances={workspace.Terrain}
for _,x in {-1.41,1.41} do
 local rail=plank:Clone()
 rail.Name="Bearer" rail.Size=v(.49,.36,3.24)
 rail.CFrame=f*CFrame.new(x,-.46,0)
 rail.Color=Color3.fromRGB(71,52,39)
 rail.Parent=pad
 for _,z in {-1.25,1.25} do
  local high=f*CFrame.new(x,-.62,z)
  local ground=workspace:Raycast(high.Position+v(0,5,0),v(0,-15,0),rp)
  local h=math.max(.38,high.Y-ground.Position.Y+.48)
  local leg=rail:Clone()
  leg.Name="Cargo stand foot" leg.Size=v(.46,h,.51)
  leg.CFrame=high*CFrame.new(0,-h/2,0)
  leg.Parent=pad
 end
end
note("Shore repairs","Cottage stack stands on three fitted planks, two bearers and four feet set into the slope.")
