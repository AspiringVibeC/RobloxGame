local root=workspace.StarterIsland
local function folder(name)
 local f=root:FindFirstChild(name) or Instance.new("Folder")
 f.Name=name f.Parent=root
 return f
end
local reports=folder("FixerReport")
local function note(key,s)
 local v=reports:FindFirstChild(key) or Instance.new("StringValue")
 v.Name=key
 v.Value..=(v.Value=="" and "" or "\n")..tostring(s)
 v.Parent=reports
end
local function solid(p,g)
 assert(p:IsA("BasePart"),p:GetFullName())
 p.CollisionGroup=g
 p.CanCollide=true p.CanTouch=false p.CanQuery=true
end
local function proxy(parent,name,frame,size,g)
 local p=Instance.new("Part")
 p.Name=name p.Anchored=true p.Transparency=1 p.CastShadow=false
 p.Size=size p.CFrame=frame solid(p,g) p.Parent=parent
 return p
end
