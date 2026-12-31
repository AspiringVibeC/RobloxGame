-- Shared by the solid hulls and the sparse surface highlights.
local Swell = {}
local tau = 2 * math.pi
function Swell.height(p, t)
	local x,z = p.X,p.Z
	local exposure = math.clamp((math.sqrt(x*x + z*z) - 115)/105, 0, 1)
	local main = (x*.08 - z*.997 - t*3.65) / 18.8
	local crossing = (-x*.31 - z*.951 - t*2.73) / 14.3
	return (.5 + exposure*.14) * (.83*math.sin(tau*main) + .17*math.sin(tau*crossing))
end

function Swell.pose(base,t)
	local p = base.Position
	local f,r = base.LookVector*3,base.RightVector*2
	local bow,stern = Swell.height(p+f,t),Swell.height(p-f,t)
	local right,left = Swell.height(p+r,t),Swell.height(p-r,t)
	local tilted = base.UpVector.Y < .999
	local heave = (tilted and 1.12 or 1)* (bow+stern+right+left)*.25
	local pitch = math.atan((bow-stern)*(tilted and .59 or .46)/6)
	local roll = math.atan((right-left)*.57/4)
	local ease = math.clamp(t/2,0,1)
	ease = ease*ease*(3-2*ease)
	return (base + Vector3.yAxis*(ease*heave))*CFrame.Angles(ease*pitch,0,ease*roll)
end
return Swell
