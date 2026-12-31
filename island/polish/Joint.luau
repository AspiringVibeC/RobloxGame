-- Fill the taper where the two deck lines diverge beside the shore lantern.
local pier=root.Dock["South pier"]
assert(not pier:FindFirstChild("Shore elbow"))
local elbow=Instance.new("Model")
elbow.Name="Shore elbow"
elbow.Parent=pier
local cf,V,rgb=CFrame.new,Vector3.new,Color3.fromRGB
local f=cf(103,5,15)*CFrame.Angles(0,-math.atan2(22,63),0)
local function timber(name,size,frame,tone,shape)
 local p=Instance.new(shape or "Part")
 p.Name=name p.Material=Enum.Material.Wood p.Color=tone
 p.Anchored=true p.CanTouch=false p.CollisionGroup="WorldStatic"
 p.Size=size p.CFrame=f*frame
 p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=elbow
 return p
end
local oak,tar=rgb(107,79,57),rgb(65,47,36)
-- Pier-local +X edge is 8.55. Quay edge crosses it at Z -11.77.
-- Local X of the wedge runs vertically. Its square end meets the first plank.
timber("Splayed corner board",V(.51,2.98,7.03),cf(7.06,-.186,-8.40)*CFrame.Angles(0,0,math.pi*.5),rgb(125,94,70),"WedgePart")
timber("Outside rubbing board",V(.87,.73,18.6),cf(8.66,-.298,-2.34),oak)
timber("Pier return bearer",V(1.09,1.35,11.36),cf(7.97,-1.095,-5.24),tar)
-- Tie the added return into the first existing pile pair.
timber("Elbow transom",V(12.5,1.18,1.09),cf(2.48,-2.33,-3.95),oak)
local a,b=V(8.48,-5.18,6.82),V(8,-1.27,-3.76)
timber("Raking knee",V(.84,.89,(b-a).Magnitude),CFrame.lookAt((a+b)*.5,b),oak)
for _,z in {-10.6,-7,-3.5,0,3.4,6.2} do
 local bolt=timber("Iron fastener",V(.035,.14,.14),cf(8.85,.082,z)*CFrame.Angles(0,0,math.pi*.5),rgb(62,54,46))
 bolt.Shape=Enum.PartType.Cylinder bolt.Material=Enum.Material.Metal
 bolt.CanCollide=false bolt.CanQuery=false bolt.CollisionGroup="Decorative"
end
note("Dock elbow","Filled the angled joint by the shore lantern with a splayed board, continuous edge trim, return bearer, transom and diagonal knee. Kept existing planks and piles.")

