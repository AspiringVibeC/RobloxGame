local root=workspace.StarterIsland
local V,cf,rot,rgb,M=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB,Enum.Material
local function model(parent,name)
	local m=Instance.new("Model")
	m.Name=name
	m.Parent=parent
	return m
end
local function part(parent,name,frame,size,color,mat,solid,shape)
	local p=Instance.new("Part")
	p.Anchored=true
	p.CanCollide=solid==true
	p.CanTouch=false
	p.CanQuery=p.CanCollide
	p.Name=name
	p.Shape=shape or Enum.PartType.Block
	p.Size=size
	p.Color=color
	p.Material=mat or M.Wood
	p.CFrame=frame
	p.TopSurface=Enum.SurfaceType.Smooth
	p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=parent
	return p
end
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={workspace.Terrain}
params.IgnoreWater=true
local function ground(x,z)
	local h=workspace:Raycast(V(x,180,z),V(0,-300,0),params)
	return h and h.Position.Y or -60
end
local function beam(parent,name,a,b,d,col,mat,solid)
	return part(parent,name,CFrame.lookAt((a+b)/2,b)*rot(0,math.pi/2,0),V((a-b).Magnitude,d,d),col,mat,solid,Enum.PartType.Cylinder)
end
