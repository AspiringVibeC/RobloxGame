-- Read-only Edit test. Include Common before running this after the pier pass.
local w=CFrame.new(57,5,-44)*CFrame.Angles(0,-math.atan2(50,58),0)
local p=CFrame.new(103,5,15)*CFrame.Angles(0,-math.atan2(22,63),0)
local params=OverlapParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={root.Dock}
params.RespectCanCollide=true
local result={}
local function lane(name,frame,size)
	local hits={}
	local block=Instance.new("Part")
 block.Name=name block.Size=size block.CFrame=frame block.Anchored=true block.CanCollide=false block.CanTouch=false block.CanQuery=false
 block.Transparency=.56 block.Color=Color3.fromRGB(50,220,150) block.Parent=folder("DEV - clearance")
 for _,part in workspace:GetPartsInPart(block,params) do
		table.insert(hits,part.Name.." "..tostring(part.Position))
	end
	if #hits>0 then block.Color=Color3.fromRGB(255,90,45) end
 result[name]=#hits==0 and "Clear" or hits
end
-- Each lane starts above the highest plank and tests the next five studs.
lane("South pier",p*CFrame.new(0,2.85,29),Vector3.new(8,5,66))
lane("Quay west",w*CFrame.new(26,2.85,10),Vector3.new(29,5,8))
lane("Quay east",w*CFrame.new(58,2.85,14.2),Vector3.new(37,5,8))
for _,x in {12.65,38} do
	lane("Slip "..x,w*CFrame.new(x,2.85,20),Vector3.new(3,5,14))
end
local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Include
ray.RespectCanCollide=true
for _,m in root.Boats:GetChildren() do
	ray.FilterDescendantsInstances={m}
	local sole=m:FindFirstChild("Sole")
	if not sole then continue end
	local a,b=nil,nil
	for _,part in m:GetChildren() do
		if part.Name=="Stem" then
			if a then b=part.Position else a=part.Position end
		end
	end
	local hits=0
	for i=1,19 do
		local pt=a:Lerp(b,i/20)
		if workspace:Raycast(pt+Vector3.yAxis*5,-Vector3.yAxis*12,ray) then hits+=1 end
	end
	result[m.Name]=hits.."/19 centerline floor rays hit"
end
return result
