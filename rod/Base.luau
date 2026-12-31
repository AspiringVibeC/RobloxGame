local tool=Instance.new("Tool")
tool.Name="StarterSpaceRod"
tool.ToolTip="Starter Space Rod"
tool:SetAttribute("DisplayName",tool.ToolTip)
tool.CanBeDropped=false
tool.ManualActivationOnly=true
tool.RequiresHandle=true
local stage=Instance.new("Folder")
stage.Name="Rod fitting bench"
stage.Parent=workspace
tool.Parent=stage
local V,cf,rot,rgb,M=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB,Enum.Material
local graphite,brass,dark,lineColor=rgb(65,55,53),rgb(188,137,75),rgb(40,33,33),rgb(231,205,166)
local function model(parent,name)
 local p=Instance.new("Model") p.Name=name p.Parent=parent return p
end
local function part(parent,name,frame,size,color,material,shape)
 local p=Instance.new("Part")
 p.Anchored=true p.Massless=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
 p.Name=name p.Material=material or M.Metal p.Color=color p.Shape=shape or Enum.PartType.Block
 p.Size=size p.CFrame=frame p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=parent return p
end
local function cyl(parent,name,a,b,d,color,mat)
 local x=(b-a).Unit
 local y=if math.abs(x.Y)>.98 then Vector3.zAxis else Vector3.yAxis
 local z=x:Cross(y).Unit
 return part(parent,name,CFrame.fromMatrix((a+b)/2,x,z:Cross(x),z),V((b-a).Magnitude,d,d),color,mat,Enum.PartType.Cylinder)
end
local function at(p,name,pos)
 local a=Instance.new("Attachment") a.Name=name a.CFrame=p.CFrame:ToObjectSpace(cf(pos)) a.Parent=p return a
end
