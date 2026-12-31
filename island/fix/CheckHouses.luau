-- Optional read-only Edit check after the collision pass.
local island=workspace.StarterIsland
local rp=RaycastParams.new()
rp.FilterType=Enum.RaycastFilterType.Include
rp.CollisionGroup="Player"
rp.RespectCanCollide=true
local function cast(model,position,delta)
	rp.FilterDescendantsInstances={model}
	local r=workspace:Raycast(position,delta,rp)
	return r and r.Instance
end
local counts={open=0,closed=0,wall=0,box=0,drum=0,coil=0,net=0,post=0}
local failures={}
local function test(kind,pass,p)
	if pass then counts[kind]+=1 else table.insert(failures,p:GetFullName().." at "..tostring(p.Position)) end
end
for _,hut in island.Village:GetChildren() do
	local frame=hut["Post and beam"]
	local f=frame.Lintel.CFrame
	local y=frame.Floor.Position.Y+.18-f.Y
	local blocked=false
	for _,x in {-1.4,0,1.4} do
		for _,h in {.5,2.5,4.5} do
			local door=cast(frame,f*Vector3.new(x,y+h,3),f.LookVector*6)
			if door then blocked=true end
		end
	end
	if frame:FindFirstChild("Open door") then test("open",not blocked,frame.Lintel)
	else test("closed",blocked,frame.Lintel) end
end
local types={["Wall core"]="wall",Box="box",["Hemp coil core"]="coil",Pole="post",Stanchion="post"}
for _,group in {island.Village,island.Props} do
	for _,p in group:GetDescendants() do
		if not p:IsA("BasePart") then continue end
		local kind=types[p.Name]
		if p.Name=="Cask" and p.Size.X>3 then kind="drum" end
		if p.Name:match("^Seine panel ") then kind="net" end
		if kind then
			local d=p.CFrame.LookVector*(p.Size.Z/2+.5)
			test(kind,cast(p,p.Position-d,2*d)==p,p)
		end
	end
end
return {checks=counts,failures=failures}
