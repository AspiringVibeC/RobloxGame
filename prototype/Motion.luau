-- Retarget the reference in torso space. R6 hands are the ends of rigid arms.
local T=require(game.ReplicatedStorage.Angling.Timing)
local frames=require(script.Parent:WaitForChild("Frames"))
local CF,rot,rad=CFrame.new,CFrame.Angles,math.rad
local Motion={}
local function ease(u)
 u=math.clamp(u,0,1)
 return u*u*(3-2*u)
end
local function hold(x,y,z,yaw,pitch)
 return CF(x,y,z)*rot(0,rad(yaw),0)*rot(0,0,rad(pitch))*CF(.26,0,0)
end
local idle=hold(.53,-.60,-1.125,139,14)
local stance=hold(.34,-.55,-1.23,96,14)
local function sample(f,key)
 local i=math.clamp(math.floor(f),1,#frames-1)
 return frames[i][key]:Lerp(frames[i+1][key],math.clamp(f-i,0,1))-frames[1][key]
end

local function rig(a)
 local c=a.tool.Parent
 local torso=c:FindFirstChild("Torso")
 local root=c:FindFirstChild("HumanoidRootPart")
 if not (torso and root) then return end
 local joints={root=root:FindFirstChild("RootJoint"),neck=torso:FindFirstChild("Neck"),
  left=torso:FindFirstChild("Left Hip"),right=torso:FindFirstChild("Right Hip")}
 local base={}
 for name,j in joints do base[name]=j.C0 end
 a.joints,a.base=joints,base
 a.animator=c.Humanoid:FindFirstChildOfClass("Animator")
end
function Motion.reset(a)
 if a.joints then
  for k,j in a.joints do if j.Parent then j.C0=a.base[k] end end
 end
end
local function body(a,offset,neck)
 if not a.joints then rig(a) end
 if not a.joints then return end
 -- Procedural offsets layer over the Animator. Yield to higher priority actions.
 if a.animator then
  for _,track in a.animator:GetPlayingAnimationTracks() do
   if track.Priority~=Enum.AnimationPriority.Core and track.Priority.Value>a.priority.Value then
    local w=math.clamp(track.WeightCurrent,0,1)
    offset,neck=offset:Lerp(CFrame.identity,w),neck:Lerp(CFrame.identity,w)
    break
   end
  end
 end
 a.offset,a.neck=offset,neck
 local j,b=a.joints,a.base
 if j.root then j.root.C0=offset*b.root end
 if j.neck then j.neck.C0=neck*b.neck end
 -- Counter-transform the hips so both soles stay planted during weight transfer.
 local planted=offset:Inverse()
 if j.left then j.left.C0=planted*b.left end
 if j.right then j.right.C0=planted*b.right end
end

local function phase(a,name,marker)
 a.phase,a.marker=name,marker
 a.priority=if name=="FishingIdle" or name=="FishingStance" then Enum.AnimationPriority.Idle else Enum.AnimationPriority.Action
end
function Motion.transition(a,state,start)
 a.previous=a.offset or CFrame.identity
 a.previousNeck=a.neck or CFrame.identity
 if state=="ChargingCast" then
  phase(a,"CastAnticipation","CastStart")
 elseif state=="Casting" then
  a.power=T.charge(start-(a.start or start))
  phase(a,"CastRelease","CastRelease")
 elseif state=="ReelingBack" then
  phase(a,"CastCancel","CastCancel")
 elseif state=="WaitingForBite" then
  phase(a,"FishingStance","BobberSplash")
 end
end

local function reference(f,drive)
 local r,l=sample(f,"hand_r"),sample(f,"hand_l")
 local lift=math.clamp((r.Y/.693+l.Y/.994)*.5,0,1)
 local turn=(sample(f,"clavicle_r").Z-sample(f,"clavicle_l").Z)*145
 local lean=sample(f,"Head").Z*86+4*lift-5*drive
 local yaw=-turn-6*lift+5*drive
 local torso=CF(r.X*.19,sample(f,"pelvis").Y-.045*drive,.14*lift-T.LungeDistance*drive)
  *rot(rad(lean),rad(yaw),rad(3*lift-2*drive))
 local neck=rot(rad(-lean*.64),rad(-yaw*.65),0)
 -- A high, short backswing gives the square head clearance.
 local rod=hold(.53+r.X+.24*lift,-.60+r.Y*.87,-1.125-.34*lift+math.min(0,r.Z)*.4,
  139-77*ease(lift),14+95*lift)
 return rod,torso,neck
end

function Motion.pose(a,t,now)
 local pose,offset,neck=stance,CFrame.identity,CFrame.identity
 local ant,charge=T.AnticipationDuration,T.ChargeDuration
 if a.state=="ChargingCast" then
  local u=math.clamp((t-ant)/charge,0,1)
  local f=if t<ant then 1+6*t/ant else 7+9*u
  phase(a,if t<ant then "CastAnticipation" else "CastCharge",
   if t<ant then "CastStart" elseif T.perfect(T.charge(t)) then "ChargeHeld" else "ChargeBegin")
  pose,offset,neck=reference(f,0)
  if u==1 then pose*=rot(0,0,.009*math.sin((t-ant-charge)*3)) end
 elseif a.state=="Casting" and a.detail=="Invalid" then
  phase(a,"InvalidCast","InvalidCast")
  local u=ease(t/.42)
  pose=a.from:Lerp(idle,u)*rot(0,0,-.13*math.sin(u*math.pi))
  offset=a.previous:Lerp(CFrame.identity,u)
  neck=a.previousNeck:Lerp(CFrame.identity,u)
 elseif a.state=="Casting" then
  local prep=math.max(0,ant-a.power*(ant+charge))
  if t<prep then
   phase(a,"CastAnticipation","CastStart")
   pose,offset,neck=reference(7-6*(prep-t)/ant,0)
  else
   local u=math.clamp((t-prep)/(T.ReleaseDuration-prep),0,1)
   local settle=ease((t-T.ReleaseDuration)/T.FollowThroughDuration)
   local f=if u<1 then 16+6*u else 22+33*settle
   local drive=ease(u)*(1-settle)
   local _,torso,head=reference(f,drive)
   local from,back,gaze=a.from,a.previous,a.previousNeck
   if prep>0 then from,back,gaze=reference(7,0) end
   local extension=hold(.32,-.46,-1.48,94,4)
   local swing=ease(u)
   pose=from:Lerp(extension,swing):Lerp(stance,settle)
   offset=back:Lerp(torso,ease(u*1.3)):Lerp(CFrame.identity,settle)
   neck=gaze:Lerp(head,ease(u*1.3)):Lerp(CFrame.identity,settle)
   if u==1 then
    phase(a,if settle==1 then "FishingStance" else "CastFollowThrough",if settle==1 then "FishingStance" else "FollowThrough")
   else
    phase(a,"CastRelease",if t>=T.LineLaunch then "LineLaunch" else "CastRelease")
   end
  end
 elseif a.state=="ReelingBack" then
  local u=ease(t/T.retrieve)
  pose=a.from:Lerp(idle,u)
  offset=a.previous:Lerp(CFrame.identity,u)
  neck=a.previousNeck:Lerp(CFrame.identity,u)
  if u==1 then phase(a,"FishingIdle") end
 else
  phase(a,"FishingStance","FishingStance")
 end
 body(a,offset,neck)
 return pose
end
return Motion
