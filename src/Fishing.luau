-- Shared geometry and timing. Only the server selects fish and accepts input.
local F = {}

function F.power(held)
	return .2 + .8 * math.clamp(held / 1.25, 0, 1)
end

-- Use only charted terrain and structures for the sight ray. Avatars, other
-- anglers' rods, and local preview dots never steer a cast.
local sight=RaycastParams.new()
sight.FilterType=Enum.RaycastFilterType.Include
local mapped
function F.target(origin, look, distance, power, camera)
	if typeof(look) ~= "Vector3" or not (math.abs(look.Magnitude - 1) < .01) then return nil end
	if type(power) ~= "number" or not (power >= .2 and power <= 1) then return nil end
	if typeof(camera)~="Vector3" or not ((camera-origin).Magnitude<=40 and camera.Y>0) then return nil end
	local bearing = Vector3.new(look.X, 0, look.Z)
	if bearing.Magnitude < .03 or look.Y>.07 then return nil end
	local islands=workspace:FindFirstChild("Isles")
	if mapped~=islands or not islands then
		mapped=islands
		sight.FilterDescendantsInstances={workspace.Terrain,islands}
	end
	local hit=workspace:Raycast(camera,look.Unit*(distance+45),sight)
	local aim=hit and hit.Position or camera+look.Unit*(distance+45)
	local delta=Vector3.new(aim.X-origin.X,0,aim.Z-origin.Z)
	if delta.Magnitude<3 or delta:Dot(bearing)<=0 then return nil end
	-- Stop at the camera hit for steep views. Never jump past a wall or shore.
	local reach=distance*power
	if hit and delta.Magnitude<=reach and hit.Material~=Enum.Material.Water then return nil end
	return Vector3.new(origin.X,0,origin.Z)+delta.Unit*math.min(reach,delta.Magnitude)
end

function F.zone(pos)
	local x,z = pos.X,pos.Z
	if (x+50)^2+(z-14)^2 < 30^2 then return "Pond" end
	if (x-86)^2+(z+560)^2 < 21^2 then return "Grotto" end
	local lake = x*x+(z+540)^2
	if lake < 33^2 then return "Deep" end
	if lake < 131^2 then return "Basin" end
	if x*x+z*z < 160^2 then return "Shore" end
	return "Ocean"
end

function F.flight(power)
	return .67 + .58 * (power - .2) / .8
end

function F.arc(from, to, power, t)
	return from:Lerp(to,t) + Vector3.yAxis * (4*t*(1-t)*(3+7*power))
end

function F.waitTime(rarity, stats, sample)
	local myth,rare=rarity>=6,rarity>=3
	local low=if myth then 14 elseif rare then 10 else 8.25
	local high=if myth then 25 elseif rare then 20 else 15
	-- Faster gear compresses the upper end of the wait, retaining a calm floor.
	return low+(high-low)*math.clamp(sample,0,1)*math.clamp(1-stats.lure/100,.4,1)
end

local widths={.22,.18,.14,.11,.09,.07,.07}
function F.challenge(rarity, stats)
	local width=widths[rarity]+stats.control*.0015+stats.resilience*.001
	return {
		rarity=rarity,
		duration=4.45+stats.resilience*.015,
		width=width,
		perfectWidth=width*.28,
	}
end

-- One continuous pass. Ease through the target so a narrow mark is still readable.
function F.marker(data,elapsed)
	local t=math.clamp((elapsed-.22)/(data.duration-.22),0,1)
	return t+.28*math.sin(2*math.pi*t)/(2*math.pi)
end

function F.grade(data,elapsed)
	local distance=math.abs(F.marker(data,elapsed)-.5)
	if distance<=data.perfectWidth*.5 then return "Perfect" end
	if distance<=data.width*.5 then return "Good" end
	return "Miss"
end

local edges={Vector3.new(2.4,0,0),Vector3.new(-2.4,0,0),Vector3.new(0,0,2.4),Vector3.new(0,0,-2.4)}
function F.waterZone(pos,water)
	if not water(pos) then return nil end
	local key=F.zone(pos)
	-- Limit water to actual pond, open sea, lake and inlet footprints.
	local x,z=pos.X,pos.Z
	if key=="Pond" and (x+50)^2+(z-14)^2>24^2 then return nil end
	if key=="Shore" and x*x+z*z<92^2 then return nil end
	if key=="Basin" and x*x+(z+540)^2>82^2 and not (math.abs(x)<22 and z> -469) then return nil end
	local clear=0
	for _,offset in edges do
		if water(pos+offset) then clear+=1 end
	end
	if clear<3 then return nil end
	return key
end

function F.clearArc(origin,pos,power,chart)
	local start=origin+Vector3.new(0,2,0)
	local prev=start
	for i=1,10 do
		local point=F.arc(start,pos,power,i/10)
		local hit=workspace:Raycast(prev,point-prev,chart)
		if hit and (i<10 or hit.Material~=Enum.Material.Water) then return nil end
		prev=point
	end
	return pos
end
return F
