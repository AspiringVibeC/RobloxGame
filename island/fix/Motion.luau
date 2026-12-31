local r=workspace.StarterIsland
local results={}
for _,b in r.Boats:GetChildren() do results[b.Name]={min=100,max=-100,drift=0,pitch=0,roll=0,step=0} end
local fixed=r.Boats["Beach dinghy"]:GetPivot()
local start=time()
while time()-start<12 do
 for _,b in r.Boats:GetChildren() do
 local p=b:GetPivot() local rest=b:GetAttribute("RestFrame") or fixed
 local delta=p.Position-rest.Position
 local x,y,z=rest:ToObjectSpace(p):ToEulerAnglesXYZ()
 local a=results[b.Name]
 a.min=math.min(a.min,delta.Y) a.max=math.max(a.max,delta.Y)
 a.pitch=math.max(a.pitch,math.abs(math.deg(x))) a.roll=math.max(a.roll,math.abs(math.deg(z)))
 a.drift=math.max(a.drift,Vector2.new(delta.X,delta.Z).Magnitude)
 a.step=math.max(a.step,math.abs((a.last or delta.Y)-delta.Y)) a.last=delta.Y
 end
 game.RunService.Heartbeat:Wait()
end
return results
