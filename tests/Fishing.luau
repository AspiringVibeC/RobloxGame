-- Studio server command bar, Play. No player state is changed.
local F=require(game.ReplicatedStorage.Fishing)
local C=require(game.ReplicatedStorage.Catalog)
local W=require(game.ServerScriptService.World)
local V=Vector3.new
local origin=V(0,7,-117.5)
local last=0
for i=0,25 do
	local power=F.power(i/20)
	local landing=W.target(origin,V(0,-.25,-1).Unit,38,power,V(0,15,-105))
	assert(landing and W.zone(landing)=="Shore")
	local range=origin.Z-landing.Z
	assert(range>last and math.abs(range-38*power)<.001 and landing.X==0)
	last=range
end
assert(F.power(0)==.2 and F.power(10)==1)
assert(not W.target(origin,Vector3.zAxis,38,1,origin))
assert(not W.target(origin,Vector3.yAxis,38,.5,origin))
assert(not W.target(origin,Vector3.zero,38,1,origin))
assert(not W.zone(V(0,0,0)) and not W.zone(V(601,0,-150)))
assert(not F.waterZone(V(0,0,-230),function(p) return p.X==0 and p.Z==-230 end))
for key,v in {Pond={-23,9,-1,0},Ocean={36,-254,0,-1},Basin={30,-476,-1,-1},Deep={18,-522,-1,-1},Grotto={92,-559,-1,0}} do
	local pos=W.target(V(v[1],7,v[2]),V(v[3],0,v[4]).Unit,38,.6,V(v[1],10,v[2]))
	assert(pos and W.zone(pos)==key,key)
end
local aimed=V(9,0,-140)
local eye=V(2,15,-105)
local p=W.target(origin,(aimed-eye).Unit,38,1,eye)
assert(p and (p-aimed).Magnitude<.1, "Ray missed aimed point")
assert(not W.target(origin,-Vector3.zAxis,38,1,V(0,99,-117.5)))
local results={}
for _,rod in C.rod do
	local total=0
	for k=0,100 do
		local delay=F.waitTime(1,rod,k/100)
		assert(delay>=6 and delay<=15)
		local q=F.challenge(1,rod)
		total+=.625+F.flight(.6)+delay+(q.duration+.22)/2+1.6
	end
	local mean=total/101
	assert(mean>=12 and mean<=25)
	results[rod.name]=mean
	for rarity=1,7 do
		local q=F.challenge(rarity,rod)
		assert(F.waitTime(rarity,rod,1)<=25)
		assert(F.grade(q,(q.duration+.22)/2)=="Perfect")
		assert(F.grade(q,0)=="Miss" and F.grade(q,q.duration)=="Miss")
		local good=false
		local previous=0
		for i=0,1000 do
			local time=q.duration*i/1000
			local x=F.marker(q,time)
			assert(x>=previous)
			previous=x
			local grade=F.grade(q,time)
			if grade=="Good" then good=true end
			assert((math.abs(x-.5)<=q.width*.5)==(grade~="Miss"))
		end
		assert(good)
		if rarity>=3 then assert(q.width<F.challenge(1,rod).width) end
	end
end
return results
