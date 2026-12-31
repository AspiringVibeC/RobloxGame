local b=root.Boats["Beach dinghy"]
-- Only waterborne hulls have a rest frame for the wave driver.
b:SetAttribute("RestFrame",nil)
b:SetAttribute("HalfLength",nil)
for _,p in b:GetDescendants() do
 if p:IsA("BasePart") then p.Anchored=true end
end
reports.Buoyancy.Value=reports.Buoyancy.Value:gsub("Beach dinghy[^\n]*","Beach dinghy rests on the beach, anchored and excluded from buoyancy.")
reports.Summary.Value=reports.Summary.Value:gsub("3 moving skiffs","2 moving skiffs and 1 grounded dinghy")
local count=0
for _,p in root.Ocean["Offshore wash"]:GetChildren() do
 if p:IsA("Beam") and p.Enabled then
  for _,a in {p.Attachment0,p.Attachment1} do
   local v=a.WorldPosition
   if v.X>=104 and v.X<136 and v.Z>3 and v.Z<46 then p.Enabled=false count+=1 break end
  end
 end
end
local cliff=root.Cliffs["Lee point"]
local function pack(x,y,z,w,h,d,yaw,near)
 local template
 for _,p in cliff:GetChildren() do
  if (p.Position-near).Magnitude<.1 then template=p break end
 end
 local p=assert(template):Clone()
 p.Name="Quay bank stone"
 p.Size=Vector3.new(w,h,d)
 p.CFrame=CFrame.new(x,y,z)*CFrame.Angles(.04,yaw,.1)
 p.Parent=cliff
end
local v=Vector3.new
pack(112.35,-.74,15.3,9,7.8,12,.24,v(108.96,-.96,23.04))
pack(113.7,.05,11.3,8,6.2,9,-.72,v(115.39,-2.35,21.28))
pack(114.8,.18,17.7,6,5.5,8,.42,v(104.14,-2.43,15.89))
note("Shore repairs","Kept Beach dinghy fixed to sand. Added three solid bank stones beneath the dock elbow and disabled "..count.." foam traces trapped between the dock and cottage rocks.")
return count
