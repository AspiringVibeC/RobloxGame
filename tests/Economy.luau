-- Run this file in the Studio server command bar during Play.
-- Only local tables are changed. No player profile or DataStore calls.
local C = require(game:GetService("ReplicatedStorage").Catalog)
local E = require(game:GetService("ServerScriptService").Economy)
local d = E.new()
assert(#C.fish >= 20 and #C.rod == 4 and #C.hook == 3 and #C.sinker == 3)
assert(#C.traits + #C.mutations >= 8)
assert(#E.roll(d, "Deep", "Eclipse") == 0)
assert(#E.roll(d, "Puddle", "Clear") == 0)
for _,bad in ipairs({-1,0,0/0,1.1,math.huge,{}, "2", 4}) do
	E.action(d,"buy","rod",bad)
	assert(d.rod == 1 and d.coins == 0)
end
local first = E.roll(d,"Shore","Clear")[1]
assert(first and first.value > 0 and d.xp == first.xp % C.need(1))
assert(d.coins == 50 and d.pearls >= 2 and d.discovered == 1)
E.action(d,"favorite",first.id)
for _ = 1,9 do E.roll(d,"Pond","Clear") end
assert(#d.bag == 10 and #E.roll(d,"Pond","Clear") == 0)
local expected = d.coins
for i = 2,10 do expected += d.bag[i].value end
E.action(d,"sell","all")
E.action(d,"sell","all")
E.action(d,"discard",first.id)
E.action(d,"discard","all")
assert(#d.bag == 1 and d.bag[1].favorite and d.coins == expected)
E.action(d,"favorite",first.id)
E.action(d,"sell",first.id)
assert(d.coins == expected + first.value and d.book[tostring(first.species)].count >= 1)
E.dev(d,"coins",100000)
E.dev(d,"level",12)
assert(#E.roll(d,"Basin","Clear") == 0)
E.action(d,"buy","island",1)
for _,key in ipairs({"rod","hook","sinker","cooler","boat"}) do
	local index = #C[key]
	local cost = C[key][index].price
	local before = d.coins
	E.action(d,"buy",key,index)
	assert(d[key] == index and d.coins == before-cost)
	E.action(d,"buy",key,index)
	assert(d.coins == before-cost)
end
E.action(d,"buy","hook",3)
E.action(d,"buy","sinker",1)
assert(C.stats(d).double == 14 and C.stats(d).maxWeight == 490)
local samples, doubles = 0, 0
for zone in C.zones do
	for _,event in ipairs(C.events) do
		for _ = 1,40 do
			local catches = E.roll(d,zone,event,true,true)
			assert(#catches > 0 and #catches <= 2 and #d.bag == #catches)
			if #catches == 2 then
				assert(catches[1].id ~= catches[2].id)
				doubles += 1
			end
			for _,f in ipairs(catches) do
				local spec = C.fish[f.species]
				assert(spec.zone == zone and (not spec.event or spec.event == event))
				assert(f.weight >= spec.minWeight and f.weight <= spec.maxWeight)
				assert(f.length >= spec.minLength and f.length <= spec.maxLength)
				samples += 1
			end
			E.action(d,"sell","all")
		end
	end
end
E.dev(d,"fish",{species=30,weight=480,trait="Halofin",mutation="Auroraveil"})
local record = d.bag[1]
E.action(d,"sell","all")
E.dev(d,"fish",{species=30,weight=200})
assert(d.book["30"].rarest.id == record.id and d.book["30"].weight == 480)
for i = 1,#C.fish do E.dev(d,"complete",i) end
assert(d.discovered == #C.fish)
return string.format("Economy passed • %d sampled fish, %d doubles, %d species logged", samples, doubles, d.discovered)
